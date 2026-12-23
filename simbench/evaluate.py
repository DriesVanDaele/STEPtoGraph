"""Evaluate similarity methods on the test bank (see make_bank.py).

    python -m simbench.evaluate [--bank simbench/bank]
                                [--methods random,types,wl2,gcn-random,wl3-canon,rel-log]
                                [--drop CLASSES] [--keep CLASSES] [--features PROFILE]
                                [--subset ORIGINALS.txt]
                                [--labelled DATA_DIR] [--out results.csv]

Tasks (all use cosine similarity; the gallery is every original in the bank):

  reser    query: re-serialised copy (new ids, shuffled order, translated if
           single part). Should retrieve its own original first.
  drop-C   query: copy with the instances of entity class C removed (one
           task per class in the bank, e.g. drop-presentation, drop-views).
           For appearance and metadata classes a robust method should still
           retrieve the original first; for structural classes (positioning)
           the score shows how much the method relies on that class.
  family   query: each original whose source document has other parts in the
           bank; relevant: the other parts of that document. Weak ground truth
           (parts of one design need not look alike), so read it relatively.
  class    only with --labelled DATA_DIR (DATA_DIR/<class>/*.step, e.g. the
           paper's TraceParts set): leave-one-out retrieval, relevant = same
           class. This is the paper's retrieval protocol.

Methods: those of simbench.methods on the parser's graph; <method>-canon on
the canonical graph and rel[-log][-block] (relational pattern kernel) on the
canonical facts, both read from --canon (canon/extract.py --tree output of
the bank; files OpenCascade cannot read get a zero vector, so they tie with
everything); soft:MODEL.json is the learned soft pattern kernel
(relational/soft_kernel.py); deeplog:RULE[:MODEL] the DeepLog match similarity
(relational/deeplog_client.py), computed against the originals only; A+B
averages the similarities of its parts.

--drop / --keep apply the parser's class filter to every graph (queries and
gallery alike) before the methods see them, so a method can be evaluated
with and without e.g. presentation; graphs are cached per filter setting.

Metrics: top1 = share of queries whose target ranks first and MRR = mean
reciprocal rank, both with ties broken at random (expected values); "tied"
counts reser queries whose target is tied with another original, i.e. a
different part the method cannot tell apart. mAP = mean average precision,
P@1 = precision of the nearest neighbour.
"""

import argparse
import csv
import os
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
from sklearn.metrics import average_precision_score

from gcn.step_dataset import cache_suffix, convert, filter_flags, load_dataset, load_graph
from relational.kernel import canon_graphs, pattern_vectors
from . import methods

REPO = Path(__file__).resolve().parent.parent


def load_bank(bank, flags=(), subset=None):
    rows = list(csv.DictReader(open(bank / "manifest.csv")))
    if subset is not None:
        rows = [r for r in rows if r["original"] in subset]
    cache = bank / f"graphs{cache_suffix(flags)}"
    with ThreadPoolExecutor(os.cpu_count()) as pool:
        jsons = list(pool.map(lambda r: convert(bank / r["file"], cache, bank, flags), rows))
    graphs, kept = [], []
    for r, js in zip(rows, jsons):
        if js is None:
            continue
        graphs.append(load_graph(js, bank / r["file"], 0))
        kept.append(r)
    return kept, graphs


def normalise(x):
    x = np.asarray(x, np.float64)                # float32 leaves ~1e-7 noise in cosines
    return x / np.maximum(np.linalg.norm(x, axis=1, keepdims=True), 1e-12)


def is_canon(part):
    return part.endswith("-canon") or part.split("-")[0] == "rel" or part.startswith("soft:")


def part_vectors(part, rows, graphs, canon):
    """(n, d) vectors of one method part for the bank rows."""
    if not is_canon(part):
        return methods.get(part)(graphs)
    stems = [canon / Path(r["file"]).with_suffix("") for r in rows]
    ok = [i for i, st in enumerate(stems) if Path(f"{st}.json").exists()]
    if part.split("-")[0] == "rel":
        v = pattern_vectors([f"{stems[i]}.pl" for i in ok], part)
    else:
        v = methods.get(part[:-len("-canon")])(canon_graphs([f"{stems[i]}.json" for i in ok]))
    out = np.zeros((len(rows), v.shape[1]), np.float64)
    out[ok] = v
    return out


