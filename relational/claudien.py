"""Clausal discovery (Claudien, De Raedt and Dehaspe, Machine Learning 26,
1997) over the background knowledge relational/primitives.pl: the most
general clauses that hold in every part of a set.

    python -m relational.claudien [--families simbench/families/canon] [--out DIR]
                                  [--max-body 4] [--max-vars 3]

Faithful to the paper's setting (characteristic induction from
interpretations):

  * each part o is an interpretation; validity is truth in M(B u o), strict
    (every substitution that satisfies the body satisfies the head);
    relational/ground.pl computes the true atoms of the bias predicates by
    calling the background knowledge;
  * clauses are range-restricted, typed, with the head literals of the
    language: one literal, a disjunction of up to max_or literals (Dlab's
    Min..Max lists in the head) or an equality X = Y (as in the paper's
    functional dependencies, section 5.1); by default the disjuncts are
    literals of the bias predicates only, the defined predicates below
    being single heads (the Dlab head templates 1..1:[defined] and
    1..max_or:[constants, relations]; OR_TEMPLATES);
  * "some related entity" is said by unary predicates of the background
    theory B that are generated from the bias before the search
    (ex_coaxial(F) :- coaxial(F, G); see make_defs), never by head
    variables outside the body;
  * the output is the set of valid clauses of the language that no other
    valid clause theta-subsumes (Property 6 of the paper), without the
    tautologies relative to B (the paper's non-redundancy option);
    relational/verify_claudien.py checks soundness, completeness and
    minimality against a brute-force enumeration of the language.

Search (level-wise, body first): from face(F0) and edge(E0), a body is
refined by one literal of the bias (a constant on a variable, a relation
between variables or to a new variable); for each body present in every
part all heads of the language are evaluated at once; valid heads are passed
on to the body's refinements (their clauses would be theta-subsumed); a body
absent from every part gives the constraint false :- Body; a body whose new
literal adds nothing (no new variable, same substitutions) is skipped, its
parent's clauses subsume its own.

Ours, not the paper's: restricting rules to bodies that occur in every part
(vacuous=True gives Claudien proper), the families benchmark around it
(evaluation of each family's clauses on all families) and the redundancy
step (relational/entail.py, a bounded chase with B and the kept rules).
Written: OUT/clauses.json and a readable OUT/report.md.

Language bias: types face (F..) and edge (E..); constants surface/2, side/2,
convexity/2, curve/2; relations face_edge/2, adjacent/3, coaxial/2,
parallel/2, perpendicular/2, coplanar/2, concentric/2, congruent/2 and the
size comparisons same_radius/2, smaller_radius/2, same_area/2, equal_length/2
(between distinct entities); head-only the defined predicates of B. With
--with between,consecutive also Hilbert's order between/3 and its
neighbour relation consecutive/2 (EXTRA_REL). Not in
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
REL = {                                     # predicate: (types, symmetry; see swap())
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
    "adjacent": (("face", "face", "edge"), (1, 0, 2)),  # symmetric in the faces
}
EXTRA_REL = {                               # optional relations (--with)
    "between": (("face", "face", "face"), (2, 1, 0)),   # symmetric in the outer planes
    "consecutive": (("face", "face"), True),            # parallel planes, none between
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
    global PREFIX, TYPE_OF, CONST, REL, BINARY, BODY_PREDS, HEAD_PREDS, DEFS
    PREFIX, CONST, REL = dict(types), dict(consts), dict(rels)
    TYPE_OF = {v: t for t, v in PREFIX.items()}
    BINARY = {p: ts for p, (ts, _) in REL.items() if len(ts) == 2}
    entail.SWAP = {p: swap(p) for p in REL if swap(p) is not None}
    BODY_PREDS = set(body_preds) if body_preds is not None else None
    HEAD_PREDS = set(head_preds) if head_preds is not None else None
    DEFS = make_defs()


def with_relations(names):
    """Add optional relations of EXTRA_REL to the language (and B)."""
    rels = dict(REL)
    for n in names:
        rels[n] = EXTRA_REL[n]
    set_language(PREFIX, CONST, rels, BODY_PREDS, HEAD_PREDS)


def swap(p):
    """The argument permutation relation p's literals are invariant under, or
    None. The symmetry entry of REL is False, True (a symmetric binary
    relation) or the permutation itself (adjacent/3: its faces, between/3:
    its outer planes)."""
    if p not in REL:
        return None
    sym = REL[p][1]
    if sym is True:
        return (1, 0)
    return sym or None


def variants(p, args):
    """The argument tuples equivalent to args under p's symmetry."""
    s = swap(p)
    return {args} if s is None else {args, tuple(args[i] for i in s)}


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
    return (p, min(variants(p, args)))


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


