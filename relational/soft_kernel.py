"""Soft pattern kernel: the pattern kernel with learned predicates (smartem env).

    python -m relational.soft_kernel final [--folds 3] [--seeds 5]   choose the setting by
            cross-validation over the train families, train it on all of them
            (several seeds), score once on the test families, save seed 0
    python -m relational.soft_kernel cv                  the cross-validation only
    python -m relational.soft_kernel train [--steps 400] [--rank-weight 1] [--l2 0.001]
    python -m relational.soft_kernel show relational/soft_kernel.json

Phase 1 of the neural-SLP plan: the derivations stay symbolic
(relational/vocabulary.pl), the predicates that compare them are learned.
Two parts are similar when their pattern instances unify; the hand-written
kernel (relational/kernel.py) unifies numeric arguments through fixed log
bins at three widths, or ignores them. Here every numeric argument k of
every pattern p gets two learned parameters,

    lambda_pk   how much the argument may be ignored (0: must match, 1: ignored)
    sigma_pk    tolerance on ln(value): values within about sigma count as equal

so two instances i, j of the same type (pattern and symbolic arguments) match
with probability

    k(i, j) = prod_k  lambda_pk + (1 - lambda_pk) exp(-(u_ik - u_jk)^2 / (2 sigma_pk^2))

(u = ln value; integer counts as ln(1 + n)). Parts are compared by

    K(A, B) = sum_p w_p sum_{i in A_p, j in B_p} c_i c_j k(i, j),
    sim(A, B) = K(A, B) / sqrt(K(A, A) K(B, B)),

where c_i = n^(gamma_p - 1) for an instance whose type occurs n times in its
part: a learned repetition exponent (gamma 1: count every instance, 0: a type
counts once however often it repeats; the hand kernel's log damping lies in
between). K is a sum of products of positive definite kernels, so it is a
kernel; all parameters are readable (see `show`).

Training (simbench/families train split): batches of a few families with a
few parts each; loss = family retrieval (softmax mass on same-family parts)
+ within-family ranking (KL from a target that prefers parts with closer
design parameters, see simbench.families.evaluate). Test with
    python -m simbench.families.evaluate --methods soft:relational/soft_kernel.json,rel-log
"""

import argparse
import json
import math
from collections import Counter, defaultdict
from pathlib import Path

import numpy as np
import torch

from relational.kernel import derive, kind_of, without_context

REPO = Path(__file__).resolve().parent.parent
FAMILIES = REPO / "simbench" / "families"


# --------------------------------------------------------------------------
#   Instances grouped by type
# --------------------------------------------------------------------------

def numeric(a):
    k = kind_of(a)
    if k == "int":
        return math.log1p(int(a))
    if k == "real":
        return math.log(max(float(a), 1e-4))
    return None


class Instances:
    """Pattern instances of a list of parts, grouped by type (pattern name and
    symbolic arguments). Per type: part index, numeric values (ln) and
    multiplicity of each distinct (part, values) row, and the number of
    instances of the type in that part."""

    def __init__(self, fact_files):
        derived = derive(fact_files)
        rows = defaultdict(Counter)                   # type key -> Counter((part, values))
        self.pattern_of = {}
        for part, f in enumerate(fact_files):
            for inst in map(without_context, derived[str(f)]):
                name, args = inst[0], inst[1:]
                vals = tuple(round(v, 6) for v in (numeric(a) for a in args) if v is not None)
                sym = tuple(a for a in args if kind_of(a) == "sym")
                key = (name, sym)
                self.pattern_of[key] = name
                rows[key][(part, vals)] += 1
        self.n = len(fact_files)
        self.types = []
        for key, cnt in sorted(rows.items()):
            items = sorted(cnt.items())
            part = np.array([p for (p, _), _ in items])
            vals = np.array([v for (_, v), _ in items], np.float64).reshape(len(items), -1)
            mult = np.array([m for _, m in items], np.float64)
            total = np.bincount(part, weights=mult, minlength=self.n)
            self.types.append({"key": key, "pattern": key[0], "part": part, "vals": vals,
                               "mult": mult, "total": total[part]})


# --------------------------------------------------------------------------
#   Model
# --------------------------------------------------------------------------

