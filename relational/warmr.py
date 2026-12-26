"""Frequent query discovery (Warmr, Dehaspe and Toivonen, Data Mining and
Knowledge Discovery 3, 1999) over the background knowledge
relational/primitives.pl: every query of the language that has a solution in
at least minfreq parts.

    python -m relational.warmr [--families simbench/families/canon] [--out DIR]
                               [--max-lits 4] [--max-vars 4] [--minfreq 10]
                               [--minconf 0.9]

The task (Definitions 1 and 2 of the paper): key = part(P), so a part is an
example (the paper's r_k, a Herbrand interpretation as in Claudien) and
frq(Q) = the number of parts in which ?- Q has a solution. Frequency is
monotone under theta-subsumption: a query that theta-subsumes another one
succeeds wherever the other one does.

The language L (Wrmode with key part(-p), face(+p,-f), edge(+p,-e) and the
literals of the Claudien bias, relational/claudien.py, with their types):
  * the variables are typed (F.. faces, E.. edges) and every literal is one of
    the bias: a constant on a variable (surface/2, side/2, convexity/2,
    curve/2; at most one value per attribute and variable, as in Claudien), a
    relation between variables (face_edge/2, adjacent/3, coaxial/2, ...);
  * a query is connected: one anchor face(F0) or edge(E0), and every literal
    after it has a variable that occurs before it. The type literals are
    implied by the typed variables and are left out once the query has
    another literal (?- face(F0), surface(F0, plane) is ?- surface(F0, plane));
  * at most max_lits literals besides the anchor and max_vars variables.
Disconnected queries are left out of the search, not out of the answer: their
components share no variable, so a conjunction holds in a part exactly when
each component does, and its frequency is the size of the intersection of
the components' part sets, which the output gives.

Generality is theta-subsumption (no object identity), as in the paper.

The algorithm (Algorithms 1-3): level-wise from the anchors; the candidates of
level d+1 are the refinements (one literal added, the Claudien refinement
operator) of the frequent queries of level d; Warmr-Gen drops a candidate
  (i) that is more specific than an infrequent query: here, when one of its
      generalizations by one literal less is known to be infrequent, or when
      the parts its generating parents share are already fewer than minfreq;
      this only saves evaluations (such a candidate would be found infrequent);
  (ii) that is equivalent to a query in Q_{d+1} or F: here only alphabetic
      variants (same canonical form). The paper also drops candidates that are
      equivalent to a shorter query found before (non-reduced queries such as
      ?- parallel(F0, F1), parallel(F0, F2)). Under theta-subsumption that loses
      frequent queries: ?- parallel(F0, F1), parallel(F0, F2), surface(F1, plane),
      surface(F2, cylinder) is reduced, but every chain of one-literal
      refinements to it passes through a non-reduced query. So non-reduced
      queries are refined like the others and only left out of the answer
      (marked reduced=False). relational/verify_warmr.py checks that the answer
      holds every frequent query of L up to equivalence, with its frequency.
Query extensions (section 3.3): A => B for frequent reduced queries A and A,B
with A a subset of the literals of A,B; confidence frq(A,B) / frq(A).

Condensed output (closed_classes): the reduced queries with the same part set
form a class; per class its closed queries (no strictly more specific query of
L has the same part set) and generators (no strictly more general one has).

Written: OUT/queries.json, OUT/closed.json and OUT/report.md
(--closed-from QUERIES computes closed.json from an earlier run).
"""
import argparse
import json
import time
from collections import defaultdict
from pathlib import Path

from relational import claudien as C

ROOT = Path(__file__).resolve().parent.parent
TYPES = ("face", "edge")


def is_type(lit):
    return lit[0] in TYPES


def strip(body):
    """A query without its type literals (the anchor alone if nothing else)."""
    rest = tuple(l for l in body if not is_type(l))
    return rest if rest else body


def canon(body):
    return C.canonical(strip(body))[0]


def size(q):
    """Literals besides the anchor."""
    return 0 if all(is_type(l) for l in q) else len(q)


def connected(lits):
    if not lits:
        return False
    vs = [set(a for a in l[1] if C.is_var(a)) for l in lits]
    seen, todo = set(vs[0]), list(range(1, len(lits)))
    grew = True
    while todo and grew:
        grew = False
        for k in list(todo):
            if vs[k] & seen:
                seen |= vs[k]
                todo.remove(k)
                grew = True
    return not todo


def children(q, max_lits, max_vars):
    """Canonical refinements of query q (one literal more)."""
    if size(q) >= max_lits:
        return set()
    return {canon(b) for b in C.refinements(q, size(q) + 2 if size(q) == 0 else max_lits, max_vars)}


