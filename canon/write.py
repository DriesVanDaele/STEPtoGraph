"""Last step of the canonical representation: the output files (any env).

    python -m canon.write IN.reference.json -o OUT_STEM

From the document of canon.reference it writes

  OUT_STEM.pl         the canonical graph as Prolog facts (spec 6.2): node/2,
                      attr/3, edge/3, prov/2 (STEP ids), meta/2; read by
                      relational/patterns.pl
  OUT_STEM.json       the same graph for Python and the viewer: nodes with
                      attributes, edges, and meta, which holds the pipeline log
  OUT_STEM.mesh.npz   the triangulation of canon.read with every triangle
                      relabelled to its canonical face, and a polyline per
                      canonical edge (its raw edges joined): for viewers, not
                      for similarity

The pipeline log (meta.pipeline) is a readable summary of what each stage did,
one record per stage, assembled here from what the stages recorded. Earlier
stages record raw faces (canon.read numbers faces before they are merged);
here they are named by the canonical face they ended up in (f3), through
merge.face_of_raw.
"""

import json
import math
import sys
from pathlib import Path

import numpy as np

from canon import EXTRACTOR_VERSION
from canon.geom import EPS
from canon.stage import load, require


# --------------------------------------------------------------------------
#   Pipeline log
# --------------------------------------------------------------------------

HEALING = ("Level 0 only: defects are recorded, not repaired. OpenCascade's built-in reader "
           "repair runs with its defaults; its effects are reconstructed where visible "
           "(faces split from one STEP face) but not logged by the reader itself. Healing "
           "levels 1-3 (spec 4.2) are not yet implemented.")


def pipeline_log(doc):
    """What each stage did: one record per stage, in the order they ran;
    changes name the canonical elements (f3, e12) and the STEP ids involved."""
    rd, raw, g, ref = doc["read"], doc["raw"], doc["graph"], doc["reference"]
    gid = doc["merge"]["face_of_raw"]
    node = lambda i: f"f{gid[i] + 1}"
    clean = lambda ids: [i for i in ids if i]
    recs, erecs, faces, edges = raw["faces"], raw["edges"], g["faces"], g["edges"]
    dropped = {**rd["dropped"], **doc["merge"]["dropped"]}

    file_step = {"step": "file", "title": "STEP file as declared", **rd["declared"]}
    defects = []
    for d in rd["defects"]:
        d = dict(d)
        if "raw_face" in d:
            d["node"] = node(d.pop("raw_face"))
        defects.append(d)
    splits = []
    for sp in rd["reader_splits"]:
        sp = dict(sp)
        sp["nodes"] = sorted({node(k) for k in sp.pop("raw_faces")}, key=lambda x: int(x[1:]))
        splits.append(sp)
    read = {"step": "read", "title": "Reading (OpenCascade)", "reader": rd["reader"],
            "faces": len(recs), "edges": len(erecs) + sum(len(rd["dropped"][k]) for k in ("degenerated", "seam")),
            "step_faces": rd["step_faces"], "valid": rd["valid"], "defects": defects,
            "reader_splits": splits, "healing": HEALING}
    if rd["outside_solids"]:                            # what was left out
        read["outside_solids"] = {**rd["outside_solids"], "note": "faces and edges outside the solids "
                                  "(supplemental or construction geometry) are left out"}
    units = {"step": "units", "title": "Units", "file_unit": rd["declared"]["length_unit"], "to": "mm, radians",
             "note": "OpenCascade converts lengths to mm while reading"}
    rec_faces = [{"node": f"f{k + 1}", "from": recs[i]["recognised_from"], "to": f["surface"],
                  "prov": recs[i]["prov"]}
                 for k, f in enumerate(faces) for i in f["members"] if "recognised_from" in recs[i]]
    rec_edges = [{"node": f"e{k + 1}", "from": e["recognised_from"], "to": e["curve"], "prov": e["prov"]}
                 for k, e in enumerate(edges) if e.get("recognised_from")]
    recognise = {"step": "recognise", "title": "Analytic recognition (S2.2)", "eps_mm": EPS,
                 "faces": rec_faces, "edges": rec_edges}
    n = doc["normalise"]
    normalise = {"step": "normalise", "title": "Pose and scale (S3)", "centroid_mm": n["centroid_mm"],
                 "scale_L_mm": n["scale_L_mm"], "kind": n["kind"],
                 "note": "positions relative to the centroid; pattern sizes relative to L; "
                         "orientation not yet canonical"}
    merge = {"step": "merge", "title": "Merging and cleanup (S2.3)",
             "faces": [{"node": f"f{k + 1}", "from": f["prov"], "count": len(f["members"]), "surface": f["surface"]}
                       for k, f in enumerate(faces) if len(f["members"]) > 1],
             "edges": [{"node": f"e{k + 1}", "from": e["prov"], "count": len(e["members"]), "curve": e["curve"]}
                       for k, e in enumerate(edges) if len(e["members"]) > 1],
             "dropped": {k: clean(v) for k, v in dropped.items()},
             "dropped_counts": {k: len(v) for k, v in dropped.items()},
             "faces_before": len(recs), "faces_after": len(faces),
             "edges_before": len(erecs), "edges_after": len(edges)}
    reference = {"step": "reference", "title": "Canonical graph (S4, S5)", "bodies": len(g["bodies"]),
                 "faces": len(faces), "edges": len(edges), "vertices": len(g["vertices"]),
                 "directions": len(ref["directions"]), "axes": len(ref["axes"]),
                 "planes": len(ref["planes"]), "centres": len(ref["centres"]),
                 "note": "faces and edges (L1) share direction, axis, plane and centre nodes (L2) "
                         "within eps; ids follow a deterministic sort"}
    return [file_step, read, units, recognise, normalise, merge, reference]


