"""Sparse-model pattern selectors for relational/select_eval.py: L1 neighbourhood
selection of the family label with stability selection.

    lasso    stability selection (Meinshausen and Buehlmann, Stability
             selection, JRSS B 72, 2010) over L1-penalised logistic
             regression of the family on the binary class features.
             - The model: in the Ising (binary Markov network) view of the
               classes and the label, the label's neighbours are the classes
               it depends on given all others; L1 logistic regression of one
               node on the rest estimates its neighbourhood (Meinshausen and
               Buehlmann 2006, Ravikumar, Wainwright and Lafferty 2010). The
               label has many values; it is regressed one family against the
               rest, and a class is selected when it has a non-zero weight for
               any family.
             - Stability: B subsamples of half the training parts (half of
               each family), each fitted along a path of 10 penalties alpha
               (from about 100 classes down to a few); a class's selection
               probability pi is the largest, over the path, fraction of
               subsamples that select it.
             - Order: by pi, then by the mean fraction over the path. Natural
               size: the classes with pi >= 0.6 (the paper's range is
               0.6-0.9). The paper's bound on the expected number of falsely
               selected classes, E[V] <= q^2 / ((2 pi_thr - 1) p), q the mean
               number of classes a subsample selects over the whole path, is
               recorded in the log line.
             Near-copies share a selection: L1 keeps one of several correlated
             features, an arbitrary one per subsample, so each copy's pi is a
             fraction of the group's. Run it on a grouped pattern set
             (relational/group_duplicates.py) to select groups instead.

Each is function(ctx, kmax, draws) -> [Pick] (see select_eval).
"""
import warnings

import numpy as np
from sklearn.exceptions import ConvergenceWarning
from sklearn.linear_model import LogisticRegression

from relational.select_baselines import pick

B = 50
PI_THR = 0.6
ALPHAS = np.logspace(0.7, 2.3, 10)       # about 100 classes down to a few per subsample


def half_sample(y, rng):
    rows = []
    for f in np.unique(y):
        idx = np.flatnonzero(y == f)
        rows += rng.sample(list(idx), len(idx) // 2)
    return np.array(sorted(rows))


def selected(X, y, alpha):
    """Classes with a non-zero weight in any one-vs-rest L1 logistic fit (liblinear;
    the multinomial L1 fit, newton-cd, is 20x slower here)."""
    sel = np.zeros(X.shape[1], bool)
    for f in np.unique(y):
        lr = LogisticRegression(alpha=alpha, l1_ratio=1.0, solver="liblinear")
        lr.fit(X, (y == f).astype(int))
        sel |= lr.coef_[0] != 0
    return sel


def stability(X, y, rng, b=B, alphas=ALPHAS):
    """(pi per class, mean fraction over the path, mean classes per subsample over the path)."""
    freq = np.zeros((len(alphas), X.shape[1]))
    union = []
    Xf = X.astype(np.float64)
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", ConvergenceWarning)
        warnings.simplefilter("ignore", FutureWarning)         # liblinear deprecated in sklearn 1.10
        for _ in range(b):
            rows = half_sample(y, rng)
            u = np.zeros(X.shape[1], bool)
            for i, a in enumerate(alphas):
                s = selected(Xf[rows], y[rows], a)
                freq[i] += s
                u |= s
            union.append(u.sum())
    freq /= b
    return freq.max(0), freq.mean(0), float(np.mean(union))


def lasso(ctx, kmax, draws=1):
    pi, mean, q = stability(ctx.X, ctx.y, ctx.rng)
    order = sorted(range(len(pi)), key=lambda j: (-pi[j], -mean[j], j))
    natural = int((pi >= PI_THR).sum())
    p = ctx.X.shape[1]
    print(f"    lasso: {natural} classes with pi >= {PI_THR}; q = {q:.0f} of p = {p}: "
          f"E[V] <= {q * q / ((2 * PI_THR - 1) * p):.1f}", flush=True)
    return [pick(order[:max(kmax, natural)], natural)]


SELECTORS = {"lasso": lasso}
