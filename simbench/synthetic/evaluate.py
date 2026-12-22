"""Score similarity methods on the synthetic benchmark (run in the smartem env).

    python -m simbench.synthetic.evaluate [--models simbench/synthetic/models]
        [--methods types,wl2,wl3,gcn-random,wl3-canon,rel-log,chamfer,chamfer-norm,hausdorff-norm,d2]
        [--points 2048] [--drop CLASSES] [--keep CLASSES]
        [--features none,fold,raw,invariant,scale_invariant] [--out results.csv]

Triplets: within each group, for every anchor A and pair of other models
(B, C), a notion "decides" the triplet if it puts B clearly closer to A
than C (or the reverse). A method agrees with that notion if its distances
order B and C the same way; an exact tie counts as half. For point-cloud
methods a difference within the spread of their resampling noise (distance
between two independent samples of one model) also counts as a tie. Notions (ground
truth from generate.py):

  geometry   volume of the symmetric difference / union, designs in their own
             frame (pose, units, NURBS and face splits do not count)
  topology   L1 distance of (faces, edges, vertices, shells, solids)
  surfaces   L1 distance of the faces-per-surface-type counts
  edits      number of design parameters that differ

No method can agree with every notion: most groups are built so that two
notions disagree. The tables show which notion each method follows.

Methods:
  types, wl<h>, gcn-random, gcn:PATH   graph methods (simbench.methods) on the
                                       parser's graph; cosine distance
  <graph method>-canon                 the same on the canonical graph
                                       (canon/extract.py output in --canon)
  rel-log, rel, rel-block, rel-log-block
                                       relational pattern kernel
                                       (relational/kernel.py): raw or log-damped
                                       counts, one vector or weighted per-pattern
                                       blocks; cosine distance
  deeplog:RULE[-all][:MODEL]           DeepLog similarity (relational/deeplog_client.py);
                                       distance = -similarity
  emb:FILE.npz                         UV-Net / BRepNet embeddings
                                       (simbench/baselines/nets.py); cosine distance
  A+B                                  vector methods combined: mean of their
                                       cosine distances
  chamfer        mean nearest-neighbour distance, both ways, raw coordinates
  chamfer-norm   the same after centring and scaling to unit RMS radius
  hausdorff-norm max nearest-neighbour distance, normalised as above
  d2             histogram of distances between random point pairs, divided
                 by their mean (pose and scale invariant); L1 distance
--features: node feature profiles of feature_rules.csv (comma separated);
graph methods are run once per profile and shown as method[profile].

Point clouds: --points samples per model, area weighted from the exported
triangulation; a suffix @N overrides it per method, e.g. chamfer-norm@256.
"""

import argparse
import csv
import json
import zlib
from itertools import combinations
from pathlib import Path

import numpy as np
from scipy.spatial import cKDTree

from gcn.step_dataset import cache_suffix, convert, filter_flags, load_graph
from relational.kernel import canon_graphs, pattern_vectors
from simbench import methods as graph_methods

HERE = Path(__file__).resolve().parent
NOTIONS = ("geometry", "topology", "surfaces", "edits")
GRAPH_METHODS = ("types", "wl", "gcn")


def is_vector_method(base):
    """Methods compared by cosine distance of per-model vectors."""
    return all(p.startswith(GRAPH_METHODS) or p.split("-")[0] == "rel" or p.endswith("-canon")
               for p in base.split("+"))


# --------------------------------------------------------------------------
#   Point clouds
# --------------------------------------------------------------------------

def sample(mesh_path, n, seed):
    m = np.load(mesh_path)
    v, f = m["vertices"], m["faces"]
    a, b, c = v[f[:, 0]], v[f[:, 1]], v[f[:, 2]]
    area = 0.5 * np.linalg.norm(np.cross(b - a, c - a), axis=1)
    rng = np.random.default_rng(seed)
    tri = rng.choice(len(f), n, p=area / area.sum())
    u, w = rng.random(n), rng.random(n)
    flip = u + w > 1
    u[flip], w[flip] = 1 - u[flip], 1 - w[flip]
    return a[tri] + u[:, None] * (b[tri] - a[tri]) + w[:, None] * (c[tri] - a[tri])


def normalised(p):
    p = p - p.mean(0)
    return p / np.sqrt((p ** 2).sum(1).mean())


