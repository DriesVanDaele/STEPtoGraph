"""Neural-SLP similarity between parts, compiled with DeepLog (deeplog env).

    python -m relational.deeplog_sim similarity --rule match [--model M.json] --out S.npy FACTS.pl...
    python -m relational.deeplog_sim train --rule match [--steps 200] [--seed 0] --out M.json
    python -m relational.deeplog_sim explain --model M.json --groups G.json --out E.json
    python -m relational.deeplog_sim show M.json

Phase 2 of the neural-SLP plan. The derivations stay symbolic
(relational/vocabulary.pl by default, see Sources below); one part's pattern instances are generated from the
other's through a learned predicate

    unify(i, j) = [type_i = type_j] prod_k lambda_pk + (1 - lambda_pk) exp(-(u_ik - u_jk)^2 / (2 sigma_pk^2))

(the soft kernel's readable form: lambda_pk how much numeric argument k of
pattern p may be ignored, sigma_pk its tolerance on ln(value)), and the rule
that combines the derivations is a DeepLog formula, compiled to a batched,
differentiable circuit. Two rules:

explains  every instance of A picks an instance of B uniformly and unifies
          with it, independently (non-unifying types get EPS):
              l(A|B) = 1/|A| sum_I log 1/|B| sum_J unify(I, J)
              DeepLog: sum(I): ((sum(J): unify(A,B,I,J)_probability)_logprobability)_real
          sim = (l(A|B) + l(B|A)) / 2. Counts hardly matter: one hole
          explains twenty.

match     a one-to-one alignment: per type, every instance of A is matched
          to a distinct instance of B or left unmatched, and so is every
          instance of B; a matched pair weighs unify(i, j), an unmatched
          instance eps (learned). Z_t(A, B) sums over all partial matchings
          (a permanent, #P-hard): DeepLog compiles, per group shape (n, m),
              expectation(M0..Mn-1): every Mi takes a value in b0..bm-1, ins
                                     and no two Mi take the same bj
          with p(Mi = bj) proportional to unify(i, j) / eps^2 and p(Mi = ins)
          to 1 (exact while n <= 8 and m <= 12, n the smaller side; larger
          groups drop the distinctness clause, a relaxation with the same
          weights). S(A, B) = sum_t log Z_t, and
              sim(A, B) = (S(A, B) - (S(A, A) + S(B, B)) / 2) / ((|A| + |B|) / 2),
          a log-space analogue of cosine normalisation. Counts matter.

Instances: the structural patterns (STRUCT) by default; --patterns all adds
surface and adjacency.

Orbits (--orbits, stored in the model): identical instances of a part (same
type, numeric values equal to 0.1%), typically the copies a circular or linear
pattern makes, are matched as one instance with their multiplicity as an
extra numeric argument (log(1 + n), learned tolerance like any other); the
other values are one copy's. A gear with 40 teeth then differs from one with
20 in counts and tooth size and shape, instead of by 20 teeth worth of
unmatched faces and edges. An orbit without a counterpart costs one eps,
whatever its size. Explanations are expanded back to instances: the copies of
two matched orbits pair up in order (they are interchangeable), and every pair
carries the orbit pair's number. With --count-step the multiplicity also
enters as 10 n: any difference in count then costs about the same (lambda of
that argument), as one design edit does, 20 vs 21 as much as 20 vs 40.

Soft sides (--soft-sides): a face's side and an edge's convexity are signs of
curvature (convex +1, flat or smooth 0, concave -1). Instead of symbols that
split types (surface(sphere, convex) never meets surface(sphere, concave)),
they become numeric arguments with a learned tolerance, appended after the
pattern's own: a bump and a dimple are the same kind of thing with a flipped
sign, and lambda says what the flip costs. Kinds like sphere-convex in
adjacency or pattern arguments are split the same way. A face's edge counts
are then taken relative to its own side (a concave face's convex edges count
as concave), so a flip is charged once, by the sign, not again by the counts.

Size as a cost (--size-cost): measurements (the patterns' real-valued
arguments: area share, radii, gaps, angles) no longer decide which instances
pair, structure does (type, counts, signs, multiplicities). Per type,
    log Z_t = log sum over matchings of the structure weights
              + sum_ij P(i ~ j) log size(i, j),
P the pairing marginals under the structure weights: a feature that grew
pairs with its counterpart and pays for the change, as an edit substitutes
rather than deletes and inserts. The size factor is floored at eps
(eps + (1 - eps) size): changing a feature's measurements never costs more
than removing the feature.

Joint matching (--joint, needs --orbits): an edge pair also needs its faces
to pair. Edges are refined by the faces they join (an adjacency orbit holds
the edges between the same two face orbits, one Weisfeiler-Lehman step), and
an edge pair's structure weight is multiplied by eps + (1 - eps) c, c the
probability that its two face orbits pair with the other's two, from the
face (surface) matching of the same two parts (taken as given, like the size
marginals: exact values, constant in the gradient). Score and explanation use
the same terms; the explanation shows the most likely joint pairing.

Best matching (--best): per type, the score of the best partial one-to-one
matching instead of the sum over all of them,
    log Z_t = (n + m) log eps + max over matchings sum_(i~j) log(unify(i, j) / eps^2),
exact at any size (a linear assignment), where the sum needs the relaxation
above n <= 8, m <= 12 that drops distinctness (one instance then counts as
matched by all its look-alikes). Without the sum over matchings, the number of
equally good matchings no longer adds to the score. The "marginals" become the
0/1 choice: under --size-cost a chosen pair pays its size factor, under --joint
an edge pair needs its faces to be paired in the best face matching.

Sources (--sources, stored in the model): the programs whose instances are
matched, relational.kernel.derive's: vocabulary (default: the frozen
vocabulary, faces with their hand-written context, edges, hand-written
patterns), entities (the plain description of faces and edges: surface type,
side and area share; adjacency), patterns (the hand-written patterns, the
face context as an instance of its own, face_context). entities + patterns
is the vocabulary with the context apart from the face.

Roles (--roles FILE, stored in the model): the output of
relational/attach_measures.pl --roles, per mined pattern, role and entity
the number of instances in which the face or edge plays that role. Each
face's surface instance and each edge's adjacency instance gets one extra
value per role of its type, log(1 + count), as structure (not a
measurement): the patterns describe the entities the matcher aligns, as the
hand-written face context does in the vocabulary, instead of being matched
as instances of their own. With --role-measures (stored too) each role also
brings the means of the pattern's values over the entity's instances in that
role, as measurements (charged by the size term, as an instance's): roles
then say how, not only how often, an entity takes part in a pattern. With
--role-counts-measured (stored too) the counts are measurements as well:
they are charged by the size term and no longer decide which rows pair.
--role-encoding (stored too): count (default, log(1 + instances) as above),
presence (whether the entity takes part, as structure, and log(1 + instances)
as a measurement: a count that grows with the design, e.g. a shaft's number
of steps, then costs gradually instead of splitting the pairing), fraction
(instances over the part's entities of the type, as structure).
--role-values (stored too; with --role-measures, on attach_measures.pl
--role-values output): instead of a summary, each role's whole list of
values (one row per instance) is compared by a nested match (nested_size):
the best non-crossing alignment of the two sorted lists, aligned values
charged by the columns' unify factors, a value without partner by the
factor's floor lambda.
An
entity without the role, or a value undefined in its instances, gets the
floor value (log 1e-4) that every such entity shares.

Attached patterns (--instances FILE, stored in the model; --no-base to leave
out the sources' instances): the output of relational/attach_measures.pl,
the instances of mined patterns with the measurements their literals leave
free, become pattern types like any other (one per pattern id, its values
the measurements). A grouped line (*N) enters orbits as N identical
instances. An undefined measurement (none) is the value 0 with a type of its
own (none@k), so that it only meets other undefined ones. Explanations show
such a group as one instance.

Correspondence in explanations (joint): faces and edges pair under one
objective, the score's own pair terms: choose a one-to-one face pairing that
maximises
    sum over paired faces of gain(f, f')
  + sum over edges whose two faces are paired with the two faces of an edge
    of the other part of gain(e, e'),
gain = log(structure / eps^2) + log(eps + (1 - eps) size), the contribution a
pair makes to log Z. Edges pair only along with their faces, so the face and
edge correspondences agree. This is a quadratic assignment; it is solved by
iterating: the per-face optimum first, then repeatedly the assignment in which
each face pair also earns the edges it would preserve, given the current
pairing of the neighbours, keeping the best objective. Exact ties (identical
copies) are broken by position (centroids relative to the part's centre, over
L). Other pattern types pair their copies by position.
"""

import argparse
import json
import math
import re
from collections import Counter, defaultdict
from pathlib import Path

import numpy as np
import torch

from relational.kernel import derive, kind_of

torch.set_default_dtype(torch.float64)

STRUCT = ["hole", "boss", "hole_end", "fillet", "bevel", "coaxial", "family",
          "circular_pattern", "linear_pattern", "plane_gap", "shells", "body"]
