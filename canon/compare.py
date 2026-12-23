"""Compare two trees of canonical files, file by file (any env).

    python -m canon.compare OLD_DIR NEW_DIR [--show 15]

For every OLD_DIR/**/X.pl, compares with NEW_DIR/X: the Prolog facts byte for
byte, the JSON graph (nodes, edges, meta; the source path is ignored and the
pipeline log compared per stage, not by order) and every array of the mesh.
Use it to check that a refactoring leaves the output unchanged, or to see
what a change to a stage changes before re-extracting a collection.
"""

import argparse
import json
from pathlib import Path

import numpy as np


def _graph(path):
    j = json.loads(path.read_text())
    j["meta"].pop("source", None)
    j["meta"]["pipeline"] = {s["step"]: s for s in j["meta"].get("pipeline", [])}
    return j


def compare(old, new):
    """(counts, differences)."""
    old, new = Path(old), Path(new)
    counts = {"files": 0, "same_pl": 0, "same_json": 0, "same_mesh": 0, "missing": 0}
    diffs = []
    for o in sorted(old.rglob("*.pl")):
        rel = o.relative_to(old)
        n = new / rel
        counts["files"] += 1
        if not n.exists():
            counts["missing"] += 1
            diffs.append(f"{rel}: missing in {new}")
            continue
        if o.read_bytes() == n.read_bytes():
            counts["same_pl"] += 1
        else:
            diffs.append(f"{rel}: facts differ")
        jo, jn = _graph(o.with_suffix(".json")), _graph(n.with_suffix(".json"))
        if jo == jn:
            counts["same_json"] += 1
        else:
            what = [k for k in ("nodes", "edges") if jo[k] != jn[k]]
            what += [f"meta.{k}" for k in sorted(set(jo["meta"]) | set(jn["meta"]))
                     if jo["meta"].get(k) != jn["meta"].get(k)]
            diffs.append(f"{rel}: JSON differs in {', '.join(what)}")
        mo, mn = o.with_suffix(".mesh.npz"), n.with_suffix(".mesh.npz")
        if mo.exists() and mn.exists():
            with np.load(mo) as a, np.load(mn) as b:
                if set(a.files) == set(b.files) and all(
                        a[k].dtype == b[k].dtype and np.array_equal(a[k], b[k]) for k in a.files):
                    counts["same_mesh"] += 1
                else:
                    diffs.append(f"{rel}: mesh differs")
    return counts, diffs


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("old")
    ap.add_argument("new")
    ap.add_argument("--show", type=int, default=15, help="differences to list")
    args = ap.parse_args()
    counts, diffs = compare(args.old, args.new)
    print(", ".join(f"{k} {v}" for k, v in counts.items()))
    for d in diffs[:args.show]:
        print("  " + d)
    if len(diffs) > args.show:
        print(f"  ... {len(diffs) - args.show} more")


if __name__ == "__main__":
    main()
