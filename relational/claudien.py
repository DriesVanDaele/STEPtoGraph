"""Clausal discovery (Claudien, De Raedt and Dehaspe 1997) over the background
knowledge relational/primitives.pl: rules that hold in every part of a set.

    python -m relational.claudien [--families simbench/families/canon] [--out DIR]
                                  [--max-body 4] [--max-vars 3]

Each part is one interpretation. A clause Head :- Body is valid in a part
when every substitution that satisfies the body also satisfies the head
(strict, as in Claudien: the search's pruning, the passing on of valid heads
to refinements, most-general selection and the redundancy chase are sound
only for strict validity; near-misses are left to other miners). Head
variables that are not in the body are existential.

Interpretations are ground models: relational/ground.pl lists, per part, the
true atoms of every predicate of the language bias, by calling the
background knowledge. Validity in the ground model is Claudien's test
(no solution to Body, \\+ Head); any predicate of the background knowledge,
or a learned one added to it, can join the bias by being grounded the same
way.

Per family of the families benchmark, the search finds the most general
clauses valid in every part of the family whose body occurs in every part:

  * level-wise from the bodies face(F0) and edge(E0), refining a body by one
    literal of the bias: a constant on a variable, a relation between two
    variables, or a relation to a new variable;
  * a body that is absent from some part is not refined (no specialisation
    can return); one absent from every part (while its parents occur) gives
    the constraint false :- Body ("never" in this family);
  * a head valid for a body is not tried again for its refinements, and of
    two valid heads rel(X, Y) and rel(X, Y), c(Y) only the stronger is kept.

The family's clauses are then evaluated on all parts of all families. A
clause valid wherever its body occurs is a truth of geometry or of the
representation (or a blind spot of the bias); one that other families
violate is a design rule of its family. Written: OUT/clauses.json and a
readable OUT/report.md.

Language bias: types face (F..) and edge (E..); constants surface/2, side/2,
convexity/2, curve/2; relations face_edge/2, adjacent/3, coaxial/2,
parallel/2, perpendicular/2, coplanar/2, concentric/2, congruent/2 and the
size comparisons same_radius/2, smaller_radius/2, same_area/2, equal_length/2
(between distinct entities). Heads: one literal on the body's variables, or a
relation to new variables with at most one constant on one of them. Not in
the bias: smaller_area/2 and shorter/2 (dense orders, half of all pairs) and
numbers of their own (counts, values).
"""
import argparse
import itertools
import json
import re
import subprocess
import tempfile
import time
from collections import Counter, defaultdict
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from relational import entail

ROOT = Path(__file__).resolve().parent.parent
GROUND = ROOT / "relational" / "ground.pl"

CONST = {                                   # predicate: (type, constants)
    "surface": ("face", ["plane", "cylinder", "cone", "sphere", "torus", "bspline"]),
    "side": ("face", ["convex", "concave"]),
    "convexity": ("edge", ["convex", "concave", "smooth"]),
    "curve": ("edge", ["line", "circle", "ellipse"]),
}
REL = {                                     # predicate: (types, symmetric)
    "face_edge": (("face", "edge"), False),
    "coaxial": (("face", "face"), True),
    "parallel": (("face", "face"), True),
    "perpendicular": (("face", "face"), True),
    "coplanar": (("face", "face"), True),
    "concentric": (("face", "face"), True),
    "congruent": (("face", "face"), True),
    "same_radius": (("face", "face"), True),
    "smaller_radius": (("face", "face"), False),
    "same_area": (("face", "face"), True),
    "equal_length": (("edge", "edge"), True),
    "adjacent": (("face", "face", "edge"), False),      # symmetric in the faces
}
PREFIX = {"face": "F", "edge": "E"}       # type: variable prefix (one capital letter)
TYPE_OF = {v: t for t, v in PREFIX.items()}
BODY_PREDS = None                           # None: every predicate may occur in bodies and heads
HEAD_PREDS = None
OI = False                                  # object identity: distinct variables, distinct objects