EPS = 1e-3                    # explains: probability that a non-unifying derivation succeeds
EXACT = (8, 12)               # match: exact while smaller group <= 8 and larger <= 12
ORBIT_DIGITS = 3              # orbits: copies agree on ln(value) to this many decimals
SIGN = {"convex": 1.0, "smooth": 0.0, "none": 0.0, "concave": -1.0}   # soft sides
# argument names of the entity rows, for the column labels of explanations (Parts.columns)
ARG_NAMES = {"surface": ["kind", "side", "area share", "convex edges", "concave edges", "smooth edges",
                         "curved neighbours"],
             "adjacency": ["face kind", "face kind", "convexity"],
             "face_context": ["side", "convex edges", "concave edges", "smooth edges", "curved neighbours"]}
KIND = re.compile(r"([a-z_]+)-(convex|concave|none)")
PARTS_OPTIONS = ("orbits", "count_step", "soft_sides", "size_cost", "joint", "best")
REPO = Path(__file__).resolve().parent.parent


def numeric(a):
    k = kind_of(a)
    if k == "int":
        return math.log1p(int(a))
    if k == "real":
        return math.log(max(float(a), 1e-4))
    return None


# --------------------------------------------------------------------------
#   Instances
# --------------------------------------------------------------------------

class Parts:
    """Pattern instances of a list of parts as padded tensors.
    tok[p, r] = (type id, pattern id, number of values, values...).
    members[p][r]: the positions in derive()'s list that row r stands for (one,
    or an orbit's copies)."""

    def __init__(self, fact_files, patterns=STRUCT, vocab=None, orbits=False, count_step=False, soft_sides=False,
                 size_cost=False, joint=False, best=False, instances=None, base=True, sources=None, roles=None,
                 role_measures=False, role_columns=None, role_counts_measured=False, role_encoding="count",
                 role_values=False):
        sources = ("vocabulary",) if sources is None else tuple(sources)
        derived = self.load_derived(fact_files, sources if base else (), instances)
        role_of, face_roles, edge_roles, width = self.load_roles(fact_files, roles, role_columns)
        # the role columns, kept in the model: parts read later (similarity, explain) get the
        # training's columns, so that each column's learned lambda and sigma stay with its role
        self.role_columns = {"face": face_roles, "edge": edge_roles, "width": width} if roles else None
        rows = []
        self.members = []
        self.size_cost = size_cost
        self.joint = joint
        self.best = best
        self.links = []                        # per part: {adjacency row: (surface row, surface row)}
        self.columns = {}                      # pattern -> label of each value column (as built)
        assert orbits or not joint, "--joint needs --orbits"
        self.support = [[sup for _, sup, _, _ in derived[str(f)]] for f in fact_files]
        self.fact_files = [str(f) for f in fact_files]
        self.list_table = {((), ()): 0} if role_values else None   # (role, value rows) -> list id (0: empty)
        layout = {}                            # (name, sym) -> [[value positions of one role's lists]]
        for f in fact_files:
            inst, pos, mult = [], [], []
            ents = role_of.get(str(f), {})
            n_of = Counter(d[0] for d, _, _, attached in derived[str(f)] if not attached)   # entities per type
            for q, (d, dsup, n, attached) in enumerate(derived[str(f)]):
                name, args = d[0], d[1:]
                if not attached and patterns is not None and name not in patterns:
                    continue
                if attached:                   # an undefined measurement: value 0, and a type of its own
                    undefined = tuple(f"none@{k}" for k, a in enumerate(args) if a == "none")
                    args = tuple("0.0" if a == "none" else a for a in args)
                if name == "face_context" and soft_sides:
                    # the context as its own instance (sources without vocabulary): edge counts
                    # relative to the face's own side, as surface's context was; the side itself
                    # is charged by the face's surface instance, not again here
                    side, args = args[0], args[1:]
                    if side == "concave":
                        args = (args[1], args[0]) + tuple(args[2:])
                vals = [round(v, 6) for v in (numeric(a) for a in args) if v is not None]
                meas = [kind_of(a) == "real" for a in args if numeric(a) is not None]
                an = ARG_NAMES.get(name, []) if not attached else []
                if name == "face_context" and soft_sides:
                    an = an[1:]
                arg_label = lambda k: an[k] if k < len(an) else f"argument {k + 1}"   # noqa: E731
                cols = [arg_label(k) for k, a in enumerate(args) if numeric(a) is not None]
                sign_cols = []
                sym, signs = [], []
                for a in (a for a in args if kind_of(a) == "sym"):
                    k = KIND.fullmatch(a) if soft_sides else None
                    if soft_sides and a in SIGN:
                        signs.append(SIGN[a])
                        sign_cols.append(f"sign of {arg_label(args.index(a))}")
                    elif k:
                        sym.append(k[1])
                        signs.append(SIGN[k[2]])
                        sign_cols.append(f"sign of {arg_label(args.index(a))}")
                    else:
                        sym.append(a)
                if attached:
                    sym.extend(undefined)
                if soft_sides and name == "surface" and signs and signs[0] < 0 and len(vals) >= 3:
                    vals[1], vals[2] = vals[2], vals[1]          # edge counts (vocabulary's surface) relative to the side
                if soft_sides and name in ("surface", "face_context") and len(cols) >= 3:
                    k0 = 1 if name == "surface" else 0
                    cols[k0:k0 + 2] = ["edges convex relative to the face's side",
                                       "edges concave relative to the face's side"]
                if roles and not attached and name in ("surface", "adjacency") and dsup:
                    # the entity's roles in the mined patterns: log(1 + instances it takes part in)
                    names = face_roles if name == "surface" else edge_roles
                    have = ents.get(dsup[0], {})
                    cnt = [have.get(r, (0, []))[0] for r in names]
                    if role_encoding == "presence":
                        # whether the entity takes part (structure: decides the pairing) and how
                        # often (a measurement: charged by the size term, never a veto)
                        vals = vals + [float(c > 0) for c in cnt] + [round(math.log1p(c), 6) for c in cnt]
                        meas = meas + [False] * len(names) + [True] * len(names)
                        cols = cols + [f"role {r}: takes part" for r in names] + \
                            [f"role {r}: log(1 + instances)" for r in names]
                    elif role_encoding == "fraction":
                        # instances over the part's entities of this type (scale free in number)
                        tot = max(n_of[name], 1)
                        vals = vals + [round(c / tot, 6) for c in cnt]
                        meas = meas + [role_counts_measured] * len(names)
                        cols = cols + [f"role {r}: instances / entities of the part" for r in names]
                    else:
                        vals = vals + [round(math.log1p(c), 6) for c in cnt]
                        meas = meas + [role_counts_measured] * len(names)
                        cols = cols + [f"role {r}: instances" for r in names]
                    if role_measures and role_values:
                        # all the pattern's values over those instances (one row per instance, sorted on
                        # the first value), as a list compared by the nested match (nested_size): one
                        # placeholder value per column, holding the list's id
                        groups = []
                        for r in names:
                            if not width[r]:
                                continue
                            ms = have.get(r, (0, []))[1]
                            cols_ = [m.split(";") for m in ms] if ms else []
                            rows_ = tuple(zip(*[[math.log(max(float(x), 1e-4)) if x != "none" else math.log(1e-4)
                                                 for x in c] for c in cols_])) if cols_ else ()
                            key = (r, tuple(tuple(round(v, 6) for v in row) for row in rows_)) if rows_ else ((), ())
                            lid = self.list_table.setdefault(key, len(self.list_table))
                            groups.append(list(range(len(vals), len(vals) + width[r])))
                            vals += [float(lid)] * width[r]
                            meas += [True] * width[r]
                            cols += [f"role {r}: values {j + 1} (nested match)" for j in range(width[r])]
                        layout[(name, tuple(sym))] = groups
                    elif role_measures:
                        # and the means of the pattern's values over those instances, as measurements
                        # (a role the entity lacks, or a value undefined there: the floor, log 1e-4)
                        for r in names:
                            ms = have.get(r, (0, []))[1]
                            ms = ms + ["none"] * (width[r] - len(ms))
                            vals += [round(math.log(max(float(m), 1e-4)) if m != "none" else math.log(1e-4), 6)
                                     for m in ms]
                            meas += [True] * width[r]
                            cols += [f"role {r}: mean value {j + 1}" for j in range(width[r])]
                if name not in self.columns:
                    self.columns[name] = cols + sign_cols + (["copies: log(1 + n)"] + (["copies: 10 n"] if count_step else [])
                                                             if orbits else [])
                copies = 1 if orbits else n
                for _ in range(copies):
                    inst.append((name, tuple(sym), vals + signs, meas + [False] * len(signs)))
                    pos.append([q])
                    mult.append(n if orbits else 1)
            sup = self.support[len(rows)]
            extra = self.edge_faces(inst, pos, sup) if joint else None
            if orbits:
                inst, pos = self.orbits(inst, pos, count_step, extra, mult)
            if joint:
                self.links.append(self.link_rows(inst, pos, sup, extra))
            rows.append(inst)
            self.members.append(pos)
        self.patterns = sorted({n for r in rows for n, _, _, _ in r} | set(vocab or []))
        pid = {p: k for k, p in enumerate(self.patterns)}
        types = {}
        self.arity = max([len(v) for r in rows for _, _, v, _ in r] + [1])
        self.n = len(rows)
        self.maxn = max([len(r) for r in rows] + [1])
        self.tok = torch.zeros(self.n, self.maxn, 3 + self.arity)
        self.meas = torch.zeros(self.n, self.maxn, self.arity, dtype=torch.bool)   # measurement arguments
        self.count = torch.zeros(self.n, dtype=torch.long)
        self.groups = []                       # per part: {type id: LongTensor of rows}
        for p, r in enumerate(rows):
            g = defaultdict(list)
            for k, (name, sym, vals, meas) in enumerate(r):
                t = types.setdefault((name, sym), len(types))
                self.tok[p, k, :3 + len(vals)] = torch.tensor([t, pid[name], len(vals)] + vals)
                self.meas[p, k, :len(meas)] = torch.tensor(meas, dtype=torch.bool)
                g[t].append(k)
            self.count[p] = len(r)
            self.groups.append({t: torch.tensor(v) for t, v in g.items()})
        self.types = types
        self.type_key = {t: k for k, t in types.items()}
        self.list_groups = {}                  # type id -> [[value columns of one role's lists]]
        if role_values:
            for (name, sym), t in types.items():
                if layout.get((name, sym)):
                    self.list_groups[t] = layout[(name, sym)]
            rows_of = sorted(self.list_table.items(), key=lambda x: x[1])
            L = max([len(k[1]) for k, _ in rows_of] + [1])
            w = max([len(k[1][0]) for k, _ in rows_of if k[1]] + [1])
            self.lists = torch.zeros(len(rows_of), L, w)
            self.list_len = torch.zeros(len(rows_of), dtype=torch.long)
            for (_, rws), i in rows_of:
                if rws:
                    self.lists[i, :len(rws), :len(rws[0])] = torch.tensor(rws)
                    self.list_len[i] = len(rws)

    @staticmethod
    def load_roles(fact_files, roles, columns=None):
        """attach_measures.pl --roles output -> ({file: {entity: {role: (count, means)}}},
        face role names, edge role names, {role: number of means}), the names sorted: a
        fixed order of extra values. columns ({"face", "edge", "width"}, as a trained model
        stores them): use those role columns instead of the roles found in these files; a
        role the files lack counts 0, a role the columns lack is left out (it has no
        learned parameters)."""
        if not roles:
            return {}, [], [], {}
        from relational.kernel import parse_instances
        raw = parse_instances(Path(roles).read_text(), support=True)
        raw = {str(Path(k).resolve()): v for k, v in raw.items()}
        out, fr, er, width = {}, set(), set(), {}
        for f in fact_files:
            key = str(Path(f).resolve())
            assert key in raw, f"{f} has no entry in {roles}"
            ent = {}
            for d, sup in raw[key]:
                ent.setdefault(sup[0], {})[d[0]] = (int(d[1]), list(d[2:]))
                width[d[0]] = max(width.get(d[0], 0), len(d) - 2)
                (fr if sup[0].startswith("f") else er).add(d[0])
            out[str(f)] = ent
        if columns:
            return out, list(columns["face"]), list(columns["edge"]), dict(columns["width"])
        return out, sorted(fr), sorted(er), width

    @staticmethod
    def load_derived(fact_files, sources, instances):
        """{fact file: [(instance, support, count, attached)]}: the instances of the source
        programs (relational.kernel.derive: vocabulary, entities, patterns) followed by
        those of an attach_measures.pl output file (instances, grouped lines with *N kept
        as one entry with count N)."""
        files = [str(f) for f in fact_files]
        out = {f: [] for f in files}
        if sources:
            for f, lst in derive(files, support=True, programs=sources).items():
                out[f] = [(d, sup, 1, False) for d, sup in lst]
        if instances:
            from relational.kernel import parse_instances
            att = parse_instances(Path(instances).read_text(), support=True, counts=True)
            att = {str(Path(k).resolve()): v for k, v in att.items()}
            for f in files:
                key = str(Path(f).resolve())
                assert key in att, f"{f} has no entry in {instances}"
                out[f] += [(d, sup, n, True) for d, sup, n in att[key]]
        return out

    @staticmethod
    def face_key(sym, vals):
        return (sym, tuple(round(v, ORBIT_DIGITS) for v in vals))

    @staticmethod
    def edge_faces(inst, pos, sup):
        """joint: {derive pos of an adjacency instance: its two faces' orbit keys, sorted}."""
        fkey = {sup[q][0]: Parts.face_key(sym, vals) for (name, sym, vals, _), (q,) in zip(inst, pos) if name == "surface"}
        out = {}
        for (name, *_), (q,) in zip(inst, pos):
            fs = [n for n in sup[q] if n.startswith("f")]
            if name == "adjacency" and len(fs) == 2 and all(f in fkey for f in fs):
                out[q] = tuple(sorted((fkey[fs[0]], fkey[fs[1]])))
        return out

    @staticmethod
    def link_rows(inst, pos, sup, extra):
        """joint: {adjacency row: (surface row, surface row)} after orbits."""
        face_row = {sup[q][0]: r for r, ((name, *_), qs) in enumerate(zip(inst, pos)) if name == "surface" for q in qs}
        out = {}
        for r, ((name, *_), qs) in enumerate(zip(inst, pos)):
            if name == "adjacency" and qs[0] in extra:
                fs = [n for n in sup[qs[0]] if n.startswith("f")]
                out[r] = (face_row[fs[0]], face_row[fs[1]])
        return out

    @staticmethod
    def orbits(inst, pos, count_step=False, extra=None, mult=None):
        """Identical instances -> one, with log(1 + n) (and 10 n) appended to its values;
        with extra ({derive pos: key}) instances also agree on their extra key; mult: how
        many identical instances each entry stands for (default 1)."""
        groups = {}
        for i, ((name, sym, vals, meas), q) in enumerate(zip(inst, pos)):
            key = (name, sym, tuple(round(v, ORBIT_DIGITS) for v in vals), (extra or {}).get(q[0]))
            groups.setdefault(key, ([], [], meas, [0]))
            groups[key][0].append(vals)
            groups[key][1].extend(q)
            groups[key][3][0] += mult[i] if mult else 1
        out, members = [], []
        for (name, sym, _, _), (vs, qs, meas, (n,)) in groups.items():
            vals = list(vs[0])
            counts = [round(math.log1p(n), 6)] + ([10.0 * n] if count_step else [])
            out.append((name, sym, vals + counts, meas + [False] * len(counts)))
            members.append(qs)
        return out, members

    def positions(self, p):
        """Instance position of part p (derive() position -> 3-vector or None): the
        mean centroid of its supporting faces, relative to the part's centre, over L."""
        cen, L = {}, 1.0
        for line in Path(self.fact_files[p]).read_text().splitlines():
            m = re.match(r"attr\((\w+), centroid, v\(([^,]+),([^,]+),([^)]+)\)\)\.", line)
            if m:
                cen[m[1]] = np.array([float(m[2]), float(m[3]), float(m[4])])
            elif line.startswith("meta(scale_L,"):
                L = float(line[len("meta(scale_L,"):].rstrip(").")) or 1.0
        out = []
        for sup in self.support[p]:
            xs = [cen[n] for n in sup if n in cen]
            out.append(np.mean(xs, 0) / L if xs else None)
        return out


