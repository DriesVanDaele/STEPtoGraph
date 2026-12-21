"""Export the synthetic benchmark's results for the web viewer (smartem env).

    python -m viewer.build [--methods ...] [--features none,fold,raw]
    python -m http.server --bind 127.0.0.1 --directory viewer 8000
    # then open http://127.0.0.1:8000

Writes viewer/data/:
  index.json        groups, models (design, export, signature, canonical
                    metadata), every method's distance matrix per group, the
                    ground-truth matrices, triplet agreement per method, group
                    and notion, and per-model explanations (relational pattern
                    instances and features, canonical-graph label counts)
  meshes/G/M.bin    triangulation: uint32 vertex count, uint32 triangle
                    count, float32 xyz..., uint32 abc...

Distances and agreement come from simbench.synthetic.evaluate, so the viewer
shows exactly what the benchmark scores.
"""

import argparse
import json
import struct
from collections import Counter
from pathlib import Path

import numpy as np

from relational.kernel import derive, features
from simbench.synthetic import evaluate as ev

ROOT = Path(__file__).resolve().parent.parent
OUT = Path(__file__).resolve().parent / "data"

DEFAULT_METHODS = "types,wl3,types-canon,wl3-canon,rel,rel+wl3-canon,chamfer-norm,d2"

DESCRIPTIONS = {
    "types": "histogram of node labels of the parser's entity graph",
    "wl": "Weisfeiler-Lehman subtree features of the parser's entity graph",
    "gcn": "graph convolutional network embedding of the parser's entity graph",
    "types-canon": "histogram of node labels of the canonical graph",
    "wl3-canon": "Weisfeiler-Lehman (3 iterations) on the canonical graph",
    "wl2-canon": "Weisfeiler-Lehman (2 iterations) on the canonical graph",
    "rel": "relational pattern kernel: shared pattern instances (relational/patterns.pl)",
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
        key = p if p in DESCRIPTIONS else next((k for k in ("wl", "gcn") if p.startswith(k)), p)
        text.append(DESCRIPTIONS.get(key, p))
    out = " + ".join(text) if len(parts) == 1 else "mean of: " + "; ".join(text)
    if prof:
        prof = prof.rstrip("]")
        out += f" (profile {prof}: {PROFILE_NOTES.get(prof, prof)})"
    return out


def write_mesh(src, dst):
    m = np.load(src)
    v = np.ascontiguousarray(m["vertices"], np.float32)
    f = np.ascontiguousarray(m["faces"], np.uint32)
    dst.parent.mkdir(parents=True, exist_ok=True)
    with open(dst, "wb") as fh:
        fh.write(struct.pack("<II", len(v), len(f)))
        fh.write(v.tobytes())
        fh.write(f.tobytes())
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
    derived = derive([f"{s}.pl" for s in stems.values()])
    vocab, index = [], {}

    def fid(k):
        if k not in index:
            index[k] = len(vocab)
            vocab.append(k)
        return index[k]

    out_groups = []
    for g in groups:
        tr = ev.truth(g)
        models = []
        for m in g["models"]:
            stem = stems[(g["name"], m["name"])]
            cj = json.loads(Path(f"{stem}.json").read_text())
            insts = derived[f"{stem}.pl"]
            feats = Counter(fid(f) for inst in insts for f in features(inst))
            mesh_rel = f"meshes/{g['name']}/{m['name']}.bin"
            if args.no_meshes and (OUT / mesh_rel).exists():
                with open(OUT / mesh_rel, "rb") as fh:
                    nv, nf = struct.unpack("<II", fh.read(8))
            else:
                nv, nf = write_mesh(root / m["mesh"], OUT / mesh_rel)
            models.append({
                "name": m["name"], "file": m["file"], "design": m["design"],
                "export": m["export"], "signature": m["signature"], "volume": m["volume"],
                "canon": {"meta": cj["meta"],
                          "labels": dict(Counter(n["label"] for n in cj["nodes"]))},
                "patterns": [list(i) for i in insts],
                "features": {str(k): v for k, v in feats.items()},
                "mesh": mesh_rel, "vertices": nv, "triangles": nf,
            })
        out_groups.append({
            "name": g["name"], "note": g["note"], "sweep": g["sweep"], "models": models,
            "truth": {t: matrix(tr[t]) for t in ev.NOTIONS},
            "dist": {nm: matrix(dist[nm][g["name"]]) for nm in names},
            "noise": {nm: list(noise[nm][g["name"]]) for nm in names},
            "score": {nm: {t: score[nm][g["name"]][t] for t in ev.NOTIONS} for nm in names},
        })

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
        "groups": out_groups,
    }
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "index.json").write_text(json.dumps(data, separators=(",", ":")))
    size = (OUT / "index.json").stat().st_size
    print(f"{len(groups)} groups, {sum(len(g['models']) for g in groups)} models, "
          f"{len(names)} methods -> {OUT / 'index.json'} ({size / 1e6:.1f} MB)")


if __name__ == "__main__":
    main()
