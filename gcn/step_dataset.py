"""Turn a directory of labelled STEP files into graph tensors.

Expected layout (as in the paper's TraceParts dataset): one sub-directory per
class,

    DATA_DIR/screw/a.step
    DATA_DIR/screw/b.stp
    DATA_DIR/nut/c.step
    ...

Each STEP file is converted once by the Prolog parser
(`swipl step2graph_cli.pl [--drop=..] [--keep=..] FILE OUT.json`) and the JSON
graph is cached in CACHE_DIR. With drop/keep, instances of those entity
classes are left out (see step_classes.pl / entity_classes.csv); use a
separate cache directory per filter setting (cache_suffix()). Following the paper, a node is an entity instance, its feature is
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
CLASS_TABLE = REPO / "entity_classes.csv"
FEATURE_RULES = REPO / "feature_rules.csv"
SCHEMA = REPO / "step_schema.csv"
STEP_SUFFIXES = {".stp", ".step"}


@dataclass
class StepGraph:
    path: str
    label: int
    types: list          # entity type name per node
    edges: np.ndarray    # (2, E) int64, both directions, no self loops
    features: list = None   # per node: {name: [values]} or None (parser --features)
    spec: dict = None       # name -> {"dim": k, "bin": "abs:W" | "log:W" | ""}


def filter_flags(drop=None, keep=None, features=None):
    """Command line flags for the parser's class filter and feature profile.

    drop/keep: comma separated class names or lists of them; features: a
    profile of feature_rules.csv (fold, raw, invariant, scale_invariant)."""
    def join(c):
        return c if isinstance(c, str) else ",".join(c)
    return ([f"--drop={join(drop)}"] if drop else []) + ([f"--keep={join(keep)}"] if keep else []) \
        + ([f"--features={features}"] if features and features != "none" else [])


def cache_suffix(flags):
    """Directory name suffix identifying a filter setting, e.g. '_drop-presentation'."""
    return "".join("_" + f.lstrip("-").replace("=", "-").replace(",", "+") for f in flags)


def find_step_files(data_dir):
    """Return (sorted class names, [(path, class_index)])."""
    data_dir = Path(data_dir)
    classes = sorted(d.name for d in data_dir.iterdir() if d.is_dir())
    files = [(p, i) for i, c in enumerate(classes)
             for p in sorted((data_dir / c).rglob("*"))
             if p.suffix.lower() in STEP_SUFFIXES]
    return classes, files


def convert(step_file, cache_dir, data_dir, flags=()):
    """Convert one STEP file to cached JSON; return the JSON path or None.

    A cached graph is reused unless the STEP file (or, when filtering, the
    class table) is newer."""
    rel = Path(step_file).relative_to(data_dir)
    out = Path(cache_dir) / rel.with_suffix(".json")
    newest = Path(step_file).stat().st_mtime
    if flags:
        newest = max(newest, CLASS_TABLE.stat().st_mtime,
                     FEATURE_RULES.stat().st_mtime, SCHEMA.stat().st_mtime)
    if out.exists() and out.stat().st_mtime >= newest:
        return out
    out.parent.mkdir(parents=True, exist_ok=True)
    tmp = out.with_suffix(".tmp.json")
    res = subprocess.run(["swipl", str(CLI), *flags, str(step_file), str(tmp)],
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
    spec = g.get("feature_spec")
    feats = [n["data"].get("features") or None for n in g["nodes"]] if spec is not None else None
    return StepGraph(str(step_path), label, types, edges, feats, spec)


def load_dataset(data_dir, cache_dir, max_nodes=None, workers=os.cpu_count(), flags=()):
    """Parse (or load from cache) every STEP file under data_dir.

    flags: parser filter flags from filter_flags()."""
    classes, files = find_step_files(data_dir)
    print(f"{len(files)} STEP files in {len(classes)} classes: {classes}")
    with ThreadPoolExecutor(workers) as pool:
        jsons = list(pool.map(lambda f: convert(f[0], cache_dir, data_dir, flags), files))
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
    """Node encoder: one-hot entity type (index 0 = unseen type), followed,
    when the graphs carry features (parser --features), by one slot per
    feature (values log-transformed if their bin is log:..., then
    standardised over the graphs the vocabulary was built from) and one
    presence bit per feature."""

    def __init__(self, graphs):
        names = sorted({t for g in graphs for t in g.types})
        self.index = {t: i + 1 for i, t in enumerate(names)}
        spec = {}
        for g in graphs:
            spec.update(g.spec or {})
        self.slots = {}                 # name -> [offset, dim, log]
        off = 0
        for name in sorted(spec):
            self.slots[name] = [off, spec[name]["dim"], spec[name]["bin"].startswith("log:")]
            off += spec[name]["dim"]
        self.mean, self.std = np.zeros(off), np.ones(off)
        if off:
            cols = [[] for _ in range(off)]
            for g in graphs:
                for f in g.features or ():
                    for name, vals in (f or {}).items():
                        o, d, lg = self.slots[name]
                        for k, v in enumerate(self._values(vals, lg)[:d]):
                            cols[o + k].append(v)
            for c, vs in enumerate(cols):
                if vs:
                    self.mean[c], self.std[c] = np.mean(vs), max(np.std(vs), 1e-6)

    @staticmethod
    def _values(vals, log):
        return [np.log(max(abs(v), 1e-12)) for v in vals] if log else list(vals)

    def __len__(self):
        return len(self.index) + 1

    @property
    def n_features(self):
        return len(self.mean)

    @property
    def dim(self):
        """Input dimension of a node: types + feature values + presence bits."""
        return len(self) + self.n_features + len(self.slots)

    def encode(self, types):
        return torch.tensor([self.index.get(t, 0) for t in types], dtype=torch.long)

    def encode_nodes(self, g):
        """(n, dim) float tensor for the nodes of graph g."""
        x = torch.nn.functional.one_hot(self.encode(g.types), len(self)).float()
        if not self.slots:
            return x
        vals = np.zeros((len(g.types), self.n_features), dtype=np.float32)
        mask = np.zeros((len(g.types), len(self.slots)), dtype=np.float32)
        order = {name: i for i, name in enumerate(self.slots)}
        for v, f in enumerate(g.features or [None] * len(g.types)):
            for name, fv in (f or {}).items():
                if name not in self.slots:
                    continue
                o, d, lg = self.slots[name]
                z = (np.array(self._values(fv, lg)[:d]) - self.mean[o:o + d]) / self.std[o:o + d]
                vals[v, o:o + len(z)] = z
                mask[v, order[name]] = 1
        return torch.cat([x, torch.from_numpy(vals), torch.from_numpy(mask)], 1)

    def state(self):
        return {"index": self.index, "slots": self.slots,
                "mean": self.mean.tolist(), "std": self.std.tolist()}

    @classmethod
    def from_state(cls, st):
        v = cls([])
        if "index" in st and isinstance(st["index"], dict):
            v.index, v.slots = st["index"], st["slots"]
            v.mean, v.std = np.array(st["mean"]), np.array(st["std"])
        else:                                   # older checkpoints: plain index
            v.index = st
        return v


def collate(graphs, vocab):
    """Stack graphs into one block-diagonal batch for StepGCN."""
    xs, edges, batch, offset = [], [], [], 0
    for i, g in enumerate(graphs):
        n = len(g.types)
        xs.append(vocab.encode_nodes(g))
        edges.append(torch.from_numpy(g.edges) + offset)
        batch.append(torch.full((n,), i))
        offset += n
    x = torch.cat(xs) if xs else torch.zeros(0, vocab.dim)
    y = torch.tensor([g.label for g in graphs])
    return x, torch.cat(edges, 1), torch.cat(batch), len(graphs), y
