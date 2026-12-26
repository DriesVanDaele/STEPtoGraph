"""Export benchmark results for the web viewer (smartem env).

    python -m viewer.build [--collections synthetic,families,nist] [--methods ...]
        [--features none,fold,raw] [--neighbours 10]
    python -m http.server --bind 127.0.0.1 --directory viewer 8000
    # then open http://127.0.0.1:8000

Collections of parts, each split into groups:

  synthetic  simbench/synthetic: 13 groups built so that notions of similarity
             disagree; ground truth geometry, topology, surfaces, edits
  families   simbench/families: 22 parametric families of 20 variants (8 test,
             14 train); ground truth: design distance within a family
             (standardised parameters, as the benchmark's rank task)
  nist       NIST MBE PMI test cases (simbench/nist/data.py): each test part
             exported several ways (AP242 with semantic PMI, AP203 with
             graphical PMI, AP203 geometry only); ground truth: same geometry
             or not

The viewer loads only what it shows, so the data scales with the number of
parts instead of the number of pairs in one file. Writes viewer/data/:

  index.json          collections (notions and their notes, groups), methods,
                      the pattern feature vocabulary
  groups/C/G.json     one group: models (design, export, signature, canonical
                      metadata, labels and structure, relational pattern
                      instances and features), ground truth, every method's
                      distance matrix, triplet agreement per method and notion,
                      and the DeepLog match similarity matrix
  groups/C/G/match/I.json  the match explanations of the pairs (I, J), I < J
  all/C/meta.json     the pseudo group "all" of collection C (one with several
                      groups): its models, per method the scale of its distances
                      and noise, and which pairs have a match explanation
  all/C/dist.bin      every method's distance matrix over all models of C:
                      uint16, row major, method after method, value / 65535 *
                      the method's scale (meta.json)
  all/C/match/I.json  match explanations of the pairs (I, J), I < J: every pair
                      if there are at most 2000, else every model with its
                      --neighbours nearest neighbours under the match
  logic/sources.json  every pattern's clauses as written in relational/entities.pl and patterns.pl
  logic/C/G/M.json    per model the proof of every distinct pattern instance and,
                      for every feature pattern it lacks, why not
                      (relational/explain.py)
  meshes/C/G/M.bin    triangulation of the canonical extraction (M.mesh.npz),
                      little endian: uint32 counts (vertices, triangles, edge
                      points, edges), float32 xyz per vertex, uint32 abc per
                      triangle, uint32 canonical face index per triangle,
                      float32 xyz per edge point (segment pairs), uint32 offset
                      per edge plus one (edge k = canonical edge e<k+1>).
                      Without a canonical mesh: the generator's, no face
                      indices (0xffffffff) and no edges.
  step/C/G/M.<ext>    the original STEP file, for the provenance views
  content/C/G/M.json  what the STEP file says beyond the B-rep (canon/content.py:
                      header, entity census, product, units, colours, layers,
                      validation properties, PMI with its faces and graphics,
                      saved views), where M.content.json was extracted
  content/overview.json  per collection what its files carry (content.overview)

--update --collections C rebuilds collection C only and keeps the others.
--content-only refreshes content/ alone, from the extracted files
(python -m canon.content --tree ...), without recomputing anything else.

Distances come from simbench.synthetic.evaluate (method_distances), so the
viewer shows what the benchmarks score.
"""

import argparse
import json
import shutil
import struct
from collections import Counter
from itertools import combinations
from pathlib import Path
from types import SimpleNamespace

import numpy as np

from relational import deeplog_client
from relational.kernel import derive, features, load_weights
from simbench.synthetic import evaluate as ev

ROOT = Path(__file__).resolve().parent.parent
OUT = Path(__file__).resolve().parent / "data"

MATCH = "deeplog:match:match_best_s0"
DEFAULT_METHODS = (f"types,wl3,types-canon,wl3-canon,{MATCH},rel-log,rel,rel-block,rel-log-block,"
                   "rel-log+wl3-canon,rel-log-block+wl3-canon,chamfer-norm,d2")