# Defined predicates (background knowledge generated from the bias). Claudien's
# clauses are range-restricted over M(B u o): a head literal with a variable
# that is not in the body would be universally quantified. "Some coaxial face"
# is said by a unary predicate that the background theory B defines, as in
#   ex_coaxial(F) :- coaxial(F, Fh1).
#   ex_coaxial__surface_plane(F) :- coaxial(F, Fh1), surface(Fh1, plane).
# One per relation and argument place of the variable, places equivalent
# under the relation's symmetry counted once, with at most one constant on
# another entity (again once per equivalent place): ex_rel for the first
# place, ex_rel_inv for the second of an asymmetric binary relation,
# ex_rel_TYPE for a place whose type occurs once in the relation, else
# ex_rel_K (place K from 0). For adjacent/3: ex_adjacent(F) :-
# adjacent(F, Fh1, Eh1) with a constant on Fh1 or Eh1, ex_adjacent_edge(E) :-
# adjacent(Fh1, Fh2, E) with a constant on Fh1; for between/3: ex_between
# (an outer plane) and ex_between_1 (the middle one); a constant's name
# carries its variable's place when two other places share a type
# (ex_between__1_surface_plane: the middle plane is planar). B is fixed before the
# search and finite; the predicates are head-only (a body can say the same
# with a variable of its own).
#
# Head templates: ("u", p, c) p(V, c); ("d", name) name(V); on two or more
# variables ("r", rel) rel(V1, V2, ...).

BINARY = {p: ts for p, (ts, _) in REL.items() if len(ts) == 2}


def make_defs():
    """{name: (type, definition literals)} of the defined predicates, the
    defined variable written PREFIX[type] + "0"."""
    out = {}

    def consts(w):
        return [(p, (w, c)) for p, (t, cs) in CONST.items() if t == vtype(w) for c in cs]

    def add(name, t, lit, extra):
        """extra: (label, constant literal); the label names the place of
        the constant's variable when another place has its type ("" else)."""
        out[name] = (t, (lit,))
        for label, c in extra:
            key = f"{name}__{label}{c[0]}_{c[1][1]}"
            assert key not in out, key
            out[key] = (t, (lit, c))
    for rel, (types, _) in REL.items():
        s = swap(rel)
        for pos, t in enumerate(types):
            if s is not None and s[pos] < pos:
                continue                    # equivalent to an earlier place
            args, count = [], Counter()
            for q, tq in enumerate(types):
                if q == pos:
                    args.append(PREFIX[t] + "0")
                else:
                    count[tq] += 1
                    args.append(f"{PREFIX[tq]}h{count[tq]}")
            others = [q for q in range(len(types)) if q != pos
                      and not (s is not None and s[q] != pos and s[q] < q)]
            if pos == 0:
                name = f"ex_{rel}"
            elif len(types) == 2:
                name = f"ex_{rel}_inv"
            elif types.count(t) == 1:
                name = f"ex_{rel}_{t}"
            else:
                name = f"ex_{rel}_{pos}"
            label = {q: (f"{q}_" if sum(types[r] == types[q] for r in others) > 1 else "") for q in others}
            add(name, t, norm_lit((rel, tuple(args))),
                [(label[q], c) for q in others for c in consts(args[q])])
    return out


DEFS = {}                                   # set at the end of the module and by set_language


