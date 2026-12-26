"""Redundancy of clauses by forward chaining (any env; pure Python).

A clause is a pair (body, head): body a tuple of literals (pred, args),
head a tuple of literals or None (a constraint, false :- body). Arguments
starting with an upper-case letter are variables, typed by their first
letter (F face, E edge); head variables not in the body are existential.
Literals are as relational/claudien.py writes them (symmetric relations in
any order; SWAP, kept in step with claudien's language by claudien.set_language).

    redundant(clause, theory)   the theory entails the clause (clauses are
                                (body, head[, head type]); disjunctive and
                                equality heads are tested, never used)
    reduce(clauses, theory)     the clauses not entailed by the theory and the
                                ones kept before them (simplest first)

Entailment is tested as in a chase: the body, with every variable's type, is
frozen into facts; the theory's rules fire on them (a rule whose head already
holds does not fire; existential head variables become fresh entities) for a
few rounds; the clause is entailed if its head then holds, or, for a
constraint, if some constraint of the theory matches the facts. Sound, not
complete (bounded rounds), which is what a filter needs: what it removes
follows from what it keeps.
"""
import itertools
import time
from collections import defaultdict


class OutOfTime(Exception):
    pass

SWAP = {p: (1, 0) for p in ("coaxial", "parallel", "perpendicular", "coplanar", "concentric",
                             "congruent", "same_radius", "same_area", "equal_length")}
SWAP["adjacent"] = (1, 0, 2)                # pred: argument permutation its literals are invariant under
TYPES = {"F": "face", "E": "edge"}


def is_var(a):
    return a[:1].isupper()


def vars_of(lits):
    out = []
    for _, args in lits:
        for a in args:
            if is_var(a) and a not in out:
                out.append(a)
    return out


def variants(lit):
    """The literal and its equivalent argument orders."""
    p, a = lit
    s = SWAP.get(p)
    return {lit} if s is None else {(p, a), (p, tuple(a[i] for i in s))}


class Facts:
    def __init__(self):
        self.by = defaultdict(set)
        self.idx = defaultdict(list)            # (pred, position, value): tuples
        self.n = 0
        self.fresh = 0

    def add(self, lit):
        new = False
        for p, a in variants(lit):
            if a not in self.by[p]:
                self.by[p].add(a)
                for i, x in enumerate(a):
                    self.idx[(p, i, x)].append(a)
                new = True
        self.n += new
        return new

    def entity(self, typ):
        self.fresh += 1
        e = f"_{typ[0]}{self.fresh}"
        self.add((typ, (e,)))
        return e


def with_types(lits):
    return tuple(lits) + tuple((TYPES[v[0]], (v,)) for v in vars_of(lits) if v[0] in TYPES)


def matches(lits, facts, b=None):
    """Assignments of the literals' variables to constants that make them facts."""
    b = dict(b or {})
    lits = sorted(lits, key=lambda l: -sum(not is_var(a) or a in b for a in l[1]))
    yield from _match(lits, facts, b)


def _match(lits, facts, b):
    if not lits:
        yield dict(b)
        return
    (p, args), rest = lits[0], lits[1:]
    cands = facts.by.get(p, ())
    for i, a in enumerate(args):
        x = b.get(a) if is_var(a) else a
        if x is not None:
            c = facts.idx.get((p, i, x), ())
            if len(c) < len(cands):
                cands = c
    for tup in list(cands):
        nb, ok = dict(b), True
        for a, x in zip(args, tup):
            if is_var(a):
                if nb.setdefault(a, x) != x:
                    ok = False
                    break
            elif a != x:
                ok = False
                break
        if ok:
            yield from _match(rest, facts, nb)


def ground_lits(lits, b):
    return [(p, tuple(b.get(a, a) for a in args)) for p, args in lits]