ALL_PAIRS = 2000            # "all": explain every pair up to this many, else nearest neighbours

DESCRIPTIONS = {
    "types": "histogram of node labels of the parser's entity graph",
    "wl": "Weisfeiler-Lehman subtree features of the parser's entity graph",
    "gcn": "graph convolutional network embedding of the parser's entity graph",
    "types-canon": "histogram of node labels of the canonical graph",
    "wl3-canon": "Weisfeiler-Lehman (3 iterations) on the canonical graph",
    "wl2-canon": "Weisfeiler-Lehman (2 iterations) on the canonical graph",
    "rel": "relational pattern kernel: shared pattern instances (relational/vocabulary.pl)",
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


def model_record(key, m, src, stem, insts, proofs, vocab_of, out, fallback_mesh=None, keep_mesh=False):
    """One model as the viewer reads it (the "models" entries of groups/C/G.json),
    writing its STEP copy, mesh and logic under out. key: C/G/M; m: name, design,
    export, signature, volume; src: the STEP file; stem: its canonical files;
    insts: derive(..., support=True) of stem.pl; proofs: explain.proofs of it.
    Also used by viewer/serve.py for uploaded files."""
    cj = json.loads(Path(f"{stem}.json").read_text())
    feats = Counter(vocab_of(f) for inst, _ in insts for f in features(inst))
    step_rel = f"{key}{Path(src).suffix}"
    (out / "step" / step_rel).parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(src, out / "step" / step_rel)
    mesh_rel = f"meshes/{key}.bin"
    if keep_mesh and (out / mesh_rel).exists():
        with open(out / mesh_rel, "rb") as fh:
            nv, nf = struct.unpack("<II", fh.read(8))
    else:
        nv, nf = write_mesh(Path(f"{stem}.mesh.npz"), fallback_mesh, out / mesh_rel)
    write_json(out / "logic" / f"{key}.json", proofs)
    return {
        "name": m["name"], "key": key, "file": step_rel, "design": m["design"],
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
    }


def matrix(a):
    return [[None if (x is None or not np.isfinite(x)) else round(float(x), 6) for x in row]
            for row in np.asarray(a, float)]


def write_json(path, obj):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(obj, separators=(",", ":")))


# --------------------------------------------------------------------------
# collections: groups of models in simbench.synthetic's manifest format
# ({name, note, sweep, models: [{name, file, mesh, design, export, signature,
# volume}]}), files relative to the collection's root, plus ground truth

def synthetic():
    root = ev.HERE / "models"
    return SimpleNamespace(
        name="synthetic", title="synthetic benchmark", root=root, canon=ev.HERE / "canon",
        groups=json.loads((root / "manifest.json").read_text())["groups"],
        notions=list(ev.NOTIONS), truth=ev.truth,
        notion_notes={
            "geometry": "volume of symmetric difference / union, designs in their own frame",
            "topology": "L1 distance of (faces, edges, vertices, shells, solids)",
            "surfaces": "L1 distance of faces-per-surface-type counts",
            "edits": "number of design parameters that differ",
        },
        design_note="Generator parameters (<code>simbench/synthetic/generate.py</code>): the ground truth.")


def families():
    from simbench.families.data import design_vectors
    here = ROOT / "simbench" / "families"
    root = here / "models"
    groups = []
    for f in json.loads((root / "manifest.json").read_text())["families"]:
        groups.append({
            "name": f["name"], "sweep": None,
            "note": f"{len(f['parts'])} variants of the {f['name']} template ({f['split']} family); "
                    "ground truth: distance of the design parameters",
            "models": [{"name": p["name"], "file": p["file"], "mesh": p["mesh"], "design": p["params"],
                        "export": {"pose": {k: [round(x, 3) for x in v] if isinstance(v, list) else round(v, 3)
                                                    for k, v in p.get("pose", {}).items()}},
                        "signature": {"solids": 1, **p["signature"]}, "volume": p["volume"]}
                       for p in f["parts"]]})

    def truth(g):
        z = design_vectors([{"params": m["design"]} for m in g["models"]])
        return {"design": np.linalg.norm(z[:, None] - z[None], axis=2)}

    return SimpleNamespace(
        name="families", title="families benchmark", root=root, canon=here / "canon", groups=groups,
        notions=["design"], truth=truth,
        notion_notes={"design": "Euclidean distance of the design parameters, each standardised within the "
                                "family (positive reals on a log scale), as the benchmark's rank task"},
        design_note="Template parameters (<code>simbench/families/templates.py</code>): the ground truth is "
                    "their standardised distance within the family.")


