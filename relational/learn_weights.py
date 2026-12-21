"""Learn the pattern weights of the block kernel from family labels (smartem env).

    python -m relational.learn_weights [--bank simbench/bank] [--counts log|raw]
        [--aspects wl3] [--l2 0.1] [--out relational/pattern_weights_abc.csv]

Model: the block variant of relational/kernel.py,

    s(A, B) = sum_p w_p cos_p(A, B) / sqrt(W_A W_B),   W_X = sum of w_p over
                                                       the blocks X has,

with one non-negative weight per pattern (14 parameters), so learned weights
drop into pattern_weights.csv unchanged and the viewer's breakdown stays
exact. --aspects adds other similarity scores as extra blocks with a weight
of their own (wl3: WL on the parser graph with presentation, views, product
and units dropped, so it cannot recognise a document by its metadata).

Training data: the bank's originals; a query is an original whose family
(source document) has other originals; relevant = the other members. Loss:
for each query, -log of the softmax probability mass (temperature learned)
on the relevant gallery items, plus l2 * sum_p (log w_p)^2, which pulls the
weights toward uniform. Weights are positive through w = exp(theta).

Evaluation: leave one family out. The weights used for a family's queries
are learned on the other families only. Metrics as simbench.evaluate
(mAP, P@1), averaged over queries (micro) and over families (macro; the
bank has two families of 56 and 45 parts that dominate the micro average).
Finally the weights are refitted on all families and written to --out, with
the mean and spread of the per-fold weights as a stability check.
"""

import argparse
import csv
from pathlib import Path

import numpy as np
import torch

from relational.kernel import pattern_counts, pattern_name
from simbench.evaluate import retrieval

REPO = Path(__file__).resolve().parent.parent


def blocks(fact_files, counts="log"):
    """Pattern names, per-pattern cosine matrices (P, n, n), presence (P, n)."""
    exists = [Path(f).exists() for f in fact_files]
    ok = [f for f, e in zip(fact_files, exists) if e]
    vocab, m = pattern_counts(ok)
    full = np.zeros((len(fact_files), m.shape[1]))
    full[np.array(exists)] = m
    m = np.log1p(full) if counts == "log" else full
    names = np.array([pattern_name(f) for f in vocab])
    pats = sorted(set(names))
    cos, pres = [], []
    for p in pats:
        b = m[:, names == p]
        nrm = np.linalg.norm(b, axis=1)
        u = b / np.maximum(nrm, 1e-12)[:, None]
        cos.append(u @ u.T)
        pres.append(nrm > 0)
    return pats, np.array(cos), np.array(pres, float)


def aspect_block(name, rows, bank):
    """Cosine matrix of an extra similarity aspect over the bank's originals."""
    from gcn.step_dataset import cache_suffix, convert, filter_flags, load_graph
    from simbench import methods
    if name != "wl3":
        raise SystemExit(f"unknown aspect {name}")
    flags = filter_flags("presentation,views,product,units", None)
    cache = bank / f"graphs{cache_suffix(flags)}"
    graphs, keep = [], []
    for i, r in enumerate(rows):
        js = convert(bank / r["file"], cache, bank, flags)
        if js is not None:
            graphs.append(load_graph(js, bank / r["file"], 0))
            keep.append(i)
    v = np.asarray(methods.get("wl3")(graphs), np.float64)
    u = v / np.maximum(np.linalg.norm(v, axis=1, keepdims=True), 1e-12)
    out = np.zeros((len(rows), len(rows)))
    out[np.ix_(keep, keep)] = u @ u.T
    pres = np.zeros(len(rows))
    pres[keep] = 1.0
    return out, pres


def similarity(w, cos, pres):
    """s = sum_p w_p cos_p / sqrt(W_A W_B) (torch or numpy)."""
    lib = torch if isinstance(w, torch.Tensor) else np
    num = (w[:, None, None] * cos).sum(0)
    W = (w[:, None] * pres).sum(0)
    return num / lib.sqrt(lib.clamp(W[:, None] * W[None, :], min=1e-12) if lib is torch
                          else np.maximum(W[:, None] * W[None, :], 1e-12))


def fit(cos, pres, fam, queries, l2=0.1, steps=400, lr=0.05):
    """Weights (numpy) maximising the softmax mass on same-family items."""
    cos_t, pres_t = torch.tensor(cos), torch.tensor(pres)
    n = cos.shape[1]
    q = torch.tensor(queries)
    rel = torch.tensor(np.array([[fam[i] == fam[j] and i != j for j in range(n)] for i in queries]))
    self_mask = torch.zeros(len(queries), n, dtype=torch.bool)
    self_mask[torch.arange(len(queries)), q] = True
    theta = torch.zeros(cos.shape[0], dtype=torch.float64, requires_grad=True)
    log_tau = torch.tensor(np.log(0.1), dtype=torch.float64, requires_grad=True)
    opt = torch.optim.Adam([theta, log_tau], lr=lr)
    for _ in range(steps):
        opt.zero_grad()
        s = similarity(torch.exp(theta), cos_t, pres_t)[q] / torch.exp(log_tau)
        s = s.masked_fill(self_mask, -1e9)
        logp = torch.log_softmax(s, 1)
        loss = -torch.logsumexp(logp.masked_fill(~rel, -1e9), 1).mean() + l2 * (theta ** 2).sum()
        loss.backward()
        opt.step()
    w = torch.exp(theta).detach().numpy()
    return w / w.mean()