def def_lits(name, v):
    """The definition of a defined predicate on variable v."""
    t, lits = DEFS[name]
    return rename(lits, {PREFIX[t] + "0": v})


def background_theory():
    """B as clauses for relational/entail.py: each definition in both
    directions (name(V) :- definition; definition :- name(V), the
    definition's other variables existential)."""
    out = []
    for name, (t, lits) in DEFS.items():
        v = PREFIX[t] + "0"
        out.append((lits, ((name, (v,)),), "atom"))
        out.append((((name, (v,)),), lits, "atom"))
    return out


def head_lits(t, vs):
    v = vs[0]
    k = t[0]
    if k == "u":
        return ((t[1], (v, t[2])),)
    if k == "d":
        return ((t[1], (v,)),)
    if k == "r":
        return (norm_lit((t[1], tuple(vs))),)
    raise ValueError(t)


def implied(head, body):
    """The head follows from the body and B: a head literal of the body, or a
    defined predicate whose definition maps into the body with its type
    literals (for these definitions exactly B entailing the clause). Such
    clauses are tautologies relative to B (Claudien's non-redundancy
    option): not reported."""
    if len(head) == 1 and head[0][0] in DEFS:
        return implied(def_lits(head[0][0], head[0][1][0]), tuple(closure(body)))
    has = set(body)
    ex = [a for a in vars_of(head) if "h" in a]
    vs = vars_of(body)
    for assign in itertools.product(*[[v for v in vs if vtype(v) == vtype(e)] for e in ex]):
        m = dict(zip(ex, assign))
        if all(l in has for l in rename(head, m)):
            return True
    return False


def clause_text(body, head, htype="atom"):
    """htype: "atom" (one literal), "or" (a disjunction) or "eq" (an equality X = Y)."""
    body = sorted(body, key=lambda l: (l[0] not in PREFIX, text(l)))      # type literals first
    if not head:
        h = "false"
    elif htype == "or":
        h = " ; ".join(text(l) for l in head)
    elif htype == "eq":
        h = f"{head[0][1][0]} = {head[0][1][1]}"
    else:
        h = conj(head)
    return f"{h} :- {conj(body)}."


# --------------------------------------------------------------------------
#   Subsumption
# --------------------------------------------------------------------------

def closure(body):
    """The body with the type literal of every variable."""
    return set(body) | {(vtype(v), (v,)) for v in vars_of(body)}


def head_items(h):
    """The items of a head key: the disjuncts of a disjunction, else the key itself."""
    if h is None:
        return ()
    return h[1] if h[0][0] == "or" else (h,)


def head_implies(hc, hb, m):
    """Theta-subsumption's head condition: under the renaming m, hc's literals
    (a disjunction's disjuncts) are among hb's."""
    return {rename_head(x, m) for x in head_items(hc)} <= set(head_items(hb))


def subsumes(c, b, hc=None, hb=None):
    """Clause (c, hc) theta-subsumes (b, hb): a mapping of c's variables to b's
    (types kept) puts c's body, types included, inside b's and c's head
    literals among b's (heads are keys). A constraint (hc None) only subsumes
    constraints here."""
    if (hc is None) != (hb is None):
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
        if all(l in bb for l in rename(cb, m)) and (hc is None or head_implies(hc, hb, m)):
            return True
    return False


def _signature(lits):
    """What a subsuming clause's literals must all find in the subsumed one:
    predicates, with the constant of a constant literal."""
    return frozenset((p, args[1]) if p in CONST else (p,) for p, args in lits)


def head_bases(h):
    return frozenset(i[0] for i in head_items(h))