def nist():
    from simbench.nist import data
    models = data.load_models()

    def truth(g):
        c = [m["design"]["geometry"] for m in g["models"]]
        return {"same geometry": np.array([[0.0 if a == b else 1.0 for b in c] for a in c])}

    return SimpleNamespace(
        name="nist", title="NIST PMI test cases", root=data.ROOT, canon=data.CANON,
        groups=[{"name": "nist", "sweep": None, "models": models,
                 "note": "NIST MBE PMI test cases, each part exported several ways by different CAD systems; "
                         "geometry-only files carry revision letters and may be other revisions"}],
        notions=["same geometry"], truth=truth,
        notion_notes={"same geometry": "0 for files of the same test case, or of stc and ftc cases with the same "
                                       "geometry (06, 07, 09, 10), else 1 (simbench/nist/data.py). ctc_03 is "
                                       "probably ctc_01 scaled by 1/3.5: kept apart"},
        design_note="Test case and STEP format (<code>simbench/nist/data.py</code>): the ground truth is the "
                    "test case, with stc and ftc cases of the same geometry merged.")


COLLECTIONS = {"synthetic": synthetic, "families": families, "nist": nist}


# --------------------------------------------------------------------------

def agreement(coll, names, dist, noise):
    """score[method][group][notion] = [agreement sum, triplets decided] (as evaluate.agreement)."""
    score = {nm: {g["name"]: {t: [0.0, 0] for t in coll.notions} for g in coll.groups} for nm in names}
    for g in coll.groups:
        tr = coll.truth(g)
        for a, b, c in ev.triplets(len(g["models"])):
            for t in coll.notions:
                s = ev.decides(tr[t], a, b, c, t)
                if s == 0:
                    continue
                for nm in names:
                    d = dist[nm][g["name"]]
                    x, y = d[a, b], d[a, c]
                    agree = 0.5 if ev.is_tie(x, y, noise[nm][g["name"]][1]) else float((x < y) == (s > 0))
                    cell = score[nm][g["name"]][t]
                    cell[0] += agree
                    cell[1] += 1
    return score


def lazy_match(res, folder, url):
    """Pair explanations as one file per model (pairs (i, j), i < j, in i.json), fetched by
    the viewer when a pair is shown; the group file keeps the similarity matrix."""
    per = {}
    for key, rec in res["pairs"].items():
        per.setdefault(int(key.split(",")[0]), {})[key] = rec
    for i, recs in per.items():
        write_json(folder / f"{i}.json", recs)
    return {"sim": res.get("sim"), "lazy": url}


def cached_similarity():
    """deeplog_client.similarity, remembered: the groups and "all" ask for the same matrix."""
    orig, memo = deeplog_client.similarity, {}

    def similarity(name, facts):
        key = (name, tuple(map(str, facts)))
        if key not in memo:
            memo[key] = orig(name, facts)
        return memo[key]
    deeplog_client.similarity = similarity


