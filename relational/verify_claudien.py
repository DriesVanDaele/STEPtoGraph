"""Brute-force check of relational/claudien.py: soundness, completeness and
minimality of claudien.discover with respect to its language bias and the data.

    python -m relational.verify_claudien [--families washer,housing] [--max-body 3] [--max-vars 2]

For a small language (by default bodies of at most 2 literals besides the
type literal and at most 2 variables), every body and every head of the
language is enumerated and checked directly on the ground models, with
nothing taken from claudien.py but the language (the tables CONST, REL,
PREFIX and the definitions DEFS of the background predicates) and the ground
atoms of the bias predicates:

  * bodies: every connected set of literals over a fixed pool of variables,
    no variable twice in one literal, at most one constant per functional
    attribute and variable, plus the type literal of one variable (the
    root), as claudien.refinements builds them;
  * substitutions: a backtracking join over the entities, written anew here;
  * heads: every head of the bias, generated from the tables (one literal,
    the defined predicates of B included; a disjunction of 2..max_or
    literals, of the templates claudien.OR_TEMPLATES; X = Y); a defined predicate is evaluated from its definition
    by a search written here;
  * validity: strict, in every part (rules: the body occurs in every part;
    constraints: the body occurs in no part); tautologies relative to B (a
    head literal in the body, or a defined predicate whose definition maps
    into the body) are left out.

Checked:
  sound      every clause discover reports is valid;
  complete   every valid clause of the language is theta-subsumed by a
             reported one (the reported body maps into the clause's body,
             types included, and the reported head literals onto head
             literals of the clause);
  minimal    no reported clause is theta-subsumed by another reported one.

Disjunctions are enumerated in their reduced form only: a disjunct no
substitution satisfies is dropped, and disjunctions containing a valid
single head or a valid shorter disjunction are not listed (each such clause
is subsumed by the shorter valid one, which is itself checked).
"""
import argparse
import itertools
import time
from collections import defaultdict
from pathlib import Path

from relational import claudien as C


# --------------------------------------------------------------------------
#   Language, enumerated from the tables
# --------------------------------------------------------------------------

def var_pool(max_vars):
    return {t: [f"{p}{k}" for k in range(max_vars)] for t, p in C.PREFIX.items()}


def vt(v):
    return C.TYPE_OF[v[0]]


def isvar(a):
    return a[:1].isupper()


def body_literals(pool):
    """Every non-type body literal over the pool (no variable twice)."""
    out = []
    for p, (t, cs) in C.CONST.items():
        for v in pool[t]:
            out += [(p, (v, c)) for c in cs]
    for p, (types, sym) in C.REL.items():
        for args in itertools.product(*[pool[t] for t in types]):
            if len(set(args)) < len(args):
                continue
            if C.norm_lit((p, args))[1] != args:
                continue                    # one of each symmetry class
            out.append((p, args))
    return out


def lvars(lits):
    out = []
    for _, args in lits:
        for a in args:
            if isvar(a) and a not in out:
                out.append(a)
    return out


def connected(lits):
    vs = lvars(lits)
    if not vs:
        return False
    seen, todo = {vs[0]}, [vs[0]]
    while todo:
        v = todo.pop()
        for _, args in lits:
            if v in args:
                for a in args:
                    if isvar(a) and a not in seen:
                        seen.add(a)
                        todo.append(a)
    return len(seen) == len(vs)


def closure(lits):
    return frozenset(lits) | {(vt(v), (v,)) for v in lvars(lits)}


def canon(cl):
    """Least text form of a closure over renamings within types."""
    vs = lvars(cl)
    by = defaultdict(list)
    for v in vs:
        by[vt(v)].append(v)
    best = None
    for perms in itertools.product(*[itertools.permutations(sorted(x)) for x in by.values()]):
        m = {}
        for t, perm in zip(by, perms):
            m.update({v: f"{C.PREFIX[t]}{k}" for k, v in enumerate(perm)})
        txt = tuple(sorted(norm((p, tuple(m.get(a, a) for a in args))) for p, args in cl))
        if best is None or txt < best:
            best = txt
    return best


def norm(l):
    return C.norm_lit(l)


def bodies(max_lits, max_vars):
    """Closures of every body of the language (one per equivalence class),
    with the number of literals of the body as discover counts them (type
    literal of the root included)."""
    pool = var_pool(max_vars)
    lits = body_literals(pool)
    out = {}
    for n in range(0, max_lits):
        for combo in itertools.combinations(lits, n):
            if n and not connected(combo):
                continue
            vs = lvars(combo)
            if sum(1 for _ in vs) > max_vars:
                continue
            fun = [(p, a[0]) for p, a in combo if p in C.CONST]
            if len(fun) != len(set(fun)):
                continue                          # one constant per functional attribute
            if n == 0:
                for t in pool:
                    cl = frozenset({(t, (pool[t][0],))})
                    out.setdefault(canon(cl), cl)
                continue
            cl = closure(combo)
            out.setdefault(canon(cl), cl)
    return list(out.values())