def most_general(clauses):
    """Clauses (body, head key or None) that no other one in the list subsumes
    (theta-subsumption with types, subsumes()); of
    equivalent clauses the first is kept. Closures and signatures are computed
    once; a clause j is tested against k only if j's head templates are among
    k's and j's body signature is inside k's, both necessary for j to subsume k."""
    info = []
    for b, h in clauses:
        cl = closure(b)
        info.append((tuple(cl), cl, vars_of(b), _signature(cl)))
    by = defaultdict(list)
    for k, (b, h) in enumerate(clauses):
        by[(h is None, head_bases(h))].append(k)

    def sub(j, k):
        cb, _, cv, _ = info[j]
        _, bb, bv, _ = info[k]
        return _subsumes(cb, bb, cv, bv, clauses[j][1], clauses[k][1])
    keep = []
    for k, (b, h) in enumerate(clauses):
        sig = info[k][3]
        bases = head_bases(h)
        groups = [frozenset(x) for r in range(0 if h is None else 1, len(bases) + 1)
                  for x in itertools.combinations(sorted(bases), r)]
        dominated = False
        for g in groups:
            for j in by.get((h is None, g), ()):
                if j == k or not info[j][3] <= sig or not sub(j, k):
                    continue
                if j < k or not sub(k, j):       # strictly more general, or equivalent and earlier
                    dominated = True
                    break
            if dominated:
                break
        if not dominated:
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
        self.defs = defaultdict(set)                        # entity: defined predicates true of it
        global OI
        oi, OI = OI, False                                  # B is plain Prolog: no object identity
        for name, (t, lits) in DEFS.items():
            subs, order = evaluate_body(tuple(lits) + ((t, (PREFIX[t] + "0",)),), self)
            i = order.index(PREFIX[t] + "0") if subs else 0
            for e in {sb[i] for sb in subs}:
                self.ext[name].add((e,))
                self.defs[e].add(name)
        OI = oi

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
        if e not in self._feats:
            self._feats[e] = ({("u",) + pc for pc in self.uconst[e]} |
                              {("d", n) for n in self.defs[e]})
        return self._feats[e]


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
    # relations of three or more places: each tuple of distinct variables of
    # the right types, once per symmetry class (the least variant)
    for rel, (types, _) in REL.items():
        if len(types) < 3:
            continue
        ext = m.ext[rel]
        for idx in itertools.permutations(range(len(order)), len(types)):
            if any(vtype(order[i]) != t for i, t in zip(idx, types)):
                continue
            key = tuple(order[i] for i in idx)
            if min(variants(rel, key)) != key:
                continue
            n = sum(c for t, c in Counter(tuple(s[i] for i in idx) for s in subs).items() if t in ext)
            if n:
                sup[(("r", rel), key)] += n
    return sup


# Head keys: (template, variables) for one head template (above); (("or",),
# (key, ...)) for a disjunction of single-literal keys;
# (("eq",), (X, Y)) for an equality-generating head X = Y.
ATOMIC = ("u", "d", "r")                   # the single-literal templates (all of them)
OR_TEMPLATES = ("u", "r")                  # those that may be disjuncts (language bias: with "d" too,
                                           # washer has 5605 valid minimal disjunctions of two literals)


def head_type(h):
    return {"or": "or", "eq": "eq"}.get(h[0][0], "atom")


def hkey_lits(h):
    if h[0][0] == "or":
        return tuple(hkey_lits(k)[0] for k in h[1])
    if h[0][0] == "eq":
        return (("=", h[1]),)
    return head_lits(h[0], h[1])


def rename_head(h, m):
    """A head key under the renaming m."""
    t, vs = h
    if t[0] == "or":
        return (t, tuple(sorted(rename_head(k, m) for k in vs)))
    vs = tuple(m.get(v, v) for v in vs)
    if t[0] == "eq":
        return (t, tuple(sorted(vs)))
    if t[0] == "r":
        vs = min(variants(t[1], vs))
    return (t, vs)


def atomic_holds(h, s, pos, m):
    """Substitution s (variables at pos) satisfies the single-literal head key h."""
    t, vs = h
    if t[0] == "u":
        return (t[1], t[2]) in m.uconst[s[pos[vs[0]]]]
    if t[0] == "d":
        return t[1] in m.defs[s[pos[vs[0]]]]
    if t[0] == "r":
        return tuple(s[pos[v]] for v in vs) in m.ext[t[1]]
    raise ValueError(t)