def nn_dists(p, q):
    return cKDTree(q).query(p)[0], cKDTree(p).query(q)[0]


def chamfer(p, q):
    a, b = nn_dists(p, q)
    return a.mean() + b.mean()


def hausdorff(p, q):
    a, b = nn_dists(p, q)
    return max(a.max(), b.max())


def d2_hist(p, seed, pairs=50000, bins=64):
    rng = np.random.default_rng(seed)
    i, j = rng.integers(len(p), size=(2, pairs))
    d = np.linalg.norm(p[i] - p[j], axis=1)
    h, _ = np.histogram(d / d.mean(), bins=bins, range=(0, 3))
    return h / h.sum()


def self_distance(name, p, q):
    """Distance between two independent samples of the same model."""
    return point_distances(name, [p, q])[0, 1]


def point_distances(name, clouds, d2_seeds=None):
    n = len(clouds)
    if name == "d2":
        hs = [d2_hist(p, d2_seeds[k] if d2_seeds else k) for k, p in enumerate(clouds)]
        return np.array([[np.abs(hs[i] - hs[j]).sum() for j in range(n)] for i in range(n)])
    f = {"chamfer": chamfer, "chamfer-norm": chamfer, "hausdorff-norm": hausdorff}[name]
    if name.endswith("-norm"):
        clouds = [normalised(p) for p in clouds]
    d = np.zeros((n, n))
    for i, j in combinations(range(n), 2):
        d[i, j] = d[j, i] = f(clouds[i], clouds[j])
    return d


# --------------------------------------------------------------------------
#   Ground truth
# --------------------------------------------------------------------------

def truth(group):
    ms = group["models"]
    n = len(ms)
    geo = np.array([[np.nan if x is None else x for x in row] for row in group["geometry"]])
    topo_v = np.array([[m["signature"][k] for k in ("faces", "edges", "vertices", "shells", "solids")]
                       for m in ms], float)
    types = sorted({t for m in ms for t in m["signature"]["surface_types"]})
    surf_v = np.array([[m["signature"]["surface_types"].get(t, 0) for t in types] for m in ms], float)

    def l1(v):
        return np.abs(v[:, None, :] - v[None, :, :]).sum(2)

    def edits(a, b):
        return sum(a.get(k) != b.get(k) for k in set(a) | set(b))

    ed = np.array([[edits(ms[i]["design"], ms[j]["design"]) for j in range(n)] for i in range(n)], float)
    return {"geometry": geo, "topology": l1(topo_v), "surfaces": l1(surf_v), "edits": ed}


def decides(d, a, b, c, notion):
    """+1 if B is clearly closer to A than C, -1 for the reverse, 0 if undecided."""
    x, y = d[a, b], d[a, c]
    if np.isnan(x) or np.isnan(y):
        return 0
    if notion == "geometry":                      # volumes: allow numerical noise
        if abs(x - y) <= max(1e-5, 0.1 * max(x, y)):
            return 0
    elif x == y:
        return 0
    return 1 if x < y else -1


def triplets(n):
    for a in range(n):
        for b, c in combinations([i for i in range(n) if i != a], 2):
            yield a, b, c



# --------------------------------------------------------------------------
#   Distances and agreement (shared with viewer/build.py)
# --------------------------------------------------------------------------

def parser_graphs(root, groups, profiles, drop=None, keep=None):
    """{profile: parser graphs of all models}; graph methods share one
    vocabulary over all groups."""
    out = {}
    for profile in profiles:
        fl = filter_flags(drop, keep, profile)
        cache = root.parent / f"graphs{cache_suffix(fl)}"
        out[profile] = []
        for g in groups:
            for m in g["models"]:
                js = convert(root / m["file"], cache, root, fl)
                if js is None:
                    raise SystemExit(f"parser failed on {m['file']}")
                out[profile].append(load_graph(js, root / m["file"], 0))
    return out


def method_names(methods, profiles):
    """Expand graph methods into one name per feature profile."""
    names = []
    for name in methods.split(","):
        if name.startswith(GRAPH_METHODS) and "-canon" not in name and len(profiles) > 1:
            names += [f"{name}[{p}]" for p in profiles]
        else:
            names.append(name)
    return names


