"""Brute-force check of relational/warmr.py: on a sample of parts, enumerate
every connected query of the language (subsets of the literals over a fixed
variable pool), compute each one's part set directly, and compare.

    python -m relational.verify_warmr [--per-family 3] [--minfreq 5]
                                      [--max-lits 3] [--max-vars 3] [--literal-ii]

Independent of warmr.py except for the bias tables (relational/claudien.py)
and the ground atoms. Checks:
  sound:    every query Warmr reports is frequent, with the right part set;
  complete: every frequent query's reduction (its core) is among Warmr's
            reduced queries, with the same part set;
  minimal:  every query Warmr marks reduced is its own core.
--literal-ii runs Warmr with the paper's step (ii) in full (non-reduced
candidates dropped) to show what that loses.
"""
import argparse
import itertools
import time
from collections import defaultdict
from pathlib import Path

from relational import claudien as C
from relational import warmr as W

ROOT = Path(__file__).resolve().parent.parent


def typ(v):
    return C.TYPE_OF[v[0]]


def isvar(a):
    return a[:1].isupper()


def norm(lit):
    p, args = lit
    if p in C.REL and C.REL[p][1]:
        return (p, tuple(sorted(args)))
    if p == "adjacent":
        return (p, tuple(sorted(args[:2])) + args[2:])
    return lit


def literals(max_vars):
    pool = {t: [f"{C.PREFIX[t]}{k}" for k in range(max_vars)] for t in C.PREFIX}
    out = set()
    for p, (t, cs) in C.CONST.items():
        for v in pool[t]:
            for c in cs:
                out.add((p, (v, c)))
    for p, (ts, _) in C.REL.items():
        for args in itertools.product(*[pool[t] for t in ts]):
            if len(set(args)) == len(args):
                out.add(norm((p, args)))
    return sorted(out)


def qvars(q):
    return sorted({a for _, args in q for a in args if isvar(a)})


def is_connected(q):
    vs = [{a for a in args if isvar(a)} for _, args in q]
    seen, left = set(vs[0]), list(range(1, len(q)))
    changed = True
    while changed:
        changed = False
        for k in list(left):
            if vs[k] & seen:
                seen |= vs[k]
                left.remove(k)
                changed = True
    return not left


def functional(q):
    keys = [(p, args[0]) for p, args in q if p in C.CONST]
    return len(keys) == len(set(keys))


def canonical(q):
    vs = qvars(q)
    by = defaultdict(list)
    for v in vs:
        by[typ(v)].append(v)
    best = None
    for perms in itertools.product(*[itertools.permutations(x) for x in by.values()]):
        m = {}
        for t, perm in zip(by, perms):
            for k, v in enumerate(perm):
                m[v] = f"{C.PREFIX[t]}{k}"
        r = tuple(sorted((norm((p, tuple(m.get(a, a) for a in args))) for p, args in q),
                         key=lambda l: f"{l[0]}({', '.join(l[1])})"))
        if best is None or r < best:
            best = r
    return best


def solve(q, facts, b=None):
    """A solution of q in facts ({pred: set of tuples}, symmetric ones both ways)."""
    b = b or {}
    if not q:
        return True
    # the literal with most bound arguments first
    k = max(range(len(q)), key=lambda i: sum((not isvar(a)) or a in b for a in q[i][1]))
    p, args = q[k]
    rest = q[:k] + q[k + 1:]
    for t in facts.get(p, ()):
        nb, ok = dict(b), True
        for a, x in zip(args, t):
            if isvar(a):
                if nb.setdefault(a, x) != x:
                    ok = False
                    break
            elif a != x:
                ok = False
                break
        if ok and solve(rest, facts, nb):
            return True
    return False


def facts_of(lits):
    f = defaultdict(set)
    for p, args in lits:
        f[p].add(args)
        if p in C.REL and C.REL[p][1]:
            f[p].add(args[::-1])
        if p == "adjacent":
            f[p].add((args[1], args[0], args[2]))
    return f


def core(q):
    q = list(q)
    changed = True
    while changed and len(q) > 1:
        changed = False
        for k in range(len(q)):
            rest = q[:k] + q[k + 1:]
            if solve(q, facts_of(rest)):
                q = rest
                changed = True
                break
    return canonical(q)


def model_facts(m):
    f = defaultdict(set)
    for p, (t, cs) in C.CONST.items():
        f[p] = {x for x in m.ext[p] if x[1] in cs}
    for p in C.REL:
        f[p] = set(m.ext[p])
    return f


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--families", default=str(ROOT / "simbench" / "families" / "canon"))
    ap.add_argument("--per-family", type=int, default=3)
    ap.add_argument("--minfreq", type=int, default=5)
    ap.add_argument("--max-lits", type=int, default=3)
    ap.add_argument("--max-vars", type=int, default=3)
    ap.add_argument("--literal-ii", action="store_true")
    a = ap.parse_args()
    parts = [str(p) for d in sorted(Path(a.families).iterdir()) if d.is_dir()
             for p in sorted(d.glob("*.pl"))[:a.per_family]]
    t0 = time.time()
    models = C.ground(parts)
    ms = [models[p] for p in parts]
    print(f"{len(ms)} parts grounded, {time.time() - t0:.0f}s", flush=True)

    t0 = time.time()
    F, _ = W.warmr(ms, a.minfreq, a.max_lits, a.max_vars, literal_ii=a.literal_ii, log=None)
    print(f"warmr: {len(F)} frequent, {sum(v[2] for v in F.values())} reduced, {time.time() - t0:.0f}s",
          flush=True)

    t0 = time.time()
    lits = literals(a.max_vars)
    qs = set()
    for n in range(1, a.max_lits + 1):
        for sub in itertools.combinations(lits, n):
            if len(qvars(sub)) <= a.max_vars and functional(sub) and is_connected(sub):
                qs.add(canonical(sub))
    print(f"language: {len(lits)} literals, {len(qs)} connected queries up to variants, "
          f"{time.time() - t0:.0f}s", flush=True)
    facts = [model_facts(m) for m in ms]
    brute = {}
    for q in qs:
        mask = sum(1 << i for i, f in enumerate(facts) if solve(list(q), f))
        if bin(mask).count("1") >= a.minfreq:
            brute[q] = mask
    for t in W.TYPES:                                   # the anchors
        q = ((t, (C.PREFIX[t] + "0",)),)
        mask = sum(1 << i for i, m in enumerate(ms) if m.ext[t])
        if bin(mask).count("1") >= a.minfreq:
            brute[q] = mask
    cores = defaultdict(set)
    for q, mask in brute.items():
        cores[core(q) if W.size(q) else q].add(mask)
    print(f"brute force: {len(brute)} frequent, {len(cores)} cores, {time.time() - t0:.0f}s", flush=True)

    ours = {canonical(q) if W.size(q) else q: v for q, v in F.items()}
    unsound = [q for q, (_, mask, _) in ours.items() if brute.get(q) != mask]
    reported = {q: mask for q, (_, mask, red) in ours.items() if red}
    missing = [q for q in cores if q not in reported]
    wrong = [q for q, ms_ in cores.items() if q in reported and ms_ != {reported[q]}]
    not_min = [q for q in reported if (core(q) if W.size(q) else q) != q]
    print(f"unsound {len(unsound)}, missing {len(missing)}, wrong frequency {len(wrong)}, "
          f"marked reduced but not {len(not_min)}")
    for name, xs in (("unsound", unsound), ("missing", missing), ("wrong", wrong), ("not reduced", not_min)):
        for q in sorted(xs)[:5]:
            print(f"  {name}: {W.text(q)}")


if __name__ == "__main__":
    main()
