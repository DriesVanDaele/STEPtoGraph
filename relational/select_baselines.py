"""Baseline pattern selectors for relational/select_eval.py.

    random  classes in random order (one draw per --draws);
    ig      classes ranked one at a time by information gain about the family
            (relational/rank_patterns.py), on the training parts;
    mdl     greedy two-part MDL set (relational/rank_patterns.py's greedy_mdl,
            vectorised): the family labels coded per cell of the partition the
            chosen classes induce (a Krichevsky-Trofimov code per cell), plus
            each chosen class's code length; add the class that lowers the
            total most. Its natural size is where no class lowers the total
            any more; past it the order continues with the class that raises
            the total least, so that every budget k has a selection;
    all     every class (natural size = the pool's size).

Each is function(ctx, kmax, draws) -> [Pick] (see select_eval).
"""
import math

import numpy as np
from scipy.special import gammaln

from relational.rank_patterns import scores

LN2 = math.log(2)


def pick(order, natural, ranked=True):
    from relational.select_eval import Pick
    return Pick(list(order), natural, ranked)


def random_order(ctx, kmax, draws=5):
    m = ctx.X.shape[1]
    return [pick(ctx.rng.sample(range(m), min(kmax, m)), None) for _ in range(draws)]


def ig_order(ctx, kmax, draws=1):
    ig, _ = scores(ctx.X, ctx.y, np.arange(len(ctx.y)), len(ctx.fams), ctx.code_bits)
    return [pick(np.argsort(-ig, kind="stable")[:kmax], None)]


def kt(counts, k):
    """KT code length in bits of label counts (..., k); an empty cell costs 0."""
    n = counts.sum(-1)
    return (gammaln(n + k / 2) - gammaln(k / 2) - (gammaln(counts + 0.5) - gammaln(0.5)).sum(-1)) / LN2


def greedy_mdl(X, y, k, bits, kmax):
    """(order, natural size). X: parts x classes bool, y: labels 0..k-1."""
    n, m = X.shape
    Y = np.eye(k)[y]                                   # n x k
    Xf = X.astype(np.float64)
    cell = np.zeros(n, dtype=np.int64)
    labels = kt(Y.sum(0), k)
    model, order, natural = 0.0, [], None
    total = labels
    for _ in range(min(kmax, m)):
        gain = np.zeros(m)                             # new label bits per class
        for c in np.unique(cell):
            rows = cell == c
            Yc, Xc = Y[rows], Xf[rows]
            a = Xc.T @ Yc                              # m x k: counts where the class holds
            b = Yc.sum(0)[None, :] - a
            gain += kt(a, k) + kt(b, k)
        new_total = gain + model + bits
        new_total[order] = np.inf
        j = int(np.argmin(new_total))
        if natural is None and new_total[j] >= total - 1e-9:
            natural = len(order)
        order.append(j)
        model += bits[j]
        total = new_total[j]
        cell = np.unique(cell * 2 + X[:, j], return_inverse=True)[1]
    if natural is None:
        natural = len(order)
    return order, natural


def mdl_order(ctx, kmax, draws=1):
    order, natural = greedy_mdl(ctx.X, ctx.y, len(ctx.fams), ctx.code_bits, kmax)
    return [pick(order, natural)]


def all_classes(ctx, kmax, draws=1):
    m = ctx.X.shape[1]
    return [pick(range(m), m, ranked=False)]


SELECTORS = {"random": random_order, "ig": ig_order, "mdl": mdl_order, "all": all_classes}
