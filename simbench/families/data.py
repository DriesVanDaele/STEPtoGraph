"""Families benchmark data helpers without heavy dependencies (any env)."""

import json

import numpy as np


def load_parts(root, split):
    fams = json.loads((root / "manifest.json").read_text())["families"]
    return [p for f in fams if split == "all" or f["split"] == split for p in f["parts"]]


def design_vectors(parts):
    """Standardised parameter vectors (one family): log for positive reals."""
    def flat(p):
        out = {}
        for k, v in p.items():
            for j, x in enumerate(v if isinstance(v, list) else [v]):
                key = f"{k}[{j}]" if isinstance(v, list) else k
                x = float(x)
                out[key] = np.log(x) if (x > 0 and not isinstance(v, bool) and not float(x).is_integer()) else x
        return out
    rows = [flat(p["params"]) for p in parts]
    keys = sorted({k for r in rows for k in r})
    m = np.array([[r.get(k, 0.0) for k in keys] for r in rows])
    sd = m.std(0)
    return (m - m.mean(0)) / np.where(sd > 0, sd, 1)
