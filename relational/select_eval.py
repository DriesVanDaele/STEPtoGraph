"""Evaluation harness for pattern selection: every selector, the same folds,
the same metrics (step of the pattern-filtering pipeline; ours).

    python -m relational.select_eval POOL [--selectors random,ig,mdl,all]
                                          [--protocols parts,families] [--ks 1,2,5,10,20,50,100,200]
                                          [--draws 5] [--seed 0] --out DIR

POOL is a pattern set (relational/patternset.py: Warmr's closed.json or the
output of any filtering step). Its classes are the candidate features; a
part's feature j says whether class j holds in it.

A selector (relational/select_*.py, registered in SELECTORS) sees only the
training parts: Ctx(X, y, fams, dist, code_bits, texts, rng) with X the
training parts x classes (bool), y their family index, dist the design
distance between training parts of one family (nan across families),
code_bits the bits to write each class's shortest query down
(rank_patterns.code_length). It returns a list of draws (one for a
deterministic selector), each Pick(order, natural, ranked): an ordered list of class
indices whose prefix of length k is the selection at budget k, and the size
the selector would stop at by itself (None if it has no such size);
ranked=False (all) means the order is arbitrary: only the natural size is
evaluated.

Protocols (selection on the training parts, evaluation on the test parts):
  parts     5 folds over the parts, stratified (part k of a family in fold
            k mod 5); all 22 families on both sides; the queries are the
            test parts, the gallery the training parts. As
            relational/rank_patterns.py.
  families  the families benchmark split (simbench/families/models/
            manifest.json): selection on the 14 train families, evaluation
            among the parts of the 8 test families, as
            simbench.families.evaluate does for every method. Whether the
            patterns generalise to families they were not chosen on.
Metrics per budget k, with Jaccard similarity over the k chosen classes:
  acc   1-nearest-neighbour family accuracy (ties: the majority of the tied,
        then the lowest label), parts protocol only;
  map   family retrieval mAP and p1 (P@1), similarities tied as in
        simbench.evaluate.retrieval (a tie at the top shares P@1);
  rho   within-family Spearman between similarity and minus design distance
        (simbench.families.evaluate.rank_scores; a constant row counts 0).
Also at the selector's natural size, and for the k at which the draws
differ (random), the mean over draws.

Caveat: the pool itself was mined on all 440 parts (no labels, but the test
parts shaped which classes exist), see 2026-12-24_warmr.

Written: DIR/results.json (every number, the picks per fold) and
DIR/report.md; DIR/selection_<selector>.json, the selection made on the
families protocol's training split (the 14 train families), for the matcher
stage (relational/select_matcher.py).
"""
import argparse
import json
import math
import random
import time
from collections import Counter, namedtuple
from pathlib import Path

import numpy as np
from scipy.stats import spearmanr
from sklearn.metrics import average_precision_score

from relational import patternset as PS
from relational.rank_patterns import code_length
from simbench.families.data import design_vectors, load_parts

REPO = Path(__file__).resolve().parent.parent
MANIFEST_ROOT = REPO / "simbench" / "families" / "models"
TIE = 1e-9                                  # as simbench.evaluate.TIE
MAX_LITS = 5

Ctx = namedtuple("Ctx", "X y fams dist code_bits texts rng")
Pick = namedtuple("Pick", "order natural ranked", defaults=(True,))


def selectors():
    """{name: function(ctx, kmax) -> [Pick]}, from the select_* modules."""
    from relational import select_baselines
    reg = dict(select_baselines.SELECTORS)
    for mod in ("select_submodular", "select_lasso"):
        try:
            reg.update(__import__(f"relational.{mod}", fromlist=["SELECTORS"]).SELECTORS)
        except ImportError:
            pass
    return reg


# --------------------------------------------------------------------------
#   Data
# --------------------------------------------------------------------------

def load_pool(path):
    """(X parts x classes bool, part stems, class records, code bits, representative texts)."""
    ps = PS.load(path)
    n = PS.n_parts(ps)
    masks = [int(c["parts"], 16) for c in ps["classes"]]
    X = np.array([[m >> i & 1 for m in masks] for i in range(n)], dtype=bool)
    reps, bits = [], []
    for c in ps["classes"]:
        if "clause" in c:                      # a clause class (relational/claudien_features.py)
            reps.append(c["clause"])
            bits.append(c["code_bits"])
            continue
        best = min(c["generators"], key=lambda q: (code_length(PS.parse(q), MAX_LITS), q))
        reps.append(best)
        bits.append(code_length(PS.parse(best), MAX_LITS))
    stems = [Path(p).stem for p in ps["parts"]]
    return X, stems, ps, np.array(bits), reps


