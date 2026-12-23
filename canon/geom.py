"""Small geometry helpers shared by the stages of the canonical representation
(any env: no CAD kernel). Points and vectors are tuples or lists of 3 floats."""

import math

EPS = 1e-4          # positional tolerance, mm (spec 5.3; the file's precision comes later)


def sub(a, b):
    return tuple(x - y for x, y in zip(a, b))


def add(a, b):
    return tuple(x + y for x, y in zip(a, b))


def mul(a, s):
    return tuple(x * s for x in a)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def norm(a):
    return math.sqrt(dot(a, a))


def unit(a):
    n = norm(a)
    return mul(a, 1 / n) if n > 0 else a


def canonical_sign(d):
    """Direction up to sign: first clearly non-zero component positive."""
    for x in d:
        if abs(x) > 1e-9:
            return d if x > 0 else mul(d, -1)
    return d


def line_distance(p, q, d):
    """Distance between the parallel lines through p and q with direction d."""
    return norm(cross(sub(q, p), d))


class UnionFind:
    def __init__(self, n):
        self.p = list(range(n))

    def find(self, i):
        while self.p[i] != i:
            self.p[i] = self.p[self.p[i]]
            i = self.p[i]
        return i

    def union(self, a, b):
        a, b = self.find(a), self.find(b)
        if a != b:
            self.p[max(a, b)] = min(a, b)


def cluster(items, same):
    """Greedy clustering in the given (deterministic) order; returns cluster index per item."""
    reps, out = [], []
    for it in items:
        for k, r in enumerate(reps):
            if same(r, it):
                out.append(k)
                break
        else:
            reps.append(it)
            out.append(len(reps) - 1)
    return out, reps
