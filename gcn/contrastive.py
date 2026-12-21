"""Self-supervised contrastive training of StepGCN as a similarity measure.

    python -m gcn.contrastive [--bank simbench/bank] [--features invariant]
                              [--drop CLASSES] [--epochs 60] [--out gcn_runs/contrastive]

No labels: the model learns that two views of the same model should embed
close together and views of different models apart (SimCLR / GraphCL,
NT-Xent loss with a projection head). A view of a model is

  1. the original or one of its bank variants that describe the same design
     (re-serialised, presentation / product / units / views removed;
     never drop-positioning, which damages the shape), then
  2. a random augmentation: drop nodes, drop edges, mask feature slots, add
     noise to feature values.

The bank's originals are split by family: --holdout of the families are
never seen in training (written to OUT/heldout.txt, for
`simbench.evaluate --subset OUT/heldout.txt`); of the rest, --val of the
families select the best epoch (top-1 retrieval of variants among the
validation originals). The checkpoint OUT/model.pt works with the
`gcn:OUT/model.pt` method of simbench.evaluate and simbench.synthetic.evaluate
(use the same --features / --drop there).
"""

import argparse
import csv
import json
import os
import random
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as F

from .model import StepGCN
from .step_dataset import TypeVocabulary, cache_suffix, convert, filter_flags, load_graph

REPO = Path(__file__).resolve().parent.parent
SAME_DESIGN = {"original", "reser", "drop-presentation", "drop-product", "drop-units", "drop-views"}


def load_bank(bank, flags, max_nodes):
    rows = [r for r in csv.DictReader(open(bank / "manifest.csv")) if r["kind"] in SAME_DESIGN]
    cache = bank / f"graphs{cache_suffix(flags)}"
    with ThreadPoolExecutor(os.cpu_count()) as pool:
        jsons = list(pool.map(lambda r: convert(bank / r["file"], cache, bank, flags), rows))
    models = {}                             # original -> {"family", "graphs": [original first, variants]}
    for r, js in zip(rows, jsons):
        if js is None:
            continue
        g = load_graph(js, bank / r["file"], 0)
        if max_nodes and len(g.types) > max_nodes:
            continue
        m = models.setdefault(r["original"], {"family": r["family"], "graphs": []})
        if r["kind"] == "original":
            m["graphs"].insert(0, g)
        else:
            m["graphs"].append(g)
    return {k: v for k, v in models.items() if v["graphs"] and v["graphs"][0].path.endswith(k)}


def split_families(models, holdout, val, rng):
    fams = sorted({m["family"] for m in models.values()})
    rng.shuffle(fams)
    n_hold, n_val = round(holdout * len(fams)), max(1, round(val * len(fams)))
    hold, valf = set(fams[:n_hold]), set(fams[n_hold:n_hold + n_val])
    part = {"train": [], "val": [], "heldout": []}
    for k, m in sorted(models.items()):
        part["heldout" if m["family"] in hold else "val" if m["family"] in valf else "train"].append(k)
    return part


class Encoded:
    """A graph as tensors: node inputs x, edges, and which columns are features."""

    def __init__(self, g, vocab):
        self.x = vocab.encode_nodes(g)
        self.edges = torch.from_numpy(g.edges)
        self.n = len(g.types)


def augment(e, vocab, rng, node_drop, edge_drop, feat_mask, feat_noise):
    x, ei, n = e.x, e.edges, e.n
    keep = torch.rand(n, generator=rng) >= node_drop
    if keep.sum() < 2:
        keep[:] = True
    new_id = torch.cumsum(keep, 0) - 1
    em = keep[ei[0]] & keep[ei[1]] & (torch.rand(ei.size(1), generator=rng) >= edge_drop)
    ei = new_id[ei[:, em]]
    x = x[keep].clone()
    t, nf, ns = len(vocab), vocab.n_features, len(vocab.slots)
    if nf:
        vals, mask = x[:, t:t + nf], x[:, t + nf:]
        vals += feat_noise * torch.randn(vals.shape, generator=rng) * (vals != 0)
        drop = torch.rand(mask.shape, generator=rng) < feat_mask
        for name, (o, d, _) in vocab.slots.items():
            j = list(vocab.slots).index(name)
            vals[drop[:, j], o:o + d] = 0
        mask[drop] = 0
    return x, ei


def batch_of(views):
    xs, eis, batch, off = [], [], [], 0
    for i, (x, ei) in enumerate(views):
        xs.append(x)
        eis.append(ei + off)
        batch.append(torch.full((x.size(0),), i))
        off += x.size(0)
    return torch.cat(xs), torch.cat(eis, 1), torch.cat(batch), len(views)


def nt_xent(z1, z2, tau):
    z = F.normalize(torch.cat([z1, z2]), dim=1)
    sim = z @ z.T / tau
    n = z1.size(0)
    sim.fill_diagonal_(float("-inf"))
    target = torch.cat([torch.arange(n, 2 * n), torch.arange(n)])
    return F.cross_entropy(sim, target)


@torch.no_grad()
def embed_all(model, encs, batch_size=16):
    model.eval()
    out = []
    for i in range(0, len(encs), batch_size):
        out.append(model.embed(*batch_of([(e.x, e.edges) for e in encs[i:i + batch_size]])))
    return F.normalize(torch.cat(out), dim=1)