class SoftPatternKernel(torch.nn.Module):
    def __init__(self, arity, init_lambda=0.5, init_sigma=0.3, init_gamma=0.5):
        """arity: {pattern: number of numeric arguments}."""
        super().__init__()
        self.arity = dict(sorted(arity.items()))
        P = list(self.arity)
        logit = lambda x: math.log(x / (1 - x))
        self.idx = {p: i for i, p in enumerate(P)}
        self.w_raw = torch.nn.Parameter(torch.zeros(len(P), dtype=torch.float64))
        self.g_raw = torch.nn.Parameter(torch.full((len(P),), logit(init_gamma), dtype=torch.float64))
        self.lam_raw = torch.nn.ParameterDict({p: torch.nn.Parameter(torch.full((a,), logit(init_lambda),
                                                                     dtype=torch.float64))
                                               for p, a in self.arity.items() if a})
        self.sig_raw = torch.nn.ParameterDict({p: torch.nn.Parameter(torch.full((a,), math.log(init_sigma),
                                                                     dtype=torch.float64))
                                               for p, a in self.arity.items() if a})
        self.log_tau = torch.nn.Parameter(torch.tensor(math.log(0.05), dtype=torch.float64))

    def weight(self, p):
        return torch.nn.functional.softplus(self.w_raw[self.idx[p]]) / math.log(2)   # 1 at init

    def gamma(self, p):
        return torch.sigmoid(self.g_raw[self.idx[p]])

    def gram(self, inst, parts=None):
        """K over the given parts (indices into inst; all if None): (B, B)."""
        parts = np.arange(inst.n) if parts is None else np.asarray(parts)
        pos = {p: k for k, p in enumerate(parts)}
        B = len(parts)
        K = torch.zeros(B, B, dtype=torch.float64)
        for t in inst.types:
            p = t["pattern"]
            if p not in self.idx:
                continue
            sel = np.isin(t["part"], parts)
            if not sel.any():
                continue
            col = torch.tensor([pos[q] for q in t["part"][sel]])
            c = torch.tensor(t["mult"][sel]) * torch.tensor(t["total"][sel]) ** (self.gamma(p) - 1)
            A = torch.zeros(len(col), B, dtype=torch.float64)
            A[torch.arange(len(col)), col] = 1.0
            A = A * c[:, None]
            u = torch.tensor(t["vals"][sel])
            if u.shape[1]:
                lam = torch.sigmoid(self.lam_raw[p])[: u.shape[1]]
                sig = torch.exp(self.sig_raw[p])[: u.shape[1]]
                d2 = (u[:, None, :] - u[None, :, :]) ** 2
                k = (lam + (1 - lam) * torch.exp(-d2 / (2 * sig ** 2))).prod(2)
                S = A.T @ (k @ A)
            else:
                s = A.sum(0)
                S = s[:, None] * s[None, :]
            K = K + self.weight(p) * S
        return K

    def sim(self, inst, parts=None):
        K = self.gram(inst, parts)
        d = torch.sqrt(torch.clamp(torch.diagonal(K), min=1e-12))
        return K / (d[:, None] * d[None, :])

    def similarity(self, fact_files):
        """numpy similarity matrix of the given fact files."""
        with torch.no_grad():
            return self.sim(Instances(fact_files)).numpy()

    # ---------------------------------------------------------------- io
    def describe(self):
        out = {}
        for p in self.arity:
            row = {"weight": self.weight(p).item(), "gamma": self.gamma(p).item()}
            if self.arity[p]:
                row["lambda"] = torch.sigmoid(self.lam_raw[p]).detach().tolist()
                row["sigma"] = torch.exp(self.sig_raw[p]).detach().tolist()
            out[p] = row
        return out

    def save(self, path, extra=None):
        state = {k: v.tolist() for k, v in self.state_dict().items()}
        Path(path).write_text(json.dumps({"arity": self.arity, "state": state,
                                          "readable": self.describe(), **(extra or {})}, indent=1))


def load_model(path):
    d = json.loads(Path(path).read_text())
    m = SoftPatternKernel(d["arity"])
    m.load_state_dict({k: torch.tensor(v, dtype=torch.float64) for k, v in d["state"].items()})
    return m


# --------------------------------------------------------------------------
#   Training
# --------------------------------------------------------------------------

