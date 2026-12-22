"""Read part embeddings written by simbench.baselines.nets (any env, numpy only)."""

import sys
from pathlib import Path

import numpy as np

REPO = Path(__file__).resolve().parents[2]


def load_embeddings(path, files):
    """(len(files), d) unit vectors for STEP files; a part the network could not
    read gets a zero vector (similarity 0 to everything) and a warning."""
    z = np.load(path)
    index = {k: i for i, k in enumerate(z["keys"])}
    keys = [str(Path(f).resolve().relative_to(REPO)) for f in files]
    missing = [k for k in keys if k not in index]
    if missing:
        print(f"warning: {path}: no embedding for {len(missing)} parts, e.g. {missing[0]}", file=sys.stderr)
    e = np.array([z["emb"][index[k]] if k in index else np.zeros(z["emb"].shape[1]) for k in keys], np.float64)
    return e / np.maximum(np.linalg.norm(e, axis=1, keepdims=True), 1e-12)