def special_support(h, subs, order, m):
    """Substitutions satisfying a disjunctive or equality head key."""
    pos = {v: k for k, v in enumerate(order)}
    if h[0][0] == "eq":
        i, j = pos[h[1][0]], pos[h[1][1]]
        return sum(1 for s in subs if s[i] == s[j])
    return sum(1 for s in subs if any(atomic_holds(k, s, pos, m) for k in h[1]))


def disjunctions(st, live, sups, valid, models, max_or):
    """Disjunctive head keys valid for a body: minimal sets of 2..max_or
    single-literal head keys such that every substitution, in every live part,
    satisfies one of them. Candidates: keys satisfied somewhere, not valid on
    their own; a set containing a disjunction already valid (inherited) is not
    minimal. Each substitution is reduced to the bitmask of the candidates it
    satisfies (masks cached per entity, pair and triple of values), then the
    minimal hitting sets of the distinct masks are enumerated by branching on
    the mask with fewest bits."""
    cand = sorted({h for k in live for h, n in sups[k].items() if n and h[0][0] in OR_TEMPLATES} - valid)
    if HEAD_PREDS is not None:
        cand = [h for h in cand if all(l[0] in HEAD_PREDS for l in hkey_lits(h))]
    if len(cand) < 2:
        return []
    bit = {h: 1 << b for b, h in enumerate(cand)}
    masks = set()
    for k in live:
        subs, order = st["subs"][k]
        m = models[k]
        pos = {v: i for i, v in enumerate(order)}
        groups = defaultdict(list)          # variable positions -> candidate keys on them
        for h in cand:
            groups[tuple(pos[v] for v in h[1])].append(h)
        groups = [(ps, hs, {}) for ps, hs in groups.items()]
        for s in subs:
            mask = 0
            for ps, hs, cache in groups:
                key = tuple(s[i] for i in ps)
                v = cache.get(key)
                if v is None:
                    v = 0
                    for h in hs:
                        if atomic_holds(h, s, pos, m):
                            v |= bit[h]
                    cache[key] = v
                mask |= v
            if not mask:
                return []                   # a substitution no candidate covers
            masks.add(mask)
    old = [sum(bit[x] for x in h[1]) for h in valid if h[0][0] == "or" and all(x in bit for x in h[1])]
    found = set()

    def search(chosen, rest):
        if not rest:
            found.add(chosen)
            return
        if bin(chosen).count("1") >= max_or:
            return
        m0 = min(rest, key=lambda x: bin(x).count("1"))
        b = m0
        while b:
            low = b & -b
            b ^= low
            c = chosen | low
            if any(o & c == o for o in old):
                continue                     # contains a valid (inherited) disjunction
            search(c, [x for x in rest if not x & low])
    search(0, sorted(masks))
    minimal = [c for c in found if not any(o != c and o & c == o for o in found)]
    out = []
    for c in sorted(minimal):
        keys = tuple(sorted(h for h in cand if bit[h] & c))
        if len(keys) >= 2:
            out.append((("or",), keys))
    return out


# --------------------------------------------------------------------------
#   Search per set of parts
# --------------------------------------------------------------------------

SUBS_LIMIT = None            # substitutions of one body in one part; more: the body is skipped (None: no limit; a limit is a resource cut, it breaks completeness)
KEEP_LIMIT = 20_000          # a body with more substitutions (all parts) does not keep them for its refinements: they are recomputed
_RECOMPUTED = {}             # the last parent whose substitutions were recomputed: {id: subs}


def parent_subs(par, models):
    """A parent's substitutions: kept, or recomputed from its body (and cached
    while its refinements are evaluated one after the other)."""
    if par["subs"] != "dropped":
        return par["subs"]
    key = id(par)
    if key not in _RECOMPUTED:
        _RECOMPUTED.clear()
        _RECOMPUTED[key] = [evaluate_body(par["body"], m) for m in models]
    return _RECOMPUTED[key]