def family_data(split):
    """(parts, fact files, family per part, design distance within families)."""
    from simbench.families.data import design_vectors, load_parts
    root = FAMILIES / "models"
    parts = load_parts(root, split)
    fam = np.array([p["family"] for p in parts])
    files = [FAMILIES / "canon" / Path(p["file"]).with_suffix(".pl") for p in parts]
    dist = np.full((len(parts), len(parts)), np.nan)
    for f in set(fam):
        idx = np.where(fam == f)[0]
        z = design_vectors([parts[i] for i in idx])
        dist[np.ix_(idx, idx)] = np.linalg.norm(z[:, None] - z[None], axis=2)
    return parts, files, fam, dist


def arity_of(inst):
    ar = {}
    for t in inst.types:
        ar[t["pattern"]] = max(ar.get(t["pattern"], 0), t["vals"].shape[1])
    return ar


def batch_loss(model, inst, fam, dist, batch, rank_weight=1.0, rank_tau=1.0):
    S = model.sim(inst, batch) / torch.exp(model.log_tau)
    fb = fam[batch]
    same = torch.tensor(fb[:, None] == fb[None, :])
    eye = torch.eye(len(batch), dtype=torch.bool)
    S = S.masked_fill(eye, -1e9)
    logp = torch.log_softmax(S, 1)
    fam_loss = -torch.logsumexp(logp.masked_fill(~same | eye, -1e9), 1).mean()
    # within-family ranking: target prefers closer designs
    D = torch.tensor(dist[np.ix_(batch, batch)])
    inside = same & ~eye
    logp_in = torch.log_softmax(S.masked_fill(~inside, -1e9), 1)
    tgt = torch.softmax((-D / rank_tau).masked_fill(~inside, -1e9), 1)
    rank_loss = -(tgt * logp_in).masked_fill(~inside, 0).sum(1).mean()
    return fam_loss + rank_weight * rank_loss, fam_loss.item(), rank_loss.item()


def fit(inst, fam, dist, subset, cfg, seed=0, log=False):
    """Train on the parts in `subset` (indices into inst); returns the model."""
    model = SoftPatternKernel(arity_of(inst))
    if cfg["steps"] == 0:
        return model
    init = {k: v.detach().clone() for k, v in model.named_parameters()}
    opt = torch.optim.Adam(model.parameters(), lr=cfg.get("lr", 0.03))
    rng = np.random.default_rng(seed)
    subset = np.asarray(subset)
    fams = sorted(set(fam[subset]))
    for step in range(1, cfg["steps"] + 1):
        chosen = rng.choice(fams, min(cfg.get("families", 8), len(fams)), replace=False)
        batch = np.concatenate([rng.choice(subset[fam[subset] == f], cfg.get("per_family", 6), replace=False)
                                for f in chosen])
        loss, fl, rl = batch_loss(model, inst, fam, dist, batch, cfg["rank_weight"])
        reg = sum(((p - init[k]) ** 2).sum() for k, p in model.named_parameters() if k != "log_tau")
        opt.zero_grad()
        (loss + cfg["l2"] * reg).backward()
        opt.step()
        if log and (step % 100 == 0 or step == 1):
            print(f"step {step:>4}: family {fl:.3f}  rank {rl:.3f}", flush=True)
    return model


def assess(model, inst, parts, fam, idx):
    """(family mAP, rank rho) on the parts idx, as simbench.families.evaluate."""
    from simbench.families.evaluate import rank_scores, scores
    with torch.no_grad():
        sim = model.sim(inst, idx).numpy()
    return scores(sim, fam[idx])[0], rank_scores(sim, [parts[i] for i in idx], fam[idx])[0]


GRID = [{"steps": 0, "rank_weight": 0, "l2": 0}] + [
    {"steps": 400, "rank_weight": rw, "l2": l2} for rw in (0.0, 1.0, 4.0) for l2 in (1e-3, 1e-1)]