def set_language(types, consts, rels, body_preds=None, head_preds=None):
    """Use another language than the faces-and-edges one above.
    types: {type: prefix letter}; consts: {pred: (type, [constants])};
    rels: {pred: (types, symmetric)}; body_preds / head_preds: the predicates
    allowed in bodies / heads (None: all)."""
    global PREFIX, TYPE_OF, CONST, REL, BINARY, BODY_PREDS, HEAD_PREDS
    PREFIX, CONST, REL = dict(types), dict(consts), dict(rels)
    TYPE_OF = {v: t for t, v in PREFIX.items()}
    BINARY = {p: ts for p, (ts, _) in REL.items() if len(ts) == 2}
    BODY_PREDS = set(body_preds) if body_preds is not None else None
    HEAD_PREDS = set(head_preds) if head_preds is not None else None


def bias_terms():
    out = [("face", ("face",)), ("edge", ("edge",))]
    out += [(p, (t, "const")) for p, (t, _) in CONST.items()]
    out += [(p, ts) for p, (ts, _) in REL.items()]
    return out


# --------------------------------------------------------------------------
#   Literals and clauses
# --------------------------------------------------------------------------

def vtype(v):
    return TYPE_OF[v[0]]


def is_var(a):
    return a[0].isupper()


def norm_lit(lit):
    """Symmetric arguments in a fixed order."""
    p, args = lit
    if p in REL and REL[p][1]:
        return (p, tuple(sorted(args)))
    if p == "adjacent":
        return (p, tuple(sorted(args[:2])) + args[2:])
    return lit


def text(lit):
    return f"{lit[0]}({', '.join(lit[1])})"


def conj(lits):
    return ", ".join(text(l) for l in lits)


def vars_of(lits):
    out = []
    for _, args in lits:
        for a in args:
            if is_var(a) and a not in out:
                out.append(a)
    return out


def rename(lits, m):
    return tuple(norm_lit((p, tuple(m.get(a, a) for a in args))) for p, args in lits)


def canonical(body):
    """(sorted body, renaming): least over renamings of the variables within each type."""
    by = defaultdict(list)
    for v in vars_of(body):
        by[vtype(v)].append(v)
    best = None
    for perms in itertools.product(*[itertools.permutations(sorted(vs)) for vs in by.values()]):
        m = {}
        for t, perm in zip(by, perms):
            m.update({v: f"{PREFIX[t]}{k}" for k, v in enumerate(perm)})
        b = tuple(sorted(rename(body, m), key=text))
        key = [text(l) for l in b]
        if best is None or key < best[2]:
            best = (b, m, key)
    return best[0], best[1]


def unary(v):
    return [(p, (v, c)) for p, (t, cs) in CONST.items() if t == vtype(v) for c in cs]


def refinements(body, max_lits, max_vars):
    """Bodies with one more literal, in body's naming."""
    if len(body) >= max_lits:
        return
    vs = vars_of(body)
    has = set(body)
    functional = {(p, a[0]) for p, a in body if p in CONST}
    allowed = (lambda p: True) if BODY_PREDS is None else (lambda p: p in BODY_PREDS)
    for v in vs:
        for lit in unary(v):
            if (lit[0], v) not in functional and allowed(lit[0]):
                yield body + (lit,)
    for p, (types, _) in REL.items():
        if not allowed(p):
            continue
        for combo in itertools.product(*[[v for v in vs if vtype(v) == t] + [None] for t in types]):
            if all(a is None for a in combo):
                continue                                    # unconnected
            args, count = [], Counter(vtype(v) for v in vs)
            for a, t in zip(combo, types):
                if a is None:
                    a = f"{PREFIX[t]}{count[t]}"
                    count[t] += 1
                args.append(a)
            if sum(count.values()) > max_vars or len(set(args)) < len(args):
                continue
            lit = norm_lit((p, tuple(args)))
            if lit not in has:
                yield body + (lit,)


# Head templates. On one variable V (a face or an edge), for any binary relation
# rel of the bias with V's type in the first (x) or second (xi) place, and W a
# new variable of the other place's type:
#   ("u", p, c)               p(V, c)
#   ("x", rel[, p, c])        rel(V, W)[, p(W, c)]
#   ("xi", rel[, p, c])       rel(W, V)[, p(W, c)]     (not for symmetric relations)
#   ("xa"[, "F"|"E", p, c])   adjacent(V, Fh1, Eh1)[, p(Fh1|Eh1, c)]
#   ("xa2"[, p, c])           adjacent(Fh1, Fh2, V)[, p(Fh1, c)]  V an edge
# On two or three variables: ("r", rel) rel(V1, V2); ("adj",) adjacent(V1, V2, E).

BINARY = {p: ts for p, (ts, _) in REL.items() if len(ts) == 2}


