"""Turn a directory of labelled STEP files into graph tensors.

Expected layout (as in the paper's TraceParts dataset): one sub-directory per
class,

    DATA_DIR/screw/a.step
    DATA_DIR/screw/b.stp
    DATA_DIR/nut/c.step
    ...

Each STEP file is converted once by the Prolog parser
(`swipl step2graph_cli.pl FILE OUT.json`) and the JSON graph is cached in
CACHE_DIR. Following the paper, a node is an entity instance, its feature is
the one-hot encoding of its entity type (complex instances use the joined
type name, e.g. "A+B"), and every #reference becomes an undirected edge.
"""

import json
import os
import subprocess
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
from pathlib import Path

import numpy as np
import torch

REPO = Path(__file__).resolve().parent.parent
CLI = REPO / "step2graph_cli.pl"
STEP_SUFFIXES = {".stp", ".step"}


@dataclass
class StepGraph:
    path: str
    label: int
    types: list          # entity type name per node
    edges: np.ndarray    # (2, E) int64, both directions, no self loops


def find_step_files(data_dir):
    """Return (sorted class names, [(path, class_index)])."""
    data_dir = Path(data_dir)
    classes = sorted(d.name for d in data_dir.iterdir() if d.is_dir())
    files = [(p, i) for i, c in enumerate(classes)
             for p in sorted((data_dir / c).rglob("*"))
             if p.suffix.lower() in STEP_SUFFIXES]
    return classes, files


def convert(step_file, cache_dir, data_dir):
    """Convert one STEP file to cached JSON; return the JSON path or None."""
    rel = Path(step_file).relative_to(data_dir)
    out = Path(cache_dir) / rel.with_suffix(".json")
    if out.exists() and out.stat().st_mtime >= Path(step_file).stat().st_mtime:
        return out
    out.parent.mkdir(parents=True, exist_ok=True)
    tmp = out.with_suffix(".tmp.json")
    res = subprocess.run(["swipl", str(CLI), str(step_file), str(tmp)],
                         capture_output=True, text=True)
    if res.returncode != 0 or not tmp.exists():
        print(f"  skipped {step_file}: {res.stderr.strip().splitlines()[-1:] or 'parse failed'}")
        tmp.unlink(missing_ok=True)
        return None
    tmp.rename(out)
    return out


def load_graph(json_path, step_path, label):
    with open(json_path) as f:
        g = json.load(f)
    ids = {n["data"]["id"]: i for i, n in enumerate(g["nodes"])}
    types = [n["data"]["label"] for n in g["nodes"]]
    pairs = np.array([(ids[e["data"]["source"]], ids[e["data"]["target"]])
                      for e in g["edges"]], dtype=np.int64).reshape(-1, 2)
    pairs = pairs[pairs[:, 0] != pairs[:, 1]]
    pairs = np.unique(np.sort(pairs, axis=1), axis=0)        # undirected, no duplicates
    edges = np.concatenate([pairs, pairs[:, ::-1]]).T.copy()
    return StepGraph(str(step_path), label, types, edges)


def load_dataset(data_dir, cache_dir, max_nodes=None, workers=os.cpu_count()):
    """Parse (or load from cache) every STEP file under data_dir."""
    classes, files = find_step_files(data_dir)
    print(f"{len(files)} STEP files in {len(classes)} classes: {classes}")
    with ThreadPoolExecutor(workers) as pool:
        jsons = list(pool.map(lambda f: convert(f[0], cache_dir, data_dir), files))
    graphs = []
    for (path, label), js in zip(files, jsons):
        if js is None:
            continue
        g = load_graph(js, path, label)
        if max_nodes and len(g.types) > max_nodes:
            print(f"  skipped {path}: {len(g.types)} nodes > --max-nodes {max_nodes}")
            continue
        graphs.append(g)
    return classes, graphs


class TypeVocabulary:
    """Entity type -> one-hot index; index 0 is reserved for unseen types."""

    def __init__(self, graphs):
        names = sorted({t for g in graphs for t in g.types})
        self.index = {t: i + 1 for i, t in enumerate(names)}

    def __len__(self):
        return len(self.index) + 1

    def encode(self, types):
        return torch.tensor([self.index.get(t, 0) for t in types])


def collate(graphs, vocab):
    """Stack graphs into one block-diagonal batch for StepGCN."""
    xs, edges, batch, offset = [], [], [], 0
    for i, g in enumerate(graphs):
        n = len(g.types)
        xs.append(vocab.encode(g.types))
        edges.append(torch.from_numpy(g.edges) + offset)
        batch.append(torch.full((n,), i))
        offset += n
    x = torch.nn.functional.one_hot(torch.cat(xs), len(vocab)).float()
    y = torch.tensor([g.label for g in graphs])
    return x, torch.cat(edges, 1), torch.cat(batch), len(graphs), y
