"""Families benchmark data helpers without heavy dependencies (any env)."""

import json

import numpy as np


# Validation families: 4 of the 14 training families, drawn once with
# random.Random(0).sample(sorted(train families), 4). Split "fit" is the other 10
# training families, "val" these 4: choices (selectors, k, variants) are made by
# fitting on "fit" and comparing on "val", so that "test" is looked at only for the
# final ones.
VAL_FAMILIES = ("collar", "pocket_plate", "u_channel", "washer")

# Grouped 4-fold cross-validation over the 14 training families: fold 0 holds the
# validation families above, folds 1-3 the other 10, drawn once with
# random.Random(0).shuffle(sorted(fit families)) and cut 4 / 3 / 3. Split "cvK-fit"
# trains on the families outside fold K, "cvK-val" evaluates on fold K; every training
# family is evaluated exactly once over the 4 folds.
CV_FOLDS = (
    VAL_FAMILIES,
    ("hinge", "profile", "ribbed_plate", "shaft"),
    ("hole_plate", "knob", "lid"),
    ("flange", "pulley", "tube"),
)


def load_parts(root, split):
    """Parts of a split: all, train, test, fit (train minus the validation families), val,
    cvK-fit / cvK-val (K = 0..3, CV_FOLDS)."""
    fams = json.loads((root / "manifest.json").read_text())["families"]

    def keep(f):
        if split == "all":
            return True
        if split == "fit":
            return f["split"] == "train" and f["name"] not in VAL_FAMILIES
        if split == "val":
            return f["name"] in VAL_FAMILIES
        if split.startswith("cv"):
            k, kind = split[2:].split("-")
            inside = f["name"] in CV_FOLDS[int(k)]
            return inside if kind == "val" else (f["split"] == "train" and not inside)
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