def head_lits(t, vs):
    v = vs[0]
    k = t[0]
    if k == "u":
        return ((t[1], (v, t[2])),)
    if k in ("x", "xi"):
        types = BINARY[t[1]]
        w = PREFIX[types[1] if k == "x" else types[0]] + "h1"
        lit = norm_lit((t[1], (v, w) if k == "x" else (w, v)))
        return (lit,) + (((t[2], (w, t[3])),) if len(t) > 2 else ())
    if k == "xa":
        lit = norm_lit(("adjacent", (v, "Fh1", "Eh1")))
        if len(t) == 1:
            return (lit,)
        return (lit, (t[2], ("Fh1" if t[1] == "F" else "Eh1", t[3])))
    if k == "xa2":
        return (("adjacent", ("Fh1", "Fh2", v)),) + (((t[1], ("Fh1", t[2])),) if len(t) > 1 else ())
    if k == "r":
        return (norm_lit((t[1], tuple(vs))),)
    if k == "adj":
        return (norm_lit(("adjacent", tuple(vs))),)
    raise ValueError(t)


def implied(head, body):
    """The body contains the head under some assignment of its existential variables."""
    has = set(body)
    ex = [a for a in vars_of(head) if "h" in a]
    vs = vars_of(body)
    for assign in itertools.product(*[[v for v in vs if vtype(v) == vtype(e)] for e in ex]):
        m = dict(zip(ex, assign))
        if all(l in has for l in rename(head, m)):
            return True
    return False


def clause_text(body, head):
    body = sorted(body, key=lambda l: (l[0] not in PREFIX, text(l)))      # type literals first
    return f"{conj(head) if head else 'false'} :- {conj(body)}."


# --------------------------------------------------------------------------
#   Subsumption
# --------------------------------------------------------------------------

def closure(body):
    """The body with the type literal of every variable."""
    return set(body) | {(vtype(v), (v,)) for v in vars_of(body)}


def subsumes(c, b, hc=None, hb=None):
    """Clause (c, hc) theta-subsumes (b, hb): a mapping of c's variables to b's
    (types kept) puts c's body, types included, inside b's and hc onto hb.
    Heads are keys (template, variables) or None (constraints)."""
    if (hc is None) != (hb is None) or (hc is not None and hc[0] != hb[0]):
        return False
    cb, bb = closure(c), closure(b)
    if len(cb) > len(bb):
        return False
    return _subsumes(tuple(cb), bb, vars_of(c), vars_of(b), hc, hb)


def _subsumes(cb, bb, cv, bv, hc, hb):
    """subsumes() on precomputed closures (cb a tuple, bb a set) and variables."""
    for img in itertools.product(*[[w for w in bv if vtype(w) == vtype(v)] for v in cv]):
        if OI and len(set(img)) < len(img):
            continue                        # object identity: subsumption keeps variables apart
        m = dict(zip(cv, img))
        if all(l in bb for l in rename(cb, m)) and (hc is None or rename_head(hc, m) == hb):
            return True
    return False


def _signature(lits):
    """What a subsuming clause's literals must all find in the subsumed one:
    predicates, with the constant of a constant literal."""
    return frozenset((p, args[1]) if p in CONST else (p,) for p, args in lits)


def most_general(clauses):
    """Clauses (body, head key or None) that no other one in the list subsumes
    with a smaller body (equal size: the first is kept). Closures, sizes and
    signatures are computed once; a pair is tested only if the candidate's
    signature is contained in the clause's (a necessary condition)."""
    info = []
    for b, h in clauses:
        cl = closure(b)
        info.append((tuple(cl), cl, vars_of(b), len(cl), _signature(cl)))
    by = defaultdict(list)
    for k, (b, h) in enumerate(clauses):
        by[h[0] if h else None].append(k)
    keep = []
    for k, (b, h) in enumerate(clauses):
        _, bb, bv, n, sig = info[k]
        sub = False
        for j in by[h[0] if h else None]:
            if j == k:
                continue
            cb, _, cv, nj, sigj = info[j]
            if not (nj < n or (nj == n and j < k)) or not sigj <= sig:
                continue
            if _subsumes(cb, bb, cv, bv, clauses[j][1], h):
                sub = True
                break
        if not sub:
            keep.append(k)
    return keep


# --------------------------------------------------------------------------
#   Ground models
# --------------------------------------------------------------------------

