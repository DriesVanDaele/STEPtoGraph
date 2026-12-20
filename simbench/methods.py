"""Similarity methods: each maps a list of StepGraphs to one vector per graph;
similarity is the cosine between vectors.

  random      random vectors: the chance level of every metric
  types       bag of entity types (count of each type), the simplest baseline
  wl<h>       Weisfeiler-Lehman subtree histograms with h refinement steps:
              counts of rooted subtrees of depth 0..h, a standard graph kernel
  gcn-random  attention-pooled embedding of an untrained StepGCN
  gcn:PATH    embedding from a StepGCN checkpoint written by gcn.train;
              append "@logits" for the softmax output (the layer the paper
              found best for retrieval) instead of the pooled embedding
"""

from collections import Counter

import numpy as np
import torch

from gcn.model import StepGCN
from gcn.step_dataset import TypeVocabulary, collate


def _vectorise(counters):
    vocab = {}
    for c in counters:
        for k in c:
            vocab.setdefault(k, len(vocab))
    x = np.zeros((len(counters), len(vocab)), dtype=np.float32)
    for i, c in enumerate(counters):
        for k, v in c.items():
            x[i, vocab[k]] = v
    return x


def random_vectors(graphs, dim=64, seed=0):
    return np.random.default_rng(seed).standard_normal((len(graphs), dim)).astype(np.float32)


def type_histogram(graphs):
    return _vectorise([Counter(g.types) for g in graphs])


def binned(features, spec, level):
    """Discretise a node's features at resolution `level` with the bins of
    the feature rules (abs:W -> round(x / W), log:W -> round(ln|x| / W)).
    A feature lists one bin per resolution, finest first; it takes part at
    the levels it has a bin for."""
    if not features:
        return ()
    out = []
    for name in sorted(features):
        bins = spec.get(name, {}).get("bin", "").split()
        if level >= len(bins):
            continue
        kind, _, w = bins[level].partition(":")
        w = float(w)
        if kind == "log":
            out.append((name, tuple(int(round(np.log(max(abs(x), 1e-12)) / w)) for x in features[name])))
        else:
            out.append((name, tuple(int(round(x / w)) for x in features[name])))
    return tuple(out)


def _wl_counts(g, initial, iterations, table, tag):
    n = len(g.types)
    labels = [table.setdefault((tag, lab), len(table)) for lab in initial]
    order = np.argsort(g.edges[0], kind="stable")
    src, dst = g.edges[0][order], g.edges[1][order]
    starts = np.searchsorted(src, np.arange(n + 1))
    counts = Counter(labels)
    for _ in range(iterations):
        lab = np.asarray(labels)
        labels = [table.setdefault((labels[v], tuple(sorted(lab[dst[starts[v]:starts[v + 1]]]))),
                                   len(table)) for v in range(n)]
        counts.update(labels)
    return counts


def wl_histogram(graphs, iterations=2):
    """WL subtree histogram; labels are compressed to ints shared across graphs.

    Without node features the initial label is the entity type. With
    features (parser --features) WL is run once on types alone and once per
    feature resolution (initial label: type + binned values, see binned()),
    and the histograms are concatenated (multi-resolution WL)."""
    table, counters = {}, []
    for g in graphs:
        counts = _wl_counts(g, g.types, iterations, table, "t")
        if g.features is not None and g.spec:
            levels = max(len(s.get("bin", "").split()) for s in g.spec.values())
            for lv in range(levels):
                init = [(t, binned(f, g.spec, lv)) for t, f in zip(g.types, g.features)]
                counts.update(_wl_counts(g, init, iterations, table, ("f", lv)))
        counters.append(counts)
    return _vectorise(counters)


@torch.no_grad()
def gcn_embedding(graphs, checkpoint=None, layer="pool", seed=0, batch_size=8):
    if checkpoint:
        ck = torch.load(checkpoint)
        vocab = TypeVocabulary.from_state(ck["vocab"])
        model = StepGCN(vocab.dim, len(ck["classes"]))
        model.load_state_dict(ck["model"])
    else:
        torch.manual_seed(seed)
        vocab = TypeVocabulary(graphs)
        model = StepGCN(vocab.dim, 2)
    model.eval()
    out = []
    for i in range(0, len(graphs), batch_size):
        x, ei, batch, n, _ = collate(graphs[i:i + batch_size], vocab)
        if layer == "logits":
            out.append(torch.softmax(model(x, ei, batch, n), 1))
        else:
            out.append(model.embed(x, ei, batch, n))
    return torch.cat(out).numpy()


def get(name):
    """Method name -> function(graphs) -> (n, d) array."""
    if name == "random":
        return random_vectors
    if name == "types":
        return type_histogram
    if name.startswith("wl"):
        return lambda gs: wl_histogram(gs, int(name[2:] or 2))
    if name == "gcn-random":
        return gcn_embedding
    if name.startswith("gcn:"):
        path, _, layer = name[4:].partition("@")
        return lambda gs: gcn_embedding(gs, path, layer or "pool")
    raise ValueError(f"unknown method {name}")