def soft_similarity(path, rows, canon):
    """Similarity of a learned soft pattern kernel (relational/soft_kernel.py);
    files without a canonical extraction get similarity 0."""
    from relational.soft_kernel import load_model
    stems = [canon / Path(r["file"]).with_suffix("") for r in rows]
    ok = [i for i, st in enumerate(stems) if Path(f"{st}.pl").exists()]
    out = np.zeros((len(rows), len(rows)))
    out[np.ix_(ok, ok)] = load_model(path).similarity([f"{stems[i]}.pl" for i in ok])
    return out


def deeplog_similarity(name, rows, canon, gallery):
    """DeepLog similarity (relational/deeplog_sim.py) of every file against the gallery
    only (all pairs would be too many); other cells and files without a canonical
    extraction get the lowest similarity (match similarities are <= 0, 0 = identical)."""
    from relational import deeplog_client
    stems = [canon / Path(r["file"]).with_suffix("") for r in rows]
    ok = [i for i, st in enumerate(stems) if Path(f"{st}.pl").exists()]
    pos = {i: k for k, i in enumerate(ok)}
    gal = [g for g in gallery if g in pos]
    pairs = sorted({(min(pos[i], pos[g]), max(pos[i], pos[g])) for i in ok for g in gal})
    s = deeplog_client.similarity_pairs(name, [f"{stems[i]}.pl" for i in ok], pairs)
    out = np.full((len(rows), len(rows)), -np.inf)
    out[:, [g for g in gallery if g not in pos]] = -1e9
    out[[i for i in range(len(rows)) if i not in pos], :] = -1e9
    for (a, b), x in zip(pairs, s):
        out[ok[a], ok[b]] = out[ok[b], ok[a]] = x
    return out


def similarity(name, rows, graphs, canon, gallery=None):
    """Cosine similarity matrix of a method; A+B averages its parts'. deeplog:... only
    against the gallery (the cells the tasks read)."""
    parts = name.split("+")
    sim = 0
    for part in parts:
        if part.startswith("deeplog:"):
            sim = sim + deeplog_similarity(part, rows, canon, gallery) / len(parts)
            continue
        if part.startswith("soft:"):
            sim = sim + soft_similarity(part[5:], rows, canon) / len(parts)
            continue
        e = normalise(part_vectors(part, rows, graphs, canon))
        sim = sim + (e @ e.T) / len(parts)
    return sim


def target_ranks(sim, queries, targets, gallery):
    """Per query: P(target ranks first) and expected reciprocal rank, with
    ties broken at random; plus whether the target had exact ties."""
    top1, rr, tied = [], [], []
    for q, t in zip(queries, targets):
        s = sim[q, gallery]
        st = sim[q, t]
        better = int(np.sum(s > st + 1e-6))
        ties = int(np.sum(np.abs(s - st) <= 1e-6)) - 1        # other originals tied with target
        top1.append((better == 0) / (ties + 1))
        rr.append(np.mean([1 / (better + 1 + j) for j in range(ties + 1)]))
        tied.append(ties > 0)
    return np.array(top1), np.array(rr), np.array(tied)


TIE = 1e-9         # similarities this close count as tied, in mAP and P@1 alike