class Model:
    """The true atoms of the bias predicates in one part, with indexes."""

    def __init__(self, atoms):
        self.ext = defaultdict(set)
        for p, args in atoms:
            if p in REL and len(args) >= 2 and args[0] == args[1]:
                continue                    # relations hold between distinct entities (congruent/2 is reflexive)
            self.ext[p].add(args)
        self.idx = {}
        self.type = {e: t for t in PREFIX for (e,) in self.ext[t]}
        self.uconst = defaultdict(set)
        for p, (_, cs) in CONST.items():
            for e, c in self.ext[p]:
                if c in cs:                                 # not side(F, none) of planes etc.
                    self.uconst[e].add((p, c))
        self._feats = {}

    def index(self, p, pos):
        key = (p, pos)
        if key not in self.idx:
            d = defaultdict(list)
            for t in self.ext[p]:
                d[t[pos]].append(t)
            self.idx[key] = d
        return self.idx[key]

    def index_multi(self, p, positions):
        """{values at positions: [tuples]} of predicate p."""
        key = (p, positions)
        if key not in self.idx:
            d = defaultdict(list)
            for t in self.ext[p]:
                d[tuple(t[i] for i in positions)].append(t)
            self.idx[key] = d
        return self.idx[key]

    def feats(self, e):
        """Head templates on one variable that hold for entity e."""
        if e in self._feats:
            return self._feats[e]
        out = {("u",) + pc for pc in self.uconst[e]}
        t = self.type.get(e)
        for rel, types in BINARY.items():
            sym = REL[rel][1]
            for k, pos, other in (("x", 0, 1), ("xi", 1, 0)):
                if types[pos] != t or (k == "xi" and sym):
                    continue
                for tup in self.index(rel, pos).get(e, []):
                    out.add((k, rel))
                    out |= {(k, rel) + pc for pc in self.uconst[tup[other]]}
        if "adjacent" not in REL:
            pass
        elif t == "face":
            for _, g, x in self.index("adjacent", 0).get(e, []):
                out.add(("xa",))
                out |= {("xa", "F") + pc for pc in self.uconst[g]}
                out |= {("xa", "E") + pc for pc in self.uconst[x]}
        else:
            for f, _, _ in self.index("adjacent", 2).get(e, []):
                out.add(("xa2",))
                out |= {("xa2",) + pc for pc in self.uconst[f]}
        self._feats[e] = out
        return out


def ground(parts, jobs=8):
    """{part: Model} from relational/ground.pl."""
    with tempfile.NamedTemporaryFile("w", suffix=".pl", delete=False) as fh:
        for p, ts in bias_terms():
            fh.write(f"bias({p}, [{', '.join(ts)}]).\n")
        spec = fh.name
    parts = [str(p) for p in parts]
    chunks = [parts[k:k + 20] for k in range(0, len(parts), 20)]

    def run(c):
        return subprocess.run(["swipl", str(GROUND), "--", spec, *c],
                              capture_output=True, text=True, check=True).stdout
    atoms = {}
    with ThreadPoolExecutor(jobs) as ex:
        for txt in ex.map(run, chunks):
            cur = None
            for line in txt.splitlines():
                if line.startswith("# "):
                    cur = atoms.setdefault(line[2:], [])
                elif line:
                    p, *args = line.split("\t")
                    cur.append((p, tuple(args)))
    Path(spec).unlink()
    return {p: Model(atoms.get(p, [])) for p in parts}


# --------------------------------------------------------------------------
#   Substitutions and head counts
# --------------------------------------------------------------------------

class TooMany(Exception):
    pass