# --------------------------------------------------------------------------
#   Substitutions and validity, written anew
# --------------------------------------------------------------------------

def holds(lit, b, m):
    p, args = lit
    if p in C.DEFS:
        return defined_holds(p, b[args[0]], m)
    vals = tuple(b[a] if isvar(a) else a for a in args)
    if p in C.PREFIX:
        return vals in m.ext[p]
    if p in C.CONST:
        return (vals[1] in C.CONST[p][1]) and vals in m.ext[p]
    return vals in m.ext[p]


def substitutions(cl, m):
    """All assignments of the closure's variables (backtracking over entities)."""
    vs = sorted(lvars(cl), key=lambda v: (v[0], v))
    dom = {v: [e for (e,) in m.ext[vt(v)]] for v in vs}
    lits = list(cl)
    out = []

    def go(k, b):
        if k == len(vs):
            out.append(dict(b))
            return
        v = vs[k]
        for e in dom[v]:
            b[v] = e
            ok = all(holds(l, b, m) for l in lits if all(not isvar(a) or a in b for a in l[1]))
            if ok:
                go(k + 1, b)
            del b[v]
    go(0, {})
    return out


def atomic_heads(vs):
    """Range-restricted head literals on the body variables."""
    out = []
    for p, (t, cs) in C.CONST.items():
        for v in vs:
            if vt(v) == t:
                out += [(p, (v, c)) for c in cs]
    for p, (types, sym) in C.REL.items():
        for args in itertools.permutations(vs, len(types)):
            if any(vt(a) != t for a, t in zip(args, types)):
                continue
            l = norm((p, args))
            if l not in out:
                out.append(l)
    return out


def defined_heads(vs):
    return [(n, (v,)) for v in vs for n, (t, _) in C.DEFS.items() if t == vt(v)]


_DEF = {}


def defined_holds(name, e, m):
    """Some values of the definition's other variables make it true for e."""
    key = (id(m), name, e)
    if key not in _DEF:
        t, lits = C.DEFS[name]
        v = C.PREFIX[t] + "0"
        new = [a for a in lvars(lits) if a != v]
        doms = [[x for (x,) in m.ext[vt(w)]] for w in new]
        _DEF[key] = any(all(holds(l, dict(zip(new, vals), **{v: e}), m) for l in lits)
                        for vals in itertools.product(*doms))
    return _DEF[key]


def tautological(l, cl):
    """B entails l :- cl: l in cl, or l's definition maps into cl."""
    if l[0] not in C.DEFS:
        return norm(l) in cl
    t, lits = C.DEFS[l[0]]
    v = C.PREFIX[t] + "0"
    new = [a for a in lvars(lits) if a != v]
    vs = lvars(cl)
    for img in itertools.product(*[[x for x in vs if vt(x) == vt(w)] for w in new]):
        mp = dict(zip(new, img), **{v: l[1][0]})
        if all(norm((p, tuple(mp.get(a, a) for a in args))) in cl for p, args in lits):
            return True
    return False


def valid_clauses(cl, models, max_or):
    """(kind, head) of every valid non-tautological clause with this body:
    kind 'constraint' (head None), 'atom' ((literal,)), 'or' (tuple of
    disjuncts, reduced), 'eq' ((X, Y))."""
    subs = [substitutions(cl, m) for m in models]
    if all(not s for s in subs):
        return [("constraint", None)]
    if not all(subs):
        return []                                    # rules need the body in every part
    vs = lvars(cl)
    out = []
    single_valid = []
    sat = {}                                         # atomic literal -> [per part: set of sub indices]
    for l in atomic_heads(vs) + defined_heads(vs):
        sat[l] = [{i for i, b in enumerate(s) if holds(l, b, m)} for s, m in zip(subs, models)]
        if all(len(x) == len(s) for x, s in zip(sat[l], subs)):
            single_valid.append(l)
            if not tautological(l, cl):
                out.append(("atom", (l,)))
    for x, y in itertools.combinations(vs, 2):
        if vt(x) == vt(y) and all(b[x] == b[y] for s in subs for b in s):
            out.append(("eq", tuple(sorted((x, y)))))
    # disjunctions, reduced: disjuncts satisfied somewhere, not valid alone, not in the body
    cand = [l for l in sat if l not in single_valid and not tautological(l, cl) and any(sat[l])
            and (l[0] not in C.DEFS or "d" in C.OR_TEMPLATES)]       # the head templates of the bias
    found = []
    for r in range(2, max_or + 1):
        for combo in itertools.combinations(cand, r):
            if any(set(f) <= set(combo) for f in found):
                continue
            if all(set().union(*[sat[l][k] for l in combo]) == set(range(len(subs[k]))) for k in range(len(subs))):
                found.append(combo)
                out.append(("or", combo))
    return out


