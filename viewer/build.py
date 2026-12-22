"""Export the synthetic benchmark's results for the web viewer (smartem env).

    python -m viewer.build [--methods ...] [--features none,fold,raw]
    python -m http.server --bind 127.0.0.1 --directory viewer 8000
    # then open http://127.0.0.1:8000

Writes viewer/data/:
  index.json        groups, models (design, export, signature, canonical
                    metadata), every method's distance matrix per group, the
                    ground-truth matrices, triplet agreement per method, group
                    and notion, and per-model explanations (relational pattern
                    instances and features, canonical-graph label counts and
                    structure: canon.graph.bounds [edge, faces…], canon.graph.refs
                    [reference node, type, members])
                    and, per pair, the DeepLog match explanation (--match:
                    per type its exact share of the similarity, the best
                    matching and each instance's probability of being matched)
  all.json          the pseudo group "all" (loaded on demand): every method's
                    distances and the match explanations over all models,
                    in the order of "models" (group, model)
  logic.json        the logic behind the patterns (loaded on demand): per
                    pattern its clauses and helper predicates as written in
                    relational/patterns.pl; per model ("group/model") the proof
                    of every distinct instance and, for every feature pattern
                    it lacks, why not (relational/explain.py)
  meshes/G/M.bin    triangulation of the canonical extraction (M.mesh.npz),
                    little endian: uint32 counts (vertices, triangles, edge
                    points, edges), float32 xyz per vertex, uint32 abc per
                    triangle, uint32 canonical face index per triangle,
                    float32 xyz per edge point (segment pairs), uint32 offset
                    per edge plus one (edge k = canonical edge e<k+1>).
                    Without a canonical mesh: the generator's, no face
                    indices (0xffffffff) and no edges.
  step/G/M.step     the original STEP file, for the provenance views (the
                    canonical faces and edges carry their STEP ids in prov,
                    and canon.meta.pipeline logs what each stage did)

Distances and agreement come from simbench.synthetic.evaluate, so the viewer
shows exactly what the benchmark scores.
"""

import argparse
import json
import shutil
import struct
from collections import Counter
from pathlib import Path

import numpy as np

from relational.kernel import derive, features, load_weights
from simbench.synthetic import evaluate as ev

ROOT = Path(__file__).resolve().parent.parent
OUT = Path(__file__).resolve().parent / "data"

MATCH = "deeplog:match:match_joint_s0"
DEFAULT_METHODS = (f"types,wl3,types-canon,wl3-canon,{MATCH},rel-log,rel,rel-block,rel-log-block,"
                   "rel-log+wl3-canon,rel-log-block+wl3-canon,chamfer-norm,d2")

DESCRIPTIONS = {
    "types": "histogram of node labels of the parser's entity graph",
    "wl": "Weisfeiler-Lehman subtree features of the parser's entity graph",
    "gcn": "graph convolutional network embedding of the parser's entity graph",
    "types-canon": "histogram of node labels of the canonical graph",
    "wl3-canon": "Weisfeiler-Lehman (3 iterations) on the canonical graph",
    "wl2-canon": "Weisfeiler-Lehman (2 iterations) on the canonical graph",
    "rel": "relational pattern kernel: shared pattern instances (relational/patterns.pl)",
    "rel-log": "relational pattern kernel, counts damped to log(1 + n)",
    "rel-block": "relational pattern kernel, each pattern weighted by pattern_weights.csv",
    "rel-log-block": "relational pattern kernel, log-damped counts, per-pattern weights",
    "deeplog": "neural-SLP rule compiled with DeepLog (relational/deeplog_sim.py); distance = -similarity",
    "chamfer": "mean nearest-neighbour distance between surface samples",
    "chamfer-norm": "chamfer distance after centring and scaling to unit RMS radius",
    "hausdorff-norm": "largest nearest-neighbour distance, normalised",
    "d2": "histogram of distances between random surface point pairs, scale free",
}

PROFILE_NOTES = {
    "none": "no node features",
    "fold": "geometry folded into node labels",
    "raw": "raw numeric node features, binned",
}