def extend(subs, order, lit, m, limit=None):
    """Substitutions of order + new variables that also satisfy lit (TooMany if
    there would be more than limit). The roles of lit's arguments (bound
    variable, constant, new variable) are worked out once; candidates are
    looked up by all bound arguments at once."""
    p, args = lit
    pos = {v: k for k, v in enumerate(order)}
    get = []                                    # per argument: index in s, or None (constant / new)
    for a in args:
        get.append(pos[a] if a in pos else None)
    isv = [is_var(a) for a in args]
    new = [a for a in dict.fromkeys(args) if a not in pos and is_var(a)]
    ext = m.ext[p]
    if not new:
        # (symmetric relations are grounded in both orders)
        return [s for s in subs if tuple(s[g] if g is not None else a for g, a in zip(get, args)) in ext], order
    bound = tuple(i for i in range(len(args)) if get[i] is not None or not isv[i])
    bget = [(get[i], args[i]) for i in bound]
    first = [args.index(a) for a in new]        # where each new variable is read from
    dups = [(i, args.index(a)) for i, a in enumerate(args) if a in new and args.index(a) != i]
    idx = m.index_multi(p, bound) if bound else None
    out = []
    for s in subs:
        if bound:
            cands = idx.get(tuple(s[g] if g is not None else a for g, a in bget), ())
        else:
            cands = ext
        for t in cands:
            if dups and any(t[i] != t[j] for i, j in dups):
                continue
            vals = tuple(t[i] for i in first)
            if OI and (len(set(vals)) < len(vals) or not set(vals).isdisjoint(s)):
                continue
            out.append(s + vals)
        if limit and len(out) > limit:
            raise TooMany
    return out, order + new


def evaluate_body(body, m):
    """(substitutions, variable order) of a body from scratch."""
    todo = list(body)
    subs, order = [()], []
    while todo:
        bound = set(order)
        def score(l):
            vs = [a for a in l[1] if is_var(a)]
            return (not any(v in bound for v in vs) and bool(order), -sum(v in bound for v in vs))
        lit = min(todo, key=score)
        todo.remove(lit)
        subs, order = extend(subs, order, lit, m)
        if not subs:
            break
    return subs, order


def head_support(subs, order, m, types_only=None):
    """{(template, vars): number of substitutions satisfying it}."""
    sup = Counter()
    for i, v in enumerate(order):
        cnt = Counter(s[i] for s in subs)
        for e, k in cnt.items():
            for t in m.feats(e):
                sup[(t, (v,))] += k
    # binary relations: the value pairs of two variables are counted once, then
    # looked up per relation (both orders of the pair)
    for i, j in itertools.combinations(range(len(order)), 2):
        vi, vj = order[i], order[j]
        rels = [(rel, types) for rel, types in BINARY.items()
                if types in ((vtype(vi), vtype(vj)), (vtype(vj), vtype(vi)))]
        if not rels:
            continue
        pairs = Counter((s[i], s[j]) for s in subs)
        for rel, types in rels:
            ext = m.ext[rel]
            for a, b, x, y in ((i, j, vi, vj), (j, i, vj, vi)):
                if types != (vtype(x), vtype(y)) or (REL[rel][1] and a > b):
                    continue
                if a == i:
                    n = sum(k for pr, k in pairs.items() if pr in ext)
                else:
                    n = sum(k for (u, w), k in pairs.items() if (w, u) in ext)
                if n:
                    key = tuple(sorted((x, y))) if REL[rel][1] else (x, y)
                    sup[(("r", rel), key)] += n
    if "adjacent" not in REL:
        return sup
    faces = [i for i, v in enumerate(order) if vtype(v) == "face"]
    edges = [i for i, v in enumerate(order) if vtype(v) == "edge"]
    adj = m.ext["adjacent"]
    for i, j in itertools.combinations(faces, 2):
        for k in edges:
            n = sum(c for t, c in Counter((s[i], s[j], s[k]) for s in subs).items() if t in adj)
            if n:
                a, b = sorted((order[i], order[j]))
                sup[(("adj",), (a, b, order[k]))] += n
    return sup


def hkey_lits(h):
    return head_lits(h[0], h[1])


def rename_head(h, m):
    """A head key (template, variables) under the renaming m."""
    t, vs = h
    vs = tuple(m.get(v, v) for v in vs)
    if t[0] == "adj":
        vs = tuple(sorted(vs[:2])) + vs[2:]
    elif t[0] == "r" and REL[t[1]][1]:
        vs = tuple(sorted(vs))
    return (t, vs)


# --------------------------------------------------------------------------
#   Search per set of parts
# --------------------------------------------------------------------------

SUBS_LIMIT = 100_000         # substitutions of one body in one part; more: the body is skipped


def subs_of(st, models):
    """A body's substitutions per part, computed from its parent's on first use
    (None if over SUBS_LIMIT somewhere)."""
    if "subs" not in st:
        par, lit, ren = st.pop("from")
        if par["subs"] is None:
            st["subs"] = None
            return None
        subs, same = [], True
        try:
            for (s, o), m in zip(par["subs"], models):
                s2, o2 = extend(s, o, lit, m, SUBS_LIMIT)
                subs.append((s2, [ren[v] for v in o2]))
                same = same and len(o2) == len(o) and len(s2) == len(s)
            st["subs"] = subs
            st["same"] = same
        except TooMany:
            st["subs"] = None
    return st["subs"]