def method_distances(names, groups, root, profiles, graph_sets, canon, points):
    """dist[method][group] = distance matrix; noise[method][group] = (mean, spread)
    of resampling distances (0 for vector methods)."""
    models = [m for g in groups for m in g["models"]]
    offsets, k = {}, 0
    for g in groups:
        offsets[g["name"]] = k
        k += len(g["models"])
    canon_stems = [canon / Path(m["file"]).with_suffix("") for m in models]

    def vectors(part, prof):
        """(n_models, d) vectors of one vector method."""
        if part.split("-")[0] == "rel":
            return pattern_vectors([f"{s}.pl" for s in canon_stems], part)
        if part.endswith("-canon"):
            return graph_methods.get(part[:-len("-canon")])(canon_graphs([f"{s}.json" for s in canon_stems]))
        return graph_methods.get(part)(graph_sets[prof])

    dist, noise = {}, {}
    for name in names:
        if name.startswith(("deeplog:", "emb:")):
            if name.startswith("emb:"):                  # network embeddings: cosine distance
                from simbench.baselines.emb import load_embeddings
                e = load_embeddings(name[4:], [root / m["file"] for m in models])
                full = np.clip(1 - e @ e.T, 0.0, 2.0)
            else:                                        # similarity in log space: distance = -sim
                from relational import deeplog_client
                s = deeplog_client.similarity(name, [f"{st}.pl" for st in canon_stems])
                full = np.clip(-s, 0.0, None)
            np.fill_diagonal(full, 0.0)
            dist[name] = {g["name"]: full[offsets[g["name"]]:offsets[g["name"]] + len(g["models"]),
                                          offsets[g["name"]]:offsets[g["name"]] + len(g["models"])]
                          for g in groups}
            noise[name] = {g["name"]: (0.0, 0.0) for g in groups}
            continue
        base, _, npts = name.partition("@")
        if is_vector_method(base.partition("[")[0]):
            base, _, prof = base.partition("[")
            prof = prof.rstrip("]") or profiles[0]
            full = 0
            parts = base.split("+")
            for part in parts:
                e = np.asarray(vectors(part, prof), np.float64)     # float32 leaves ~1e-7 noise
                e = e / np.maximum(np.linalg.norm(e, axis=1, keepdims=True), 1e-12)
                d = np.clip(1 - e @ e.T, 0.0, 2.0)
                np.fill_diagonal(d, 0.0)
                full = full + d / len(parts)
            dist[name] = {g["name"]: full[offsets[g["name"]]:offsets[g["name"]] + len(g["models"]),
                                          offsets[g["name"]]:offsets[g["name"]] + len(g["models"])]
                          for g in groups}
            noise[name] = {g["name"]: (0.0, 0.0) for g in groups}
        else:
            n = int(npts or points)
            dist[name], noise[name] = {}, {}
            for g in groups:
                # seeded by the model's own group, also inside a pseudo group of several
                seeds = [zlib.crc32(f"{m.get('group', g['name'])}/{m['name']}".encode()) for m in g["models"]]
                clouds = [sample(root / m["mesh"], n, s) for m, s in zip(g["models"], seeds)]
                dist[name][g["name"]] = point_distances(
                    base, clouds, [m.get("index", k) for k, m in enumerate(g["models"])])
                own = [self_distance(base, p, sample(root / m["mesh"], n, s + 1))
                       for p, m, s in zip(clouds, g["models"], seeds)]
                noise[name][g["name"]] = (float(np.mean(own)), float(np.ptp(own)))
    return dist, noise


def is_tie(x, y, spread):
    return abs(x - y) <= max(spread, 1e-9 * max(1.0, abs(x), abs(y)))


def agreement(names, groups, dist, noise):
    """score[method][group][notion] = [agreement sum, triplets decided]."""
    score = {nm: {g["name"]: {t: [0.0, 0] for t in NOTIONS} for g in groups} for nm in names}
    for g in groups:
        tr = truth(g)
        for a, b, c in triplets(len(g["models"])):
            for t in NOTIONS:
                s = decides(tr[t], a, b, c, t)
                if s == 0:
                    continue
                for nm in names:
                    d = dist[nm][g["name"]]
                    x, y = d[a, b], d[a, c]
                    agree = 0.5 if is_tie(x, y, noise[nm][g["name"]][1]) else float((x < y) == (s > 0))
                    cell = score[nm][g["name"]][t]
                    cell[0] += agree
                    cell[1] += 1
    return score

# --------------------------------------------------------------------------

