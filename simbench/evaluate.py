"""Evaluate similarity methods on the test bank (see make_bank.py).

    python -m simbench.evaluate [--bank simbench/bank]
                                [--methods random,types,wl2,gcn-random]
                                [--labelled DATA_DIR]

Tasks (all use cosine similarity; the gallery is every original in the bank):

  reser    query: re-serialised copy (new ids, shuffled order, translated if
           single part). Should retrieve its own original first.
  nopres   query: copy without presentation entities (colours, styles,
           layers). Same shape, different exporter output; should retrieve
           its own original first.
  family   query: each original whose source document has other parts in the
           bank; relevant: the other parts of that document. Weak ground truth
           (parts of one design need not look alike), so read it relatively.
  class    only with --labelled DATA_DIR (DATA_DIR/<class>/*.step, e.g. the
           paper's TraceParts set): leave-one-out retrieval, relevant = same
           class. This is the paper's retrieval protocol.

Metrics: top1 = share of queries whose target ranks first and MRR = mean
reciprocal rank, both with ties broken at random (expected values); the
note after each row counts queries whose target is tied with another
original, i.e. a different part the method cannot tell apart, mAP = mean average precision, P@1 =
precision of the nearest neighbour.
"""

import argparse
import csv
import time
from pathlib import Path

import numpy as np
from sklearn.metrics import average_precision_score

from gcn.step_dataset import convert, load_dataset, load_graph
from . import methods

REPO = Path(__file__).resolve().parent.parent


def load_bank(bank):
    rows = list(csv.DictReader(open(bank / "manifest.csv")))
    graphs, kept = [], []
    for r in rows:
        js = convert(bank / r["file"], bank / "graphs", bank)
        if js is None:
            continue
        graphs.append(load_graph(js, bank / r["file"], 0))
        kept.append(r)
    return kept, graphs


def normalise(x):
    return x / np.maximum(np.linalg.norm(x, axis=1, keepdims=True), 1e-12)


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


def retrieval(sim, labels, queries):
    """Leave-one-out: mAP and P@1 with relevant = same label."""
    aps, p1 = [], []
    for q in queries:
        others = np.array([i for i in range(len(labels)) if i != q])
        rel = labels[others] == labels[q]
        s = sim[q, others]
        aps.append(average_precision_score(rel, s))
        top = np.abs(s - s.max()) <= 1e-9
        p1.append(rel[top].mean())
    return np.mean(aps), np.mean(p1)


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--bank", default=str(REPO / "simbench" / "bank"))
    ap.add_argument("--methods", default="random,types,wl2,gcn-random")
    ap.add_argument("--labelled", default=None)
    args = ap.parse_args()
    bank = Path(args.bank)

    rows, graphs = load_bank(bank)
    kind = np.array([r["kind"] for r in rows])
    orig_idx = {r["original"]: i for i, r in enumerate(rows) if r["kind"] == "original"}
    gallery = np.array(sorted(orig_idx.values()))
    fam = np.array([r["family"] for r in rows])
    fam_size = {f: np.sum(fam[gallery] == f) for f in set(fam[gallery])}
    fam_queries = [i for i in gallery if fam_size[fam[i]] > 1]
    print(f"bank: {len(gallery)} originals, {np.sum(kind == 'reser')} reser, "
          f"{np.sum(kind == 'nopres')} nopres, {len(fam_queries)} family queries "
          f"in {sum(1 for n in fam_size.values() if n > 1)} families")

    labelled = None
    if args.labelled:
        data_dir = Path(args.labelled).resolve()
        classes, lgraphs = load_dataset(data_dir, data_dir.parent / f"{data_dir.name}_graphs")
        labelled = (lgraphs, np.array([g.label for g in lgraphs]))

    header = f"{'method':<14}{'reser top1':>11}{'MRR':>7}{'nopres top1':>13}{'MRR':>7}" \
             f"{'family mAP':>12}{'P@1':>7}" + (f"{'class mAP':>11}{'P@1':>7}" if labelled else "") \
             + f"{'time':>8}"
    print("\n" + header)
    for name in args.methods.split(","):
        t0 = time.time()
        sim_of = methods.get(name)
        e = normalise(sim_of(graphs))
        sim = e @ e.T
        cells, notes = [], []
        for k in ("reser", "nopres"):
            q = np.where(kind == k)[0]
            top1, rr, tied = target_ranks(sim, q, [orig_idx[rows[i]["original"]] for i in q], gallery)
            cells += [f"{np.mean(top1):>11.1%}" if k == "reser" else f"{np.mean(top1):>13.1%}",
                      f"{np.mean(rr):>7.3f}"]
            notes.append(f"{k}: {np.sum(tied)}/{len(q)} targets tied with another original")
        sub = sim[np.ix_(gallery, gallery)]
        local = {g: i for i, g in enumerate(gallery)}
        m, p = retrieval(sub, fam[gallery], [local[i] for i in fam_queries])
        cells += [f"{m:>12.3f}", f"{p:>7.3f}"]
        if labelled:
            le = normalise(sim_of(labelled[0]))
            m, p = retrieval(le @ le.T, labelled[1], range(len(labelled[1])))
            cells += [f"{m:>11.3f}", f"{p:>7.3f}"]
        label = name if len(name) <= 13 else name[:5] + "…" + name[-7:]
        print(f"{label:<14}" + "".join(cells) + f"{time.time() - t0:>7.1f}s   ({'; '.join(notes)})")


if __name__ == "__main__":
    main()