def discover(models, max_lits=4, max_vars=3, log=None, vacuous=False):
    """Most general clauses valid in every model whose body occurs in every model.
    models: [Model]. Returns {"rules": [(body, head lits, support, violations)],
    "constraints": [body], "stats": [...]}. Substitutions are kept only for
    bodies that are refined further, and only until their refinements are
    evaluated (memory: two levels at a time, the last one never).
    vacuous: a body absent from a part makes the clause true there (Claudien
    proper); default: such a body is not refined and gives no rules."""
    level = {}
    for t in PREFIX:
        body = ((t, (f"{PREFIX[t]}0",)),)
        level[body] = {"inh": set(),
                       "subs": [([(e,) for (e,) in m.ext[t]], [f"{PREFIX[t]}0"]) for m in models]}
    seen = set(level)
    rules, constraints, known_cons, stats = [], [], set(), []
    depth = 1
    while level:
        t0 = time.time()
        nxt, n_rules, n_cons, n_heads, n_big, n_same = {}, 0, 0, 0, 0, 0
        for body, st in level.items():
            if subs_of(st, models) is None:
                n_big += 1
                continue
            if st.get("same"):
                # no contribution (as in the DTAI Claudien): the new literal binds no new
                # variable and holds for every substitution of the parent, so this body's
                # heads and refinements are those of the parent's, which is more general
                st["subs"] = None
                n_same += 1
                continue
            ns = [len(s) for s, _ in st["subs"]]
            if all(n == 0 for n in ns):
                if not any(canonical(tuple(l for l in body if l != x))[0] in known_cons for x in body):
                    constraints.append(body)
                    n_cons += 1
                known_cons.add(body)
                continue
            if any(n == 0 for n in ns) and not vacuous:
                continue
            live = [k for k, n in enumerate(ns) if n]
            sups = {k: head_support(*st["subs"][k], models[k]) for k in live}
            cands = set(sups[live[0]])
            for k in live[1:]:
                cands &= set(sups[k])
            if HEAD_PREDS is not None:
                cands = {h for h in cands if all(l[0] in HEAD_PREDS for l in hkey_lits(h))}
            valid = set(st["inh"])
            new_valid = []
            for h in sorted(cands - st["inh"]):         # sorted: same output on every run
                n_heads += 1
                if all(sups[k][h] == ns[k] for k in live):
                    lits = hkey_lits(h)
                    if implied(lits, body):
                        valid.add(h)                    # trivially true: not reported, not retried
                        continue
                    new_valid.append(h)
                    valid.add(h)
            for h in new_valid:                          # keep the strongest of rel / rel + constant
                lits = hkey_lits(h)
                if any(len(hkey_lits(g)) > len(lits) and hkey_lits(g)[:len(lits)] == lits for g in new_valid):
                    continue
                rules.append((body, h, sum(ns), sum(ns[k] - sups[k][h] for k in live)))
                n_rules += 1
            del sups
            for r in refinements(body, max_lits, max_vars):
                cb, ren = canonical(r)
                inh = {rename_head(h, ren) for h in valid}
                if cb in nxt:
                    nxt[cb]["inh"] |= inh
                    continue
                if cb in seen:
                    continue
                seen.add(cb)
                nxt[cb] = {"inh": inh, "from": (st, r[-1], ren)}
            if len(body) >= max_lits:
                st["subs"] = None                    # never refined: not needed any more
        stats.append({"level": depth, "bodies": len(level), "heads tried": n_heads, "rules": n_rules,
                      "constraints": n_cons, "too large": n_big, "no contribution": n_same,
                      "seconds": round(time.time() - t0, 1)})
        if log:
            log(stats[-1])
        level, depth = nxt, depth + 1
    keep = most_general([(b, h) for b, h, *_ in rules])
    rules = [rules[k] for k in keep]
    keep = most_general([(b, None) for b in constraints])
    constraints = [constraints[k] for k in keep]
    return {"rules": rules, "constraints": constraints, "stats": stats}


# --------------------------------------------------------------------------
#   Families benchmark
# --------------------------------------------------------------------------

