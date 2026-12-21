"""Kernels on the relational patterns and on the canonical graph.

    python -m relational.kernel FACTS.pl ...      print each file's features

Pattern kernel. relational/patterns.pl derives the ground pattern instances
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
similarity. Two parts share a feature when they have instances of a pattern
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
LOG_WIDTHS = (1.0, 0.3, 0.05)       # bins of ln(x), coarse to fine


def derive(fact_files, support=False):
    """{fact file: [pattern instance as a tuple of strings]} from patterns.pl.
    With support=True, instances come as (instance, [supporting node ids])."""
    out = subprocess.run(["swipl", str(PATTERNS), "--", *map(str, fact_files)],
                         capture_output=True, text=True, check=True).stdout
    result, cur = {}, None
    for line in out.splitlines():
        if line.startswith("# "):
            cur = line[2:]
            result[cur] = []
        elif line and cur is not None:
            fields = line.split("|")
            sup = fields.pop()[1:].split("+") if fields[-1].startswith("@") else []
            inst = tuple(fields)
            result[cur].append((inst, [s for s in sup if s]) if support else inst)
    return {str(f): result.get(str(f), []) for f in fact_files}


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


def features(instance):
    name, args = instance[0], instance[1:]
    for combo in product(*(options(a) for a in args)):
        yield name + "(" + ",".join(combo) + ")"


def pattern_vectors(fact_files):
    """(n, d) count matrix of pattern features, one row per fact file."""
    derived = derive(fact_files)
    counters = [Counter(f for inst in derived[str(p)] for f in features(inst)) for p in fact_files]
    vocab = sorted({k for c in counters for k in c})
    index = {k: i for i, k in enumerate(vocab)}
    m = np.zeros((len(fact_files), len(vocab)), np.float32)
    for r, c in enumerate(counters):
        for k, v in c.items():
            m[r, index[k]] = v
    return m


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