def parents(q):
    """Canonical generalizations of q by one literal less that are in L."""
    if size(q) <= 1:
        return set()
    out = set()
    for k in range(len(q)):
        rest = q[:k] + q[k + 1:]
        if connected(rest):
            out.add(canon(rest))
    return out


def holds(q, m):
    """?- q has a solution in model m."""
    if size(q) == 0:
        return bool(m.ext[q[0][0]])
    return next(C.iter_subs(C.plan(q, m), m), None) is not None


class Tiny:
    """A query as a model (its variables as constants), for homomorphism tests."""

    def __init__(self, lits):
        self.ext = defaultdict(set)
        for p, args in lits:
            self.ext[p] |= C.variants(p, args)
        self.idx = {}

    index_multi = C.Model.index_multi


def maps_into(q, target):
    """A substitution theta with q theta a subset of target (types kept)."""
    if not target:
        return False
    return next(C.iter_subs(list(q), Tiny(target)), None) is not None


def reduced(q):
    """q is not equivalent to a query with fewer literals (no literal can be
    mapped away, Plotkin's reduction)."""
    if size(q) <= 1:
        return True
    return not any(maps_into(q, q[:k] + q[k + 1:]) for k in range(len(q)))


def popcount(x):
    return bin(x).count("1")


class Serial:
    """Evaluates queries on models held in this process."""

    def __init__(self, models):
        self.models = list(models)

    def __len__(self):
        return len(self.models)

    def __call__(self, items):
        out = []
        for q, upper in items:
            mask = 0
            for i, m in enumerate(self.models):
                if upper >> i & 1 and holds(q, m):
                    mask |= 1 << i
            out.append(mask)
        return out

    def close(self):
        pass


def _worker(conn, parts, idx, rels=()):
    """Grounds its own parts (every jobs-th one) and answers batches of queries
    with masks over the global part indices. rels: the optional relations of
    the parent's language (a spawned process starts with the default one)."""
    extra = [r for r in rels if r not in C.REL]
    if extra:
        C.with_relations(extra)
    models = C.ground([parts[i] for i in idx], jobs=1)
    ms = [(i, models[parts[i]]) for i in idx]
    conn.send("ready")
    while True:
        items = conn.recv()
        if items is None:
            return
        out = []
        for q, upper in items:
            mask = 0
            for i, m in ms:
                if upper >> i & 1 and holds(q, m):
                    mask |= 1 << i
            out.append(mask)
        conn.send(out)


class Parallel:
    """Evaluates queries in jobs processes, each holding a share of the parts
    (interleaved, so the large families are spread). Memory is that of one copy
    of the models. The split changes the time, not the answer."""

    def __init__(self, parts, jobs):
        import multiprocessing as mp
        ctx = mp.get_context("spawn")
        self.n, self.conns, self.procs = len(parts), [], []
        for k in range(jobs):
            a, b = ctx.Pipe()
            pr = ctx.Process(target=_worker, args=(b, list(parts), list(range(k, len(parts), jobs)), tuple(C.REL)),
                             daemon=True)
            pr.start()
            self.conns.append(a)
            self.procs.append(pr)
        for c in self.conns:
            assert c.recv() == "ready"

    def __len__(self):
        return self.n

    def __call__(self, items):
        for c in self.conns:
            c.send(items)
        out = [0] * len(items)
        for c in self.conns:
            for k, mask in enumerate(c.recv()):
                out[k] |= mask
        return out

    def close(self):
        for c in self.conns:
            c.send(None)
        for pr in self.procs:
            pr.join()


