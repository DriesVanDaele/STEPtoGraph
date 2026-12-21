"""Neural-SLP similarity between parts, compiled with DeepLog (deeplog env).

    python -m relational.deeplog_sim similarity --rule match [--model M.json] --out S.npy FACTS.pl...
    python -m relational.deeplog_sim train --rule match [--steps 200] [--seed 0] --out M.json
    python -m relational.deeplog_sim show M.json

Phase 2 of the neural-SLP plan. The derivations stay symbolic
(relational/patterns.pl); one part's pattern instances are generated from the
other's through a learned predicate

    unify(i, j) = [type_i = type_j] prod_k lambda_pk + (1 - lambda_pk) exp(-(u_ik - u_jk)^2 / (2 sigma_pk^2))

(the soft kernel's readable form: lambda_pk how much numeric argument k of
pattern p may be ignored, sigma_pk its tolerance on ln(value)), and the rule
that combines the derivations is a DeepLog formula, compiled to a batched,
differentiable circuit. Two rules:

explains  every instance of A picks an instance of B uniformly and unifies
          with it, independently (non-unifying types get EPS):
              l(A|B) = 1/|A| sum_I log 1/|B| sum_J unify(I, J)
              DeepLog: sum(I): ((sum(J): unify(A,B,I,J)_probability)_logprobability)_real
          sim = (l(A|B) + l(B|A)) / 2. Counts hardly matter: one hole
          explains twenty.

match     a one-to-one alignment: per type, every instance of A is matched
          to a distinct instance of B or left unmatched, and so is every
          instance of B; a matched pair weighs unify(i, j), an unmatched
          instance eps (learned). Z_t(A, B) sums over all partial matchings
          (a permanent, #P-hard): DeepLog compiles, per group shape (n, m),
              expectation(M0..Mn-1): every Mi takes a value in b0..bm-1, ins
                                     and no two Mi take the same bj
          with p(Mi = bj) proportional to unify(i, j) / eps^2 and p(Mi = ins)
          to 1 (exact while n <= 8 and m <= 12, n the smaller side; larger
          groups drop the distinctness clause, a relaxation with the same
          weights). S(A, B) = sum_t log Z_t, and
              sim(A, B) = (S(A, B) - (S(A, A) + S(B, B)) / 2) / ((|A| + |B|) / 2),
          a log-space analogue of cosine normalisation. Counts matter.

Instances: the structural patterns (STRUCT) by default; --patterns all adds
surface and adjacency.
"""

import argparse
import json
import math
from collections import defaultdict
from pathlib import Path

import numpy as np
import torch

from relational.kernel import derive, kind_of

torch.set_default_dtype(torch.float64)

STRUCT = ["hole", "boss", "hole_end", "fillet", "bevel", "coaxial", "family",
          "circular_pattern", "linear_pattern", "plane_gap", "shells", "body"]
EPS = 1e-3                    # explains: probability that a non-unifying derivation succeeds
EXACT = (8, 12)               # match: exact while smaller group <= 8 and larger <= 12
REPO = Path(__file__).resolve().parent.parent


def numeric(a):
    k = kind_of(a)
    if k == "int":
        return math.log1p(int(a))
    if k == "real":
        return math.log(max(float(a), 1e-4))
    return None


# --------------------------------------------------------------------------
#   Instances
# --------------------------------------------------------------------------

