"""Claudien's clauses as presence features: a pattern set whose classes are
clauses, a part having one when the clause is true in it.

    python -m relational.claudien_features CLAUSES.json OUT.json.gz
        [--owners train|all] [--parts-from PATTERNSET] [--jobs 4]

CLAUSES.json is relational/claudien.py's output (clauses.json: every clause
some family's run found, with the redundancy step's kept_in/kept_general).
A clause is a candidate when it is kept (not redundant) in a family it was
mined in, and with --owners train (the default) only if one of those
families is a training family of the benchmark split: a clause mined in a
test family alone exists because it holds there, and would tell the
selectors that family's label.

Truth in a part is Claudien's own semantics, a clause true in an
interpretation: a rule unless the part violates it (a solution of the body
without the head; a body without solutions makes it vacuously true), a
constraint (false :- Body) when the body has no solution (claudien.check).
Clauses true in every part, or in none, are left out (they carry nothing).
Classes are written as relational/patternset.py records with "parts" (the
mask over PATTERNSET's parts, in its order) and, instead of query
generators, "clause" (the text) and "code_bits", which select_eval and
group_duplicates use in place of the query's code length:

    bits = log2(max literals + 1) + 1 (rule or constraint)
           + per literal, body then head: log2(predicates) + per argument
             log2(earlier variables of its type + 1) or log2(constants)

the code of rank_patterns.code_length, with the clause's own predicates
(type literals, the defined ex_* atoms of the language bias, =) counted in.
"""
import argparse
import json
import math
import time
from collections import defaultdict
from multiprocessing import get_context
from pathlib import Path

import relational.claudien as C
import relational.patternset as PS

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "simbench" / "families" / "models" / "manifest.json"
DEFAULT_PARTS = ROOT / "experimental_results" / "2026-12-24_pattern_filtering" / "1_tautologies.json.gz"

_MODELS = None


def _check(args):
    clauses, parts = args
    return C.check(clauses, {p: _MODELS[p] for p in parts})


def lits_of(x):
    return tuple((p, tuple(a)) for p, a in x)


def lit_key(p, args):
    """A head literal as claudien's head key (claudien.head_lits inverted)."""
    if p in C.CONST:
        return (("u", p, args[1]), (args[0],))
    if p.startswith("ex_"):
        return (("d", p), (args[0],))
    if p == "adjacent":
        return (("adj",), tuple(args))
    assert p in C.REL, p
    return (("r", p), tuple(args))


def head_key(r):
    if r["head"] is None:
        return None
    lits = lits_of(r["head"])
    if r["head_type"] == "eq":
        return (("eq",), lits[0][1])
    if r["head_type"] == "or":
        return (("or",), tuple(sorted(lit_key(p, a) for p, a in lits)))
    return lit_key(*lits[0])


def clause_bits(body, head, preds, max_lits):
    bits = math.log2(max_lits + 1) + 1
    seen, vs = defaultdict(int), set()
    for p, args in list(body) + list(head or []):
        bits += math.log2(preds)
        for a in args:
            if C.is_var(a):
                t = C.vtype(a)
                bits += math.log2(seen[t] + 1)
                if a not in vs:
                    vs.add(a)
                    seen[t] += 1
            else:
                n = len(C.CONST[p][1]) if p in C.CONST else 2
                bits += math.log2(n)
    return round(bits, 3)


def main():
    global _MODELS
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("clauses")
    ap.add_argument("out")
    ap.add_argument("--owners", default="train", choices=["train", "all"])
    ap.add_argument("--parts-from", default=str(DEFAULT_PARTS))
    ap.add_argument("--jobs", type=int, default=4)
    a = ap.parse_args()

    d = json.loads(Path(a.clauses).read_text())
    split = {f["name"]: f["split"] for f in json.loads(MANIFEST.read_text())["families"]}
    ok = (lambda fs: any(split[f] == "train" for f in fs)) if a.owners == "train" else (lambda fs: bool(fs))
    recs = [r for r in d["clauses"]
            if ok(r["kept_in"]) or (r["kept_general"] and ok(r["families"]))]
    keys = [(lits_of(r["body"]), None if r["head"] is None else lits_of(r["head"])) for r in recs]
    parts = PS.load(a.parts_from)["parts"]
    print(f"{len(recs)} candidate clauses (owners {a.owners}) on {len(parts)} parts", flush=True)

    t0 = time.time()
    _MODELS = C.ground(parts, a.jobs)
    print(f"ground: {time.time() - t0:.0f} s", flush=True)
    t0 = time.time()
    clauses = [(lits_of(r["body"]), head_key(r)) for r in recs]          # as claudien.check takes them
    chunks = [parts[k::a.jobs * 4] for k in range(a.jobs * 4)]
    res = defaultdict(dict)
    with get_context("fork").Pool(a.jobs) as pool:       # the workers share the models
        for k, r in enumerate(pool.imap_unordered(_check, [(clauses, c) for c in chunks])):
            for key, per in r.items():
                res[key].update(per)
            print(f"  chunk {k + 1}/{len(chunks)}: {time.time() - t0:.0f} s", flush=True)

    max_lits = max(len(b) + len(h or []) for b, h in keys)
    preds = len({p for b, h in keys for p, _ in list(b) + list(h or [])})
    out, const = [], 0
    for r, (b, h), ck in zip(recs, keys, clauses):
        per = res[ck]
        true = [(per[p][1] == 0) if h is not None else (per[p][0] == 0) for p in parts]
        if all(true) or not any(true):
            const += 1
            continue
        mask = sum(1 << i for i, t in enumerate(true) if t)
        out.append({"clause": r["clause"], "kind": r["kind"], "head_type": r["head_type"],
                    "mined_in": r["families"], "kept_in": r["kept_in"], "general": r["general"],
                    "parts": format(mask, "x"), "frequency": sum(true),
                    "code_bits": clause_bits(b, h, preds, max_lits)})
    ps = {"parts": parts, "classes": out, "steps": []}
    PS.add_step(ps, "claudien_features", vars(a),
                {"candidates": len(recs), "constant": const, "classes": len(out),
                 "seconds": round(time.time() - t0)})
    PS.save(ps, a.out)
    print(ps["steps"][-1]["summary"])


if __name__ == "__main__":
    main()
