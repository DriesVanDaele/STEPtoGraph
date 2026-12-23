"""Retrieval of the same part across STEP exports, NIST PMI test cases (smartem env).

    python -m simbench.nist.evaluate [--methods rel-log,deeplog:match:match_best_s0,...]
        [--label geometry|case] [--out results.csv]

Every file queries the 31 others; relevant = the same geometry (default: same
test case, with stc and ftc cases of the same geometry merged, see
simbench/nist/data.py), or with --label case the same test case only. The same
part comes from different CAD systems and STEP schemas, with different face
splits, PMI and sometimes another revision, so this measures robustness to
export rather than to design changes. mAP and P@1 (ties at the top share P@1),
plus the ctc_01 / ctc_03 confusion: ctc_03 is very likely ctc_01 scaled by
about 1/3.5, so scale-invariant methods may rank them together.

Methods as in simbench.synthetic.evaluate (method_distances): parser-graph
methods are left out when the STEP parser fails on a file.
"""

import argparse
import csv

import numpy as np

from simbench.evaluate import retrieval
from simbench.nist import data
from simbench.synthetic import evaluate as ev

DEFAULT = ("types-canon,wl3-canon,rel,rel-log,rel-block,rel-log-block,deeplog:match:match_joint_s0,"
           "deeplog:match:match_best_s0,chamfer-norm,d2")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--methods", default=DEFAULT)
    ap.add_argument("--features", default="none")
    ap.add_argument("--points", type=int, default=2048)
    ap.add_argument("--label", default="geometry", choices=["geometry", "case"])
    ap.add_argument("--out", default=None)
    args = ap.parse_args()

    models = data.load_models()
    group = [{"name": "nist", "models": models}]
    profiles = args.features.split(",")
    names = ev.method_names(args.methods, profiles)
    try:
        graph_sets = ev.parser_graphs(data.ROOT, group, profiles)
    except SystemExit as e:
        print(f"{e}; parser-graph methods left out")
        graph_sets = {p: [] for p in profiles}
        names = [n for n in names if not n.partition("[")[0].startswith(ev.GRAPH_METHODS) or "-canon" in n]
    dist, _ = ev.method_distances(names, group, data.ROOT, profiles, graph_sets, data.CANON, args.points)
    key = "geometry" if args.label == "geometry" else "test case"
    labels = np.array([m["design"][key] for m in models])
    queries = [q for q in range(len(models)) if (labels == labels[q]).sum() > 1]
    c1 = [i for i, m in enumerate(models) if m["design"]["test case"] == "ctc_01"]
    c3 = [i for i, m in enumerate(models) if m["design"]["test case"] == "ctc_03"]

    print(f"{len(models)} files, {len(set(labels))} {args.label} labels, {len(queries)} queries\n")
    print(f"{'method':34s} {'mAP':>6s} {'P@1':>6s}   ctc_01/03 top-1 confusions")
    rows = []
    for nm in names:
        sim = -np.asarray(dist[nm]["nist"], float)
        m, p1 = retrieval(sim, labels, queries)
        conf = 0
        for q in c1 + c3:
            others = [j for j in range(len(models)) if j != q]
            top = others[int(np.argmax(sim[q, others]))]
            conf += (q in c1 and top in c3) or (q in c3 and top in c1)
        print(f"{nm:34s} {m:6.3f} {p1:6.3f}   {conf}/{len(c1) + len(c3)}")
        rows.append({"method": nm, "label": args.label, "map": m, "p1": p1, "ctc01_03_confusions": conf})
    if args.out:
        with open(args.out, "w", newline="") as fh:
            w = csv.DictWriter(fh, fieldnames=list(rows[0]))
            w.writeheader()
            w.writerows(rows)
        print(f"\nresults: {args.out}")


if __name__ == "__main__":
    main()
