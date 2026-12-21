"""Family retrieval on the families benchmark (smartem env).

    python -m simbench.families.evaluate [--methods rel-log,wl3-canon,wl3,d2]
        [--split test|train|all] [--out results.csv]

Two tasks, on the parts of the split (--split test: held-out families only,
the setting for methods trained on the train families):

  family  every part is a query, the gallery is the other parts; relevant =
          same family (template). mAP and P@1 (as simbench.evaluate).
          Coarse: templates differ in topology, so label counts do well.
  rank    every part is a query, ranked against the other parts of its own
          family; truth = design distance (Euclidean over the family's
          parameters, each standardised within the family; positive reals
          on a log scale). Spearman correlation between similarity and
          minus the design distance, averaged over queries. Fine: within a
          family topology hardly changes, proportions and arrangement do.

Methods: types, wl<h>, gcn-random (parser graph); <method>-canon and
rel[-log][-block] (canonical facts, --canon); soft:MODEL.pt (learned soft
pattern kernel, relational/soft_kernel.py); d2, chamfer-norm (point clouds);
A+B averages the similarities of its parts.
"""

import argparse
import csv
import json
from pathlib import Path

import numpy as np

from gcn.step_dataset import cache_suffix, convert, filter_flags, load_graph
from relational.kernel import canon_graphs, pattern_vectors
from simbench import methods
from simbench.evaluate import normalise, retrieval
from simbench.synthetic.evaluate import chamfer, d2_hist, normalised, sample

HERE = Path(__file__).resolve().parent


def load_parts(root, split):
    fams = json.loads((root / "manifest.json").read_text())["families"]
    return [p for f in fams if split == "all" or f["split"] == split for p in f["parts"]]


def part_similarity(part, parts, root, canon):
    stems = [canon / Path(p["file"]).with_suffix("") for p in parts]
    if part.startswith("soft:"):
        from relational.soft_kernel import load_model
        return load_model(part[5:]).similarity([f"{s}.pl" for s in stems])
    if part.split("-")[0] == "rel":
        e = normalise(pattern_vectors([f"{s}.pl" for s in stems], part))
        return e @ e.T
    if part.endswith("-canon"):
        e = normalise(methods.get(part[:-6])(canon_graphs([f"{s}.json" for s in stems])))
        return e @ e.T
    if part in ("d2", "chamfer-norm"):
        clouds = [sample(root / p["mesh"], 2048, k) for k, p in enumerate(parts)]
        n = len(parts)
        if part == "d2":
            h = np.array([d2_hist(c, k) for k, c in enumerate(clouds)])
            d = np.abs(h[:, None, :] - h[None, :, :]).sum(2)
        else:
            cs = [normalised(c) for c in clouds]
            d = np.zeros((n, n))
            for i in range(n):
                for j in range(i + 1, n):
                    d[i, j] = d[j, i] = chamfer(cs[i], cs[j])
        return -d
    flags = filter_flags(None, None)
    cache = root.parent / f"graphs{cache_suffix(flags)}"
    graphs = []
    for p in parts:
        js = convert(root / p["file"], cache, root, flags)
        graphs.append(load_graph(js, root / p["file"], 0))
    e = normalise(methods.get(part)(graphs))
    return e @ e.T


def similarity(name, parts, root, canon):
    ps = name.split("+")
    return sum(part_similarity(p, parts, root, canon) for p in ps) / len(ps)


def design_vectors(parts):
    """Standardised parameter vectors (one family): log for positive reals."""
    def flat(p):
        out = {}
        for k, v in p.items():
            for j, x in enumerate(v if isinstance(v, list) else [v]):
                key = f"{k}[{j}]" if isinstance(v, list) else k
                x = float(x)
                out[key] = np.log(x) if (x > 0 and not isinstance(v, bool) and not float(x).is_integer()) else x
        return out
    rows = [flat(p["params"]) for p in parts]
    keys = sorted({k for r in rows for k in r})
    m = np.array([[r.get(k, 0.0) for k in keys] for r in rows])
    sd = m.std(0)
    return (m - m.mean(0)) / np.where(sd > 0, sd, 1)


def rank_scores(sim, parts, fam):
    """(mean Spearman, {family: mean Spearman}) of similarity vs -design distance."""
    from scipy.stats import spearmanr
    rho = np.full(len(parts), np.nan)
    for f in set(fam):
        idx = np.where(fam == f)[0]
        z = design_vectors([parts[i] for i in idx])
        d = np.linalg.norm(z[:, None] - z[None], axis=2)
        for a, q in enumerate(idx):
            others = [b for b in range(len(idx)) if b != a]
            s = sim[q, idx[others]]
            if np.ptp(s) == 0:
                rho[q] = 0.0                      # no ranking at all
            else:
                rho[q] = spearmanr(s, -d[a, others]).statistic
    return np.nanmean(rho), {f: np.nanmean(rho[fam == f]) for f in sorted(set(fam))}


def scores(sim, fam):
    """(mAP, P@1, {family: mAP})."""
    aps, p1 = [], []
    for q in range(len(fam)):
        m, p = retrieval(sim, fam, [q])
        aps.append(m)
        p1.append(p)
    aps = np.array(aps)
    return aps.mean(), float(np.mean(p1)), {f: aps[fam == f].mean() for f in sorted(set(fam))}


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--models", default=str(HERE / "models"))
    ap.add_argument("--canon", default=str(HERE / "canon"))
    ap.add_argument("--methods", default="types,wl3,types-canon,wl3-canon,rel,rel-log,rel-block,d2")
    ap.add_argument("--split", default="test", choices=["test", "train", "all"])
    ap.add_argument("--out", default=None)
    args = ap.parse_args()
    root, canon = Path(args.models), Path(args.canon)
    parts = load_parts(root, args.split)
    fam = np.array([p["family"] for p in parts])
    print(f"{len(parts)} parts in {len(set(fam))} families ({args.split} split)\n")
    names = args.methods.split(",")
    w = max(16, max(map(len, names)) + 2)
    results, ranks = {}, {}
    for name in names:
        sim = similarity(name, parts, root, canon)
        results[name] = scores(sim, fam)
        ranks[name] = rank_scores(sim, parts, fam)
    fams = sorted(set(fam))
    print("family task: mAP, P@1, per-family mAP")
    print(f"{'method':<{w}}{'mAP':>7}{'P@1':>7}   " + " ".join(f"{f[:8]:>8}" for f in fams))
    for name in names:
        m, p, per = results[name]
        print(f"{name:<{w}}{m:>7.3f}{p:>7.3f}   " + " ".join(f"{per[f]:>8.3f}" for f in fams))
    print("\nrank task: Spearman of similarity vs design closeness within the family (0 = no relation)")
    print(f"{'method':<{w}}{'rho':>7}          " + " ".join(f"{f[:8]:>8}" for f in fams))
    for name in names:
        r, per = ranks[name]
        print(f"{name:<{w}}{r:>7.3f}          " + " ".join(f"{per[f]:>8.3f}" for f in fams))
    if args.out:
        with open(args.out, "w", newline="") as fh:
            wr = csv.writer(fh)
            wr.writerow(["method", "split", "family", "task", "value"])
            for name in names:
                m, p, per = results[name]
                wr.writerow([name, args.split, "ALL", "family_map", m])
                wr.writerows([name, args.split, f, "family_map", v] for f, v in per.items())
                r, per = ranks[name]
                wr.writerow([name, args.split, "ALL", "rank_rho", r])
                wr.writerows([name, args.split, f, "rank_rho", v] for f, v in per.items())


if __name__ == "__main__":
    main()
