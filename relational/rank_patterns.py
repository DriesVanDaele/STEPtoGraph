"""Rank Warmr's pattern classes by how well they tell the families apart, on
held-out parts, and by MDL (selection step of the pattern pool; ours, not the
Warmr paper's).

    python -m relational.rank_patterns --run experimental_results/2026-12-24_warmr/raw
                                       [--out DIR] [--folds 5]

Input: a Warmr run's queries.json(.gz) and closed.json (relational/warmr.py).
A class is a part set: all reduced frequent queries that hold in exactly those
parts. Classes are the features; a part's family is the label.

Two scores per class, computed on training parts only:
  * information gain IG = H(family) - H(family | class holds);
  * MDL gain (two-part code, in bits): the family labels of the parts coded
    with Krichevsky-Trofimov codes, without any pattern versus split by the
    pattern (KT code of the labels where it holds + where it does not) plus
    L(Q), the bits to write the class's shortest query down in the bias's
    grammar (literal count, then per literal its predicate, per argument an
    earlier variable of its type or a new one, or a constant of the attribute).
    A pattern scores only by paying for itself; of the queries in a class the
    one with the shortest code is the representative.

Held-out evaluation: stratified folds over the parts (part k of a family in
fold k mod folds). Per fold, the classes are ranked on the training parts and
the top k are used on the test parts:
  * accuracy of a 1-nearest-neighbour classifier (Jaccard over the top-k binary
    features) against random sets of k classes;
  * test information gain of the top classes;
  * per family, the best one-vs-rest class (MDL gain on the training parts;
    the family is where it holds or where it fails, whichever the training
    parts say) and its recall and false positives on the test parts;
  * a greedy MDL pattern set: patterns added one at a time while they lower
    the total code (labels coded per cell of the partition the chosen patterns
    induce, plus the patterns' code lengths); MDL decides its size.
Written: OUT/ranking.json (every class with its scores on all parts), OUT/report.md.
"""
import argparse
import gzip
import json
import math
import random
from collections import Counter, defaultdict
from pathlib import Path

import numpy as np

from relational import claudien as C
from relational import warmr as W

LN2 = math.log(2)


def code_length(q, max_lits):
    """Bits to write query q down: its literal count, then per literal (in
    canonical order) the predicate and per argument an earlier variable of the
    type or a new one, or a constant of the attribute."""
    preds = len(C.CONST) + len(C.REL)
    bits = math.log2(max_lits + 1)
    if W.size(q) == 0:
        return bits + 1                                  # which anchor
    seen = defaultdict(int)
    vars_seen = set()
    for p, args in q:
        bits += math.log2(preds)
        if p in C.CONST:
            v, c = args
            bits += math.log2(seen[C.vtype(v)] + 1)
            if v not in vars_seen:
                vars_seen.add(v)
                seen[C.vtype(v)] += 1
            bits += math.log2(len(C.CONST[p][1]))
            continue
        for a in args:
            t = C.vtype(a)
            bits += math.log2(seen[t] + 1)
            if a not in vars_seen:
                vars_seen.add(a)
                seen[t] += 1
    return bits


def kt_bits(counts, k):
    """Krichevsky-Trofimov code length (bits) of a label sequence with these
    counts over k labels (order-independent)."""
    n = sum(counts)
    v = math.lgamma(n + k / 2) - math.lgamma(k / 2)
    for c in counts:
        v -= math.lgamma(c + 0.5) - math.lgamma(0.5)
    return v / LN2


def entropy(counts):
    n = sum(counts)
    return -sum(c / n * math.log2(c / n) for c in counts if c) if n else 0.0


def scores(X, y, rows, k, lq):
    """Per class (column of X): (IG, MDL gain) on the parts in rows.
    X: parts x classes bool; y: label index per part; lq: code length per class."""
    Xr, yr = X[rows], y[rows]
    n = len(rows)
    base_counts = np.bincount(yr, minlength=k)
    h0, kt0 = entropy(base_counts), kt_bits(base_counts, k)
    onehot = np.eye(k, dtype=np.int64)[yr]                   # n x k
    inside = Xr.T.astype(np.int64) @ onehot                  # classes x k
    outside = base_counts[None, :] - inside
    ig, mdl = np.zeros(X.shape[1]), np.zeros(X.shape[1])
    for j in range(X.shape[1]):
        a, b = inside[j], outside[j]
        na = a.sum()
        ig[j] = h0 - (na / n) * entropy(a) - ((n - na) / n) * entropy(b)
        mdl[j] = kt0 - kt_bits(a, k) - kt_bits(b, k) - lq[j]
    return ig, mdl