def meta(doc):
    rd, gid = doc["read"], doc["merge"]["face_of_raw"]
    return {"source": rd["source"], "extractor_version": EXTRACTOR_VERSION,
            "scale_L": rd["mass"]["scale_L"], "epsilon_mm": EPS, "kind": rd["mass"]["kind"],
            "reader": rd["reader"], "valid": rd["valid"],                # healing level 0
            "outside_solids": rd["outside_solids"], "volume": rd["mass"]["volume"],
            "faces_before_merge": len(doc["raw"]["faces"]), "edges_before_merge": len(doc["raw"]["edges"]),
            # canonical face of each face in OpenCascade's order (TopExp::MapShapes,
            # as BRepNet / Fusion 360 Gallery .seg labels), to carry per-face labels over
            "occ_faces": [f"f{k + 1}" for k in gid],
            "pipeline": pipeline_log(doc)}


# --------------------------------------------------------------------------
#   Mesh: raw triangulation relabelled
# --------------------------------------------------------------------------

def mesh(doc):
    """The canonical mesh, or None when the document carries no raw mesh."""
    rm = doc.get("raw_mesh")
    if rm is None:
        return None
    gid = np.array(doc["merge"]["face_of_raw"], np.uint32)
    pts, offs = rm["edge_points"], rm["raw_edge_offsets"]
    pieces, offsets = [], [0]
    for e in doc["graph"]["edges"]:
        for r in e["members"]:
            pieces.append(pts[offs[r]:offs[r + 1]])
        offsets.append(offsets[-1] + sum(len(pts[offs[r]:offs[r + 1]]) for r in e["members"]))
    return {"vertices": rm["vertices"], "faces": rm["faces"],
            "face_ids": gid[rm["raw_face_ids"]] if len(rm["raw_face_ids"]) else np.zeros(0, np.uint32),
            "edge_points": (np.concatenate(pieces) if pieces else np.zeros((0, 3), np.float32)).reshape(-1, 3),
            "edge_offsets": np.array(offsets, np.uint32)}


# --------------------------------------------------------------------------
#   Graph: Prolog facts and JSON
# --------------------------------------------------------------------------

def num(x):
    if not math.isfinite(x) or abs(x) < 1e-9:           # float noise (and -0) -> 0
        return "0"
    return f"{x:.9g}"


def term(v):
    if isinstance(v, (tuple, list)) and len(v) == 3 and all(isinstance(x, float) for x in v):
        return "v(" + ",".join(num(x) for x in v) + ")"
    if isinstance(v, float):
        return num(v)
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, int):
        return str(v)
    return str(v)


FACE_ATTRS = ("surface", "side", "area", "centroid", "radius", "semi_angle",
              "major_radius", "minor_radius", "normal", "offset")
EDGE_ATTRS = ("curve", "length", "convexity", "dihedral", "radius")


