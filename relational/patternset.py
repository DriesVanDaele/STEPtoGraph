"""Pattern sets: the file every pattern-filtering step reads and writes.

A pattern set is relational/warmr.py's closed.json (one record per class of
queries with the same part set: parts as a hex mask, frequency, per_family,
queries, generators, closed, ...) with a list of the steps applied:

    {"parts": [fact file per part, the order of the masks' bits], "classes": [record, ...],
     "steps": [{"step": name, "params": {...}, "summary": {...}}, ...]}

Each step is a program of its own (relational/filter_*.py, simplify_*.py)
that reads a pattern set (closed.json itself is one, with no steps), removes
classes or adds fields to them, records itself in "steps" and writes a new
pattern set, so that steps can be combined and compared in any order.
Queries are kept as the miners write them ("?- lit, lit."); parse() turns
one into relational/entail.py's literals ((pred, args) tuples), text() back.
"""

import gzip
import json
import re
from pathlib import Path

LIT = re.compile(r"([a-z_]+)\(([^()]*)\)")


def load(path):
    path = Path(path)
    opener = gzip.open if path.suffix == ".gz" else open
    with opener(path, "rt") as f:
        ps = json.load(f)
    ps.setdefault("steps", [])
    return ps


def save(ps, path):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    opener = gzip.open if path.suffix == ".gz" else open
    with opener(path, "wt") as f:
        json.dump(ps, f)


def add_step(ps, step, params, summary):
    ps["steps"].append({"step": step, "params": params, "summary": summary})


def n_parts(ps):
    return len(ps["parts"])


def parse(query):
    """'?- adjacent(F0, F1, E0), side(F0, concave).' -> ((pred, args), ...)."""
    return tuple((p, tuple(a.strip() for a in args.split(","))) for p, args in LIT.findall(query))


def text(lits):
    return "?- " + ", ".join(f"{p}({', '.join(a)})" for p, a in lits) + "."


def representative(record):
    """The class's shortest generator (fewest literals, then alphabetical)."""
    return min(record["generators"], key=lambda q: (len(parse(q)), q))