def cross_validate(args):
    """Choose the training setting by cross-validation over the train families only."""
    parts, files, fam, dist = family_data("train")
    inst = Instances(files)
    fams = sorted(set(fam))
    rng = np.random.default_rng(args.seed)
    order = list(rng.permutation(fams))
    folds = [order[k::args.folds] for k in range(args.folds)]
    print(f"{len(fams)} train families in {args.folds} folds: " + " | ".join(", ".join(f) for f in folds))
    print(f"\n{'setting':<40}{'family mAP':>11}{'rank rho':>10}{'sum':>8}")
    best = None
    for cfg in GRID:
        res = []
        for held in folds:
            test = np.where(np.isin(fam, held))[0]
            train_idx = np.where(~np.isin(fam, held))[0]
            res.append(assess(fit(inst, fam, dist, train_idx, cfg, args.seed), inst, parts, fam, test))
        m, r = np.mean(res, 0)
        label = "untrained" if cfg["steps"] == 0 else f"rank_weight {cfg['rank_weight']}, l2 {cfg['l2']}"
        print(f"{label:<40}{m:>11.3f}{r:>10.3f}{m + r:>8.3f}", flush=True)
        if best is None or m + r > best[0]:
            best = (m + r, cfg)
    print(f"\nchosen: {best[1]}")
    return best[1]


def final(args):
    """Cross-validate on the train families, then train the chosen setting on all
    of them with several seeds and score each once on the test families."""
    cfg = cross_validate(args)
    parts, files, fam, dist = family_data("all")
    inst = Instances(files)
    split = {f["name"]: f["split"] for f in json.loads((FAMILIES / "models" / "manifest.json").read_text())["families"]}
    train_idx = np.array([i for i, p in enumerate(parts) if split[p["family"]] == "train"])
    test_idx = np.array([i for i, p in enumerate(parts) if split[p["family"]] == "test"])
    base = assess(fit(inst, fam, dist, train_idx, GRID[0]), inst, parts, fam, test_idx)
    res = []
    for seed in range(args.seeds):
        model = fit(inst, fam, dist, train_idx, cfg, seed)
        res.append(assess(model, inst, parts, fam, test_idx))
        if seed == 0:
            model.save(args.out, {"trained": True, "setting": cfg, "seed": 0})
    res = np.array(res)
    print(f"\ntest families: untrained family mAP {base[0]:.3f}, rank rho {base[1]:.3f}")
    print(f"trained ({args.seeds} seeds): family mAP {res[:, 0].mean():.3f} +- {res[:, 0].std():.3f}, "
          f"rank rho {res[:, 1].mean():.3f} +- {res[:, 1].std():.3f}")
    print(f"model (seed 0): {args.out}")
    show(args.out)


def train(args):
    parts, files, fam, dist = family_data("train")
    inst = Instances(files)
    cfg = {"steps": args.steps, "rank_weight": args.rank_weight, "l2": args.l2, "lr": args.lr,
           "families": args.families, "per_family": args.per_family}
    model = fit(inst, fam, dist, np.arange(len(parts)), cfg, args.seed, log=True)
    model.save(args.out, {"trained": args.steps > 0, "setting": cfg, "seed": args.seed})
    print(f"model: {args.out}")
    show(args.out)


def show(path):
    d = json.loads(Path(path).read_text())["readable"]
    print(f"\n{'pattern':<18}{'weight':>7}{'gamma':>7}   arguments: ignore (lambda), tolerance (sigma on ln, ~ +-%)")
    for p, r in sorted(d.items(), key=lambda kv: -kv[1]["weight"]):
        args = "  ".join(f"[{l:.2f}, {s:.2f} ~{100 * (math.exp(s) - 1):.0f}%]"
                         for l, s in zip(r.get("lambda", []), r.get("sigma", [])))
        print(f"{p:<18}{r['weight']:>7.2f}{r['gamma']:>7.2f}   {args}")


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    t = sub.add_parser("train")
    t.add_argument("--steps", type=int, default=400)
    t.add_argument("--families", type=int, default=8)
    t.add_argument("--per-family", type=int, default=6)
    t.add_argument("--lr", type=float, default=0.03)
    t.add_argument("--l2", type=float, default=0.001)
    t.add_argument("--rank-weight", type=float, default=1.0)
    t.add_argument("--seed", type=int, default=0)
    t.add_argument("--out", default=str(REPO / "relational" / "soft_kernel.json"))
    s = sub.add_parser("show")
    s.add_argument("model")
    for name in ("cv", "final"):
        c = sub.add_parser(name)
        c.add_argument("--folds", type=int, default=3)
        c.add_argument("--seed", type=int, default=0)
        c.add_argument("--seeds", type=int, default=5)
        c.add_argument("--out", default=str(REPO / "relational" / "soft_kernel.json"))
    args = ap.parse_args()
    {"train": train, "show": lambda a: show(a.model), "cv": cross_validate, "final": final}[args.cmd](args)


if __name__ == "__main__":
    main()