def build_collection(coll, args, profiles, vocab_of):
    C, root, canon = coll.name, coll.root, coll.canon
    groups = coll.groups
    names = ev.method_names(args.methods, profiles)
    try:
        graph_sets = ev.parser_graphs(root, groups, profiles)
    except SystemExit as e:                       # the STEP parser fails on some real files
        print(f"{C}: {e}; parser-graph methods left out")
        graph_sets = {p: [] for p in profiles}
        names = [n for n in names if not n.partition("[")[0].startswith(ev.GRAPH_METHODS) or "-canon" in n]
    dist, noise = ev.method_distances(names, groups, root, profiles, graph_sets, canon, args.points)
    score = agreement(coll, names, dist, noise)
    stem = {(g["name"], m["name"]): canon / Path(m["file"]).with_suffix("") for g in groups for m in g["models"]}
    derived = derive([f"{s}.pl" for s in stem.values()], support=True)
    match = (deeplog_client.explain(args.match, [[f"{stem[(g['name'], m['name'])]}.pl" for m in g["models"]]
                                                 for g in groups]) if args.match else None)

    from relational import explain
    proofs = explain.proofs([f"{s}.pl" for s in stem.values()])

    listing = []
    for gi, g in enumerate(groups):
        G, models = g["name"], []
        for m in g["models"]:
            s = stem[(G, m["name"])]
            models.append(model_record(f"{C}/{G}/{m['name']}", m, root / m["file"], s, derived[f"{s}.pl"],
                                       proofs[f"{s}.pl"], vocab_of, OUT, root / m["mesh"], args.no_meshes))
        tr = coll.truth(g)
        write_json(OUT / "groups" / C / f"{G}.json", {
            "name": G, "collection": C, "note": g["note"], "sweep": g["sweep"], "models": models,
            "truth": {t: matrix(tr[t]) for t in coll.notions},
            "dist": {nm: matrix(dist[nm][G]) for nm in names},
            "noise": {nm: list(noise[nm][G]) for nm in names},
            "score": {nm: {t: score[nm][G][t] for t in coll.notions} for nm in names},
            "match": lazy_match(match["groups"][gi], OUT / "groups" / C / G / "match",
                                f"groups/{C}/{G}/match") if match else None,
        })
        listing.append({"name": G, "note": g["note"], "n": len(models)})
    print(f"{C}: {len(groups)} groups, {sum(len(g['models']) for g in groups)} models, {len(names)} methods",
          flush=True)

    write_content(coll)
    entry = {"name": C, "title": coll.title, "notions": coll.notions, "notion_notes": coll.notion_notes,
             "design_note": coll.design_note, "methods": names, "groups": listing, "all": None,
             "match_model": match["model"] if match else None}
    if len(groups) > 1:
        entry["all"] = build_all(coll, args, names, profiles, graph_sets, stem)
    return entry


def write_logic(coll):
    """logic/C/G/M.json per model: the proofs and why-nots of relational/explain.py,
    for a change in the patterns or the background knowledge that leaves the
    instances as they are (otherwise rebuild)."""
    from relational import explain
    keys = {f"{coll.canon / Path(m['file']).with_suffix('')}.pl": f"{coll.name}/{g['name']}/{m['name']}"
            for g in coll.groups for m in g["models"]}
    for f, proofs in explain.proofs(list(keys)).items():
        write_json(OUT / "logic" / f"{keys[f]}.json", proofs)


def write_content(coll):
    """content/C/G/M.json per model with an extracted M.content.json; returns the
    collection's overview."""
    found = []
    for g in coll.groups:
        for m in g["models"]:
            src = Path(f"{coll.canon / Path(m['file']).with_suffix('')}.content.json")
            if src.exists():
                dst = OUT / "content" / coll.name / g["name"] / f"{m['name']}.json"
                dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(src, dst)
                found.append(json.loads(src.read_text()))
    from canon.content import overview
    ov = overview(found)
    path = OUT / "content" / "overview.json"
    allov = json.loads(path.read_text()) if path.exists() else {}
    allov[coll.name] = {"title": coll.title, **ov}
    write_json(path, allov)
    print(f"{coll.name}: STEP content of {len(found)} models", flush=True)
    return ov