def warmr(models, minfreq, max_lits=4, max_vars=4, literal_ii=False, log=print):
    """{canonical query: (level, part mask, reduced)} of the frequent queries,
    and per-level stats. models: list of Model in a fixed order, or an
    evaluator (Serial, Parallel). literal_ii:
    drop non-reduced candidates as the paper's step (ii) does (for the
    verifier; incomplete)."""
    ev = models if isinstance(models, (Serial, Parallel)) else Serial(models)
    allmask = (1 << len(ev)) - 1
    F, I = {}, set()
    level = {}
    for t in TYPES:
        level[((t, (C.PREFIX[t] + "0",)),)] = allmask
    stats = []
    d = 0
    while level:
        t0 = time.time()
        freq_d = {}
        todo = [(q, up) for q, up in level.items() if popcount(up) >= minfreq]
        n_eval = len(todo)
        masks = dict(zip((q for q, _ in todo), ev(todo)))
        for q in level:
            mask = masks.get(q, 0)
            if popcount(mask) >= minfreq:
                freq_d[q] = mask
            else:
                I.add(q)
        for q, mask in freq_d.items():
            F[q] = (d, mask, reduced(q))
        nxt = {}
        n_i = n_ii = 0
        for q, mask in freq_d.items():
            for c in children(q, max_lits, max_vars):
                if c in nxt:
                    nxt[c] &= mask
                    continue
                if c in F:
                    continue
                ps = parents(c)
                if ps & I:                              # (i)
                    n_i += 1
                    I.add(c)
                    continue
                if literal_ii and not reduced(c):       # the paper's (ii) in full
                    n_ii += 1
                    continue
                up = mask
                for p in ps:
                    up &= F[p][1] if p in F else allmask
                nxt[c] = up
        stats.append({"level": d, "candidates": len(level), "evaluated": n_eval,
                      "frequent": len(freq_d), "reduced": sum(F[q][2] for q in freq_d),
                      "pruned_i": n_i, "dropped_ii": n_ii, "seconds": round(time.time() - t0, 1)})
        if log:
            log(f"level {d}: {stats[-1]}")
        level = nxt
        d += 1
    return F, stats


def extensions(F, minconf):
    """Query extensions A => B (A, A+B frequent and reduced, A a subset of the
    literals) with confidence at least minconf: [(A, A+B, conf)]."""
    from itertools import combinations
    red = {q: v for q, v in F.items() if v[2]}
    out = []
    for q, (_, mask, _) in red.items():
        n = popcount(mask)
        if size(q) < 2:
            continue
        for k in range(1, len(q)):
            for sub in combinations(q, k):
                if not connected(sub):
                    continue
                a = canon(sub)
                if a not in red:
                    continue
                conf = n / popcount(red[a][1])
                if conf >= minconf:
                    out.append((a, q, conf))
    return out


def text(q):
    return "?- " + C.conj(q) + "."


# --------------------------------------------------------------------------
#   Closed queries and generators (condensed output)
# --------------------------------------------------------------------------
# Queries with the same part set form a class. In a class, a query is closed
# when no strictly more specific query of L has the same part set, and a
# generator when no strictly more general one does. Under theta-subsumption a
# strict specialization of q within L is reached by merging variables of q and
# then adding literals, and every query on the way is in L (no more literals or
# variables than the end point); by monotonicity all of them have q's part set
# if the end point has. So q is closed iff no chain of immediate
# specializations (one literal added, two variables merged) leads, through
# queries equivalent to q, to a frequent query with q's part set that is not
# equivalent to q. Dually, q is a generator iff no chain of immediate
# generalizations (a literal dropped, a variable split in two, possibly keeping
# a copy of a literal: a merge can collapse two literals) does. F holds every
# frequent query of L (non-reduced ones included), so these are look-ups.

def _valid(lits):
    """In L: distinct arguments per literal, one value per attribute and
    variable, connected."""
    for _, args in lits:
        vs = [a for a in args if C.is_var(a)]
        if len(set(vs)) < len(vs):
            return False
    keys = [(p, args[0]) for p, args in lits if p in C.CONST]
    return len(keys) == len(set(keys)) and connected(lits)


def merges(q):
    """Canonical queries of L from q by merging two variables of one type."""
    vs = C.vars_of(q)
    out = set()
    for i, u in enumerate(vs):
        for v in vs[i + 1:]:
            if C.vtype(u) != C.vtype(v):
                continue
            lits = tuple(dict.fromkeys(C.rename(q, {v: u})))
            if _valid(lits):
                out.add(canon(lits))
    return out


def splits(q, max_vars, max_lits):
    """Canonical queries of L from q by splitting a variable v in two (the inverse
    of a merge): each literal with v keeps v, takes a new variable w, or is
    present both ways (a merge can collapse two literals into one); at least one
    literal has v and one has w."""
    from itertools import product
    vs = C.vars_of(q)
    if len(vs) >= max_vars:
        return set()
    out = set()
    for v in vs:
        t = C.vtype(v)
        w = f"{C.PREFIX[t]}{sum(C.vtype(x) == t for x in vs)}"
        mine = [k for k, (_, args) in enumerate(q) if v in args]
        rest = [l for k, l in enumerate(q) if k not in mine]
        for choice in product((0, 1, 2), repeat=len(mine)):    # 0: v, 1: w, 2: both
            if not any(c != 1 for c in choice) or not any(c != 0 for c in choice):
                continue
            lits = list(rest)
            for k, c in zip(mine, choice):
                p, args = q[k]
                moved = C.norm_lit((p, tuple(w if a == v else a for a in args)))
                lits += [q[k]] if c == 0 else [moved] if c == 1 else [q[k], moved]
            lits = tuple(dict.fromkeys(lits))
            if len(lits) <= max_lits and _valid(lits):
                out.add(canon(lits))
    return out