def saturate(body, theory, goal=None, rounds=3, limit=2000, budget=None):
    """Facts of the frozen body after the theory's rules fired (constants = the
    body's variable names, prefixed with '~' so that they are not variables).
    Each round runs the rules without existential variables to a fixpoint,
    then fires the others once, on matches that involve the body's own
    variables (new entities next to them, not next to other new ones); goal(facts) is checked after every step and
    stops the chase when true. Returns (facts, frozen, goal reached)."""
    facts = Facts()
    frozen = {v: f"~{v}" for v in vars_of(body)}
    for lit in with_types(body):
        facts.add(ground_lits([lit], frozen)[0])
    rules = [(with_types(b), h, [v for v in vars_of(h) if v not in vars_of(b)])
             for b, h, *_ in theory if h is not None]
    datalog = [r for r in rules if not r[2]]
    exist = [r for r in rules if r[2]]
    reached = lambda: goal is not None and goal(facts, frozen)

    deadline = time.time() + budget if budget else None

    def fire(rs):
        changed = False
        for b, h, ex in rs:
            if deadline and time.time() > deadline:
                raise OutOfTime
            for m in list(matches(b, facts)):
                if ex and not any(str(x).startswith("~") for x in m.values()):
                    continue                    # new entities only next to the clause's own
                if any(True for _ in matches(h, facts, m)):
                    continue                                    # the head already holds
                m2 = dict(m)
                for v in ex:
                    m2[v] = facts.entity(TYPES[v[0]])
                for lit in ground_lits(h, m2):
                    changed |= facts.add(lit)
        return changed

    if reached():
        return facts, frozen, True
    for _ in range(rounds):
        while fire(datalog):
            if reached():
                return facts, frozen, True
            if facts.n > limit:
                return facts, frozen, False
        if reached():
            return facts, frozen, True
        if not fire(exist) or facts.n > limit:
            break
        if reached():
            return facts, frozen, True
    while fire(datalog) and facts.n <= limit:
        pass
    return facts, frozen, reached()


def redundant(clause, theory, rounds=3, budget=1.0):
    """The theory entails the clause (False when the test takes longer than
    budget seconds: a filter may keep a redundant clause, never drop one)."""
    body, head = clause[:2]
    htype = clause[2] if len(clause) > 2 else "atom"
    theory = [c for c in theory if axiom(c)]
    if htype == "eq":
        return False                        # no equality reasoning: never pruned by the chase
    if head is None:
        cons = [with_types(b) for b, h, *_ in theory if h is None]
        goal = lambda facts, frozen: any(True for c in cons for _ in matches(c, facts))
    elif htype == "or":
        goal = lambda facts, frozen: any(True for l in head for _ in matches((l,), facts, frozen))
    else:
        goal = lambda facts, frozen: any(True for _ in matches(head, facts, frozen))
    try:
        return saturate(body, theory, goal, rounds, budget=budget)[2]
    except OutOfTime:
        return False


def axiom(clause):
    """Usable as a rule of the chase: a constraint or a rule with an atomic
    head (disjunctive heads would need a branching chase, equalities equality
    reasoning; such clauses are only ever tested, never used)."""
    return len(clause) < 3 or clause[2] in ("atom", None)


def complexity(clause):
    body, head = clause[:2]
    return (len(with_types(body)), len(head or ()), str(clause))


def reduce(clauses, theory=(), rounds=3, budget=1.0, stats=None, key=complexity):
    """Indices of the clauses kept: each one not entailed by the theory and the
    clauses kept before it, in the order of key (default: simplest first).
    stats (a dict), if given, counts the tests that ran out of time
    ("timeouts"; those clauses are kept)."""
    order = sorted(range(len(clauses)), key=lambda k: key(clauses[k]))
    kept, keep = list(theory), []
    for k in order:
        t = time.time()
        if not redundant(clauses[k], kept, rounds, budget):
            if stats is not None and time.time() - t >= budget:
                stats["timeouts"] = stats.get("timeouts", 0) + 1
            kept.append(clauses[k])
            keep.append(k)
    return sorted(keep)