def kt_cells(cell, y, k):
    """KT code length (bits) of labels y coded per cell (one KT code per cell)."""
    from scipy.special import gammaln
    ncell = int(cell.max()) + 1
    counts = np.bincount(cell * k + y, minlength=ncell * k).reshape(ncell, k)
    n = counts.sum(1)
    n, counts = n[n > 0], counts[n > 0]
    v = (gammaln(n + k / 2) - gammaln(k / 2)).sum() - (gammaln(counts + 0.5) - gammaln(0.5)).sum()
    return v / LN2


def greedy_mdl(X, y, rows, k, lq, max_steps=200):
    """Pattern set by greedy two-part MDL: the family labels of the parts in rows
    coded per cell of the partition the chosen patterns induce (KT code per
    cell), plus each chosen pattern's code length; add the pattern that lowers
    the total most, stop when none does. [(column, total bits after it)]."""
    Xr, yr = X[rows].astype(np.int64), y[rows]
    cell = np.zeros(len(rows), dtype=np.int64)
    total = kt_cells(cell, yr, k)
    chosen = []
    for _ in range(max_steps):
        best, best_total, best_cell = None, total, None
        model = sum(lq[c] for c, _ in chosen)
        for j in range(X.shape[1]):
            key = cell * 2 + Xr[:, j]
            _, nc = np.unique(key, return_inverse=True)
            t = kt_cells(nc, yr, k) + model + lq[j]
            if t < best_total - 1e-9:
                best, best_total, best_cell = j, t, nc
        if best is None:
            break
        chosen.append((best, best_total))
        cell = best_cell
        total = best_total            # labels + all chosen patterns
    return chosen