def evaluate(w, cos, pres, fam, queries):
    """Per-query average precision and P@1."""
    sim = similarity(w, cos, pres)
    aps, p1 = [], []
    for q in queries:
        m, p = retrieval(sim, fam, [q])
        aps.append(m)
        p1.append(p)
    return np.array(aps), np.array(p1)


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--bank", default=str(REPO / "simbench" / "bank"))
    ap.add_argument("--canon", default=None)
    ap.add_argument("--counts", default="log", choices=["log", "raw"])
    ap.add_argument("--aspects", default="", help="extra similarity blocks, e.g. wl3")
    ap.add_argument("--l2", type=float, default=0.1)
    ap.add_argument("--out", default=None, help="write the weights fitted on all families")
    args = ap.parse_args()
    bank = Path(args.bank)
    canon = Path(args.canon) if args.canon else bank / "canon"
    rows = [r for r in csv.DictReader(open(bank / "manifest.csv")) if r["kind"] == "original"]
    fam = np.array([r["family"] for r in rows])
    stems = [canon / Path(r["file"]).with_suffix("") for r in rows]

    pats, cos, pres = blocks([f"{s}.pl" for s in stems], args.counts)
    for a in filter(None, args.aspects.split(",")):
        c, p = aspect_block(a, rows, bank)
        pats.append(f"[{a}]")
        cos = np.concatenate([cos, c[None]])
        pres = np.concatenate([pres, p[None]])

    sizes = {f: int(np.sum(fam == f)) for f in set(fam)}
    queries = [i for i in range(len(rows)) if sizes[fam[i]] > 1]
    families = sorted({fam[i] for i in queries}, key=lambda f: -sizes[f])
    print(f"{len(rows)} originals, {len(queries)} queries in {len(families)} families; "
          f"{len(pats)} blocks; counts {args.counts}; l2 {args.l2}")

    uniform = np.ones(len(pats))
    res = {"uniform": {}, "learned": {}}
    fold_w = []
    for f in families:
        test = [i for i in queries if fam[i] == f]
        train = [i for i in queries if fam[i] != f]
        w = fit(cos, pres, fam, train, args.l2)
        fold_w.append(w)
        res["uniform"][f] = evaluate(uniform, cos, pres, fam, test)
        res["learned"][f] = evaluate(w, cos, pres, fam, test)

    print("\nLeave-one-family-out retrieval (weights never see the family they are tested on)")
    print(f"{'weights':<10}{'mAP':>8}{'P@1':>8}{'macro mAP':>11}{'macro P@1':>11}")
    for k, r in res.items():
        aps = np.concatenate([r[f][0] for f in families])
        p1 = np.concatenate([r[f][1] for f in families])
        print(f"{k:<10}{aps.mean():>8.3f}{p1.mean():>8.3f}"
              f"{np.mean([r[f][0].mean() for f in families]):>11.3f}"
              f"{np.mean([r[f][1].mean() for f in families]):>11.3f}")
    print("\nper family (size): mAP uniform -> learned")
    for f in families:
        print(f"  {f[:40]:<42}{sizes[f]:>4}  {res['uniform'][f][0].mean():.3f} -> {res['learned'][f][0].mean():.3f}")

    w_all = fit(cos, pres, fam, queries, args.l2)
    fw = np.array(fold_w)
    present = pres.mean(1)
    print("\nweights (mean 1): fitted on all families; per-fold mean [min, max]; share of parts with the block")
    for k in np.argsort(-w_all):
        print(f"  {pats[k]:<18}{w_all[k]:>7.2f}   {fw[:, k].mean():.2f} [{fw[:, k].min():.2f}, {fw[:, k].max():.2f}]"
              f"   {present[k]:.0%}")
    if args.out:
        with open(args.out, "w", newline="") as fh:
            fh.write("# Pattern weights learned on the ABC bank families (relational/learn_weights.py,\n"
                     f"# counts {args.counts}, l2 {args.l2}); normalised to mean 1.\n")
            wr = csv.writer(fh)
            wr.writerow(["pattern", "weight", "note"])
            for k in np.argsort(-w_all):
                wr.writerow([pats[k], f"{w_all[k]:.4f}", f"fold range {fw[:, k].min():.2f}-{fw[:, k].max():.2f}"])
        print(f"\nweights: {args.out}")


if __name__ == "__main__":
    main()