def subs_of(st, models):
    """A body's substitutions per part, computed from its parent's on first use
    (None if over SUBS_LIMIT somewhere). A parent's substitutions are freed
    when its last refinement has been computed."""
    if "subs" not in st:
        par, lit, ren = st.pop("from")
        psubs = parent_subs(par, models)
        par["kids"] -= 1
        if par["kids"] == 0:
            par["subs"] = None
            _RECOMPUTED.pop(id(par), None)
        if psubs is None:
            st["subs"] = None
            return None
        subs, same = [], True
        try:
            for (s, o), m in zip(psubs, models):
                s2, o2 = extend(s, o, lit, m, SUBS_LIMIT)
                subs.append((s2, [ren[v] for v in o2]))
                same = same and len(o2) == len(o) and len(s2) == len(s)
            st["subs"] = subs
            st["same"] = same
        except TooMany:
            st["subs"] = None
    return st["subs"]


def discover(models, max_lits=4, max_vars=3, log=None, vacuous=False, max_or=3, eq=True):
    """Most general clauses valid in every model whose body occurs in every model.
    models: [Model]. Returns {"rules": [(body, head lits, support, violations)],
    "constraints": [body], "stats": [...]}. Substitutions are kept only for
    bodies that are refined further, and only until their last refinement is
    evaluated; a body with more than KEEP_LIMIT of them does not keep them,
    they are recomputed when its refinements are evaluated (memory against
    time; the search is the same).
    vacuous: a body absent from a part makes the clause true there (Claudien
    proper); default: such a body is not refined and gives no rules.
    max_or: longest disjunctive head (< 2: none).
    eq: also equality-generating heads X = Y (two variables of one type that
    every substitution binds to the same entity)."""
    level = {}
    for t in PREFIX:
        body = ((t, (f"{PREFIX[t]}0",)),)
        level[body] = {"inh": set(), "body": body, "kids": 0,
                       "subs": [([(e,) for (e,) in m.ext[t]], [f"{PREFIX[t]}0"]) for m in models]}
    seen = set(level)
    rules, constraints, known_cons, stats = [], [], set(), []
    depth = 1
    while level:
        t0 = time.time()
        nxt, n_rules, n_cons, n_heads, n_big, n_same = {}, 0, 0, 0, 0, 0
        for body, st in level.items():
            if st.get("conly"):
                # constraint-only: a generalisation is absent from some part, so this body
                # and its refinements are too; they can only be constraints, for which
                # their presence per part is enough (first solution, depth first)
                present = [k for k in st["parts"]
                           if next(iter_subs(plan(body, models[k]), models[k]), None) is not None]
                if not present:
                    if not any(canonical(tuple(l for l in body if l != x))[0] in known_cons for x in body):
                        constraints.append(body)
                        n_cons += 1
                    known_cons.add(body)
                    continue
                for r in refinements(body, max_lits, max_vars):
                    cb, ren = canonical(r)
                    if cb not in nxt and cb not in seen:
                        seen.add(cb)
                        nxt[cb] = {"inh": set(), "conly": True, "parts": present, "body": cb}
                continue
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
            heads = vacuous or all(n > 0 for n in ns)   # rules need the body in every part ...
            live = [k for k, n in enumerate(ns) if n]
            valid = set(st["inh"])
            if heads:
                n_rules, n_heads = self_heads(body, st, live, ns, valid, models, rules, max_or, eq,
                                              n_rules, n_heads)
            # ... but a body present in some parts is still refined: a refinement absent
            # from every part is a constraint
            for r in refinements(body, max_lits, max_vars):
                cb, ren = canonical(r)
                if not heads:
                    if cb not in nxt and cb not in seen:
                        seen.add(cb)
                        nxt[cb] = {"inh": set(), "conly": True, "parts": live, "body": cb}
                    continue
                inh = {rename_head(h, ren) for h in valid}
                if cb in nxt:
                    nxt[cb]["inh"] |= inh
                    continue
                if cb in seen:
                    continue
                seen.add(cb)
                nxt[cb] = {"inh": inh, "from": (st, r[-1], ren), "body": cb, "kids": 0}
                st["kids"] += 1
            if len(body) >= max_lits or st["kids"] == 0:
                st["subs"] = None                    # never refined: not needed any more
            elif sum(ns) > KEEP_LIMIT:
                st["subs"] = "dropped"               # recomputed when the refinements need it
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