def check(clauses, models):
    """{(body, head key or None): {part: (N, violations)}} on every model."""
    by = defaultdict(list)
    for body, h in clauses:
        by[body].append(h)
    out = defaultdict(dict)
    for body, hs in by.items():
        for part, m in models.items():
            subs, order = evaluate_body(body, m)
            n = len(subs)
            sup = head_support(subs, order, m) if n and any(h is not None for h in hs) else {}
            for h in hs:
                out[(body, h)][part] = (n, 0 if h is None else n - sup.get(h, 0))
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--families", default=str(ROOT / "simbench" / "families" / "canon"))
    ap.add_argument("--only", default="", help="comma-separated families (default all)")
    ap.add_argument("--out", default=str(ROOT / "experimental_results" / "claudien"))
    ap.add_argument("--max-body", type=int, default=4, help="literals in a body, the type literal included")
    ap.add_argument("--max-vars", type=int, default=3)
    ap.add_argument("--jobs", type=int, default=8)
    ap.add_argument("--reduce-only", action="store_true",
                    help="redo the redundancy step and the report on OUT/clauses.json")
    a = ap.parse_args()
    out = Path(a.out)
    if a.reduce_only:
        d = json.loads((out / "clauses.json").read_text())
        fams = {d2.name: sorted(d2.glob("*.pl")) for d2 in sorted(Path(a.families).iterdir()) if d2.is_dir()}
        d["reduction"] = reduce_records(d["clauses"], list(d["families"]))
        print(f"redundancy: {d['reduction']}")
        (out / "clauses.json").write_text(json.dumps(d, indent=1))
        for k in ("max_body", "max_vars"):
            setattr(a, k, d["settings"][k])
        report(d["clauses"], list(d["families"]), fams, a, out)
        return
    out.mkdir(parents=True, exist_ok=True)
    fams = {d.name: [str(p) for p in sorted(d.glob("*.pl"))]
            for d in sorted(Path(a.families).iterdir()) if d.is_dir()}
    t0 = time.time()
    models = ground([p for ps in fams.values() for p in ps], a.jobs)
    print(f"ground models of {len(models)} parts: {time.time() - t0:.0f}s", flush=True)
    mine = {k: v for k, v in fams.items() if not a.only or k in a.only.split(",")}

    def one(f):
        t = time.time()
        r = discover([models[p] for p in mine[f]], a.max_body, a.max_vars)
        r["seconds"] = round(time.time() - t, 1)
        return f, r
    found = {}
    for f, r in map(one, mine):
        found[f] = r
        print(f"{f}: {len(r['rules'])} rules, {len(r['constraints'])} constraints, {r['seconds']}s "
              f"(bodies per level {[s['bodies'] for s in r['stats']]})", flush=True)

    clauses = defaultdict(set)
    for f, r in found.items():
        for body, h, *_ in r["rules"]:
            clauses[(body, h)].add(f)
        for body in r["constraints"]:
            clauses[(body, None)].add(f)
    t0 = time.time()
    res = check(list(clauses), models)
    print(f"cross-check: {len(clauses)} clauses on {len(models)} parts, {time.time() - t0:.0f}s", flush=True)

    records = []
    for (body, h), owners in clauses.items():
        per = {}
        for f, parts in fams.items():
            cnt = [res[(body, h)][p] for p in parts]
            present = [(n, v) for n, v in cnt if n > 0]
            if h is None:
                st = "violated" if present else "holds"
            elif not present:
                st = "absent"
            elif all(v == 0 for n, v in present):
                st = "holds" if len(present) == len(parts) else "holds where present"
            else:
                st = "violated"
            per[f] = {"status": st, "present": len(present),
                      "violating": sum(v > 0 for n, v in present)}
        violated = sorted(f for f in fams if per[f]["status"] == "violated")
        records.append({
            "clause": clause_text(body, hkey_lits(h) if h else None), "kind": "rule" if h else "constraint",
            "body": body, "head": hkey_lits(h) if h else None,
            "families": sorted(owners), "body_literals": len(body),
            "occurs_in": sum(per[f]["status"] != "absent" for f in fams),
            "violated_in": violated, "general": not violated, "per_family": per,
        })
    t0 = time.time()
    reduction = reduce_records(records, list(mine))
    print(f"redundancy: {reduction}, {time.time() - t0:.0f}s", flush=True)
    (out / "clauses.json").write_text(json.dumps({
        "settings": vars(a), "reduction": reduction,
        "families": {f: {"stats": r["stats"], "seconds": r["seconds"]} for f, r in found.items()},
        "clauses": records}, indent=1))
    report(records, list(mine), fams, a, out)