def _reaches(q, mask, F, step, strict):
    """Some query reached from q by immediate steps (specializations or
    generalizations) through frequent queries equivalent to q is frequent, has
    q's part set and is strictly more specific / general (strict)."""
    seen, todo = {q}, [q]
    while todo:
        x = todo.pop()
        for y in step(x):
            if y in seen or y not in F or F[y][1] != mask:
                continue
            if strict(y):
                return True
            seen.add(y)
            todo.append(y)                          # equivalent to q: go on from it
    return False


def closed_classes(F, max_vars, max_lits, log=print):
    """{part mask: {"queries": [reduced queries], "closed": [...], "generators": [...]}}
    over the reduced frequent queries of F (canonical query: (level, mask, reduced))."""
    children = defaultdict(set)                     # one literal added, from the parents
    for q in F:
        for p in parents(q):
            children[p].add(q)
    classes = defaultdict(lambda: {"queries": [], "closed": [], "generators": []})
    t0 = time.time()
    for n, (q, (_, mask, red)) in enumerate(F.items()):
        if not red:
            continue
        c = classes[mask]
        c["queries"].append(q)
        if size(q) == 0:
            c["generators"].append(q)
            continue
        if not _reaches(q, mask, F, lambda x: children[x] | merges(x), lambda s: not maps_into(s, q)):
            c["closed"].append(q)
        if not _reaches(q, mask, F, lambda x: parents(x) | splits(x, max_vars, max_lits),
                        lambda g: not maps_into(q, g)):
            c["generators"].append(q)
        if log and n % 50000 == 0 and n:
            log(f"  closed classes: {n} queries, {time.time() - t0:.0f}s")
    return dict(classes)


def load_queries(path):
    """F from a queries.json(.gz) of main(): {canonical query: (level, mask, reduced)}."""
    import gzip
    op = gzip.open if str(path).endswith(".gz") else open
    with op(path, "rt") as fh:
        d = json.load(fh)
    F = {tuple((p, tuple(a)) for p, a in r["literals"]): (r["level"], int(r["parts"], 16), r["reduced"])
         for r in d["queries"]}
    return d, F