def self_heads(body, st, live, ns, valid, models, rules, max_or, eq, n_rules, n_heads):
    """The heads valid for one body, in every live part: atomic heads,
    equalities, disjunctions; those not inherited and not trivial (a head
    literal in the body) are appended to rules. All valid heads are added to
    valid (passed on to the refinements). Returns (n_rules, n_heads)."""
    sups = {k: head_support(*st["subs"][k], models[k]) for k in live}
    cands = set(sups[live[0]])
    for k in live[1:]:
        cands &= set(sups[k])
    if HEAD_PREDS is not None:
        cands = {h for h in cands if all(l[0] in HEAD_PREDS for l in hkey_lits(h))}
    new_valid = []
    for h in sorted(cands - valid):                  # sorted: same output on every run
        n_heads += 1
        if all(sups[k][h] == ns[k] for k in live):
            valid.add(h)
            if not implied(hkey_lits(h), body):      # trivially true: not reported, not retried
                new_valid.append(h)
    for h in new_valid:
        rules.append((body, h, sum(ns), sum(ns[k] - sups[k][h] for k in live)))
        n_rules += 1
    order = st["subs"][live[0]][1]
    if eq and (HEAD_PREDS is None or "=" in HEAD_PREDS):
        for i, j in itertools.combinations(range(len(order)), 2):
            if vtype(order[i]) != vtype(order[j]):
                continue
            h = (("eq",), tuple(sorted((order[i], order[j]))))
            if h in valid:
                continue
            n_heads += 1
            if all(s[i] == s[j] for k in live for s in st["subs"][k][0]):
                valid.add(h)
                rules.append((body, h, sum(ns), 0))
                n_rules += 1
    if max_or >= 2:
        for h in disjunctions(st, live, sups, valid, models, max_or):
            valid.add(h)
            rules.append((body, h, sum(ns), 0))
            n_rules += 1
    return n_rules, n_heads


# --------------------------------------------------------------------------
#   Families benchmark
# --------------------------------------------------------------------------

def plan(body, m):
    """Body literals in an evaluation order for model m: connected to the
    variables bound so far, fewest new variables, smallest relation first
    (filters before joins). The order changes the time, not the answer."""
    todo, bound, out = list(body), set(), []
    while todo:
        def score(l):
            vs = {a for a in l[1] if is_var(a)}
            return (bool(bound) and not vs & bound, len(vs - bound), len(m.ext[l[0]]))
        lit = min(todo, key=score)
        todo.remove(lit)
        out.append(lit)
        bound |= {a for a in lit[1] if is_var(a)}
    return out


def iter_subs(lits, m, b=None):
    """Substitutions (dicts) of the planned literals, depth first (lazily)."""
    b = b or {}
    if not lits:
        yield b
        return
    (p, args), rest = lits[0], lits[1:]
    bound = tuple(i for i, a in enumerate(args) if not is_var(a) or a in b)
    key = tuple(b.get(args[i], args[i]) for i in bound)
    if len(bound) == len(args):
        if key in m.ext[p]:
            yield from iter_subs(rest, m, b)
        return
    cands = m.index_multi(p, bound).get(key, ()) if bound else m.ext[p]
    for t in cands:
        nb = dict(b)
        ok = True
        for i, a in enumerate(args):
            if i in bound:
                continue
            if nb.setdefault(a, t[i]) != t[i]:
                ok = False
                break
        if not ok:
            continue
        if OI:
            new = [nb[a] for a in dict.fromkeys(args) if is_var(a) and a not in b]
            if len(set(new)) < len(new) or not set(new).isdisjoint(b.values()):
                continue
        yield from iter_subs(rest, m, nb)