# --------------------------------------------------------------------------
#   The neural predicate
# --------------------------------------------------------------------------

class Unify(torch.nn.Module):
    def __init__(self, patterns, arity, lam=0.5, sig=0.3, eps=0.1):
        super().__init__()
        self.patterns = list(patterns)
        self.lam = torch.nn.Parameter(torch.full((len(patterns), arity), math.log(lam / (1 - lam))))
        self.sig = torch.nn.Parameter(torch.full((len(patterns), arity), math.log(sig)))
        self.log_eps = torch.nn.Parameter(torch.tensor(math.log(eps)))
        self.log_tau = torch.nn.Parameter(torch.tensor(math.log(0.5)))

    def factors(self, x, j):
        """Per-argument unify factors for rows x, j of one type: (..., arity), 1 past the values."""
        p = x[..., 1].long()
        a = self.lam.shape[1]
        lam, sig = torch.sigmoid(self.lam[p]), torch.exp(self.sig[p])
        f = lam + (1 - lam) * torch.exp(-(x[..., 3:3 + a] - j[..., 3:3 + a]) ** 2 / (2 * sig ** 2))
        k = torch.arange(a) < x[..., 2:3]
        return torch.where(k, f, torch.ones_like(f))

    def forward(self, x, j):
        """unify for rows x, j (..., 3 + arity) -> (...); 0 across types."""
        same = (x[..., 0] == j[..., 0]).double()
        return same * self.factors(x, j).prod(-1)

    def describe(self):
        out = {}
        for k, p in enumerate(self.patterns):
            out[p] = {"lambda": torch.sigmoid(self.lam[k]).tolist(), "sigma": torch.exp(self.sig[k]).tolist()}
        return {"eps": math.exp(self.log_eps.item()), "tau": math.exp(self.log_tau.item()), "patterns": out}

    def save(self, path, extra=None):
        state = {k: v.detach().tolist() for k, v in self.state_dict().items()}
        Path(path).write_text(json.dumps({"patterns": self.patterns, "state": state,
                                          "readable": self.describe(), **(extra or {})}, indent=1))