def retrieval_top1(model, models, keys, enc):
    """Share of variants whose nearest original (among `keys`) is their own."""
    if not keys:
        return float("nan")
    gal = embed_all(model, [enc[k][0] for k in keys])
    hits, total = 0, 0
    for i, k in enumerate(keys):
        if len(enc[k]) < 2:
            continue
        q = embed_all(model, enc[k][1:])
        hits += int((q @ gal.T).argmax(1).eq(i).sum())
        total += q.size(0)
    return hits / max(total, 1)


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--bank", default=str(REPO / "simbench" / "bank"))
    ap.add_argument("--features", default=None, help="feature profile (feature_rules.csv)")
    ap.add_argument("--drop", default=None, help="entity classes left out of the graphs")
    ap.add_argument("--keep", default=None)
    ap.add_argument("--out", default=str(REPO / "gcn_runs" / "contrastive"))
    ap.add_argument("--epochs", type=int, default=60)
    ap.add_argument("--batch-size", type=int, default=16)
    ap.add_argument("--lr", type=float, default=1e-3)
    ap.add_argument("--tau", type=float, default=0.2)
    ap.add_argument("--node-drop", type=float, default=0.1)
    ap.add_argument("--edge-drop", type=float, default=0.1)
    ap.add_argument("--feat-mask", type=float, default=0.1)
    ap.add_argument("--feat-noise", type=float, default=0.1)
    ap.add_argument("--dropout", type=float, default=0.0)
    ap.add_argument("--holdout", type=float, default=0.5, help="share of families never trained on")
    ap.add_argument("--val", type=float, default=0.15, help="share of families for model selection")
    ap.add_argument("--max-nodes", type=int, default=20000)
    ap.add_argument("--seed", type=int, default=0)
    args = ap.parse_args()
    random.seed(args.seed)
    torch.manual_seed(args.seed)
    rng = random.Random(args.seed)
    trng = torch.Generator().manual_seed(args.seed)
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)

    flags = filter_flags(args.drop, args.keep, args.features)
    models = load_bank(Path(args.bank), flags, args.max_nodes)
    part = split_families(models, args.holdout, args.val, rng)
    (out / "heldout.txt").write_text("\n".join(part["heldout"]) + "\n")
    train_graphs = [g for k in part["train"] for g in models[k]["graphs"]]
    vocab = TypeVocabulary(train_graphs)
    enc = {k: [Encoded(g, vocab) for g in models[k]["graphs"]] for k in part["train"] + part["val"]}
    print(f"{len(models)} models: train {len(part['train'])}, val {len(part['val'])}, "
          f"held out {len(part['heldout'])}; {len(vocab) - 1} types, {len(vocab.slots)} features; "
          f"filter {' '.join(flags) or 'none'}")

    model = StepGCN(vocab.dim, 2, dropout=args.dropout)
    head = nn.Sequential(nn.Linear(32, 64), nn.ReLU(), nn.Linear(64, 32))
    opt = torch.optim.Adam(list(model.parameters()) + list(head.parameters()), lr=args.lr)
    best, log = -1.0, []
    v0 = retrieval_top1(model, models, part["val"], enc)
    print(f"epoch   0  val top1 {v0:.3f} (untrained)")
    for epoch in range(1, args.epochs + 1):
        t0 = time.time()
        model.train()
        head.train()
        keys = part["train"][:]
        rng.shuffle(keys)
        losses = []
        for i in range(0, len(keys) - 1, args.batch_size):
            ks = keys[i:i + args.batch_size]
            if len(ks) < 2:
                continue
            v1, v2 = [], []
            for k in ks:
                a, b = rng.choice(enc[k]), rng.choice(enc[k])
                aug = (vocab, trng, args.node_drop, args.edge_drop, args.feat_mask, args.feat_noise)
                v1.append(augment(a, *aug))
                v2.append(augment(b, *aug))
            z1 = head(model.embed(*batch_of(v1)))
            z2 = head(model.embed(*batch_of(v2)))
            loss = nt_xent(z1, z2, args.tau)
            opt.zero_grad()
            loss.backward()
            nn.utils.clip_grad_norm_(model.parameters(), 1.0)
            opt.step()
            losses.append(loss.item())
        val = retrieval_top1(model, models, part["val"], enc)
        log.append({"epoch": epoch, "loss": float(np.mean(losses)), "val_top1": val})
        mark = ""
        if val > best:
            best, mark = val, " *"
            torch.save({"model": model.state_dict(), "vocab": vocab.state(), "classes": ["_", "_"],
                        "flags": flags, "epoch": epoch, "val_top1": val, "args": vars(args)},
                       out / "model.pt")
        print(f"epoch {epoch:3d}  loss {np.mean(losses):.3f}  val top1 {val:.3f}  "
              f"{time.time() - t0:.0f}s{mark}", flush=True)
    (out / "log.json").write_text(json.dumps(log, indent=1))
    print(f"best val top1 {best:.3f}; checkpoint {out / 'model.pt'}; held-out originals {out / 'heldout.txt'}")


if __name__ == "__main__":
    main()