def describe(name):
    base, _, prof = name.partition("[")
    parts = base.partition("@")[0].split("+")
    text = []
    for p in parts:
        key = p if p in DESCRIPTIONS else next((k for k in ("wl", "gcn", "deeplog") if p.startswith(k)), p)
        text.append(DESCRIPTIONS.get(key, p))
    out = " + ".join(text) if len(parts) == 1 else "mean of: " + "; ".join(text)
    if prof:
        prof = prof.rstrip("]")
        out += f" (profile {prof}: {PROFILE_NOTES.get(prof, prof)})"
    return out


def graph_of(cj):
    """The canonical graph's structure for drawing: per edge its faces, per
    reference node (axis, plane, centre) its member faces and edges."""
    nodes = cj["nodes"]
    bounds, refs = {}, {}
    for a, b, kind in cj["edges"]:
        na, nb = nodes[a], nodes[b]
        if kind == "bounds":
            bounds.setdefault(na["id"], []).append(nb["id"])
        elif kind == "on" and na["type"] in ("face", "edge") and nb["type"] in ("axis", "plane", "centre"):
            refs.setdefault(nb["id"], [nb["type"], []])[1].append(na["id"])
    return {"bounds": [[e, *fs] for e, fs in bounds.items()],
            "refs": [[r, t, ms] for r, (t, ms) in refs.items()]}


def write_mesh(canon_mesh, fallback, dst):
    if canon_mesh.exists():
        m = np.load(canon_mesh)
        fid, ep, eo = m["face_ids"], m["edge_points"], m["edge_offsets"]
    else:
        m = np.load(fallback)
        fid = np.full(len(m["faces"]), 0xFFFFFFFF, np.uint32)
        ep, eo = np.zeros((0, 3), np.float32), np.zeros(1, np.uint32)
    v = np.ascontiguousarray(m["vertices"], "<f4")
    f = np.ascontiguousarray(m["faces"], "<u4")
    dst.parent.mkdir(parents=True, exist_ok=True)
    with open(dst, "wb") as fh:
        fh.write(struct.pack("<IIII", len(v), len(f), len(ep), len(eo) - 1))
        for a, t in ((v, "<f4"), (f, "<u4"), (fid, "<u4"), (ep, "<f4"), (eo, "<u4")):
            fh.write(np.ascontiguousarray(a, t).tobytes())
    return len(v), len(f)


