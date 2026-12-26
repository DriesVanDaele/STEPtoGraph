"""Claudien clauses as a program for relational/attach_measures.pl --clauses.

    python -m relational.claudien_program SELECTION.json OUT.pl [--k 20]
        [--clauses experimental_results/2026-12-24_claudien_faithful/raw/clauses.json]

SELECTION.json is a relational/select_eval.py selection over a pool of
clause classes (relational/claudien_features.py): its first k classes, each
a clause text, are looked up in Claudien's clauses.json for their body and
head, and written as

    clause(cK, (face(F0), parallel(F0, F1), side(F0, concave)),
               (same_radius(F0, F1) ; surface(F1, plane))).
    def(ex_adjacent__side_convex, F0, (adjacent(F0, Fh1, Eh1), side(Fh1, convex))).

K the class index in the pool. Head is false for a constraint, a literal, a
disjunction, X = Y, or a defined atom of Claudien's background theory, whose
definition (claudien.DEFS) follows as a def/3 term for every one used.
"""
import argparse
import json
from pathlib import Path

import relational.claudien as C

ROOT = Path(__file__).resolve().parents[1]
CLAUSES = ROOT / "experimental_results" / "2026-12-24_claudien_faithful" / "raw" / "clauses.json"


def lit_text(p, args):
    return f"{p}({', '.join(args)})"


def head_text(r):
    if r["head"] is None:
        return "false"
    lits = [(p, tuple(a)) for p, a in r["head"]]
    if r["head_type"] == "eq":
        x, y = lits[0][1]
        return f"{x} = {y}"
    if len(lits) > 1:
        return "(" + " ; ".join(lit_text(*l) for l in lits) + ")"
    return lit_text(*lits[0])


def program(records, ids):
    lines, used = [], set()
    for r, k in zip(records, ids):
        body = ", ".join(lit_text(p, a) for p, a in r["body"])
        lines.append(f"% {r['clause']}")
        lines.append(f"clause({k}, ({body}), {head_text(r)}).")
        used |= {p for p, _ in (r["head"] or []) if p in C.DEFS}
    for name in sorted(used):
        t, lits = C.DEFS[name]
        v = C.PREFIX[t] + "0"
        lines.append(f"def({name}, {v}, ({', '.join(lit_text(p, a) for p, a in lits)})).")
    return "\n".join(lines) + "\n"


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("selection")
    ap.add_argument("out")
    ap.add_argument("--k", type=int, default=20)
    ap.add_argument("--clauses", default=str(CLAUSES))
    a = ap.parse_args()
    sel = json.loads(Path(a.selection).read_text())
    by_text = {r["clause"]: r for r in json.loads(Path(a.clauses).read_text())["clauses"]}
    classes = sel["classes"][:a.k]
    recs = [by_text[c["query"]] for c in classes]
    Path(a.out).write_text(program(recs, [f"c{c['index']}" for c in classes]))
    print(f"{len(recs)} clauses -> {a.out}")


if __name__ == "__main__":
    main()