def write_closed(F, classes, parts, fam_of, out):
    """OUT/closed.json: one record per class (part set), most frequent first."""
    def per_family(mask):
        c = defaultdict(int)
        for i, f in enumerate(fam_of):
            if mask >> i & 1:
                c[f] += 1
        return dict(c)
    recs = []
    for mask, c in sorted(classes.items(), key=lambda kv: (-popcount(kv[0]), kv[0])):
        recs.append({"parts": format(mask, "x"), "frequency": popcount(mask), "per_family": per_family(mask),
                     "queries": len(c["queries"]),
                     "generators": [text(q) for q in sorted(c["generators"], key=lambda q: (len(q), text(q)))],
                     "closed": [text(q) for q in sorted(c["closed"], key=lambda q: (len(q), text(q)))],
                     "generator_literals": sorted(c["generators"], key=lambda q: (len(q), text(q)))})
    (Path(out) / "closed.json").write_text(json.dumps({"parts": parts, "classes": recs}))
    return recs


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--families", default=str(ROOT / "simbench" / "families" / "canon"))
    ap.add_argument("--out", default=str(ROOT / "experimental_results" / "warmr"))
    ap.add_argument("--max-lits", type=int, default=4, help="literals besides the anchor")
    ap.add_argument("--max-vars", type=int, default=4)
    ap.add_argument("--minfreq", type=int, default=10, help="parts (absolute)")
    ap.add_argument("--minconf", type=float, default=0.9)
    ap.add_argument("--jobs", type=int, default=8)
    ap.add_argument("--closed-from", default="",
                    help="only compute OUT/closed.json from an earlier queries.json(.gz)")
    ap.add_argument("--with", dest="with_rels", default="",
                    help="optional relations to add to the language, comma-separated (claudien.EXTRA_REL: between)")
    a = ap.parse_args()
    if a.with_rels:
        C.with_relations(a.with_rels.split(","))
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    if a.closed_from:
        d, F = load_queries(a.closed_from)
        t0 = time.time()
        classes = closed_classes(F, d["settings"]["max_vars"], d["settings"]["max_lits"], log=lambda s: print(s, flush=True))
        fam_of = [Path(p).parent.name for p in d["parts"]]
        recs = write_closed(F, classes, d["parts"], fam_of, out)
        print(f"{len(recs)} classes, {sum(len(c['closed']) for c in classes.values())} closed queries, "
              f"{sum(len(c['generators']) for c in classes.values())} generators, {time.time() - t0:.0f}s")
        return
    fams = {d.name: [str(p) for p in sorted(d.glob("*.pl"))]
            for d in sorted(Path(a.families).iterdir()) if d.is_dir()}
    parts = [p for ps in fams.values() for p in ps]
    fam_of = [f for f, ps in fams.items() for _ in ps]
    t0 = time.time()
    ev = Parallel(parts, a.jobs) if a.jobs > 1 else Serial([C.ground(parts)[p] for p in parts])
    print(f"ground models of {len(parts)} parts: {time.time() - t0:.0f}s", flush=True)
    t0 = time.time()
    F, stats = warmr(ev, a.minfreq, a.max_lits, a.max_vars, log=lambda s: print(s, flush=True))
    ev.close()
    secs = time.time() - t0
    t0 = time.time()
    ext = extensions(F, a.minconf)
    print(f"{len(F)} frequent queries ({sum(v[2] for v in F.values())} reduced), "
          f"{len(ext)} extensions, {secs:.0f}s + {time.time() - t0:.0f}s", flush=True)

    def per_family(mask):
        c = defaultdict(int)
        for i, f in enumerate(fam_of):
            if mask >> i & 1:
                c[f] += 1
        return dict(c)
    records = [{"query": text(q), "literals": q, "level": lev, "frequency": popcount(mask),
                "reduced": red, "per_family": per_family(mask),
                "parts": format(mask, "x")}
               for q, (lev, mask, red) in sorted(F.items(), key=lambda kv: (kv[1][0], text(kv[0])))]
    (out / "queries.json").write_text(json.dumps({
        "settings": vars(a), "stats": stats, "seconds": round(secs, 1),
        "parts": parts, "parts_note": "a query's parts: hex mask, bit i = parts[i]", "families": {f: len(ps) for f, ps in fams.items()},
        "queries": records,
        "extensions": [{"if": text(x), "then": text(y), "confidence": round(c, 4)} for x, y, c in ext]},
        ))
    t0 = time.time()
    classes = closed_classes(F, a.max_vars, a.max_lits, log=lambda s: print(s, flush=True))
    recs = write_closed(F, classes, parts, fam_of, out)
    print(f"{len(recs)} classes (part sets), {sum(len(c['closed']) for c in classes.values())} closed, "
          f"{sum(len(c['generators']) for c in classes.values())} generators, {time.time() - t0:.0f}s", flush=True)
    report(records, fams, stats, ext, a, out)


def report(records, fams, stats, ext, a, out):
    n = sum(len(ps) for ps in fams.values())
    red = [r for r in records if r["reduced"]]
    lines = [f"# Warmr on the families benchmark\n",
             f"Key part(P), {n} parts; queries up to {a.max_lits} literals besides the anchor "
             f"and {a.max_vars} variables; minfreq {a.minfreq} parts. "
             f"{len(records)} frequent queries, {len(red)} of them reduced; "
             f"{len(ext)} query extensions with confidence >= {a.minconf}.\n",
             "| level | candidates | evaluated | frequent | reduced | pruned (i) | s |",
             "|---|---|---|---|---|---|---|"]
    for s in stats:
        lines.append(f"| {s['level']} | {s['candidates']} | {s['evaluated']} | {s['frequent']} | "
                     f"{s['reduced']} | {s['pruned_i']} | {s['seconds']} |")
    lines.append("\n## Per family: reduced queries in every part of the family, rarest elsewhere first\n")
    for f, ps in fams.items():
        k = len(ps)
        own = [r for r in red if r["per_family"].get(f, 0) == k]
        own.sort(key=lambda r: (r["frequency"] - k, r["level"], r["query"]))
        lines.append(f"### {f}\n")
        lines.append(f"{len(own)} reduced queries hold in all {k} parts. The 10 rarest elsewhere:\n")
        lines.append("```prolog")
        for r in own[:10]:
            lines.append(f"{r['query']}\n    % in {r['frequency'] - k} of the {n - k} other parts")
        lines.append("```\n")
    (out / "report.md").write_text("\n".join(lines))


if __name__ == "__main__":
    main()