def key_holds(h, b, m):
    """Substitution b (a dict) satisfies the head key h."""
    t, vs = h
    if t[0] == "or":
        return any(key_holds(k, b, m) for k in vs)
    if t[0] == "eq":
        return b[vs[0]] == b[vs[1]]
    if t[0] == "u":
        return (t[1], t[2]) in m.uconst[b[vs[0]]]
    if t[0] == "d":
        return t[1] in m.defs[b[vs[0]]]
    if t[0] == "r":
        return tuple(b[v] for v in vs) in m.ext[t[1]]
    raise ValueError(t)


def head_vars(h):
    if h[0][0] == "or":
        return [v for k in h[1] for v in head_vars(k)]
    return list(h[1])


def check(clauses, models):
    """{(body, head key or None): {part: (present, violated)}} on every model,
    each 0 or 1: Claudien's test (a solution to Body, \\+ Head?). Depth first:
    the literals up to the one that binds the last head variable are
    enumerated (each value combination of the head variables once), the rest
    of the body only checked for one solution; stops once every head of the
    body is violated."""
    by = defaultdict(list)
    for body, h in clauses:
        by[body].append(h)
    out = defaultdict(dict)
    for body, hs in by.items():
        heads = [h for h in hs if h is not None]
        hv = list(dict.fromkeys(v for h in heads for v in head_vars(h)))
        for part, m in models.items():
            lits = plan(body, m)
            k, bound = 0, set()
            while not set(hv) <= bound:
                bound |= {a for a in lits[k][1] if is_var(a)}
                k += 1
            prefix, rest = lits[:k], lits[k:]
            present, todo, seen = False, list(heads), set()
            for b in iter_subs(prefix, m):
                proj = tuple(b[v] for v in hv)
                if proj in seen:
                    continue
                if next(iter_subs(rest, m, b), None) is None:
                    continue
                seen.add(proj)
                present = True
                todo = [h for h in todo if key_holds(h, b, m)]
                if not todo:
                    break
            for h in hs:
                out[(body, h)][part] = (int(present), 0 if h is None else int(h not in todo))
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
    ap.add_argument("--with", dest="with_rels", default="",
                    help="optional relations to add to the language, comma-separated (claudien.EXTRA_REL: between)")
    a = ap.parse_args()
    if a.with_rels:
        with_relations(a.with_rels.split(","))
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
            "clause": clause_text(body, hkey_lits(h) if h else None, head_type(h) if h else "atom"),
            "kind": "rule" if h else "constraint", "head_type": head_type(h) if h else None,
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


def reduction_order(clause):
    """Simplest body first; for one body, the stronger head first (a defined
    predicate with a longer definition entails, through B, the one it
    extends: ex_coaxial__surface_plane(F) before ex_coaxial(F))."""
    body, head = clause[:2]
    strength = -sum(len(DEFS[l[0]][1]) for l in head if l[0] in DEFS) if head else 0
    c = entail.complexity(clause)
    return (c[0], strength) + c[1:]


def reduce_records(records, families):
    """Mark redundant clauses (relational/entail.py): the general rules are reduced
    among themselves (simplest first; "kept_general"), then each family's other
    clauses against the kept general rules and the family's simpler kept clauses
    ("kept_in": the families where the clause is not redundant)."""
    for r in records:
        if "body" not in r:
            r["body"], r["head"] = parse_clause(r["clause"])
    cl = [(as_lits(r["body"]), as_lits(r["head"]), r.get("head_type") or "atom") for r in records]
    gen = [k for k, r in enumerate(records) if r["general"] and r["kind"] == "rule"]
    stats = {}
    B = background_theory()
    keep = entail.reduce([cl[k] for k in gen], B, stats=stats, key=reduction_order)
    theory = B + [cl[gen[k]] for k in keep]
    kept_gen = {gen[k] for k in keep}
    for k, r in enumerate(records):
        r["kept_general"] = k in kept_gen
        r["kept_in"] = []
    out = {"general": [len(gen), len(keep)], "families": {}}
    for f in families:
        own = [k for k, r in enumerate(records) if f in r["families"] and not (r["general"] and r["kind"] == "rule")]
        st = {}
        kk = entail.reduce([cl[k] for k in own], theory, stats=st, key=reduction_order)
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


DEFS = make_defs()


if __name__ == "__main__":
    main()
