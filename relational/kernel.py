"""Kernels on the relational patterns and on the canonical graph.

    python -m relational.kernel FACTS.pl ...      print each file's features

Pattern kernel. relational/vocabulary.pl (the description of faces and
edges, relational/entities.pl, with the hand-written patterns,
relational/patterns.pl) derives the ground pattern instances
of a part (one per instance, spec R12), e.g. circular_pattern(cylinder-
concave, 6, 0.569). Each instance is expanded into features at several
levels of detail, from the bare pattern to all its values:

    circular_pattern(cylinder-concave, *, *)          the pattern occurs
    circular_pattern(cylinder-concave, 6, *)          with 6 members
    circular_pattern(cylinder-concave, *, ~0.57)      on a ring of about that size
    circular_pattern(cylinder-concave, 6, ~0.57)      both

Symbolic arguments are always kept. Integer arguments are kept exactly or
abstracted; real arguments are abstracted or binned on a log scale at three
widths (coarse to fine), as the multi-resolution bins of feature_rules.csv.
A part's vector counts its features; parts are compared by cosine
similarity. Variants (method names rel[-log][-block], see weigh()): log
damps repeated instances (rel-log is the default: on the synthetic benchmark
it gains over raw counts and loses nowhere), block gives every pattern a weight of its own
(relational/pattern_weights.csv: a prior; to be learned later) instead of
letting patterns with many instances dominate. Two parts share a feature when they have instances of a pattern
that agree at that level of detail, so this is a kernel on derivations,
simplified to the derivations' heads (a full proof-tree kernel would also
compare the subgoals).

Canonical graph. canon_graphs() turns canon/extract.py's JSON into the
StepGraph objects of gcn.step_dataset, so the WL methods of simbench.methods
run on the canonical graph unchanged (node label = type, surface or curve
type, side or convexity).
"""

import math
import subprocess
import sys
from collections import Counter
from itertools import product
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
PATTERNS = ROOT / "relational" / "patterns.pl"
# instance programs (relational/*.pl): vocabulary = entities + hand-written
# patterns as frozen (the default); entities = the plain description of faces
# and edges; patterns = the hand-written patterns alone (incl. face_context)
PROGRAMS = {n: ROOT / "relational" / f"{n}.pl" for n in ("vocabulary", "entities", "patterns")}
LOG_WIDTHS = (1.0, 0.3, 0.05)       # bins of ln(x), coarse to fine
# Trailing context arguments some patterns carry for instance-level matching
# (deeplog match): surface(T, S, Frac, Convex, Concave, Smooth, Curved). The
# feature kernels (rel*, soft) drop them: as features they would multiply each
# face's feature count by 16 and change those methods' results.
CONTEXT_ARGS = {"surface": 4}
WEIGHTS = ROOT / "relational" / "pattern_weights.csv"


def derive(fact_files, support=False, programs=("vocabulary",)):
    """{fact file: [pattern instance as a tuple of strings]}, the instances of
    the given programs (names in PROGRAMS or paths), concatenated in that order.
    The default, relational/vocabulary.pl, is the frozen vocabulary (the output
    of patterns_handwritten.pl). With support=True, instances come as
    (instance, [supporting node ids])."""
    files = {str(f): [] for f in fact_files}
    for prog in programs:
        out = subprocess.run(["swipl", str(PROGRAMS.get(prog, prog)), "--", *map(str, fact_files)],
                             capture_output=True, text=True, check=True).stdout
        for f, lst in parse_instances(out, support).items():
            if f in files:
                files[f] += lst
    return files


def parse_instances(text, support=False, counts=False):
    """{fact file: [instance]} from the output of patterns.pl or
    attach_measures.pl: per file "# FILE", then lines "name|arg...[|*N]|@node+...".
    *N (attach_measures.pl) stands for N instances with these arguments. By
    default such a line is expanded into N copies, so that every consumer
    counts as before; counts=True keeps one entry with its count instead:
    (instance, N), or (instance, support, N) with support=True."""
    result, cur = {}, None
    for line in text.splitlines():
        if line.startswith("# "):
            cur = line[2:]
            result[cur] = []
        elif line and cur is not None:
            fields = line.split("|")
            sup = fields.pop()[1:].split("+") if fields[-1].startswith("@") else []
            sup = [s for s in sup if s]
            n = int(fields.pop()[1:]) if len(fields) > 1 and fields[-1].startswith("*") else 1
            inst = tuple(fields)
            entry = (inst, sup) if support else inst
            if counts:
                result[cur].append((*entry, n) if support else (entry, n))
            else:
                result[cur].extend([entry] * n)
    return result


