"""Write a selection of mined patterns as a patterns file for relational/attach_measures.pl.

    python -m relational.export_patterns --select mdl,best [--pool viewer/data/pool.json] --out P.pl
    python -m relational.export_patterns --ids w112,w2184 --out P.pl

Selections over the WARMR classes of the pattern pool (viewer.build_pool):
mdl the greedy MDL set, best the best pattern per family (direction aside:
an absence indicator is exported as its query), all every class. Each class
is exported as its representative query (the shortest member). One term per
pattern,

    pattern(w2184, (adjacent(F0, F1, E0), side(F0, concave), side(F1, convex))).

preceded by a comment with its tags.
"""

import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def selected(p, select):
    return ("all" in select or ("mdl" in select and p.get("mdl_set"))
            or ("best" in select and p.get("best_for")))


def body(text):
    t = text.strip()
    if t.startswith("?-"):
        t = t[2:]
    return t.strip().rstrip(".")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--pool", default=str(ROOT / "viewer" / "data" / "pool.json"))
    ap.add_argument("--select", default="", help="comma separated: mdl, best, all")
    ap.add_argument("--ids", default="", help="comma separated pattern ids")
    ap.add_argument("--out", required=True)
    a = ap.parse_args()
    pool = json.loads(Path(a.pool).read_text())
    pats = pool["patterns"] if isinstance(pool, dict) else pool
    select = {s for s in a.select.split(",") if s}
    ids = {s for s in a.ids.split(",") if s}
    out = []
    for p in pats:
        if p["source"] != "warmr" or not (p["id"] in ids or selected(p, select)):
            continue
        tags = []
        if p.get("mdl_set"):
            tags.append(f"MDL set #{p['mdl_set']}")
        if p.get("best_for"):
            tags.append("best for " + ", ".join(p["best_for"]))
        tags.append(f"{p['frequency']} parts")
        out.append(f"% {'; '.join(tags)}\npattern({p['id']}, ({body(p['text'])})).\n")
    Path(a.out).write_text("".join(out))
    print(f"{len(out)} patterns -> {a.out}")


if __name__ == "__main__":
    main()