# --------------------------------------------------------------------------
#   Generality (theta-subsumption with types), written anew
# --------------------------------------------------------------------------

def items(kind, head):
    if kind == "constraint":
        return []
    if kind == "or":
        return [(l,) for l in head]
    if kind == "eq":
        return [(("=", head),)]
    return [head]


def is_valid(c, models):
    """Direct check of one clause (closure, kind, head) on the models."""
    cl, kind, head = c
    subs = [substitutions(cl, m) for m in models]
    if kind == "constraint":
        return all(not s for s in subs)
    if not all(subs):
        return False
    pairs = [(b, m) for s, m in zip(subs, models) for b in s]
    if kind == "eq":
        return all(b[head[0]] == b[head[1]] for b, m in pairs)
    if kind == "or":
        return all(any(holds(l, b, m) for l in head) for b, m in pairs)
    return all(holds(head[0], b, m) for b, m in pairs)


def ren(lits, mp):
    return tuple(norm((p, tuple(mp.get(a, a) for a in args))) if p != "=" else
                 (p, tuple(sorted(mp.get(a, a) for a in args))) for p, args in lits)


def more_general(c, d):
    """Clause c = (closure, kind, head) is at least as general as d."""
    (cc, ck, ch), (dc, dk, dh) = c, d
    if (ck == "constraint") != (dk == "constraint"):
        return False
    cv, dv = lvars(cc), lvars(dc)
    di = items(dk, dh)
    for img in itertools.product(*[[w for w in dv if vt(w) == vt(v)] for v in cv]):
        mp = dict(zip(cv, img))
        if not all(norm((p, tuple(mp.get(a, a) for a in args))) in dc for p, args in cc):
            continue
        if all(ren(i, mp) in di for i in items(ck, ch)):
            return True
    return False


# --------------------------------------------------------------------------

def from_discover(r):
    """discover's output as (closure, kind, head) triples."""
    out = []
    for b, h, *_ in r["rules"]:
        kind = C.head_type(h)
        lits = C.hkey_lits(h)
        head = tuple(lits) if kind != "eq" else tuple(sorted(lits[0][1]))
        out.append((closure(b), kind, head))
    for b in r["constraints"]:
        out.append((closure(b), "constraint", None))
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--families", default="washer,housing")
    ap.add_argument("--max-body", type=int, default=3, help="literals incl. the root's type literal")
    ap.add_argument("--max-vars", type=int, default=2)
    ap.add_argument("--max-or", type=int, default=3)
    ap.add_argument("--with", dest="with_rels", default="",
                    help="optional relations to add to the language, comma-separated (claudien.EXTRA_REL: between)")
    a = ap.parse_args()
    if a.with_rels:
        C.with_relations(a.with_rels.split(","))
    ok_all = True
    for fam in a.families.split(","):
        parts = [str(p) for p in sorted((C.ROOT / "simbench" / "families" / "canon" / fam).glob("*.pl"))]
        M = C.ground(parts)
        models = [M[p] for p in parts]
        t = time.time()
        r = C.discover(models, a.max_body, a.max_vars, max_or=a.max_or)
        ours = from_discover(r)
        t_ours = time.time() - t
        t = time.time()
        truth = []
        for cl in bodies(a.max_body, a.max_vars):
            for kind, head in valid_clauses(cl, models, a.max_or):
                truth.append((cl, kind, head))
        t_truth = time.time() - t
        unsound = [c for c in ours if not is_valid(c, models)]
        missing = [c for c in truth if not any(more_general(o, c) for o in ours)]
        redundant = [(i, j) for i, c in enumerate(ours) for j, d in enumerate(ours)
                     if i != j and more_general(c, d) and not (more_general(d, c) and i > j)]
        print(f"{fam}: discover {len(ours)} clauses ({t_ours:.1f}s); brute force {len(truth)} valid clauses "
              f"({t_truth:.1f}s); unsound {len(unsound)}, not covered {len(missing)}, "
              f"subsumed by another reported {len(redundant)}")
        for c in unsound[:5]:
            print("   UNSOUND", c)
        for c in missing[:5]:
            print("   MISSING", c)
        for i, j in redundant[:5]:
            print("   REDUNDANT", ours[j], "by", ours[i])
        ok_all = ok_all and not (unsound or missing or redundant)
    print("OK" if ok_all else "FAILED")


if __name__ == "__main__":
    main()