def as_lits(x):
    return None if x is None else tuple((p, tuple(args)) for p, args in x)


def parse_clause(s):
    """(body, head) of a clause as clause_text writes it."""
    h, b = s.rstrip(".").split(" :- ")
    lits = lambda t: tuple((p, tuple(x.strip() for x in a.split(",")))
                           for p, a in re.findall(r"(\w+)\(([^)]*)\)", t))
    return lits(b), (None if h == "false" else lits(h))


def reduce_records(records, families):
    """Mark redundant clauses (relational/entail.py): the general rules are reduced
    among themselves (simplest first; "kept_general"), then each family's other
    clauses against the kept general rules and the family's simpler kept clauses
    ("kept_in": the families where the clause is not redundant)."""
    for r in records:
        if "body" not in r:
            r["body"], r["head"] = parse_clause(r["clause"])
    cl = [(as_lits(r["body"]), as_lits(r["head"])) for r in records]
    gen = [k for k, r in enumerate(records) if r["general"] and r["kind"] == "rule"]
    stats = {}
    keep = entail.reduce([cl[k] for k in gen], (), stats=stats)
    theory = [cl[gen[k]] for k in keep]
    kept_gen = {gen[k] for k in keep}
    for k, r in enumerate(records):
        r["kept_general"] = k in kept_gen
        r["kept_in"] = []
    out = {"general": [len(gen), len(keep)], "families": {}}
    for f in families:
        own = [k for k, r in enumerate(records) if f in r["families"] and not (r["general"] and r["kind"] == "rule")]
        st = {}
        kk = entail.reduce([cl[k] for k in own], theory, stats=st)
        for j in kk:
            records[own[j]]["kept_in"].append(f)
        out["families"][f] = [len(own), len(kk), st.get("timeouts", 0)]
    out["timeouts_general"] = stats.get("timeouts", 0)
    return out


def report(records, found, fams, a, out):
    rules = [r for r in records if r["kind"] == "rule"]
    general = sorted((r for r in rules if r["general"] and r.get("kept_general", True)),
                     key=lambda r: (r["body_literals"], -r["occurs_in"], r["clause"]))
    lines = ["# Claudien on the families benchmark\n",
             f"Body up to {a.max_body} literals and {a.max_vars} variables, strict validity. "
             f"{len(records)} distinct clauses ({len(rules)} rules, {len(records) - len(rules)} constraints). "
             f"{sum(r['general'] for r in rules)} rules hold in every family where their body occurs: truths of "
             f"geometry or of the representation, or blind spots of the bias; {len(general)} of them are not "
             f"entailed by simpler ones (relational/entail.py). The others are violated by some family. Below, "
             f"only clauses not entailed by the general rules and simpler clauses of their family.\n",
             "## Rules that hold everywhere (simplest first, first 40)\n", "```prolog"]
    lines += [r["clause"] for r in general[:40]] + ["```\n"]
    for f in found:
        own = [r for r in records if f in r["families"] and (f in r.get("kept_in", [f]))]
        # distinctive: violated by at least half the other families where the body occurs; simplest first
        dist = sorted((r for r in own if r["occurs_in"] > 1 and len(r["violated_in"]) >= (r["occurs_in"] - 1) / 2),
                      key=lambda r: (r["body_literals"], -len(r["violated_in"]), r["clause"]))
        lines.append(f"## {f}\n")
        lines.append(f"{sum(r['kind'] == 'rule' for r in own)} rules and {sum(r['kind'] == 'constraint' for r in own)} "
                     f"constraints valid in all {len(fams[f])} parts and not redundant; {len(dist)} of them are distinctive (violated by at "
                     f"least half the other families where their body occurs). Simplest first:\n")
        lines.append("```prolog")
        for r in dist[:15]:
            lines.append(f"{r['clause']}\n    % violated in {len(r['violated_in'])} of the "
                         f"{r['occurs_in'] - 1} other families where the body occurs")
        lines.append("```\n")
    (out / "report.md").write_text("\n".join(lines))


if __name__ == "__main__":
    main()