def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--models", default=str(HERE / "models"))
    ap.add_argument("--methods",
                    default="types,wl2,wl3,gcn-random,wl3-canon,rel-log,chamfer,chamfer-norm,hausdorff-norm,d2")
    ap.add_argument("--points", type=int, default=2048)
    ap.add_argument("--drop", default=None, help="entity classes left out of the graphs")
    ap.add_argument("--keep", default=None, help="keep only these entity classes in the graphs")
    ap.add_argument("--features", default="none",
                    help="comma separated feature profiles for the graph methods")
    ap.add_argument("--out", default=None, help="write per-group agreement as CSV")
    ap.add_argument("--canon", default=str(HERE / "canon"),
                    help="canonical representations (canon/extract.py --tree output)")
    args = ap.parse_args()
    root = Path(args.models)
    manifest = json.loads((root / "manifest.json").read_text())
    groups = manifest["groups"]
    profiles = args.features.split(",")
    flags = filter_flags(args.drop, args.keep)
    models = [m for g in groups for m in g["models"]]
    graph_sets = parser_graphs(root, groups, profiles, args.drop, args.keep)

    names = method_names(args.methods, profiles)
    dist, noise = method_distances(names, groups, root, profiles, graph_sets,
                                   Path(args.canon), args.points)
    score = agreement(names, groups, dist, noise)

    w = max(14, max(len(n) for n in names) + 2)
    print(f"{len(groups)} groups, {len(models)} models"
          + (f"; graph filter: {' '.join(flags)}" if flags else "")
          + (f"; feature profile: {profiles[0]}" if len(profiles) == 1 and profiles[0] != "none" else "") + "\n")
    print("Agreement with each notion over all triplets it decides (50% = chance)")
    counts = {t: sum(score[names[0]][g["name"]][t][1] for g in groups) for t in NOTIONS}
    print(f"{'method':<{w}}" + "".join(f"{t + ' (' + str(counts[t]) + ')':>18}" for t in NOTIONS))
    for nm in names:
        row = []
        for t in NOTIONS:
            a = sum(score[nm][g["name"]][t][0] for g in groups)
            row.append(f"{a / counts[t]:>18.0%}" if counts[t] else f"{'-':>18}")
        print(f"{nm:<{w}}" + "".join(row))

    print("\nPer group: agreement with geometry / topology / surfaces / edits ('-' = notion undecided)")
    for g in groups:
        print(f"\n{g['name']}: {g['note']}")
        for nm in names:
            cells = []
            for t in NOTIONS:
                a, c = score[nm][g["name"]][t]
                cells.append(f"{a / c:>6.0%}" if c else f"{'-':>6}")
            print(f"  {nm:<{w}}" + " ".join(cells))

    print("\nSweeps: distance from the anchor. Graph methods: cosine distance. Point methods: as a\n"
          "multiple of their resampling noise (distance between two samples of one model);\n"
          "about 1 means indistinguishable from resampling the same shape")
    for g in groups:
        if not g["sweep"]:
            continue
        anchor, order, param = g["sweep"]
        idx = {m["name"]: i for i, m in enumerate(g["models"])}
        geo = truth(g)["geometry"]
        vals = [g["models"][idx[o]]["design"][param] for o in order]
        print(f"\n{g['name']}: {anchor} -> {param} = {', '.join(map(str, vals))}")
        print(f"  {'geometry (truth)':<{w}}" + " ".join(f"{geo[idx[anchor], idx[o]]:>8.4f}" for o in order))
        for nm in names:
            d = dist[nm][g["name"]]
            scale = noise[nm][g["name"]][0] or 1
            print(f"  {nm:<{w}}" + " ".join(f"{d[idx[anchor], idx[o]] / scale:>8.2f}" for o in order)
                  + ("   (x noise)" if noise[nm][g["name"]][0] else ""))

    if args.out:
        with open(args.out, "w", newline="") as f:
            wr = csv.writer(f)
            wr.writerow(["method", "group", "notion", "agreement", "triplets", "filter"])
            for nm in names:
                for g in groups:
                    for t in NOTIONS:
                        a, c = score[nm][g["name"]][t]
                        if c:
                            wr.writerow([nm, g["name"], t, a / c, c, " ".join(flags)])
        print(f"\nresults: {args.out}")


if __name__ == "__main__":
    main()