def load_model(path):
    d = json.loads(Path(path).read_text())
    st = {k: torch.tensor(v) for k, v in d["state"].items()}
    m = Unify(d["patterns"], st["lam"].shape[1])
    m.load_state_dict(st)
    return m, d


def fit_model(model, parts):
    """A model over parts.patterns / parts.arity, taking known patterns' values from model."""
    m = Unify(parts.patterns, parts.arity)
    if model is not None:
        with torch.no_grad():
            for k, p in enumerate(parts.patterns):
                if p in model.patterns:
                    q = model.patterns.index(p)
                    a = min(parts.arity, model.lam.shape[1])
                    m.lam[k, :a] = model.lam[q, :a]
                    m.sig[k, :a] = model.sig[q, :a]
            m.log_eps.copy_(model.log_eps)
            m.log_tau.copy_(model.log_tau)
    return m


# --------------------------------------------------------------------------
#   DeepLog circuits
# --------------------------------------------------------------------------

_CIRCUITS = {}


def _log_to_real(input_shape):
    from functools import partial
    from deeplog.formula.circuit_node import cast_name
    from deeplog.formula.lowering.transform_cast import _StructureCast
    from deeplog.shape import map_shape
    return _StructureCast(lambda x: x, input_shape, map_shape(partial(cast_name, "real"), input_shape))


def explains_circuit(slots):
    """Module (pair weights (B, slots*slots)) -> sum_I log sum_J w[I, J]."""
    key = ("explains", slots)
    if key not in _CIRCUITS:
        from deeplog import Compiler, Domain, Predicate, SymTensor, parse_formula_to_module, reshape
        from deeplog.formula.lowering.default_builders import default_transformation_builders

        class Weight(Predicate):
            """w(R, I, J): column I*slots+J of the weight row R."""
            def __init__(self, atoms):
                s = Domain.of_tensor(torch.arange(slots))
                super().__init__(atoms, (Domain.of_values(), s, s))

            def forward_predicate(self, r, i, j):
                return _ROWS[r.long(), i.long() * slots + j.long()]

        comp = Compiler(atom_builders={("w", 3, "probability"): Weight},
                        transformation_builders={**default_transformation_builders,
                                                 ("logprobability", "real"): _log_to_real})
        _CIRCUITS[key] = reshape(parse_formula_to_module(
            "sum(I): ((sum(J): w(R,I,J)_probability)_logprobability)_real", compiler=comp),
            input=SymTensor(["R"]))
    return _CIRCUITS[key]


_ROWS = None


def run_explains(w):
    """sum_I log sum_J w[b, I, J] for a batch of padded (slots x slots) weights, via DeepLog."""
    global _ROWS
    slots = w.shape[1]
    _ROWS = w.reshape(len(w), -1)
    try:
        return explains_circuit(slots)(torch.arange(len(w), dtype=torch.float64)[:, None]).reshape(-1)
    finally:
        _ROWS = None


def match_circuit(n, m):
    """Module (B, n*(m+1)) weights -> sum over partial one-to-one matchings."""
    key = ("match", n, m)
    if key not in _CIRCUITS:
        from deeplog import Compiler, Domain, SymTensor, parse_formula_to_module, reshape
        vals = [f"b{j}" for j in range(m)] + ["ins"]
        M = [f"M{i}" for i in range(n)]
        some = " and ".join("(" + " or ".join(f"=({v},{x})_boolean" for x in vals) + ")" for v in M)
        distinct = [f"not (=({M[a]},b{j})_boolean and =({M[c]},b{j})_boolean)"
                    for a in range(n) for c in range(a + 1, n) for j in range(m)]
        body = " and ".join([some] + distinct)
        comp = Compiler(variables={(v,): Domain.of(vals) for v in M})
        _CIRCUITS[key] = reshape(parse_formula_to_module(f"expectation({', '.join(M)}): {body}", compiler=comp),
                                 input=SymTensor([f"{v.lower()}({x}) _ probability" for v in M for x in vals]))
    return _CIRCUITS[key]


# --------------------------------------------------------------------------
#   Rules
# --------------------------------------------------------------------------