def write(doc, stem):
    """Write STEM.pl, STEM.json and (with a raw mesh) STEM.mesh.npz; returns the meta."""
    require(doc, "write", ["read", "normalise", "merge", "reference"])
    g, ref = doc["graph"], doc["reference"]
    m = meta(doc)
    lines, nodes, links = [], [], []
    ids = {}

    def node(nid, ntype, label):
        ids[nid] = len(nodes)
        nodes.append({"id": nid, "type": ntype, "label": label, "attrs": {}})
        lines.append(f"node({nid}, {ntype}).")

    def attr(nid, k, v):
        lines.append(f"attr({nid}, {k}, {term(v)}).")
        nodes[ids[nid]]["attrs"][k] = (list(v) if isinstance(v, tuple) else v)

    def link(kind, a, b):
        lines.append(f"edge({kind}, {a}, {b}).")
        links.append([a, b, kind])

    lines.append(f"meta(scale_L, {num(m['scale_L'])}).")
    lines.append(f"meta(epsilon_mm, {num(m['epsilon_mm'])}).")
    lines.append(f"meta(kind, {m['kind']}).")
    lines.append(f"meta(valid, {'true' if m['valid'] else 'false'}).")
    lines.append(f"meta(reader, {m['reader']}).")
    lines.append(f"meta(extractor_version, {m['extractor_version']}).")
    lines.append(f"meta(faces_before_merge, {m['faces_before_merge']}).")
    lines.append(f"meta(edges_before_merge, {m['edges_before_merge']}).")
    for b, body in enumerate(g["bodies"], 1):
        node(f"b{b}", "body", f"body:{body['kind']}")
        attr(f"b{b}", "kind", body["kind"])
        for s, sh in enumerate(body["shells"], 1):
            sid = f"s{b}_{s}"
            node(sid, "shell", "shell:" + ("outer" if sh["outer"] else "inner"))
            attr(sid, "outer", sh["outer"])
            link("contains", f"b{b}", sid)
            for f in sh["faces"]:
                link("contains", sid, f"f{f + 1}")
    for k, f in enumerate(g["faces"], 1):
        fid = f"f{k}"
        node(fid, "face", f"face:{f['surface']}:{f.get('side', '-')}")
        for key in FACE_ATTRS:
            if key in f:
                attr(fid, key, f[key])
        lines.append(f"prov({fid}, {list(f['prov'])}).")        # STEP entity ids
        nodes[ids[fid]]["attrs"]["prov"] = list(f["prov"])
    for k, e in enumerate(g["edges"], 1):
        eid = f"e{k}"
        node(eid, "edge", f"edge:{e['curve']}:{e['convexity']}")
        for key in EDGE_ATTRS:
            if key in e:
                attr(eid, key, e[key])
        if e.get("prov"):
            lines.append(f"prov({eid}, {list(e['prov'])}).")
            nodes[ids[eid]]["attrs"]["prov"] = list(e["prov"])
        for f in e["faces"]:
            link("bounds", eid, f"f{f + 1}")
        for v in e["vertices"]:
            link("uses", eid, f"v{v + 1}")
    for k, v in enumerate(g["vertices"], 1):
        node(f"v{k}", "vertex", "vertex")
        attr(f"v{k}", "point", tuple(float(x) for x in v["point"]))
    for k, d in enumerate(ref["directions"], 1):
        node(f"d{k}", "direction", "direction")
        attr(f"d{k}", "vector", d)
    for k, (dc, p) in enumerate(ref["axes"], 1):
        node(f"a{k}", "axis", "axis")
        attr(f"a{k}", "point", p)
        link("on", f"a{k}", f"d{dc + 1}")
    for k, (dc, off) in enumerate(ref["planes"], 1):
        node(f"p{k}", "plane", "plane")
        attr(f"p{k}", "offset", off)
        link("on", f"p{k}", f"d{dc + 1}")
    for k, p in enumerate(ref["centres"], 1):
        node(f"c{k}", "centre", "centre")
        attr(f"c{k}", "point", p)

    def owner(o):
        return f"{'f' if o[0] == 'f' else 'e'}{o[1] + 1}"

    # faces link to their plane or axis, not to the direction directly; edges
    # (circles) link to their axis and centre
    for links_key, prefix in (("axis_links", "a"), ("plane_links", "p"), ("centre_links", "c")):
        for o, c in ref[links_key]:
            link("on", owner(o), f"{prefix}{c + 1}")
    Path(stem).parent.mkdir(parents=True, exist_ok=True)
    Path(f"{stem}.pl").write_text("\n".join(lines) + "\n")
    Path(f"{stem}.json").write_text(json.dumps({
        "meta": m, "nodes": nodes,
        "edges": [[ids[a], ids[b], kind] for a, b, kind in links]}))
    me = mesh(doc)
    if me is not None:
        np.savez_compressed(f"{stem}.mesh.npz", **me)
    return m


def main(argv):
    import argparse
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("input", help="document of canon.reference")
    ap.add_argument("-o", "--out-stem", required=True)
    args = ap.parse_args(argv)
    write(load(args.input), args.out_stem)
    print(f"write: {args.out_stem}.pl, .json, .mesh.npz")


if __name__ == "__main__":
    main(sys.argv[1:])
