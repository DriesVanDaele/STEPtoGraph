"""Families benchmark data helpers without heavy dependencies (any env)."""

import json

import numpy as np


# Validation families: 4 of the 14 training families, drawn once with
# random.Random(0).sample(sorted(train families), 4). Split "fit" is the other 10
# training families, "val" these 4: choices (selectors, k, variants) are made by
# fitting on "fit" and comparing on "val", so that "test" is looked at only for the
# final ones.
VAL_FAMILIES = ("collar", "pocket_plate", "u_channel", "washer")


def load_parts(root, split):
    """Parts of a split: all, train, test, fit (train minus the validation families), val."""
    fams = json.loads((root / "manifest.json").read_text())["families"]

    def keep(f):
        if split == "all":
            return True
        if split == "fit":
            return f["split"] == "train" and f["name"] not in VAL_FAMILIES
        if split == "val":
            return f["name"] in VAL_FAMILIES
        return f["split"] == split
    return [p for f in fams if keep(f) for p in f["parts"]]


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