def explains_loglik(model, parts, ia, ib):
    """l(A|B) for index tensors ia, ib, through the DeepLog explains circuit
    (parts are bucketed by padded size: one compiled module per bucket)."""
    na, nb = parts.count[ia].double(), parts.count[ib].double()
    need = torch.maximum(parts.count[ia], parts.count[ib])
    S = torch.zeros(len(ia))
    lo = 0
    for s in sorted({b for b in (8, 16, 32, 64, 128, 256, 512) if b < parts.maxn} | {parts.maxn}):
        sel_all = ((need <= s) & (need > lo)).nonzero().reshape(-1)
        lo = s
        chunk = max(1, 4_000_000 // (s * s))                    # bound the padded (B, s, s) tensors
        for c in range(0, len(sel_all), chunk):
            sel = sel_all[c:c + chunk]
            ta, tb = parts.tok[ia[sel], :s], parts.tok[ib[sel], :s]
            u = EPS + (1 - EPS) * model(ta[:, :, None], tb[:, None, :])       # (B, s, s)
            vi = torch.arange(s)[None, :] < parts.count[ia[sel]][:, None]
            vj = torch.arange(s)[None, :] < parts.count[ib[sel]][:, None]
            u = torch.where(vj[:, None, :], u, torch.zeros_like(u))
            u = torch.where(vi[:, :, None], u, (torch.arange(s) == 0).double()[None, None, :].expand_as(u))
            S = S.index_put((sel,), run_explains(u))
    out = (S - na * torch.log(nb.clamp(min=1))) / na.clamp(min=1)
    out = torch.where(na == 0, torch.where(nb == 0, 0.0, math.log(EPS)), out)
    return torch.where((nb == 0) & (na > 0), torch.full_like(out, math.log(EPS)), out)


def explains_sim(model, parts, idx):
    idx = torch.as_tensor(idx)
    n = len(idx)
    ia, ib = idx.repeat_interleave(n), idx.repeat(n)
    L = explains_loglik(model, parts, ia, ib).reshape(n, n)
    return (L + L.T) / 2


def structure_size(model, parts, xa, xb, meas, groups=None):
    """Unify of all pairs of rows xa (..., n, F), xb (..., m, F) of one type, split
    into (structure, size) when parts.size_cost (size None otherwise). groups: the
    type's list columns (--role-values), compared by nested_size instead."""
    f = model.factors(xa[..., :, None, :], xb[..., None, :, :])            # (..., n, m, arity)
    nested = None
    if groups:
        cols = [c for g in groups for c in g]
        keep = torch.ones(f.shape[-1], dtype=torch.bool)
        keep[cols] = False
        f = torch.where(keep, f, torch.ones_like(f))
        nested = torch.exp(sum(nested_size(model, parts, xa, xb, g) for g in groups))
    if not parts.size_cost:
        return f.prod(-1) * (nested if nested is not None else 1.0), None
    mk = meas[..., :, None, :]
    size = torch.where(mk, f, torch.ones_like(f)).prod(-1)
    return torch.where(mk, torch.ones_like(f), f).prod(-1), size * nested if nested is not None else size


NEG = -1e9


def nested_size(model, parts, xa, xb, cols):
    """The nested match of one role's value lists (--role-values), log of a factor in
    (0, 1] per pair of rows xa (B, n, F), xb (B, m, F): the best non-crossing alignment
    of the two lists (each sorted on its first value), an aligned pair of values
    weighing the columns' unify factors lambda + (1 - lambda) exp(-d^2 / 2 sigma^2),
    a value left without a partner the factors' floor lambda, as a value unlike any
    other. Identical lists weigh 1; a list one value longer than an otherwise
    identical one, lambda. Exact: dynamic programming over the rows of the first
    list, each step a cumulative maximum over the second's."""
    c0 = cols[0]
    ia = xa[..., 3 + c0].long()                                             # (B, n) list ids
    ib = xb[..., 3 + c0].long()
    p = xa[:, 0, 1].long()                                                  # (B,) pattern (one per batch item)
    lam = torch.sigmoid(model.lam[p][:, cols])                              # (B, w)
    sig = torch.exp(model.sig[p][:, cols])
    la, lb = parts.list_len[ia], parts.list_len[ib]                         # (B, n), (B, m)
    La, Lb = max(int(la.max()), 1), max(int(lb.max()), 1)
    w = len(cols)
    A = parts.lists[ia][..., :La, :w]                                       # (B, n, La, w)
    Bv = parts.lists[ib][..., :Lb, :w]                                      # (B, m, Lb, w)
    log_floor = torch.log(lam).sum(-1)                                      # (B,)
    lam_, sig_ = lam[:, None, None, None, None, :], sig[:, None, None, None, None, :]
    d = A[:, :, None, :, None, :] - Bv[:, None, :, None, :, :]              # (B, n, m, La, Lb, w)
    g = torch.log(lam_ + (1 - lam_) * torch.exp(-d ** 2 / (2 * sig_ ** 2))).sum(-1) \
        - 2 * log_floor[:, None, None, None, None]                          # gain of aligning over leaving both
    ok = (torch.arange(La)[None, None, :] < la[..., None])[:, :, None, :, None] & \
         (torch.arange(Lb)[None, None, :] < lb[..., None])[:, None, :, None, :]
    g = torch.where(ok, g, torch.full_like(g, NEG))
    D = torch.zeros(g.shape[:3] + (Lb + 1,))                                # best gain, first i rows x first j
    for i in range(La):
        E = torch.cat([D[..., :1], torch.maximum(D[..., 1:], D[..., :-1] + g[..., i, :])], -1)
        D = torch.cummax(E, -1)[0]
    unmatched = (la[:, :, None] + lb[:, None, :]).to(D.dtype)
    return unmatched * log_floor[:, None, None] + D[..., -1]


def logz_matchings(lv, n, m):
    """log sum over partial one-to-one matchings, pair weights exp(lv) (B, n, m),
    an unmatched row weighing 1 (exact while small, else distinctness dropped)."""
    v = torch.exp(lv)
    if n <= EXACT[0] and m <= EXACT[1]:
        denom = 1 + v.sum(2, keepdim=True)                                  # per-row normaliser
        w = torch.cat([v, torch.ones(len(lv), n, 1)], 2) / denom
        return torch.log(denom).sum((1, 2)) + torch.log(match_circuit(n, m)(w.reshape(len(lv), -1)).reshape(-1))
    return torch.log1p(v.sum(2)).sum(1)


def best_matching(lv):
    """The best partial one-to-one matching of a batch (B, n, m) of pair gains lv (an
    unmatched row gains 0): (sum of the chosen gains (B,), 0/1 choice (B, n, m)).
    Exact at any size (linear assignment); the gradient flows through the chosen pairs."""
    from scipy.optimize import linear_sum_assignment
    g = lv.detach().cpu().numpy()
    pick = np.zeros(g.shape)
    for k in range(len(g)):
        rows, cols = linear_sum_assignment(np.maximum(g[k], 0.0), maximize=True)
        keep = g[k][rows, cols] > 0
        pick[k, rows[keep], cols[keep]] = 1.0
    pick = torch.tensor(pick)
    return (lv * pick).sum((1, 2)), pick


def oriented(fm, flip):
    return {(y, x): v for (x, y), v in fm.items()} if flip else fm


def type_logz(lv, size, n, m, log_eps, create_graph, want_marg=False, best=False):
    """log Z_t for a batch (B, n, m) of log structure weights lv (= log unify / eps^2),
    plus, with size, sum_ij P(i ~ j) log size(i, j). Returns (log Z, marginals).
    The marginals are exact but enter the gradient as constants (the compiled
    circuit has no second derivative), as in EM: training moves the size
    tolerances given the pairing, and the structure weights through log Z.
    With best (--best), the score of the best matching instead of the sum over
    matchings, and its 0/1 choice in place of the marginals."""
    if best:
        with torch.enable_grad():
            s, marg = best_matching(lv)
            lz = (n + m) * log_eps + s
        if size is not None:
            eps = torch.exp(log_eps)
            lz = lz + (marg * torch.log(eps + (1 - eps) * size)).sum((1, 2))
        return lz, marg
    with torch.enable_grad():
        lz = (n + m) * log_eps + logz_matchings(lv, n, m)
        marg = None
        if size is not None or not create_graph or want_marg:
            marg, = torch.autograd.grad(lz.sum(), lv, retain_graph=create_graph)
            marg = marg.detach()
    if size is not None:                        # a change never costs more than a removal (eps)
        eps = torch.exp(log_eps)
        lz = lz + (marg * torch.log(eps + (1 - eps) * size)).sum((1, 2))
    return lz, marg


def consistency(parts, a, b, ra, rb, fm):
    """joint: c (len(ra), len(rb)) for adjacency rows ra of part a and rb of part b: the
    probability that their two face orbits pair with each other's, from the face
    marginals fm {(face row of a, face row of b): P}."""
    c = np.zeros((len(ra), len(rb)))
    la, lb = parts.links[a], parts.links[b]
    for i, r in enumerate(ra):
        if r not in la:
            continue
        x, y = la[r]
        for j, r2 in enumerate(rb):
            if r2 in lb:
                x2, y2 = lb[r2]
                c[i, j] = max(fm.get((x, x2), 0.0) * fm.get((y, y2), 0.0), fm.get((x, y2), 0.0) * fm.get((y, x2), 0.0))
    return torch.tensor(c)


def edge_factor(parts, t, pa, ra, pb, rb, fm, log_eps):
    """log(eps + (1 - eps) c) for an adjacency type under --joint, else 0. fm is oriented (pa, pb)."""
    if not parts.joint or parts.type_key[t][0] != "adjacency":
        return 0.0
    eps = torch.exp(log_eps)
    return torch.log(eps + (1 - eps) * consistency(parts, pa, pb, [int(x) for x in ra], [int(x) for x in rb], fm))


def match_logz(model, parts, pairs):
    """S(A, B) = sum_t log Z_t(A, B) for a list of (a, b) part indices."""
    grad = torch.is_grad_enabled()
    log_eps = model.log_eps
    out = [torch.zeros(()) for _ in pairs]
    jobs = defaultdict(list)                    # (phase, n, m) -> [(pair k, rows of small side, part, rows, part, type)]
    for k, (a, b) in enumerate(pairs):
        ga, gb = parts.groups[a], parts.groups[b]
        lone = 0
        for t in set(ga) | set(gb):
            if t not in ga or t not in gb:
                lone += len(ga.get(t, [])) + len(gb.get(t, []))
                continue
            ra, rb, pa, pb = ga[t], gb[t], a, b
            if len(ra) > len(rb):
                ra, rb, pa, pb = rb, ra, b, a
            phase = 0 if parts.joint and parts.type_key[t][0] == "surface" else 1
            lay = tuple(map(tuple, parts.list_groups.get(t, []))) if getattr(parts, "list_groups", None) else ()
            jobs[(phase, len(ra), len(rb), lay)].append((k, pa, ra, pb, rb, t))
        out[k] = out[k] + lone * log_eps
    fms = [{} for _ in pairs]                   # joint: face marginals per pair, oriented (a, b)
    for (phase, n, m, lay), js in sorted(jobs.items(), key=lambda x: x[0][0]):
        ks = torch.tensor([j[0] for j in js])
        xa = torch.stack([parts.tok[j[1], j[2]] for j in js])               # (B, n, F)
        xb = torch.stack([parts.tok[j[3], j[4]] for j in js])               # (B, m, F)
        ma = torch.stack([parts.meas[j[1], j[2]] for j in js])              # (B, n, arity)
        with torch.enable_grad():
            st, size = structure_size(model, parts, xa, xb, ma, [list(g) for g in lay])
            lv = torch.log(st.clamp(min=1e-300)) - 2 * log_eps              # log(u / eps^2)
            if parts.joint and phase == 1:
                lv = lv + torch.stack([edge_factor(parts, j[5], j[1], j[2], j[3], j[4], oriented(fms[j[0]], j[1] != pairs[j[0]][0]),
                                                   log_eps) if parts.type_key[j[5]][0] == "adjacency" else torch.zeros(n, m)
                                       for j in js])
            if not lv.requires_grad:
                lv = lv.detach().requires_grad_()
            lz, marg = type_logz(lv, size, n, m, log_eps, create_graph=grad, want_marg=phase == 0, best=parts.best)
            if phase == 0:
                for i, j in enumerate(js):
                    flip = j[1] != pairs[j[0]][0]
                    for x, ra_ in enumerate(j[2].tolist()):
                        for y, rb_ in enumerate(j[4].tolist()):
                            fms[j[0]][(rb_, ra_) if flip else (ra_, rb_)] = float(marg[i, x, y])
        if not grad:
            lz = lz.detach()
        for i, k in enumerate(ks.tolist()):
            out[k] = out[k] + lz[i]
    return torch.stack(out)


def match_sim(model, parts, idx):
    idx = [int(i) for i in idx]
    n = len(idx)
    pairs = [(idx[a], idx[b]) for a in range(n) for b in range(a, n)]
    s = match_logz(model, parts, pairs)
    S = torch.zeros(n, n)
    iu = torch.triu_indices(n, n)
    S = S.index_put((iu[0], iu[1]), s).index_put((iu[1], iu[0]), s)
    d = torch.diagonal(S)
    size = parts.count[torch.tensor(idx)].double()
    mean = ((size[:, None] + size[None, :]) / 2).clamp(min=1)
    return (S - (d[:, None] + d[None, :]) / 2) / mean


def match_sim_pairs(model, parts, pairs, chunk=2000):
    """match_sim for a list of (a, b) part indices only, in chunks (memory): for sets too
    large for every pair, e.g. queries against a gallery."""
    self_s = torch.cat([match_logz(model, parts, [(p, p) for p in range(k, min(k + chunk, parts.n))])
                        for k in range(0, parts.n, chunk)])
    out = []
    for k in range(0, len(pairs), chunk):
        pc = pairs[k:k + chunk]
        s = match_logz(model, parts, pc)
        a, b = torch.tensor([x for x, _ in pc]), torch.tensor([y for _, y in pc])
        mean = ((parts.count[a] + parts.count[b]).double() / 2).clamp(min=1)
        out.append((s - (self_s[a] + self_s[b]) / 2) / mean)
    return torch.cat(out) if out else torch.zeros(0)


def face_marginals(model, parts, a, b):
    """joint: {(face row of a, face row of b): P(pair)} over the surface types."""
    fm = {}
    for t in set(parts.groups[a]) & set(parts.groups[b]):
        if parts.type_key[t][0] == "surface":
            tab = group_logz(model, parts, a, b, t, grad=True)[3]
            for i, r in enumerate(tab[0]):
                for j, r2 in enumerate(tab[1]):
                    fm[(r, r2)] = float(tab[3][i, j])
    return fm


def group_logz(model, parts, a, b, t, grad=False, fm=None):
    """log Z_t(A, B) for one type (no gradient to the model); with grad also, per
    instance of A and of B, the probability that it is matched (from the marginals
    P(i ~ j) = d log Z / d log v_ij) and the best matching (row, row, marginal, unify),
    chosen on the structure weights."""
    ga, gb = parts.groups[a], parts.groups[b]
    log_eps = model.log_eps.detach()
    if t not in ga or t not in gb:
        lone = [(int(r), 0.0) for r in ga.get(t, [])], [(int(r), 0.0) for r in gb.get(t, [])]
        return (len(ga.get(t, [])) + len(gb.get(t, []))) * log_eps, lone, [], None
    ra, rb, flip = ga[t], gb[t], False
    if len(ra) > len(rb):
        ra, rb, flip = rb, ra, True
    pa, pb = (b, a) if flip else (a, b)
    n, m = len(ra), len(rb)
    with torch.no_grad():
        st, size = structure_size(model, parts, parts.tok[pa, ra][None], parts.tok[pb, rb][None], parts.meas[pa, ra][None],
                                  getattr(parts, "list_groups", {}).get(t))
    lv = torch.log(st.clamp(min=1e-300)) - 2 * log_eps
    if parts.joint and fm is not None:
        lv = lv + edge_factor(parts, t, pa, ra, pb, rb, oriented(fm, flip), log_eps)
    lv = lv.detach().requires_grad_()
    lz, marg = type_logz(lv, size, n, m, log_eps, create_graph=False, best=parts.best)
    lz, marg = lz[0].detach(), marg[0]
    if not grad:
        return lz, None, [], None
    from scipy.optimize import linear_sum_assignment
    gain = lv[0].detach().numpy()
    rows, cols = linear_sum_assignment(np.maximum(gain, 0.0), maximize=True)
    best = [(int(i), int(j)) for i, j in zip(rows, cols) if gain[i, j] > 0]
    u = (st[0] * (size[0] if size is not None else 1.0))
    if flip:
        marg, u = marg.T, u.T
        best = [(j, i) for i, j in best]
        ra, rb = rb, ra
    gain = gain.T if flip else gain
    if size is not None:                                                     # + the pair's size cost
        eps = math.exp(log_eps.item())
        sz = size[0].T if flip else size[0]
        gain = gain + np.log(eps + (1 - eps) * sz.numpy())
    table = (ra.tolist(), rb.tolist(), gain, marg.numpy(), u.numpy())         # rows of A x rows of B
    best = [(int(ra[i]), int(rb[j]), float(marg[i, j]), float(u[i, j])) for i, j in best]
    matched = ([(int(r), float(x)) for r, x in zip(ra, marg.sum(1))],      # P(instance is matched)
               [(int(r), float(x)) for r, x in zip(rb, marg.sum(0))])
    return lz, matched, best, table


def explain_pair(model, parts, a, b, self_terms):
    """Exact split of match_sim(A, B) over types, with each type's best matching,
    expanded to instances (positions in derive()'s instance lists): matches are
    [i, j, marginal, unify, orbit pair], pa / pb [i, P(matched)]."""
    mean = max(1.0, (parts.count[a] + parts.count[b]).item() / 2)
    ma, mb = parts.members[a], parts.members[b]
    xa, xb = parts.positions(a), parts.positions(b)
    types = sorted(set(parts.groups[a]) | set(parts.groups[b]))
    fm = face_marginals(model, parts, a, b) if parts.joint else None
    res = {t: group_logz(model, parts, a, b, t, grad=True, fm=fm) for t in types}
    joint = joint_correspondence(parts, a, b, {t: r[3] for t, r in res.items() if r[3] is not None}, xa, xb)
    out = []
    for t in types:
        lz, matched, best, _ = res[t]
        c = (lz - (self_terms[a].get(t, 0.0) + self_terms[b].get(t, 0.0)) / 2) / mean
        name, sym = parts.type_key[t]
        ra, rb = parts.groups[a].get(t, []), parts.groups[b].get(t, [])
        matches, paired = [], (set(), set())      # copies that got a partner
        if name in JOINT:
            # the entity-level view is the joint correspondence: a pair counts as matched
            # (with --best) when its own gain is positive, else it is a counterpart the joint
            # objective proposes (for its edges) that is too different to match; without
            # --best its orbits' marginal. The instances' matched values below follow from
            # these pairs, so pairs and flags never disagree.
            for x, y, pr, u, g in joint.get(t, []):
                p = (1.0 if g is not None and g > 0 else 0.0) if parts.best else pr
                matches.append([x, y, round(p, 4), round(u, 4), 0])
            best_rows = None
        else:
            for o, (i, j, pr, u) in enumerate(best):
                matches += [[x, y, round(pr, 4), round(u, 4), o] for x, y in copy_pairs(ma[i], mb[j], xa, xb)]
            best_rows = ({i for i, *_ in best}, {j for _, j, *_ in best})
        for x, y, *_ in matches:
            paired[0].add(x)
            paired[1].add(y)

        def rows_of(p, rs):
            """The matcher's rows of a joint type: [derive positions, values, measurement flags
            as a string of M (measurement) and S (structure)], values as compared (log scale)."""
            out_ = []
            for r in rs.tolist() if len(rs) else []:
                n_ = int(parts.tok[p, r, 2])
                out_.append([parts.members[p][r], [round(float(v), 6) for v in parts.tok[p, r, 3:3 + n_]],
                             "".join("M" if f_ else "S" for f_ in parts.meas[p, r, :n_].tolist())])
            return out_

        def side(mem, mt, pd, rows, k):
            if rows is None:                   # joint types: P(matched) from the exported pairs
                got = defaultdict(float)
                for m_ in matches:
                    got[m_[k]] += m_[2]
                return [[q, round(min(1.0, got[q]), 4)] for r, _ in mt for q in mem[r]]
            return [[q, round(x, 4) if r not in rows or q in pd else 0.0] for r, x in mt for q in mem[r]]
        out.append({"pattern": name, "sym": list(sym), "a": sum(len(ma[int(r)]) for r in ra),
                    "b": sum(len(mb[int(r)]) for r in rb), "orbits": [len(ra), len(rb)], "contrib": float(c),
                    "exact": min(len(ra), len(rb)) <= EXACT[0] and max(len(ra), len(rb)) <= EXACT[1],
                    "matches": matches,
                    "pa": side(ma, matched[0], paired[0], best_rows and best_rows[0], 0),
                    "pb": side(mb, matched[1], paired[1], best_rows and best_rows[1], 1),
                    **({"rows": [rows_of(a, ra if len(ra) else torch.tensor([], dtype=torch.long)),
                                 rows_of(b, rb if len(rb) else torch.tensor([], dtype=torch.long))]}
                       if name in JOINT else {})})
    out.sort(key=lambda x: x["contrib"])
    return out


JOINT = ("surface", "adjacency")       # pattern types paired jointly: faces and the edges between them
TIE = 1e-3                             # joint: position tie-break weight (per unit of distance / L)


def joint_correspondence(parts, a, b, tables, xa, xb, iters=20):
    """{type: [(derive pos in A, derive pos in B, marginal, unify, gain)]} for the surface
    (face) and adjacency (edge) types, from the joint objective (module docstring). The
    marginal is the orbit-level matching's for the two instances' orbits; gain is the
    pair's own (its unify and size against eps, without the bonus of its edges, which
    may be what made the joint objective pair it)."""
    from scipy.optimize import linear_sum_assignment

    def index(p):
        faces, edges = {}, []                  # face -> (type, row, pos); [(face, face, type, row, pos)]
        for t, rows in parts.groups[p].items():
            name = parts.type_key[t][0]
            for r in rows.tolist() if name in JOINT else []:
                for q in parts.members[p][r]:
                    sup = parts.support[p][q]
                    fs = [n for n in sup if n.startswith("f")]
                    if name == "surface" and len(fs) == 1:
                        faces[fs[0]] = (t, r, q)
                    elif name == "adjacency" and len(fs) == 2 and fs[0] != fs[1]:
                        edges.append((fs[0], fs[1], t, r, q))
        return faces, edges

    def lookup(t, r, r2, k):                   # k: 2 gain, 3 marginal, 4 unify
        tab = tables.get(t)
        if tab is None:
            return None
        ia, ib = tab[0].index(r) if r in tab[0] else None, tab[1].index(r2) if r2 in tab[1] else None
        return None if ia is None or ib is None else float(tab[k][ia, ib])

    FA, EA = index(a)
    FB, EB = index(b)
    fa, fb = list(FA), list(FB)
    if not fa or not fb:
        return {}
    ia, ib = {f: i for i, f in enumerate(fa)}, {f: i for i, f in enumerate(fb)}
    U = np.full((len(fa), len(fb)), -1e9)
    for i, f in enumerate(fa):
        t, r, q = FA[f]
        for j, g in enumerate(fb):
            t2, r2, q2 = FB[g]
            if t == t2:
                v = lookup(t, r, r2, 2)
                if v is not None:
                    d = np.linalg.norm(xa[q] - xb[q2]) if xa[q] is not None and xb[q2] is not None else 0.0
                    U[i, j] = v - TIE * d
    nb_b = defaultdict(list)                   # face of B -> [(other face, type, row, pos)]
    between_b = defaultdict(list)              # (face, face) of B -> [(type, row, pos)]
    for f, g, t, r, q in EB:
        nb_b[f].append((g, t, r, q))
        nb_b[g].append((f, t, r, q))
        between_b[(f, g)].append((t, r, q))
        between_b[(g, f)].append((t, r, q))
    edge_gain = lambda t, r, t2, r2: (lookup(t, r, r2, 2) if t == t2 else None)

    def assign(S):
        rows, cols = linear_sum_assignment(np.maximum(S, 0.0), maximize=True)
        return {fa[i]: fb[j] for i, j in zip(rows, cols) if S[i, j] > 0}

    def edge_pairs(M):
        """Edges of A whose faces map onto the faces of edges of B, paired one to one per face pair."""
        out, by_pair = [], defaultdict(list)
        for f, g, t, r, q in EA:
            if f in M and g in M and between_b.get((M[f], M[g])):
                by_pair[(f, g)].append((t, r, q))
        for (f, g), ea in by_pair.items():
            eb = between_b[(M[f], M[g])]
            G = np.array([[edge_gain(t, r, t2, r2) or -1e9 for t2, r2, _ in eb] for t, r, _ in ea])
            rows, cols = linear_sum_assignment(np.maximum(G, 0.0), maximize=True)
            out += [(ea[i], eb[j], G[i, j]) for i, j in zip(rows, cols) if G[i, j] > 0]
        return out

    def objective(M):
        return sum(U[ia[f], ib[g]] for f, g in M.items()) + sum(gn for _, _, gn in edge_pairs(M))

    M = assign(U)
    best, best_val = M, objective(M)
    for _ in range(iters):
        S = U.copy()
        for f, g, t, r, q in EA:               # f earns the edges to g's partner's neighbours
            for x, y in ((f, g), (g, f)):
                if y in M:
                    for z, t2, r2, _ in nb_b[M[y]]:
                        gn = edge_gain(t, r, t2, r2)
                        if gn and gn > 0:
                            S[ia[x], ib[z]] += gn
        M2 = assign(S)
        if M2 == M:
            break
        M = M2
        val = objective(M)
        if val > best_val:
            best, best_val = M, val
    out = defaultdict(list)
    for f, g in best.items():
        (t, r, q), (_, r2, q2) = FA[f], FB[g]
        out[t].append((q, q2, lookup(t, r, r2, 3), lookup(t, r, r2, 4), lookup(t, r, r2, 2)))
    for (t, r, q), (_, r2, q2), _ in edge_pairs(best):
        out[t].append((q, q2, lookup(t, r, r2, 3), lookup(t, r, r2, 4), lookup(t, r, r2, 2)))
    return out


def copy_pairs(qa, qb, xa, xb):
    """The copies qa, qb (derive() positions) of two matched orbits, paired one to
    one by position (nearest overall); copies without a position pair in order."""
    if len(qa) == 1 and len(qb) == 1:
        return [(qa[0], qb[0])]
    from scipy.optimize import linear_sum_assignment
    D = np.array([[np.linalg.norm(xa[x] - xb[y]) if xa[x] is not None and xb[y] is not None else 0.0
                   for y in qb] for x in qa])
    rows, cols = linear_sum_assignment(D)
    return [(qa[i], qb[j]) for i, j in zip(rows, cols)]


RULES = {"explains": explains_sim, "match": match_sim}


class Similarity:
    """Duck-types relational.soft_kernel models for its batch_loss: .sim(parts, idx), .log_tau."""

    def __init__(self, model, rule):
        self.model, self.rule = model, rule
        self.log_tau = model.log_tau

    def sim(self, parts, idx):
        return RULES[self.rule](self.model, parts, idx)


# --------------------------------------------------------------------------
#   Commands
# --------------------------------------------------------------------------

def parts_options(args, meta):
    """Parts options: from the command line, else as the model was trained."""
    opts = {k: bool(getattr(args, k, False) or meta.get(k)) for k in PARTS_OPTIONS}
    opts["instances"] = getattr(args, "instances", None) or meta.get("instances")
    opts["base"] = not (getattr(args, "no_base", False) or meta.get("base") is False)
    src = getattr(args, "sources", None)
    opts["sources"] = src.split(",") if src else meta.get("sources", ["vocabulary"])
    opts["roles"] = getattr(args, "roles", None) or meta.get("roles")
    opts["role_measures"] = bool(getattr(args, "role_measures", False) or meta.get("role_measures", False))
    opts["role_columns"] = meta.get("role_columns")
    opts["role_counts_measured"] = bool(getattr(args, "role_counts_measured", False) or meta.get("role_counts_measured", False))
    opts["role_encoding"] = getattr(args, "role_encoding", None) or meta.get("role_encoding", "count")
    opts["role_values"] = bool(getattr(args, "role_values", False) or meta.get("role_values", False))
    return opts


def similarity(args):
    model, meta = load_model(args.model) if args.model else (None, {})
    pats = None if (args.patterns or meta.get("patterns_set", "struct")) == "all" else STRUCT
    parts = Parts(args.facts, pats, vocab=model.patterns if model else None, **parts_options(args, meta))
    m = fit_model(model, parts)
    with torch.no_grad():
        if args.pairs:
            assert args.rule == "match", "--pairs: match rule only"
            pairs = [tuple(p) for p in json.loads(Path(args.pairs).read_text())]
            S = match_sim_pairs(m, parts, pairs).numpy()
        else:
            S = RULES[args.rule](m, parts, range(parts.n)).numpy()
    np.save(args.out, S)


def explain(args):
    """Per group (a list of fact files): match similarity matrix and, per pair a < b,
    the per-type split and best matchings. A group can also be {"files": [...],
    "pairs": [[a, b], ...]}: then only those pairs are explained, without the
    similarity matrix (for large sets, where all pairs would be too many)."""
    model, meta = load_model(args.model) if args.model else (None, {})
    pats = None if (args.patterns or meta.get("patterns_set", "struct")) == "all" else STRUCT
    groups = json.loads(Path(args.groups).read_text())
    files_of = lambda g: g["files"] if isinstance(g, dict) else g    # noqa: E731
    flat = [f for g in groups for f in files_of(g)]
    parts = Parts(flat, pats, vocab=model.patterns if model else None, **parts_options(args, meta))
    m = fit_model(model, parts)
    out, k = [], 0
    with torch.no_grad():
        self_terms = []
        for p in range(parts.n):
            fm = face_marginals(m, parts, p, p) if parts.joint else None
            self_terms.append({t: group_logz(m, parts, p, p, t, fm=fm)[0].item() for t in parts.groups[p]})
    for g in groups:
        files = files_of(g)
        idx = list(range(k, k + len(files)))
        k += len(files)
        if isinstance(g, dict):
            out.append({"pairs": {f"{i},{j}": explain_pair(m, parts, idx[i], idx[j], self_terms)
                                  for i, j in g["pairs"]}})
            continue
        with torch.no_grad():
            S = match_sim(m, parts, idx).numpy()
        pairs = {f"{i},{j}": explain_pair(m, parts, idx[i], idx[j], self_terms)
                 for i in range(len(g)) for j in range(i + 1, len(g))}
        out.append({"sim": S.round(6).tolist(), "pairs": pairs})
    info = {"eps": math.exp(m.log_eps.item()), "exact": list(EXACT), "patterns": m.patterns,
            **parts_options(args, meta),
            "lambda": torch.sigmoid(m.lam).tolist(), "sigma": torch.exp(m.sig).tolist(),
            "columns": parts.columns,
            "model": args.model, "trained": bool(meta.get("trained"))}
    Path(args.out).write_text(json.dumps({"model": info, "groups": out}))


def train(args):
    from relational.soft_kernel import batch_loss, family_data
    parts_meta, files, fam, dist = family_data(getattr(args, "train_split", "train"))
    opts = parts_options(args, {})
    parts = Parts(files, None if args.patterns == "all" else STRUCT, **opts)
    opts["role_columns"] = parts.role_columns
    model = fit_model(None, parts)
    sim = Similarity(model, args.rule)
    init = {k: v.detach().clone() for k, v in model.named_parameters()}
    opt = torch.optim.Adam(model.parameters(), lr=args.lr)
    rng = np.random.default_rng(args.seed)
    fams = sorted(set(fam))
    for step in range(1, args.steps + 1):
        chosen = rng.choice(fams, min(8, len(fams)), replace=False)
        batch = np.concatenate([rng.choice(np.where(fam == f)[0], 6, replace=False) for f in chosen])
        loss, fl, rl = batch_loss(sim, parts, fam, dist, batch, args.rank_weight)
        reg = sum(((p - init[k]) ** 2).sum() for k, p in model.named_parameters() if k != "log_tau")
        opt.zero_grad()
        (loss + args.l2 * reg).backward()
        opt.step()
        if step % 50 == 0 or step == 1:
            print(f"step {step:>4}: family {fl:.3f}  rank {rl:.3f}  eps {math.exp(model.log_eps.item()):.3g}",
                  flush=True)
    model.save(args.out, {"rule": args.rule, "patterns_set": args.patterns, "trained": args.steps > 0,
                          **opts,
                          "setting": {"train_split": args.train_split, "steps": args.steps, "rank_weight": args.rank_weight, "l2": args.l2,
                                      "lr": args.lr, "seed": args.seed}})
    print(f"model: {args.out}")


def show(args):
    d = json.loads(Path(args.model).read_text())
    r = d["readable"]
    print(f"rule {d.get('rule')}  eps {r['eps']:.3g}  tau {r['tau']:.3g}")
    for p, v in r["patterns"].items():
        print(f"  {p:<18} lambda " + " ".join(f"{x:.2f}" for x in v["lambda"])
              + "   sigma " + " ".join(f"{x:.2f}" for x in v["sigma"]))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("similarity")
    s.add_argument("--rule", default="match", choices=sorted(RULES))
    s.add_argument("--model", default=None)
    s.add_argument("--patterns", default=None, choices=["struct", "all"],
                   help="default: the model's, else struct")
    s.add_argument("--out", required=True)
    s.add_argument("--pairs", default=None, help="JSON [[a, b], ...]: only these pairs, as a vector")
    s.add_argument("facts", nargs="+")
    s.add_argument("--orbits", action="store_true", help="match identical instances as one orbit")
    s.add_argument("--count-step", action="store_true", help="orbits: any count difference costs alike")
    s.add_argument("--soft-sides", action="store_true", help="sides and convexity as numeric signs")
    s.add_argument("--size-cost", action="store_true", help="measurements cost on pairs, structure decides pairing")
    s.add_argument("--joint", action="store_true", help="edge pairs need their faces to pair (needs --orbits)")
    s.add_argument("--best", action="store_true", help="score the best matching, not the sum over matchings")
    s.add_argument("--instances", default=None, help="attach_measures.pl output: extra pattern instances")
    s.add_argument("--no-base", action="store_true", help="no source program's instances (only --instances)")
    s.add_argument("--roles", default=None,
                     help="attach_measures.pl --roles output: faces and edges described by their roles in mined patterns")
    s.add_argument("--role-measures", action="store_true",
                     help="with --roles, also the means of the patterns' values per role, as measurements")
    s.add_argument("--role-counts-measured", action="store_true",
                     help="with --roles, the role counts as measurements (size term) instead of structure")
    s.add_argument("--role-encoding", default=None, choices=["count", "presence", "fraction"],
                     help="with --roles: how role counts enter (default count)")
    s.add_argument("--role-values", action="store_true",
                     help="with --roles --role-measures: whole value lists per role, compared by a nested match")
    s.add_argument("--sources", default=None,
                     help="instance programs, comma separated: vocabulary (default; the frozen vocabulary), "
                          "entities (faces and edges), patterns (hand-written, context as its own instance)")
    s.set_defaults(func=similarity)
    x = sub.add_parser("explain")
    x.add_argument("--rule", default="match", choices=["match"])
    x.add_argument("--model", default=None)
    x.add_argument("--patterns", default=None, choices=["struct", "all"])
    x.add_argument("--groups", required=True, help="JSON list of lists of fact files")
    x.add_argument("--out", required=True)
    x.add_argument("--orbits", action="store_true", help="match identical instances as one orbit")
    x.add_argument("--count-step", action="store_true", help="orbits: any count difference costs alike")
    x.add_argument("--soft-sides", action="store_true", help="sides and convexity as numeric signs")
    x.add_argument("--size-cost", action="store_true", help="measurements cost on pairs, structure decides pairing")
    x.add_argument("--joint", action="store_true", help="edge pairs need their faces to pair (needs --orbits)")
    x.add_argument("--best", action="store_true", help="score the best matching, not the sum over matchings")
    x.add_argument("--instances", default=None, help="attach_measures.pl output: extra pattern instances")
    x.add_argument("--no-base", action="store_true", help="no source program's instances (only --instances)")
    x.add_argument("--roles", default=None,
                     help="attach_measures.pl --roles output: faces and edges described by their roles in mined patterns")
    x.add_argument("--role-measures", action="store_true",
                     help="with --roles, also the means of the patterns' values per role, as measurements")
    x.add_argument("--role-counts-measured", action="store_true",
                     help="with --roles, the role counts as measurements (size term) instead of structure")
    x.add_argument("--role-encoding", default=None, choices=["count", "presence", "fraction"],
                     help="with --roles: how role counts enter (default count)")
    x.add_argument("--role-values", action="store_true",
                     help="with --roles --role-measures: whole value lists per role, compared by a nested match")
    x.add_argument("--sources", default=None,
                     help="instance programs, comma separated: vocabulary (default; the frozen vocabulary), "
                          "entities (faces and edges), patterns (hand-written, context as its own instance)")
    x.set_defaults(func=explain)
    t = sub.add_parser("train")
    t.add_argument("--rule", default="match", choices=sorted(RULES))
    t.add_argument("--patterns", default="struct", choices=["struct", "all"])
    t.add_argument("--steps", type=int, default=200)
    t.add_argument("--rank-weight", type=float, default=4.0)
    t.add_argument("--l2", type=float, default=1e-3)
    t.add_argument("--lr", type=float, default=0.03)
    t.add_argument("--seed", type=int, default=0)
    t.add_argument("--train-split", default="train", choices=["train", "fit"] + [f"cv{k}-fit" for k in range(4)],
                   help="families to train on: the 14 training families, or the 10 'fit' families "
                        "(simbench.families.data.VAL_FAMILIES held out for validation)")
    t.add_argument("--out", required=True)
    t.add_argument("--orbits", action="store_true", help="match identical instances as one orbit")
    t.add_argument("--count-step", action="store_true", help="orbits: any count difference costs alike")
    t.add_argument("--soft-sides", action="store_true", help="sides and convexity as numeric signs")
    t.add_argument("--size-cost", action="store_true", help="measurements cost on pairs, structure decides pairing")
    t.add_argument("--joint", action="store_true", help="edge pairs need their faces to pair (needs --orbits)")
    t.add_argument("--best", action="store_true", help="score the best matching, not the sum over matchings")
    t.add_argument("--instances", default=None, help="attach_measures.pl output: extra pattern instances")
    t.add_argument("--no-base", action="store_true", help="no source program's instances (only --instances)")
    t.add_argument("--roles", default=None,
                     help="attach_measures.pl --roles output: faces and edges described by their roles in mined patterns")
    t.add_argument("--role-measures", action="store_true",
                     help="with --roles, also the means of the patterns' values per role, as measurements")
    t.add_argument("--role-counts-measured", action="store_true",
                     help="with --roles, the role counts as measurements (size term) instead of structure")
    t.add_argument("--role-encoding", default=None, choices=["count", "presence", "fraction"],
                     help="with --roles: how role counts enter (default count)")
    t.add_argument("--role-values", action="store_true",
                     help="with --roles --role-measures: whole value lists per role, compared by a nested match")
    t.add_argument("--sources", default=None,
                     help="instance programs, comma separated: vocabulary (default; the frozen vocabulary), "
                          "entities (faces and edges), patterns (hand-written, context as its own instance)")
    t.set_defaults(func=train)
    w = sub.add_parser("show")
    w.add_argument("model")
    w.set_defaults(func=show)
    args = ap.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