def knn_accuracy(X, y, train, test, cols):
    """1-NN with Jaccard similarity over the columns cols; ties: the most
    common label among the tied, then the lowest."""
    if len(cols) == 0:
        return 0.0
    A = X[np.ix_(test, cols)].astype(np.int32)
    B = X[np.ix_(train, cols)].astype(np.int32)
    inter = A @ B.T
    union = A.sum(1)[:, None] + B.sum(1)[None, :] - inter
    sim = np.where(union > 0, inter / np.maximum(union, 1), 1.0)
    correct = 0
    ytr = y[train]
    for i, row in enumerate(sim):
        best = np.flatnonzero(row == row.max())
        lab = Counter(ytr[best]).most_common()
        top = max(c for _, c in lab)
        pred = min(l for l, c in lab if c == top)
        correct += pred == y[test[i]]
    return correct / len(test)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--run", required=True, help="a relational.warmr output folder")
    ap.add_argument("--out", default="")
    ap.add_argument("--folds", type=int, default=5)
    ap.add_argument("--seed", type=int, default=0)
    a = ap.parse_args()
    run = Path(a.run)
    out = Path(a.out) if a.out else run.parent / "selection"
    out.mkdir(parents=True, exist_ok=True)
    qpath = run / "queries.json.gz" if (run / "queries.json.gz").exists() else run / "queries.json"
    d, F = W.load_queries(qpath)
    max_lits = d["settings"]["max_lits"]
    closed = json.loads((run / "closed.json").read_text())
    parts = d["parts"]
    fam_of = [Path(p).parent.name for p in parts]
    fams = sorted(set(fam_of))
    y = np.array([fams.index(f) for f in fam_of])
    k = len(fams)

    # classes, their members and representatives
    members = defaultdict(list)
    for q, (_, mask, red) in F.items():
        if red:
            members[mask].append(q)
    classes = [int(c["parts"], 16) for c in closed["classes"]]
    meta = {int(c["parts"], 16): c for c in closed["classes"]}
    rep, lq = [], np.zeros(len(classes))
    for j, mask in enumerate(classes):
        best = min(members[mask], key=lambda q: (code_length(q, max_lits), W.text(q)))
        rep.append(best)
        lq[j] = code_length(best, max_lits)
    X = np.array([[m >> i & 1 for m in classes] for i in range(len(parts))], dtype=bool)
    print(f"{len(classes)} classes over {len(parts)} parts, {k} families", flush=True)

    # folds
    pos = defaultdict(int)
    fold = np.zeros(len(parts), dtype=int)
    for i, f in enumerate(fam_of):
        fold[i] = pos[f] % a.folds
        pos[f] += 1
    ks = [1, 2, 5, 10, 20, 50, 100, 200, 500, 1000, len(classes)]
    rng = random.Random(a.seed)
    acc = {"IG": defaultdict(list), "MDL": defaultdict(list), "random": defaultdict(list)}
    mdlset = {"size": [], "acc": [], "random_same_size": []}
    test_ig_top = {"IG": [], "MDL": []}
    corr = {"IG": [], "MDL": []}
    fam_hits = {f: Counter() for f in fams}
    for fo in range(a.folds):
        train = np.flatnonzero(fold != fo)
        test = np.flatnonzero(fold == fo)
        ig, mdl = scores(X, y, train, k, lq)
        ig_te, _ = scores(X, y, test, k, lq)
        for name, s in (("IG", ig), ("MDL", mdl)):
            order = np.argsort(-s, kind="stable")
            for kk in ks:
                acc[name][kk].append(knn_accuracy(X, y, train, test, order[:kk]))
            test_ig_top[name].append(float(ig_te[order[:50]].mean()))
            rs = np.argsort(np.argsort(-s)); rt = np.argsort(np.argsort(-ig_te))
            corr[name].append(float(np.corrcoef(rs, rt)[0, 1]))       # Spearman
        chosen = [j for j, _ in greedy_mdl(X, y, train, k, lq)]
        mdlset["size"].append(len(chosen))
        mdlset["acc"].append(knn_accuracy(X, y, train, test, np.array(chosen)))
        mdlset["random_same_size"].append(float(np.mean([knn_accuracy(X, y, train, test,
            np.array(rng.sample(range(len(classes)), len(chosen)))) for _ in range(5)])))
        for kk in ks:
            acc["random"][kk].append(float(np.mean([knn_accuracy(X, y, train, test,
                np.array(rng.sample(range(len(classes)), kk))) for _ in range(5)])))
        # per family: one-vs-rest MDL on the training parts
        for fi, f in enumerate(fams):
            yb = (y == fi).astype(int)
            _, m1 = scores(X, yb, train, 2, lq)
            j = int(np.argmax(m1))
            # direction from the training parts: the family is where it holds or where it does not
            inside = yb[train][X[train, j]].mean() if X[train, j].any() else 0
            outside = yb[train][~X[train, j]].mean() if (~X[train, j]).any() else 0
            hit = X[test, j] if inside >= outside else ~X[test, j]
            fam_hits[f]["tp"] += int((hit & (yb[test] == 1)).sum())
            fam_hits[f]["fp"] += int((hit & (yb[test] == 0)).sum())
            fam_hits[f]["pos"] += int((yb[test] == 1).sum())
        print(f"fold {fo}: done", flush=True)

    # scores on all parts, for the pool
    allp = np.arange(len(parts))
    ig_all, mdl_all = scores(X, y, allp, k, lq)
    fam_best = {}
    for fi, f in enumerate(fams):
        yb = (y == fi).astype(int)
        _, m1 = scores(X, yb, allp, 2, lq)
        j = int(np.argmax(m1))
        pos_dir = yb[X[:, j]].mean() >= (yb[~X[:, j]].mean() if (~X[:, j]).any() else 0)
        fam_best[f] = (j, float(m1[j]), bool(pos_dir))
    full_set = greedy_mdl(X, y, allp, k, lq)
    recs = []
    for j, mask in enumerate(classes):
        c = meta[mask]
        recs.append({"representative": W.text(rep[j]), "code_bits": round(float(lq[j]), 2),
                     "frequency": c["frequency"], "per_family": c["per_family"], "parts": c["parts"],
                     "queries": c["queries"], "generators": c["generators"][:20], "closed": c["closed"][:20],
                     "ig": round(float(ig_all[j]), 4), "mdl_gain": round(float(mdl_all[j]), 2)})
    summary = {
        "folds": a.folds, "ks": ks,
        "knn_accuracy": {n: {kk: float(np.mean(v)) for kk, v in acc[n].items()} for n in acc},
        "test_ig_top50": {n: float(np.mean(v)) for n, v in test_ig_top.items()},
        "spearman_train_test": {n: float(np.mean(v)) for n, v in corr.items()},
        "per_family_heldout": {f: dict(h) for f, h in fam_hits.items()},
        "per_family_best_all": {f: {"class": j, "mdl_gain": g, "holds": pos, "query": recs[j]["representative"],
                                    "per_family": recs[j]["per_family"]} for f, (j, g, pos) in fam_best.items()},
        "mdl_set_heldout": {"sizes": mdlset["size"], "accuracy": float(np.mean(mdlset["acc"])),
                            "random_same_size": float(np.mean(mdlset["random_same_size"]))},
        "mdl_set_all": [{"class": j, "total_bits": round(float(t), 1), "query": recs[j]["representative"],
                         "per_family": recs[j]["per_family"], "frequency": recs[j]["frequency"]}
                        for j, t in full_set],
        "label_bits_without_patterns": round(float(kt_cells(np.zeros(len(parts), dtype=np.int64), y, k)), 1),
    }
    (out / "ranking.json").write_text(json.dumps({"summary": summary, "classes": recs}))
    report(summary, recs, fams, len(parts), out)