class Parts:
    """Pattern instances of a list of parts as padded tensors.
    tok[p, r] = (type id, pattern id, number of values, values...)."""

    def __init__(self, fact_files, patterns=STRUCT, vocab=None):
        derived = derive([str(f) for f in fact_files])
        rows = []
        for f in fact_files:
            inst = []
            for d in derived[str(f)]:
                name, args = d[0], d[1:]
                if patterns is not None and name not in patterns:
                    continue
                vals = [round(v, 6) for v in (numeric(a) for a in args) if v is not None]
                sym = tuple(a for a in args if kind_of(a) == "sym")
                inst.append((name, sym, vals))
            rows.append(inst)
        self.patterns = sorted({n for r in rows for n, _, _ in r} | set(vocab or []))
        pid = {p: k for k, p in enumerate(self.patterns)}
        types = {}
        self.arity = max([len(v) for r in rows for _, _, v in r] + [1])
        self.n = len(rows)
        self.maxn = max([len(r) for r in rows] + [1])
        self.tok = torch.zeros(self.n, self.maxn, 3 + self.arity)
        self.count = torch.zeros(self.n, dtype=torch.long)
        self.groups = []                       # per part: {type id: LongTensor of rows}
        for p, r in enumerate(rows):
            g = defaultdict(list)
            for k, (name, sym, vals) in enumerate(r):
                t = types.setdefault((name, sym), len(types))
                self.tok[p, k, :3 + len(vals)] = torch.tensor([t, pid[name], len(vals)] + vals)
                g[t].append(k)
            self.count[p] = len(r)
            self.groups.append({t: torch.tensor(v) for t, v in g.items()})
        self.types = types


# --------------------------------------------------------------------------
#   The neural predicate
# --------------------------------------------------------------------------

class Unify(torch.nn.Module):
    def __init__(self, patterns, arity, lam=0.5, sig=0.3, eps=0.1):
        super().__init__()
        self.patterns = list(patterns)
        self.lam = torch.nn.Parameter(torch.full((len(patterns), arity), math.log(lam / (1 - lam))))
        self.sig = torch.nn.Parameter(torch.full((len(patterns), arity), math.log(sig)))
        self.log_eps = torch.nn.Parameter(torch.tensor(math.log(eps)))
        self.log_tau = torch.nn.Parameter(torch.tensor(math.log(0.5)))

    def forward(self, x, j):
        """unify for rows x, j (..., 3 + arity) -> (...); 0 across types."""
        same = (x[..., 0] == j[..., 0]).double()
        p = x[..., 1].long()
        a = self.lam.shape[1]
        lam, sig = torch.sigmoid(self.lam[p]), torch.exp(self.sig[p])
        f = lam + (1 - lam) * torch.exp(-(x[..., 3:3 + a] - j[..., 3:3 + a]) ** 2 / (2 * sig ** 2))
        k = torch.arange(a) < x[..., 2:3]
        return same * torch.where(k, f, torch.ones_like(f)).prod(-1)

    def describe(self):
        out = {}
        for k, p in enumerate(self.patterns):
            out[p] = {"lambda": torch.sigmoid(self.lam[k]).tolist(), "sigma": torch.exp(self.sig[k]).tolist()}
        return {"eps": math.exp(self.log_eps.item()), "tau": math.exp(self.log_tau.item()), "patterns": out}

    def save(self, path, extra=None):
        state = {k: v.detach().tolist() for k, v in self.state_dict().items()}
        Path(path).write_text(json.dumps({"patterns": self.patterns, "state": state,
                                          "readable": self.describe(), **(extra or {})}, indent=1))


def load_model(path):
    d = json.loads(Path(path).read_text())
    st = {k: torch.tensor(v) for k, v in d["state"].items()}
    m = Unify(d["patterns"], st["lam"].shape[1])
    m.load_state_dict(st)
    return m, d


def fit_model(model, parts):
    """A model over parts.patterns / parts.arity, taking known patterns' values from model."""
    m = Unify(parts.patterns, parts.arity)
    if model is not None:
        with torch.no_grad():
            for k, p in enumerate(parts.patterns):
                if p in model.patterns:
                    q = model.patterns.index(p)
                    a = min(parts.arity, model.lam.shape[1])
                    m.lam[k, :a] = model.lam[q, :a]
                    m.sig[k, :a] = model.sig[q, :a]
            m.log_eps.copy_(model.log_eps)
            m.log_tau.copy_(model.log_tau)
    return m


# --------------------------------------------------------------------------
#   DeepLog circuits
# --------------------------------------------------------------------------