def matrix(a):
    return [[None if (x is None or not np.isfinite(x)) else round(float(x), 6) for x in row]
            for row in np.asarray(a, float)]


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--models", default=str(ev.HERE / "models"))
    ap.add_argument("--canon", default=str(ev.HERE / "canon"))
    ap.add_argument("--methods", default=DEFAULT_METHODS)
    ap.add_argument("--features", default="none,fold,raw")
    ap.add_argument("--points", type=int, default=2048)
    ap.add_argument("--no-meshes", action="store_true", help="keep existing mesh files")
    ap.add_argument("--match", default=MATCH, help="deeplog match method to explain ('' for none)")
    args = ap.parse_args()

    root, canon = Path(args.models), Path(args.canon)
    groups = json.loads((root / "manifest.json").read_text())["groups"]
    profiles = args.features.split(",")
    names = ev.method_names(args.methods, profiles)
    graph_sets = ev.parser_graphs(root, groups, profiles)
    dist, noise = ev.method_distances(names, groups, root, profiles, graph_sets, canon, args.points)
    score = ev.agreement(names, groups, dist, noise)

    # explanations: relational pattern instances and their features
    stems = {(g["name"], m["name"]): canon / Path(m["file"]).with_suffix("")
             for g in groups for m in g["models"]}
    derived = derive([f"{s}.pl" for s in stems.values()], support=True)
    vocab, index = [], {}

    def fid(k):
        if k not in index:
            index[k] = len(vocab)
            vocab.append(k)
        return index[k]

    match = None
    from relational import deeplog_client
    if args.match:
        match = deeplog_client.explain(args.match, [[f"{stems[(g['name'], m['name'])]}.pl" for m in g["models"]]
                                                    for g in groups])

    out_groups = []
    for gi, g in enumerate(groups):
        tr = ev.truth(g)
        models = []
        for m in g["models"]:
            stem = stems[(g["name"], m["name"])]
            cj = json.loads(Path(f"{stem}.json").read_text())
            insts = derived[f"{stem}.pl"]
            feats = Counter(fid(f) for inst, _ in insts for f in features(inst))
            step_dst = OUT / "step" / m["file"]
            step_dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(root / m["file"], step_dst)
            mesh_rel = f"meshes/{g['name']}/{m['name']}.bin"
            if args.no_meshes and (OUT / mesh_rel).exists():
                with open(OUT / mesh_rel, "rb") as fh:
                    nv, nf = struct.unpack("<II", fh.read(8))
            else:
                nv, nf = write_mesh(Path(f"{stem}.mesh.npz"), root / m["mesh"], OUT / mesh_rel)
            models.append({
                "name": m["name"], "file": m["file"], "design": m["design"],
                "export": m["export"], "signature": m["signature"], "volume": m["volume"],
                "canon": {"meta": cj["meta"],
                          "labels": dict(Counter(n["label"] for n in cj["nodes"])),
                          "nodes": {n["id"]: {"label": n["label"], "attrs": n.get("attrs", {})}
                                    for n in cj["nodes"] if n["type"] in ("face", "edge")},
                          "graph": graph_of(cj)},
                "patterns": [list(i) for i, _ in insts],
                "support": [sup for _, sup in insts],
                "features": {str(k): v for k, v in feats.items()},
                "mesh": mesh_rel, "vertices": nv, "triangles": nf,
            })
        out_groups.append({
            "name": g["name"], "note": g["note"], "sweep": g["sweep"], "models": models,
            "truth": {t: matrix(tr[t]) for t in ev.NOTIONS},
            "dist": {nm: matrix(dist[nm][g["name"]]) for nm in names},
            "noise": {nm: list(noise[nm][g["name"]]) for nm in names},
            "score": {nm: {t: score[nm][g["name"]][t] for t in ev.NOTIONS} for nm in names},
            "match": match["groups"][gi] if match else None,
        })

    # logic behind the patterns: clause sources, proofs, why not (loaded on demand)
    from relational import explain
    expl = explain.proofs([f"{s}.pl" for s in stems.values()])
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "logic.json").write_text(json.dumps({
        "sources": explain.sources(),
        "models": {f"{gn}/{mn}": expl[f"{s}.pl"] for (gn, mn), s in stems.items()},
    }, separators=(",", ":")))

    # the pseudo group "all": every method's distances and the match explanations
    # over all models (models stay in their groups; the viewer assembles them)
    pseudo = [{"name": "all", "models": [{**m, "group": g["name"], "index": k}
                                           for g in groups for k, m in enumerate(g["models"])]}]
    adist, anoise = ev.method_distances(names, pseudo, root, profiles, graph_sets, canon, args.points)
    everything = {
        "models": [[g["name"], m["name"]] for g in groups for m in g["models"]],
        "dist": {nm: matrix(adist[nm]["all"]) for nm in names},
        "noise": {nm: list(anoise[nm]["all"]) for nm in names},
        "match": (deeplog_client.explain(args.match, [[f"{stems[(g['name'], m['name'])]}.pl"
                                                       for g in groups for m in g["models"]]])["groups"][0]
                  if args.match else None),
    }
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "all.json").write_text(json.dumps(everything, separators=(",", ":")))

    data = {
        "benchmark": "synthetic",
        "notions": list(ev.NOTIONS),
        "notion_notes": {
            "geometry": "volume of symmetric difference / union, designs in their own frame",
            "topology": "L1 distance of (faces, edges, vertices, shells, solids)",
            "surfaces": "L1 distance of faces-per-surface-type counts",
            "edits": "number of design parameters that differ",
        },
        "methods": [{"name": nm, "description": describe(nm),
                     "kind": "vector" if ev.is_vector_method(nm.partition("[")[0].partition("@")[0])
                     else "points"} for nm in names],
        "feature_vocab": vocab,
        "pattern_weights": load_weights(),
        "match_method": args.match or None,
        "match_model": match["model"] if match else None,
        "groups": out_groups,
    }
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "index.json").write_text(json.dumps(data, separators=(",", ":")))
    size = (OUT / "index.json").stat().st_size
    print(f"all.json: {(OUT / 'all.json').stat().st_size / 1e6:.1f} MB, "
          f"logic.json: {(OUT / 'logic.json').stat().st_size / 1e6:.1f} MB")
    print(f"{len(groups)} groups, {sum(len(g['models']) for g in groups)} models, "
          f"{len(names)} methods -> {OUT / 'index.json'} ({size / 1e6:.1f} MB)")


if __name__ == "__main__":
    main()
