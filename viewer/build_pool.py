"""Collect the pattern pool for the viewer's pool page (viewer/pool.html):
viewer/data/pool.json.

    python -m viewer.build_pool [--warmr experimental_results/2026-12-24_warmr]
                                [--claudien experimental_results/2026-12-24_claudien_faithful]

Sources:
  * Warmr (relational/warmr.py, relational/rank_patterns.py): every class (a
    part set), with its shortest query, MDL gain, information gain, the parts
    per family in which it holds, its number of queries, generators and closed
    queries; flagged when in the greedy MDL set or a family's best one-vs-rest
    rule;
  * Claudien (relational/claudien.py, strict run): the general rules kept after
    redundancy pruning, and the family clauses kept for a family where they are
    distinctive (violated by at least half the other families where their body
    occurs), with their status per family.

Layout: {"families": [...], "family_size": n, "sources": {...}, "patterns":
[{id, source, kind, text, fam: [per family a number], ...}]}. fam: for Warmr the
parts of the family where the query holds; for Claudien 2 holds, 1 holds where
the body occurs, -1 violated, 0 body absent.
"""
import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
STATUS = {"holds": 2, "holds where present": 1, "violated": -1, "absent": 0}


def distinctive(c, f):
    others = [g for g, v in c["per_family"].items() if g != f and v["status"] != "absent"]
    bad = [g for g in others if g in c["violated_in"]]
    return bool(others) and 2 * len(bad) >= len(others)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--warmr", default=str(ROOT / "experimental_results" / "2026-12-24_warmr"))
    ap.add_argument("--claudien", default=str(ROOT / "experimental_results" / "2026-12-24_claudien_faithful"))
    ap.add_argument("--out", default=str(ROOT / "viewer" / "data" / "pool.json"))
    a = ap.parse_args()
    rk = json.loads((Path(a.warmr) / "selection" / "ranking.json").read_text())
    cd = json.loads((Path(a.claudien) / "raw" / "clauses.json").read_text())
    fams = sorted(cd["families"])
    s = rk["summary"]
    in_set = {r["class"]: k + 1 for k, r in enumerate(s["mdl_set_all"])}
    best_for = {}
    for f, b in s["per_family_best_all"].items():
        best_for.setdefault(b["class"], []).append((f, b["holds"]))
    pats = []
    for j, r in enumerate(rk["classes"]):
        p = {"id": f"w{j}", "source": "warmr", "kind": "query", "text": r["representative"],
             "fam": [r["per_family"].get(f, 0) for f in fams], "frequency": r["frequency"],
             "mdl": r["mdl_gain"], "ig": r["ig"], "bits": r["code_bits"], "queries": r["queries"],
             "generators": r["generators"][:8], "closed": r["closed"][:5]}
        if j in in_set:
            p["mdl_set"] = in_set[j]
        if j in best_for:
            p["best_for"] = [f if pos else f"not {f}" for f, pos in best_for[j]]
        pats.append(p)
    n_cl = 0
    for c in cd["clauses"]:
        general = c["general"] and c.get("kept_general")
        dist_for = [f for f in c.get("kept_in", []) if not c["general"] and distinctive(c, f)]
        if not general and not dist_for:
            continue
        pats.append({"id": f"c{n_cl}", "source": "claudien",
                     "kind": c["head_type"] if c["kind"] == "rule" else "constraint",
                     "text": c["clause"], "fam": [STATUS[c["per_family"][f]["status"]] for f in fams],
                     "general": bool(general), "found_in": c["families"], "distinctive_for": dist_for,
                     "body_literals": c["body_literals"], "violated_in": len(c["violated_in"]),
                     "occurs_in": c["occurs_in"]})
        n_cl += 1
    out = {"families": fams, "family_size": 20,
           "sources": {
               "warmr": {"title": "Warmr: frequent queries, one per class of queries holding in the same parts",
                         "run": str(Path(a.warmr).relative_to(ROOT)),
                         "note": "key part(P); up to 5 literals, 4 variables, minfreq 10 parts; MDL gain: bits saved "
                                 "coding the family labels with the query, net of the query's own length"},
               "claudien": {"title": "Claudien: clauses true in every part of a family",
                            "run": str(Path(a.claudien).relative_to(ROOT)),
                            "note": "strict validity; general = holds in every family where its body occurs; "
                                    "family clauses shown where distinctive"}},
           "label_bits": s["label_bits_without_patterns"], "patterns": pats}
    Path(a.out).write_text(json.dumps(out, separators=(",", ":")))
    print(f"{len(pats)} patterns ({len(rk['classes'])} Warmr, {n_cl} Claudien) -> {a.out} "
          f"({Path(a.out).stat().st_size / 1e6:.1f} MB)")


if __name__ == "__main__":
    main()