def rebuild_match(coll, args):
    """--match-only: the match explanations of a collection again (the pairs explained
    before: every pair of each group, and in "all" the pairs found in its match files),
    the group files' similarity matrices updated; returns the model info for the index."""
    C, canon = coll.name, coll.canon
    stem = {(g["name"], m["name"]): canon / Path(m["file"]).with_suffix("") for g in coll.groups for m in g["models"]}
    match = deeplog_client.explain(args.match, [[f"{stem[(g['name'], m['name'])]}.pl" for m in g["models"]]
                                                for g in coll.groups])
    for gi, g in enumerate(coll.groups):
        G = g["name"]
        shutil.rmtree(OUT / "groups" / C / G / "match", ignore_errors=True)
        path = OUT / "groups" / C / f"{G}.json"
        rec = json.loads(path.read_text())
        rec["match"] = lazy_match(match["groups"][gi], OUT / "groups" / C / G / "match", f"groups/{C}/{G}/match")
        write_json(path, rec)
    folder = OUT / "all" / C / "match"
    if folder.exists():
        pairs = sorted([int(i), int(j)] for f in folder.glob("*.json")
                       for i, j in (k.split(",") for k in json.loads(f.read_text())))
        flat = [(g["name"], m) for g in coll.groups for m in g["models"]]
        files = [f"{stem[(G, m['name'])]}.pl" for G, m in flat]
        res = deeplog_client.explain(args.match, [{"files": files, "pairs": pairs}])["groups"][0]
        shutil.rmtree(folder)
        lazy_match(res, folder, f"all/{C}/match")
    print(f"{C}: match explanations refreshed", flush=True)
    return match["model"]


def build_all(coll, args, names, profiles, graph_sets, stem):
    """The pseudo group "all" of a collection: distances as uint16 per method, match
    explanations for all pairs or each model's nearest neighbours, one file per model."""
    C, groups = coll.name, coll.groups
    flat = [(g["name"], m) for g in groups for m in g["models"]]
    pseudo = [{"name": "all", "models": [{**m, "group": G, "index": k} for k, (G, m) in enumerate(flat)]}]
    dist, noise = ev.method_distances(names, pseudo, coll.root, profiles, graph_sets, coll.canon, args.points)
    n = len(flat)
    every = n * (n - 1) // 2 <= ALL_PAIRS
    out = OUT / "all" / C
    out.mkdir(parents=True, exist_ok=True)
    scale = {}
    with open(out / "dist.bin", "wb") as fh:
        for nm in names:
            d = np.nan_to_num(np.asarray(dist[nm]["all"], float), nan=0.0)
            mx = float(d.max()) or 1.0
            scale[nm] = mx
            fh.write(np.round(d / mx * 65535).astype("<u2").tobytes())
    pairs = []
    if args.match:
        if every:
            pairs = [[i, j] for i, j in combinations(range(n), 2)]
        else:
            d = np.asarray(dist[args.match]["all"], float)
            near = set()
            for i in range(n):
                order = [j for j in np.argsort(d[i], kind="stable") if j != i][:args.neighbours]
                near |= {(min(i, int(j)), max(i, int(j))) for j in order}
            pairs = [list(p) for p in sorted(near)]
        files = [f"{stem[(G, m['name'])]}.pl" for G, m in flat]
        lazy_match(deeplog_client.explain(args.match, [{"files": files, "pairs": pairs}])["groups"][0],
                   out / "match", f"all/{C}/match")
    explained = "all pairs" if every else f"each model with its {args.neighbours} nearest neighbours under the match"
    write_json(out / "meta.json", {
        "models": [[G, m["name"]] for G, m in flat], "methods": names, "scale": scale,
        "noise": {nm: list(noise[nm]["all"]) for nm in names}, "explained": explained, "pairs": len(pairs)})
    print(f"{C}/all: {n} models, {len(pairs)} explained pairs, "
          f"{(out / 'dist.bin').stat().st_size / 1e6:.1f} MB of distances", flush=True)
    return {"n": n, "explained": explained}


