"""Group near-duplicate classes of a pattern set (pattern-filtering step;
label-free).

    python -m relational.group_duplicates IN OUT [--min-jaccard 0.95] [--report R.md]

Two classes are near-duplicates when they hold in nearly the same parts:
Jaccard(parts(A), parts(B)) >= t. Classes are grouped by complete linkage at
1 - t: every two classes of a group are near-duplicates (no chains through
intermediate classes, as single linkage would make). Each group is kept as
one class. Since every member is within t of every other, any member stands
for the group's part sets to within t; the one kept is the most readable:
the member whose representative query has the shortest code
(rank_patterns.code_length), ties broken by the largest summed Jaccard to
the others (the medoid), then the lower index. The group itself is kept in
the record:

    group: [{"parts": hex, "frequency": n, "representative": query}, ...]   (other members)
    group_size: members including the medoid

No labels are used. A selection over the grouped set picks among groups,
each with one fixed representative, so that correlated near-copies no longer
share (and split) a selection: the step L1 / stability selection needs
(relational/select_lasso.py). Report: OUT minus its suffixes, plus .md.
"""
import argparse
import math
from pathlib import Path

import numpy as np
from scipy.cluster.hierarchy import fcluster, linkage
from scipy.spatial.distance import squareform

from relational import patternset as PS
from relational.rank_patterns import code_length


def jaccard_matrix(masks, n):
    X = np.array([[m >> i & 1 for m in masks] for i in range(n)], dtype=np.float32)
    inter = X.T @ X
    size = X.sum(0)
    union = size[:, None] + size[None, :] - inter
    return np.where(union > 0, inter / np.maximum(union, 1), 1.0)


def groups(J, t):
    """Cluster labels (complete linkage, every pair within a cluster has Jaccard >= t)."""
    D = np.clip(1.0 - J, 0, None)
    np.fill_diagonal(D, 0)
    Z = linkage(squareform(D, checks=False), method="complete")
    return fcluster(Z, t=1.0 - t + 1e-9, criterion="distance")


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("inp")
    ap.add_argument("out")
    ap.add_argument("--min-jaccard", type=float, default=0.95)
    ap.add_argument("--report", default=None)
    a = ap.parse_args()
    ps = PS.load(a.inp)
    cls = ps["classes"]
    masks = [int(c["parts"], 16) for c in cls]
    J = jaccard_matrix(masks, PS.n_parts(ps))
    lab = groups(J, a.min_jaccard)
    rep = [c["clause"] if "clause" in c else min(c["generators"], key=lambda q: (code_length(PS.parse(q), 5), q))
           for c in cls]
    bits = [c["code_bits"] if "clause" in c else code_length(PS.parse(q), 5) for c, q in zip(cls, rep)]
    kept, sizes = [], []
    for g in np.unique(lab):
        idx = np.flatnonzero(lab == g)
        score = J[np.ix_(idx, idx)].sum(1)
        med = min(idx, key=lambda i: (round(bits[i], 6), -round(float(score[list(idx).index(i)]), 6), i))
        rec = dict(cls[med])
        rec["group"] = [{"parts": cls[i]["parts"], "frequency": cls[i]["frequency"], "representative": rep[i]}
                        for i in idx if i != med]
        rec["group_size"] = len(idx)
        rec["group_min_jaccard"] = round(float(J[np.ix_(idx, idx)].min()), 4)
        kept.append((min(idx), rec))
        sizes.append(len(idx))
    kept.sort(key=lambda x: x[0])                 # keep the input order of the classes
    ps["classes"] = [r for _, r in kept]
    sizes = np.array(sizes)
    summary = {"classes_in": len(cls), "groups": len(kept), "singletons": int((sizes == 1).sum()),
               "largest_group": int(sizes.max()), "mean_group_size": round(float(sizes.mean()), 2)}
    PS.add_step(ps, "group_duplicates", {"min_jaccard": a.min_jaccard, "linkage": "complete",
                                         "kept": "shortest code, then medoid"}, summary)
    PS.save(ps, a.out)
    print(summary)
    out = Path(a.out)
    report = Path(a.report) if a.report else out.with_name(out.name.split(".")[0] + ".md")
    hist = np.bincount(sizes)
    L = [f"# Near-duplicate groups (Jaccard over parts >= {a.min_jaccard}, complete linkage)\n",
         f"Input {a.inp}: {len(cls)} classes -> {len(kept)} groups ({summary['singletons']} singletons, "
         f"largest {summary['largest_group']}, mean size {summary['mean_group_size']}).\n",
         "| group size | groups |", "|---|---|"]
    L += [f"| {s} | {h} |" for s, h in enumerate(hist) if h and s <= 10]
    if len(hist) > 11:
        L.append(f"| > 10 | {int(hist[11:].sum())} |")
    L.append("\n## The 10 largest groups\n")
    for _, r in sorted(kept, key=lambda x: -x[1]["group_size"])[:10]:
        L.append(f"- `{r['clause'] if 'clause' in r else min(r['generators'], key=lambda q: (code_length(PS.parse(q), 5), q))}` ({r['frequency']} parts, {r['group_size']} classes, "
                 f"min Jaccard {r['group_min_jaccard']}); e.g.")
        L += [f"  - `{m['representative']}` ({m['frequency']} parts)" for m in r["group"][:3]]
    report.write_text("\n".join(L) + "\n")


if __name__ == "__main__":
    main()