_CIRCUITS = {}


def _log_to_real(input_shape):
    from functools import partial
    from deeplog.formula.circuit_node import cast_name
    from deeplog.formula.lowering.transform_cast import _StructureCast
    from deeplog.shape import map_shape
    return _StructureCast(lambda x: x, input_shape, map_shape(partial(cast_name, "real"), input_shape))


def explains_circuit(slots):
    """Module (pair weights (B, slots*slots)) -> sum_I log sum_J w[I, J]."""
    key = ("explains", slots)
    if key not in _CIRCUITS:
        from deeplog import Compiler, Domain, Predicate, SymTensor, parse_formula_to_module, reshape
        from deeplog.formula.lowering.default_builders import default_transformation_builders

        class Weight(Predicate):
            """w(R, I, J): column I*slots+J of the weight row R."""
            def __init__(self, atoms):
                s = Domain.of_tensor(torch.arange(slots))
                super().__init__(atoms, (Domain.of_values(), s, s))

            def forward_predicate(self, r, i, j):
                return _ROWS[r.long(), i.long() * slots + j.long()]

        comp = Compiler(atom_builders={("w", 3, "probability"): Weight},
                        transformation_builders={**default_transformation_builders,
                                                 ("logprobability", "real"): _log_to_real})
        _CIRCUITS[key] = reshape(parse_formula_to_module(
            "sum(I): ((sum(J): w(R,I,J)_probability)_logprobability)_real", compiler=comp),
            input=SymTensor(["R"]))
    return _CIRCUITS[key]


_ROWS = None


def run_explains(w):
    """sum_I log sum_J w[b, I, J] for a batch of padded (slots x slots) weights, via DeepLog."""
    global _ROWS
    slots = w.shape[1]
    _ROWS = w.reshape(len(w), -1)
    try:
        return explains_circuit(slots)(torch.arange(len(w), dtype=torch.float64)[:, None]).reshape(-1)
    finally:
        _ROWS = None


def match_circuit(n, m):
    """Module (B, n*(m+1)) weights -> sum over partial one-to-one matchings."""
    key = ("match", n, m)
    if key not in _CIRCUITS:
        from deeplog import Compiler, Domain, SymTensor, parse_formula_to_module, reshape
        vals = [f"b{j}" for j in range(m)] + ["ins"]
        M = [f"M{i}" for i in range(n)]
        some = " and ".join("(" + " or ".join(f"=({v},{x})_boolean" for x in vals) + ")" for v in M)
        distinct = [f"not (=({M[a]},b{j})_boolean and =({M[c]},b{j})_boolean)"
                    for a in range(n) for c in range(a + 1, n) for j in range(m)]
        body = " and ".join([some] + distinct)
        comp = Compiler(variables={(v,): Domain.of(vals) for v in M})
        _CIRCUITS[key] = reshape(parse_formula_to_module(f"expectation({', '.join(M)}): {body}", compiler=comp),
                                 input=SymTensor([f"{v.lower()}({x}) _ probability" for v in M for x in vals]))
    return _CIRCUITS[key]


# --------------------------------------------------------------------------
#   Rules
# --------------------------------------------------------------------------

