"""Submodular pattern selectors for relational/select_eval.py.

Each maximises a monotone submodular set function F of the chosen classes
greedily (add the class with the largest gain F(S + j) - F(S)), which is
within 1 - 1/e of the best set of the same size (Nemhauser, Wolsey and Fisher
1978). The greedy order is the ranking: its prefix of length k is the
selection at budget k. None has a natural size (F only grows); budgets are
compared in the harness.

A near-duplicate of a chosen class gains almost nothing in every F below:
redundancy is handled by the objective itself, without a threshold.

    fl       facility location, label-free: F(S) = sum over all classes j of
             max over s in S of K(j, s), K the Jaccard similarity of the two
             classes' part sets on the training parts. S are the classes that
             best stand in for the whole pool ("medoids").
    pairs    coverage of the pairs of training parts from different families:
             F(S) = mean over pairs (a, b) of 1 - 2^-n_ab(S), n_ab the number
             of chosen classes that hold in exactly one of a and b. Each class
             that separates a pair halves what is left to gain on it, so pairs
             that no class separates yet count most. Under Jaccard similarity
             these are the classes that push a and b apart.
    triples  coverage of within-family design order: triples (a, b, c) of
             training parts of one family with d(a, b) < d(a, c), d the design
             distance; a class serves the triple if it agrees on a and b and
             not on c (x_a = x_b != x_c), so that it raises sim(a, b) above
             sim(a, c). F(S) = mean over triples of 1 - 2^-n_abc(S).
    cover    pairs + triples, each a mean, so both count alike: telling the
             families apart and ordering designs within a family, the two
             tasks of the benchmark (family mAP and rank rho).
"""
import numpy as np

from relational.select_baselines import pick


def greedy(gain_fn, update_fn, m, kmax):
    order, chosen = [], np.zeros(m, bool)
    for _ in range(min(kmax, m)):
        g = gain_fn()
        g[chosen] = -np.inf
        j = int(np.argmax(g))
        order.append(j)
        chosen[j] = True
        update_fn(j)
    return order


def class_jaccard(X):
    Xi = X.astype(np.float32)
    inter = Xi.T @ Xi
    size = Xi.sum(0)
    union = size[:, None] + size[None, :] - inter
    return np.where(union > 0, inter / np.maximum(union, 1), 1.0).astype(np.float32)


def facility_location(ctx, kmax, draws=1):
    K = class_jaccard(ctx.X)
    cur = np.zeros(K.shape[0], np.float32)

    def gain():
        return np.maximum(K - cur[None, :], 0).sum(1).astype(np.float64)

    def update(j):
        np.maximum(cur, K[j], out=cur)
    return [pick(greedy(gain, update, K.shape[0], kmax), None)]


class Pairs:
    """Coverage of the pairs of parts from different families, weights 2^-n_ab."""

    def __init__(self, X, y):
        self.X = X.astype(np.float64)
        diff = y[:, None] != y[None, :]
        self.mask = np.triu(diff, 1)
        self.n = np.zeros(self.mask.shape)
        self.total = self.mask.sum()

    def gain(self):
        # sum over pairs of v_ab [x_a xor x_b] = x.(V 1) - x' V x, V symmetric
        V = np.where(self.mask, 0.5 ** (self.n + 1), 0.0)
        V = V + V.T
        X = self.X
        return (X.T @ V.sum(1) - (X * (V @ X)).sum(0)) / self.total

    def update(self, j):
        x = self.X[:, j]
        self.n += np.abs(x[:, None] - x[None, :]) * self.mask


class Triples:
    """Coverage of within-family design order triples, weights 2^-n_abc."""

    def __init__(self, X, y, dist):
        self.X = X
        tri = []
        for f in np.unique(y):
            idx = np.flatnonzero(y == f)
            for a in idx:
                for b in idx:
                    for c in idx:
                        if len({a, b, c}) == 3 and b < c and dist[a, b] != dist[a, c]:
                            tri.append((a, b, c) if dist[a, b] < dist[a, c] else (a, c, b))
        self.t = np.array(tri, dtype=np.int64).reshape(-1, 3)
        self.n = np.zeros(len(self.t))

    def serves(self, cols=None):
        X = self.X if cols is None else self.X[:, cols]
        xa, xb, xc = X[self.t[:, 0]], X[self.t[:, 1]], X[self.t[:, 2]]
        return (xa == xb) & (xa != xc)

    def gain(self):
        w = 0.5 ** (self.n + 1)
        out = np.zeros(self.X.shape[1])
        for s in range(0, len(self.t), 5000):                 # in blocks: triples x classes
            blk = slice(s, s + 5000)
            xa, xb, xc = (self.X[self.t[blk, i]] for i in range(3))
            out += w[blk] @ ((xa == xb) & (xa != xc))
        return out / max(len(self.t), 1)

    def update(self, j):
        self.n += self.serves([j])[:, 0]


def pairs(ctx, kmax, draws=1):
    P = Pairs(ctx.X, ctx.y)
    return [pick(greedy(P.gain, P.update, ctx.X.shape[1], kmax), None)]


def triples(ctx, kmax, draws=1):
    T = Triples(ctx.X, ctx.y, ctx.dist)
    return [pick(greedy(T.gain, T.update, ctx.X.shape[1], kmax), None)]


def cover(ctx, kmax, draws=1):
    P, T = Pairs(ctx.X, ctx.y), Triples(ctx.X, ctx.y, ctx.dist)

    def update(j):
        P.update(j)
        T.update(j)
    return [pick(greedy(lambda: P.gain() + T.gain(), update, ctx.X.shape[1], kmax), None)]


SELECTORS = {"fl": facility_location, "pairs": pairs, "triples": triples, "cover": cover}