def kind_of(a):
    try:
        int(a)
        return "int"
    except ValueError:
        pass
    try:
        float(a)
        return "real"
    except ValueError:
        return "sym"


def options(a):
    """The ways an argument appears in features: abstracted or at some detail."""
    k = kind_of(a)
    if k == "sym":
        return [a]
    if k == "int":
        return ["*", a]
    x = float(a)
    if x <= 0:
        return ["*", "0"]
    return ["*"] + [f"~{w}:{math.floor(math.log(x) / w)}" for w in LOG_WIDTHS]


def without_context(instance):
    k = CONTEXT_ARGS.get(instance[0], 0)
    return instance[:-k] if k else instance


def features(instance):
    instance = without_context(instance)
    name, args = instance[0], instance[1:]
    for combo in product(*(options(a) for a in args)):
        yield name + "(" + ",".join(combo) + ")"


def pattern_name(feature):
    return feature[:feature.index("(")]


def load_weights(path=WEIGHTS):
    """{pattern name: prior weight} from a CSV with columns pattern,weight,note;
    patterns not listed weigh 1."""
    if not Path(path).exists():
        return {}
    import csv
    with open(path, newline="") as f:
        return {r["pattern"]: float(r["weight"]) for r in csv.DictReader(
            line for line in f if not line.startswith("#"))}


def variant(name):
    """Options of a pattern-kernel method name: rel[-log][-block]."""
    parts = name.split("-")
    if parts[0] != "rel" or not set(parts[1:]) <= {"log", "block"}:
        raise ValueError(f"unknown pattern kernel {name!r}")
    return {"counts": "log" if "log" in parts else "raw", "block": "block" in parts}


def pattern_counts(fact_files):
    """(vocab, (n, d) matrix of feature counts), one row per fact file."""
    derived = derive(fact_files)
    counters = [Counter(f for inst in derived[str(p)] for f in features(inst)) for p in fact_files]
    vocab = sorted({k for c in counters for k in c})
    index = {k: i for i, k in enumerate(vocab)}
    m = np.zeros((len(fact_files), len(vocab)), np.float32)
    for r, c in enumerate(counters):
        for k, v in c.items():
            m[r, index[k]] = v
    return vocab, m


def weigh(vocab, m, counts="raw", block=False, weights=None):
    """Turn feature counts into the vectors compared by cosine similarity.

    counts  raw: as counted; log: log(1 + n), so that repeating a pattern
            instance has diminishing returns (sublinear term weighting)
    block   False: one vector over all features (patterns with many
            instances, such as adjacency, dominate). True: each pattern's
            features are normalised on their own and scaled by sqrt(w_p), so
            cosine(A, B) = sum_p w_p cos_p(A, B) / sqrt(W_A W_B), where W_X
            sums w_p over the patterns X has: every pattern counts by its
            weight, not by its number of instances, and a pattern only one
            side has lowers the similarity through the norms
    weights {pattern: w_p} (block only); missing patterns weigh 1
    """
    m = np.log1p(m) if counts == "log" else m.astype(np.float64)
    if not block:
        return m
    weights = weights or {}
    names = np.array([pattern_name(f) for f in vocab])
    out = np.zeros_like(m, dtype=np.float64)
    for p in sorted(set(names)):
        cols = names == p
        b = m[:, cols]
        nrm = np.linalg.norm(b, axis=1, keepdims=True)
        out[:, cols] = np.where(nrm > 0, b / np.maximum(nrm, 1e-12), 0) * np.sqrt(weights.get(p, 1.0))
    return out


def pattern_vectors(fact_files, name="rel-log", weights=None):
    """(n, d) vectors of pattern kernel `name` (see variant), one row per file."""
    opts = variant(name)
    vocab, m = pattern_counts(fact_files)
    return weigh(vocab, m, opts["counts"], opts["block"],
                 load_weights() if weights is None else weights)


def canon_graphs(json_files):
    """StepGraph objects (gcn.step_dataset) from canonical JSON graphs."""
    import json
    from gcn.step_dataset import StepGraph
    graphs = []
    for p in json_files:
        g = json.loads(Path(p).read_text())
        e = np.array([[a for a, b, _ in g["edges"]] + [b for a, b, _ in g["edges"]],
                      [b for a, b, _ in g["edges"]] + [a for a, b, _ in g["edges"]]], np.int64)
        graphs.append(StepGraph(str(p), 0, [n["label"] for n in g["nodes"]],
                                e.reshape(2, -1)))
    return graphs


if __name__ == "__main__":
    files = sys.argv[1:]
    for f, insts in derive(files).items():
        print(f"# {f}: {len(insts)} pattern instances")
        for inst in sorted(set(insts)):
            print("  ", "|".join(inst), "x", insts.count(inst))