def benchmark(stems):
    """Per pool part: family, split (train/test), and the design distance matrix
    (within a family, as simbench.families.evaluate.rank_scores; nan across)."""
    parts = load_parts(MANIFEST_ROOT, "all")
    split = {f["name"]: f["split"] for f in json.loads((MANIFEST_ROOT / "manifest.json").read_text())["families"]}
    by_stem = {Path(p["file"]).stem: p for p in parts}
    rec = [by_stem[s] for s in stems]
    fam = np.array([r["family"] for r in rec])
    sp = np.array([split[f] for f in fam])
    dist = np.full((len(rec), len(rec)), np.nan)
    for f in set(fam):
        idx = np.flatnonzero(fam == f)
        z = design_vectors([rec[i] for i in idx])
        dist[np.ix_(idx, idx)] = np.linalg.norm(z[:, None] - z[None], axis=2)
    return fam, sp, dist


def folds(fam, protocol, n_folds=5):
    """[(train rows, test rows)]."""
    if protocol == "families":
        raise ValueError
    pos, fold = Counter(), np.zeros(len(fam), dtype=int)
    for i, f in enumerate(fam):
        fold[i] = pos[f] % n_folds
        pos[f] += 1
    return [(np.flatnonzero(fold != k), np.flatnonzero(fold == k)) for k in range(n_folds)]


# --------------------------------------------------------------------------
#   Metrics
# --------------------------------------------------------------------------

def jaccard(A, B):
    A, B = A.astype(np.int32), B.astype(np.int32)
    inter = A @ B.T
    union = A.sum(1)[:, None] + B.sum(1)[None, :] - inter
    return np.where(union > 0, inter / np.maximum(union, 1), 1.0)


def nn_accuracy(sim, yq, yg):
    correct = 0
    for i, row in enumerate(sim):
        lab = Counter(yg[np.flatnonzero(row == row.max())]).most_common()
        top = lab[0][1]
        correct += min(l for l, c in lab if c == top) == yq[i]
    return correct / len(yq)


def retrieval(sim, yq, yg, self_mask=None):
    """mAP and P@1, relevant = same family; self_mask[i, j] True drops gallery j for query i."""
    aps, p1 = [], []
    for i, row in enumerate(sim):
        keep = ~self_mask[i] if self_mask is not None else np.ones(len(yg), bool)
        rel = yg[keep] == yq[i]
        s = np.round(row[keep] / TIE)
        aps.append(average_precision_score(rel, s) if rel.any() else 0.0)
        top = s == s.max()
        p1.append(rel[top].mean())
    return float(np.mean(aps)), float(np.mean(p1))


def rank_rho(sim, yq, yg, dist, self_mask=None):
    """Mean over queries of Spearman(similarity, -design distance) over the gallery parts
    of the query's family (a constant similarity row counts 0)."""
    rho = []
    for i, row in enumerate(sim):
        keep = (yg == yq[i]) & (~self_mask[i] if self_mask is not None else True)
        s, d = row[keep], dist[i, keep]
        if len(s) < 3:
            continue
        rho.append(0.0 if np.ptp(s) == 0 else spearmanr(s, -d).statistic)
    return float(np.mean(rho))


def metrics(X, cols, q, g, fam_idx, dist, same_set):
    """All metrics of the selection cols for queries q against gallery g."""
    cols = np.asarray(cols, dtype=int)
    if len(cols) == 0:
        return None
    sim = jaccard(X[np.ix_(q, cols)], X[np.ix_(g, cols)])
    mask = (q[:, None] == g[None, :]) if same_set else None
    yq, yg = fam_idx[q], fam_idx[g]
    out = {}
    if not same_set:
        out["acc"] = nn_accuracy(sim, yq, yg)
    out["map"], out["p1"] = retrieval(sim, yq, yg, mask)
    out["rho"] = rank_rho(sim, yq, yg, dist[np.ix_(q, g)], mask)
    return out


def mean_dicts(ds):
    ds = [d for d in ds if d]
    return {k: float(np.mean([d[k] for d in ds])) for k in ds[0]} if ds else None


# --------------------------------------------------------------------------
#   Running selectors
# --------------------------------------------------------------------------

