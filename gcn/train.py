"""Train and evaluate the STEP-graph GCN classifier.

    python -m gcn.train DATA_DIR [--epochs 50] [--max-nodes 50000] ...

DATA_DIR holds one sub-directory of STEP files per class (see
step_dataset.py). Defaults follow arXiv:2210.16815: Adam, lr 5e-4, 90/10
train/test split with 10% of train held out for validation, lr x0.1 when the
training loss exceeds the mean of the previous 5 epochs. Label smoothing
(0.1), dropout (0.5) and gradient clipping (0.5) are taken from the authors'
code. The model with the best validation accuracy is evaluated on the test
set and saved, with its vocabulary and class names, to OUT_DIR/model.pt.
"""

import argparse
import random
import time
from pathlib import Path

import numpy as np
import torch
import torch.nn.functional as F

from .model import StepGCN
from .step_dataset import TypeVocabulary, cache_suffix, collate, filter_flags, load_dataset


def stratified_split(graphs, test_frac, val_frac, seed):
    rng = random.Random(seed)
    train, val, test = [], [], []
    for label in sorted({g.label for g in graphs}):
        group = [g for g in graphs if g.label == label]
        rng.shuffle(group)
        n_test = max(1, round(len(group) * test_frac))
        rest = group[n_test:]
        n_val = max(1, round(len(rest) * val_frac))
        test += group[:n_test]
        val += rest[:n_val]
        train += rest[n_val:]
    return train, val, test


def run_epoch(model, graphs, vocab, batch_size, smoothing, optimizer=None):
    """One pass over graphs; trains if an optimizer is given. Returns (loss, acc, preds)."""
    model.train(optimizer is not None)
    order = list(range(len(graphs)))
    if optimizer:
        random.shuffle(order)
    total_loss, preds = 0.0, torch.empty(len(graphs), dtype=torch.long)
    for start in range(0, len(order), batch_size):
        idx = order[start:start + batch_size]
        x, edge_index, batch, n, y = collate([graphs[i] for i in idx], vocab)
        with torch.set_grad_enabled(optimizer is not None):
            logits = model(x, edge_index, batch, n)
            loss = F.cross_entropy(logits, y, label_smoothing=smoothing)
        if optimizer:
            optimizer.zero_grad()
            loss.backward()
            torch.nn.utils.clip_grad_norm_(model.parameters(), 0.5)
            optimizer.step()
        total_loss += loss.item() * len(idx)
        preds[idx] = logits.argmax(1)
    labels = torch.tensor([g.label for g in graphs])
    return total_loss / len(graphs), (preds == labels).float().mean().item(), preds


def report(graphs, preds, classes):
    labels = torch.tensor([g.label for g in graphs])
    k = len(classes)
    cm = torch.zeros(k, k, dtype=torch.long)
    for t, p in zip(labels, preds):
        cm[t, p] += 1
    print("\nConfusion matrix (rows = true, cols = predicted):")
    width = max(len(c) for c in classes)
    print(" " * width, *[f"{i:>5}" for i in range(k)])
    for i, c in enumerate(classes):
        acc = cm[i, i].item() / max(1, cm[i].sum().item())
        print(f"{c:>{width}}", *[f"{v:>5}" for v in cm[i].tolist()], f"  acc {acc:.1%}")


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("data_dir")
    ap.add_argument("--cache-dir", default=None,
                    help="default: DATA_DIR/../<name>_graphs[_<filter>]")
    ap.add_argument("--drop", default=None,
                    help="entity classes to leave out, e.g. presentation,views (see entity_classes.csv)")
    ap.add_argument("--keep", default=None, help="keep only these entity classes")
    ap.add_argument("--features", default=None,
                    help="node feature profile of feature_rules.csv (fold, raw, invariant, scale_invariant)")
    ap.add_argument("--out-dir", default="gcn_runs")
    ap.add_argument("--epochs", type=int, default=50)
    ap.add_argument("--lr", type=float, default=5e-4)
    ap.add_argument("--batch-size", type=int, default=1)
    ap.add_argument("--dropout", type=float, default=0.5)
    ap.add_argument("--label-smoothing", type=float, default=0.1)
    ap.add_argument("--max-nodes", type=int, default=None,
                    help="skip graphs larger than this (memory/time)")
    ap.add_argument("--seed", type=int, default=0)
    args = ap.parse_args()

    random.seed(args.seed)
    np.random.seed(args.seed)
    torch.manual_seed(args.seed)

    data_dir = Path(args.data_dir).resolve()
    flags = filter_flags(args.drop, args.keep, args.features)
    cache_dir = args.cache_dir or data_dir.parent / f"{data_dir.name}_graphs{cache_suffix(flags)}"
    classes, graphs = load_dataset(data_dir, cache_dir, args.max_nodes, flags=flags)
    train, val, test = stratified_split(graphs, 0.1, 0.1, args.seed)
    vocab = TypeVocabulary(train)
    sizes = [len(g.types) for g in graphs]
    print(f"{len(graphs)} graphs (nodes: median {int(np.median(sizes))}, max {max(sizes)}); "
          f"split {len(train)}/{len(val)}/{len(test)}; {len(vocab) - 1} entity types")

    model = StepGCN(vocab.dim, len(classes), dropout=args.dropout)
    optimizer = torch.optim.Adam(model.parameters(), lr=args.lr)
    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    best, train_losses = (-1.0, float("inf")), []

    for epoch in range(1, args.epochs + 1):
        t0 = time.time()
        loss, acc, _ = run_epoch(model, train, vocab, args.batch_size,
                                 args.label_smoothing, optimizer)
        vloss, vacc, _ = run_epoch(model, val, vocab, args.batch_size, args.label_smoothing)
        train_losses.append(loss)
        note = ""
        if len(train_losses) > 5 and loss > np.mean(train_losses[-6:-1]):
            for group in optimizer.param_groups:
                group["lr"] *= 0.1
            note += f" lr->{optimizer.param_groups[0]['lr']:.1e}"
        if (vacc, -vloss) > (best[0], -best[1]):
            best = (vacc, vloss)
            torch.save({"model": model.state_dict(), "vocab": vocab.state(),
                        "classes": classes, "args": vars(args)}, out_dir / "model.pt")
            note += " saved"
        print(f"epoch {epoch:3d} {time.time() - t0:5.1f}s  train loss {loss:.3f} acc {acc:.1%}"
              f"  val loss {vloss:.3f} acc {vacc:.1%}{note}")

    model.load_state_dict(torch.load(out_dir / "model.pt")["model"])
    tloss, tacc, preds = run_epoch(model, test, vocab, args.batch_size, args.label_smoothing)
    print(f"\nTest: loss {tloss:.3f}, accuracy {tacc:.1%} ({len(test)} graphs)")
    report(test, preds, classes)


if __name__ == "__main__":
    main()