def retrieval(sim, labels, queries):
    """Leave-one-out: mAP and P@1 with relevant = same label. Similarities are
    rounded to TIE first, so that float noise between equivalent parts (e.g.
    two exports of one geometry) ties instead of deciding the order: a tie at
    the top gives P@1 the share of relevant parts among the tied, and AP counts
    tied parts as retrieved together (scikit-learn's precision-recall steps;
    one relevant and one other part tied at the top: AP 0.5)."""
    aps, p1 = [], []
    for q in queries:
        others = np.array([i for i in range(len(labels)) if i != q])
        rel = labels[others] == labels[q]
        s = np.round(np.asarray(sim[q, others], np.float64) / TIE)
        aps.append(average_precision_score(rel, s))
        top = s == s.max()
        p1.append(rel[top].mean())
    return np.mean(aps), np.mean(p1)


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--bank", default=str(REPO / "simbench" / "bank"))
    ap.add_argument("--methods", default="random,types,wl2,gcn-random")
    ap.add_argument("--drop", default=None, help="entity classes to leave out of every graph")
    ap.add_argument("--keep", default=None, help="keep only these entity classes")
    ap.add_argument("--features", default=None,
                    help="node feature profile (feature_rules.csv) for the graph methods")
    ap.add_argument("--subset", default=None,
                    help="file listing originals (one per line): evaluate only those and their variants, "
                         "e.g. the held-out list of gcn.contrastive")
    ap.add_argument("--labelled", default=None)
    ap.add_argument("--canon", default=None,
                    help="canonical representations of the bank (default BANK/canon)")
    ap.add_argument("--out", default=None, help="also write results as CSV (method,task,metric,value)")
    args = ap.parse_args()
    bank = Path(args.bank)
    canon = Path(args.canon) if args.canon else bank / "canon"
    flags = filter_flags(args.drop, args.keep, args.features)

    subset = set(Path(args.subset).read_text().split()) if args.subset else None
    rows, graphs = load_bank(bank, flags, subset)
    kind = np.array([r["kind"] for r in rows])
    variant_kinds = ["reser"] + sorted(k for k in set(kind) if k.startswith("drop-"))
    orig_idx = {r["original"]: i for i, r in enumerate(rows) if r["kind"] == "original"}
    gallery = np.array(sorted(orig_idx.values()))
    fam = np.array([r["family"] for r in rows])
    fam_size = {f: np.sum(fam[gallery] == f) for f in set(fam[gallery])}
    fam_queries = [i for i in gallery if fam_size[fam[i]] > 1]
    counts = ", ".join(f"{np.sum(kind == k)} {k}" for k in variant_kinds)
    print(f"bank: {len(gallery)} originals; queries: {counts}; {len(fam_queries)} family queries "
          f"in {sum(1 for n in fam_size.values() if n > 1)} families"
          + (f"; filter: {' '.join(flags)}" if flags else ""))

    labelled = None
    if args.labelled:
        data_dir = Path(args.labelled).resolve()
        _, lgraphs = load_dataset(data_dir, data_dir.parent / f"{data_dir.name}_graphs{cache_suffix(flags)}",
                                  flags=flags)
        labelled = (lgraphs, np.array([g.label for g in lgraphs]))

    short = {k: k.replace("drop-", "-") for k in variant_kinds}
    cols = [short[k] for k in variant_kinds] + ["fam mAP", "fam P@1"] + \
           (["cls mAP", "cls P@1"] if labelled else []) + ["tied", "time"]
    widths = [max(8, len(c) + 2) for c in cols]
    print("\ntop1 per variant task (MRR in the second table)")
    print(f"{'method':<16}" + "".join(f"{c:>{w}}" for c, w in zip(cols, widths)))
    results, mrr_lines = [], []
    for name in args.methods.split(","):
        t0 = time.time()
        sim = similarity(name, rows, graphs, canon, gallery)
        cells, mrrs, tied_reser = [], [], 0
        for k in variant_kinds:
            q = np.where(kind == k)[0]
            top1, rr, tied = target_ranks(sim, q, [orig_idx[rows[i]["original"]] for i in q], gallery)
            cells.append(f"{np.mean(top1):.1%}")
            mrrs.append(f"{np.mean(rr):.3f}")
            results += [(name, k, "top1", np.mean(top1)), (name, k, "mrr", np.mean(rr))]
            if k == "reser":
                tied_reser = int(np.sum(tied))
        sub = sim[np.ix_(gallery, gallery)]
        local = {g: i for i, g in enumerate(gallery)}
        m, p = retrieval(sub, fam[gallery], [local[i] for i in fam_queries])
        cells += [f"{m:.3f}", f"{p:.3f}"]
        results += [(name, "family", "map", m), (name, "family", "p@1", p)]
        if labelled and any(is_canon(p) for p in name.split("+")):
            cells += ["-", "-"]                       # no canonical extraction of that set
        elif labelled:
            le = normalise(methods.get(name)(labelled[0]))
            m, p = retrieval(le @ le.T, labelled[1], range(len(labelled[1])))
            cells += [f"{m:.3f}", f"{p:.3f}"]
            results += [(name, "class", "map", m), (name, "class", "p@1", p)]
        cells += [str(tied_reser), f"{time.time() - t0:.1f}s"]
        label = name if len(name) <= 15 else name[:6] + "…" + name[-8:]
        print(f"{label:<16}" + "".join(f"{c:>{w}}" for c, w in zip(cells, widths)))
        mrr_lines.append(f"{label:<16}" + "".join(f"{c:>{w}}" for c, w in zip(mrrs, widths)))

    print("\nMRR per variant task")
    print(f"{'method':<16}" + "".join(f"{short[k]:>{w}}" for k, w in zip(variant_kinds, widths)))
    print("\n".join(mrr_lines))
    if args.out:
        with open(args.out, "w", newline="") as f:
            w = csv.writer(f)
            w.writerow(["method", "task", "metric", "value", "filter"])
            w.writerows((*r, " ".join(flags)) for r in results)
        print(f"\nresults: {args.out}")


if __name__ == "__main__":
    main()