def explains_loglik(model, parts, ia, ib):
    """l(A|B) for index tensors ia, ib, through the DeepLog explains circuit
    (parts are bucketed by padded size: one compiled module per bucket)."""
    na, nb = parts.count[ia].double(), parts.count[ib].double()
    need = torch.maximum(parts.count[ia], parts.count[ib])
    S = torch.zeros(len(ia))
    lo = 0
    for s in sorted({b for b in (8, 16, 32, 64, 128, 256, 512) if b < parts.maxn} | {parts.maxn}):
        sel_all = ((need <= s) & (need > lo)).nonzero().reshape(-1)
        lo = s
        chunk = max(1, 4_000_000 // (s * s))                    # bound the padded (B, s, s) tensors
        for c in range(0, len(sel_all), chunk):
            sel = sel_all[c:c + chunk]
            ta, tb = parts.tok[ia[sel], :s], parts.tok[ib[sel], :s]
            u = EPS + (1 - EPS) * model(ta[:, :, None], tb[:, None, :])       # (B, s, s)
            vi = torch.arange(s)[None, :] < parts.count[ia[sel]][:, None]
            vj = torch.arange(s)[None, :] < parts.count[ib[sel]][:, None]
            u = torch.where(vj[:, None, :], u, torch.zeros_like(u))
            u = torch.where(vi[:, :, None], u, (torch.arange(s) == 0).double()[None, None, :].expand_as(u))
            S = S.index_put((sel,), run_explains(u))
    out = (S - na * torch.log(nb.clamp(min=1))) / na.clamp(min=1)
    out = torch.where(na == 0, torch.where(nb == 0, 0.0, math.log(EPS)), out)
    return torch.where((nb == 0) & (na > 0), torch.full_like(out, math.log(EPS)), out)


def explains_sim(model, parts, idx):
    idx = torch.as_tensor(idx)
    n = len(idx)
    ia, ib = idx.repeat_interleave(n), idx.repeat(n)
    L = explains_loglik(model, parts, ia, ib).reshape(n, n)
    return (L + L.T) / 2


def match_logz(model, parts, pairs):
    """S(A, B) = sum_t log Z_t(A, B) for a list of (a, b) part indices."""
    log_eps = model.log_eps
    out = [torch.zeros(()) for _ in pairs]
    jobs = defaultdict(list)                    # (n, m) -> [(pair k, rows of small side, part, rows, part)]
    for k, (a, b) in enumerate(pairs):
        ga, gb = parts.groups[a], parts.groups[b]
        lone = 0
        for t in set(ga) | set(gb):
            if t not in ga or t not in gb:
                lone += len(ga.get(t, [])) + len(gb.get(t, []))
                continue
            ra, rb, pa, pb = ga[t], gb[t], a, b
            if len(ra) > len(rb):
                ra, rb, pa, pb = rb, ra, b, a
            jobs[(len(ra), len(rb))].append((k, pa, ra, pb, rb))
        out[k] = out[k] + lone * log_eps
    for (n, m), js in jobs.items():
        ks = torch.tensor([j[0] for j in js])
        xa = torch.stack([parts.tok[j[1], j[2]] for j in js])               # (B, n, F)
        xb = torch.stack([parts.tok[j[3], j[4]] for j in js])               # (B, m, F)
        v = model(xa[:, :, None], xb[:, None, :]) * torch.exp(-2 * log_eps)  # (B, n, m) = u / eps^2
        const = (n + m) * log_eps
        if n <= EXACT[0] and m <= EXACT[1]:
            denom = 1 + v.sum(2, keepdim=True)                              # per-row normaliser
            w = torch.cat([v, torch.ones(len(js), n, 1)], 2) / denom
            e = match_circuit(n, m)(w.reshape(len(js), -1)).reshape(-1)
            lz = const + torch.log(denom).sum((1, 2)) + torch.log(e)
        else:
            lz = const + torch.log1p(v.sum(2)).sum(1)                       # distinctness dropped
        for i, k in enumerate(ks.tolist()):
            out[k] = out[k] + lz[i]
    return torch.stack(out)


def match_sim(model, parts, idx):
    idx = [int(i) for i in idx]
    n = len(idx)
    pairs = [(idx[a], idx[b]) for a in range(n) for b in range(a, n)]
    s = match_logz(model, parts, pairs)
    S = torch.zeros(n, n)
    iu = torch.triu_indices(n, n)
    S = S.index_put((iu[0], iu[1]), s).index_put((iu[1], iu[0]), s)
    d = torch.diagonal(S)
    size = parts.count[torch.tensor(idx)].double()
    mean = ((size[:, None] + size[None, :]) / 2).clamp(min=1)
    return (S - (d[:, None] + d[None, :]) / 2) / mean


RULES = {"explains": explains_sim, "match": match_sim}


class Similarity:
    """Duck-types relational.soft_kernel models for its batch_loss: .sim(parts, idx), .log_tau."""

    def __init__(self, model, rule):
        self.model, self.rule = model, rule
        self.log_tau = model.log_tau

    def sim(self, parts, idx):
        return RULES[self.rule](self.model, parts, idx)


# --------------------------------------------------------------------------
#   Commands
# --------------------------------------------------------------------------

def similarity(args):
    model, meta = load_model(args.model) if args.model else (None, {})
    pats = None if (args.patterns or meta.get("patterns_set", "struct")) == "all" else STRUCT
    parts = Parts(args.facts, pats, vocab=model.patterns if model else None)
    m = fit_model(model, parts)
    with torch.no_grad():
        S = RULES[args.rule](m, parts, range(parts.n)).numpy()
    np.save(args.out, S)


def train(args):
    from relational.soft_kernel import batch_loss, family_data
    parts_meta, files, fam, dist = family_data("train")
    parts = Parts(files, None if args.patterns == "all" else STRUCT)
    model = fit_model(None, parts)
    sim = Similarity(model, args.rule)
    init = {k: v.detach().clone() for k, v in model.named_parameters()}
    opt = torch.optim.Adam(model.parameters(), lr=args.lr)
    rng = np.random.default_rng(args.seed)
    fams = sorted(set(fam))
    for step in range(1, args.steps + 1):
        chosen = rng.choice(fams, min(8, len(fams)), replace=False)
        batch = np.concatenate([rng.choice(np.where(fam == f)[0], 6, replace=False) for f in chosen])
        loss, fl, rl = batch_loss(sim, parts, fam, dist, batch, args.rank_weight)
        reg = sum(((p - init[k]) ** 2).sum() for k, p in model.named_parameters() if k != "log_tau")
        opt.zero_grad()
        (loss + args.l2 * reg).backward()
        opt.step()
        if step % 50 == 0 or step == 1:
            print(f"step {step:>4}: family {fl:.3f}  rank {rl:.3f}  eps {math.exp(model.log_eps.item()):.3g}",
                  flush=True)
    model.save(args.out, {"rule": args.rule, "patterns_set": args.patterns, "trained": args.steps > 0,
                          "setting": {"steps": args.steps, "rank_weight": args.rank_weight, "l2": args.l2,
                                      "lr": args.lr, "seed": args.seed}})
    print(f"model: {args.out}")


def show(args):
    d = json.loads(Path(args.model).read_text())
    r = d["readable"]
    print(f"rule {d.get('rule')}  eps {r['eps']:.3g}  tau {r['tau']:.3g}")
    for p, v in r["patterns"].items():
        print(f"  {p:<18} lambda " + " ".join(f"{x:.2f}" for x in v["lambda"])
              + "   sigma " + " ".join(f"{x:.2f}" for x in v["sigma"]))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("similarity")
    s.add_argument("--rule", default="match", choices=sorted(RULES))
    s.add_argument("--model", default=None)
    s.add_argument("--patterns", default=None, choices=["struct", "all"],
                   help="default: the model's, else struct")
    s.add_argument("--out", required=True)
    s.add_argument("facts", nargs="+")
    s.set_defaults(func=similarity)
    t = sub.add_parser("train")
    t.add_argument("--rule", default="match", choices=sorted(RULES))
    t.add_argument("--patterns", default="struct", choices=["struct", "all"])
    t.add_argument("--steps", type=int, default=200)
    t.add_argument("--rank-weight", type=float, default=4.0)
    t.add_argument("--l2", type=float, default=1e-3)
    t.add_argument("--lr", type=float, default=0.03)
    t.add_argument("--seed", type=int, default=0)
    t.add_argument("--out", required=True)
    t.set_defaults(func=train)
    w = sub.add_parser("show")
    w.add_argument("model")
    w.set_defaults(func=show)
    args = ap.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