def main():
    global OUT
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--collections", default="synthetic,families,nist")
    ap.add_argument("--methods", default=DEFAULT_METHODS)
    ap.add_argument("--features", default="none,fold,raw")
    ap.add_argument("--points", type=int, default=2048)
    ap.add_argument("--neighbours", type=int, default=10, help='"all": explained neighbours per model')
    ap.add_argument("--no-meshes", action="store_true", help="keep existing mesh files")
    ap.add_argument("--content-only", action="store_true", help="refresh content/ only")
    ap.add_argument("--logic-only", action="store_true",
                    help="refresh logic/ only (the rules changed, their instances did not)")
    ap.add_argument("--update", action="store_true",
                    help="rebuild only --collections, keeping the others (and the feature vocabulary) of the existing build")
    ap.add_argument("--match", default=MATCH, help="deeplog match method to explain ('' for none)")
    ap.add_argument("--match-only", action="store_true",
                    help="refresh the match explanations only (groups, all, the index's match_model), "
                         "for the pairs explained before; the rest of the build stays")
    ap.add_argument("--out", default=str(Path(__file__).resolve().parent / "data"), help="output folder (the viewer reads viewer/data)")
    args = ap.parse_args()
    OUT = Path(args.out).resolve()

    if args.content_only:
        for c in args.collections.split(","):
            shutil.rmtree(OUT / "content" / c, ignore_errors=True)
            write_content(COLLECTIONS[c]())
        return
    if args.match_only:
        index = json.loads((OUT / "index.json").read_text())
        for c in args.collections.split(","):
            model = rebuild_match(COLLECTIONS[c](), args)
            for e in index["collections"]:
                if e["name"] == c:
                    e["match_model"] = model
        write_json(OUT / "index.json", index)
        return
    if args.logic_only:
        from relational import explain
        write_json(OUT / "logic" / "sources.json", explain.sources())
        for c in args.collections.split(","):
            write_logic(COLLECTIONS[c]())
        return
    cached_similarity()
    profiles = args.features.split(",")
    vocab, index = [], {}
    old = json.loads((OUT / "index.json").read_text()) if args.update and (OUT / "index.json").exists() else None
    if old:                                     # the other collections' feature indices stay valid
        vocab = list(old["feature_vocab"])
        index = {k: i for i, k in enumerate(vocab)}

    def vocab_of(k):
        if k not in index:
            index[k] = len(vocab)
            vocab.append(k)
        return index[k]

    # what an earlier build left (meshes stay with --no-meshes)
    for sub in ("groups", "all", "logic", "step", "content") + (() if args.no_meshes else ("meshes",)):
        if old:
            for c in args.collections.split(","):
                shutil.rmtree(OUT / sub / c, ignore_errors=True)
        else:
            shutil.rmtree(OUT / sub, ignore_errors=True)
    for stale in ("all.json", "logic.json"):
        (OUT / stale).unlink(missing_ok=True)

    from relational import explain
    write_json(OUT / "logic" / "sources.json", explain.sources())
    entries = [build_collection(COLLECTIONS[c](), args, profiles, vocab_of) for c in args.collections.split(",")]
    if old:                                     # in the earlier order, rebuilt ones replaced
        new = {e["name"]: e for e in entries}
        entries = [new.pop(e["name"], e) for e in old["collections"]] + list(new.values())
    names = list(dict.fromkeys(nm for e in entries for nm in e["methods"]))
    write_json(OUT / "index.json", {
        "collections": entries,
        "methods": [{"name": nm, "description": describe(nm),
                     "kind": "vector" if ev.is_vector_method(nm.partition("[")[0].partition("@")[0])
                     else "points"} for nm in names],
        "feature_vocab": vocab, "pattern_weights": load_weights(),
        "match_method": args.match or None,
    })
    size = sum(p.stat().st_size for p in OUT.rglob("*") if p.is_file())
    print(f"{OUT}: {(OUT / 'index.json').stat().st_size / 1e6:.1f} MB index, {size / 1e6:.0f} MB in all")


if __name__ == "__main__":
    main()