def report(s, recs, fams, n, out):
    L = ["# Ranking Warmr's pattern classes\n",
         f"{len(recs)} classes (part sets) over {n} parts; {s['folds']}-fold held-out evaluation.\n",
         "## 1-NN accuracy on held-out parts with the top-k classes\n",
         "| k | " + " | ".join(str(k) for k in s["ks"]) + " |",
         "|---|" + "---|" * len(s["ks"])]
    for name in ("IG", "MDL", "random"):
        L.append(f"| {name} | " + " | ".join(f"{s['knn_accuracy'][name][k]:.3f}" for k in s["ks"]) + " |")
    ms = s["mdl_set_heldout"]
    L.append(f"\n**Greedy MDL pattern set** (chosen per fold on the training parts, stops when no pattern "
             f"pays for itself): {ms['sizes']} patterns, held-out 1-NN accuracy {ms['accuracy']:.3f} "
             f"(random sets of the same size: {ms['random_same_size']:.3f}).\n")
    L.append(f"\nMean test IG of the top 50: IG ranking {s['test_ig_top50']['IG']:.3f}, "
             f"MDL ranking {s['test_ig_top50']['MDL']:.3f}. Spearman between train score and test IG: "
             f"IG {s['spearman_train_test']['IG']:.3f}, MDL {s['spearman_train_test']['MDL']:.3f}.\n")
    L += ["## Per family: best one-vs-rest class (MDL), held out\n",
          "| family | test recall | test false positives | query (best on all parts; not: the family is where it fails) | where the query holds |",
          "|---|---|---|---|---|"]
    for f in fams:
        h, b = s["per_family_heldout"][f], s["per_family_best_all"][f]
        where = ", ".join(f"{g} {c}" for g, c in sorted(b["per_family"].items(), key=lambda x: -x[1])[:4])
        q = b["query"] if b["holds"] else f"not {b['query']}"
        L.append(f"| {f} | {h['tp']}/{h['pos']} | {h['fp']} | `{q}` | {where} |")
    L += [f"\n## Greedy MDL pattern set on all parts\n",
          f"Family labels without patterns: {s['label_bits_without_patterns']} bits. Total code (labels + patterns) after each pattern:\n",
          "```prolog"]
    for r in s["mdl_set_all"]:
        where = ", ".join(f"{g} {c}" for g, c in sorted(r["per_family"].items(), key=lambda x: -x[1])[:6])
        L.append(f"{r['query']}\n    % total {r['total_bits']} bits; {r['frequency']} parts ({where}{', ...' if len(r['per_family']) > 6 else ''})")
    L.append("```")
    L += ["\n## Top 30 classes by MDL gain, one at a time (all parts)\n", "```prolog"]
    for r in sorted(recs, key=lambda r: -r["mdl_gain"])[:30]:
        where = ", ".join(f"{g} {c}" for g, c in sorted(r["per_family"].items(), key=lambda x: -x[1])[:5])
        L.append(f"{r['representative']}\n    % {r['mdl_gain']:.0f} bits, IG {r['ig']:.3f}, "
                 f"{r['frequency']} parts ({where}{', ...' if len(r['per_family']) > 5 else ''}); "
                 f"{r['queries']} queries in the class")
    L.append("```")
    (out / "report.md").write_text("\n".join(L))


if __name__ == "__main__":
    main()