def evaluate(name, select, X, fam_idx, fams, dist, bits, reps, splits, ks, draws, seed, same_set):
    """{k: metrics averaged over splits (and draws)}, natural sizes, picks."""
    per_k, natural, picks, secs = {}, [], [], 0.0
    for s, (train, test) in enumerate(splits):
        rng = random.Random(seed * 1000 + s)
        ctx = Ctx(X[train], fam_idx[train], fams, dist[np.ix_(train, train)], bits, reps, rng)
        t0 = time.time()
        pk = select(ctx, min(max(k for k in ks if k <= X.shape[1]), X.shape[1]), draws=draws)
        secs += time.time() - t0
        picks.append([{"order": [int(c) for c in p.order], "natural": p.natural} for p in pk])
        q, g = (test, test) if same_set else (test, train)
        for k in ks + ["natural"]:
            ms = []
            for p in pk:
                kk = p.natural if k == "natural" else k
                if kk is None or kk > len(p.order) or (k != "natural" and (k > X.shape[1] or not p.ranked)):
                    continue
                ms.append(metrics(X, p.order[:kk], q, g, fam_idx, dist, same_set))
            if ms:
                per_k.setdefault(str(k), []).append(mean_dicts(ms))
        natural.append([p.natural for p in pk])
    out = {k: mean_dicts(v) for k, v in per_k.items() if len(v) == len(splits)}
    return {"by_k": out, "natural": natural, "picks": picks, "seconds": round(secs, 1)}


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("pool")
    ap.add_argument("--selectors", default="random,ig,mdl,all")
    ap.add_argument("--protocols", default="parts,families")
    ap.add_argument("--ks", default="1,2,5,10,20,50,100,200")
    ap.add_argument("--draws", type=int, default=5)
    ap.add_argument("--seed", type=int, default=0)
    ap.add_argument("--out", required=True)
    a = ap.parse_args()
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    X, stems, ps, bits, reps = load_pool(a.pool)
    fam, split, dist = benchmark(stems)
    fams = sorted(set(fam))
    fam_idx = np.array([fams.index(f) for f in fam])
    ks = [int(k) for k in a.ks.split(",")]
    reg = selectors()
    names = a.selectors.split(",")
    print(f"{X.shape[1]} classes over {X.shape[0]} parts; selectors {names}", flush=True)
    results = {"pool": a.pool, "classes": X.shape[1], "ks": ks, "draws": a.draws, "seed": a.seed,
               "pool_steps": [s["step"] for s in ps["steps"]], "protocols": {}}
    for prot in a.protocols.split(","):
        if prot == "parts":
            splits, same_set = folds(fam, "parts"), False
        else:
            splits, same_set = [(np.flatnonzero(split == "train"), np.flatnonzero(split == "test"))], True
        res = {}
        for name in names:
            r = evaluate(name, reg[name], X, fam_idx, fams, dist, bits, reps, splits, ks, a.draws, a.seed, same_set)
            res[name] = r
            best = r["by_k"].get("natural") or r["by_k"].get(str(ks[-1])) or {}
            print(f"{prot:<9} {name:<12} natural {r['natural']}  "
                  + "  ".join(f"{m} {v:.3f}" for m, v in best.items()) + f"  ({r['seconds']} s)", flush=True)
            if prot == "families":
                p = r["picks"][0][0]
                k = p["natural"] or min(len(p["order"]), 50)
                (out / f"selection_{name}.json").write_text(json.dumps({
                    "selector": name, "pool": a.pool, "trained_on": "families train split", "natural": p["natural"],
                    "classes": [{"index": c, "query": reps[c], "parts": ps["classes"][c]["parts"],
                                 "frequency": ps["classes"][c]["frequency"]} for c in p["order"][:max(k, 50)]]},
                    indent=1))
        results["protocols"][prot] = res
    (out / "results.json").write_text(json.dumps(results))
    report(results, reps, out)


def report(r, reps, out):
    L = ["# Pattern selection: held-out evaluation\n",
         f"Pool `{r['pool']}` ({r['classes']} classes; steps applied: {', '.join(r['pool_steps']) or 'none'}). "
         f"Similarity: Jaccard over the chosen classes. Random: mean of {r['draws']} draws.\n"]
    for prot, res in r["protocols"].items():
        mets = ["acc", "map", "rho"] if prot == "parts" else ["map", "p1", "rho"]
        L.append(f"## Protocol: {prot}\n")
        L.append("| selector | natural size | " + " | ".join(f"{m}@{k}" for m in mets for k in ["nat"] + r["ks"]) + " |")
        L.append("|---|---|" + "---|" * (len(mets) * (len(r["ks"]) + 1)))
        for name, x in res.items():
            nat = sorted({n for f in x["natural"] for n in f if n is not None})
            cells = []
            for m in mets:
                for k in ["natural"] + [str(k) for k in r["ks"]]:
                    v = (x["by_k"].get(k) or {}).get(m)
                    cells.append("" if v is None else f"{v:.3f}")
            L.append(f"| {name} | {', '.join(map(str, nat)) or '–'} | " + " | ".join(cells) + " |")
        L.append("")
        if prot == "families":
            L.append("Selections on the 14 train families (first 10, or up to the natural size):\n")
            for name, x in res.items():
                if name in ("random", "all"):
                    continue
                p = x["picks"][0][0]
                k = min(p["natural"] or 10, 20)
                L.append(f"- **{name}** ({p['natural'] or '–'} natural):")
                L += [f"  - `{reps[c]}`" for c in p["order"][:k]]
            L.append("")
    (out / "report.md").write_text("\n".join(L))


if __name__ == "__main__":
    main()
