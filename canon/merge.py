"""Stage 3 of the canonical representation: merging and cleanup (any env).

    python -m canon.merge IN.normalise.json -o OUT.json

CAD systems split faces and edges differently (a cylinder in two halves, a
circle in arcs); this stage undoes such splits, so that one surface is one
face whatever the file (spec S2.3):

  faces     adjacent raw faces on the same surface (type, side, parameters
            within EPS, angles within EPS / L) across a smooth edge become one
            canonical face: areas add up, the centroid is the area-weighted
            mean, prov joins
  edges     raw edges inside a merged face are dropped; raw edges between the
            same two canonical faces on the same curve become one canonical
            edge (lengths add up)
  vertices  the end points of the canonical edges, within EPS; a vertex that only
            marks where an edge was split (between two of its pieces, on no
            other edge) is dropped, but a closed chain keeps one
  bodies    solids and shells, with their canonical faces

Provenance: a canonical face and edge lists its raw faces / edges (members), a
vertex its canonical edges, and merge.face_of_raw maps every raw face to its
canonical face, so that anything recorded about raw faces (defects, reader
splits, triangles) can be carried over. Canonical faces and edges are numbered
in a deterministic order (raw order of their first member; edges sorted by
their faces and curve), not yet a canonical form.
"""

import sys

from canon.geom import EPS, UnionFind, canonical_sign, dot, line_distance, mul, norm, sub
from canon.stage import require

FACE_RAW_ONLY = ("recognised_from", "split")              # stays with the raw face
EDGE_RAW_ONLY = ("faces", "vertex_points", "recognised_from")


def same_surface(a, b, atol):
    if a["surface"] != b["surface"] or a["surface"] in ("bspline", "other"):
        return False
    if a.get("side") != b.get("side"):
        return False
    if a["surface"] == "plane":
        return dot(a["normal"], b["normal"]) > 1 - atol and abs(a["offset"] - b["offset"]) < EPS
    for k in ("radius", "semi_angle", "major_radius", "minor_radius"):
        if (k in a) != (k in b) or (k in a and abs(a[k] - b[k]) > EPS):
            return False
    if "axis_dir" in a:
        if abs(dot(a["axis_dir"], b["axis_dir"])) < 1 - atol:
            return False
        if line_distance(a["axis_point"], b["axis_point"], a["axis_dir"]) > EPS:
            return False
    if "centre" in a and norm(sub(a["centre"], b["centre"])) > EPS:
        return False
    return True


def merged_faces(recs, groups):
    out = []
    for members in groups:
        first = recs[members[0]]
        m = {k: v for k, v in first.items() if k not in FACE_RAW_ONLY}
        area = sum(recs[i]["area"] for i in members)
        m["area"] = area
        m["centroid"] = mul(tuple(sum(recs[i]["centroid"][k] * recs[i]["area"] for i in members)
                                  for k in range(3)), 1 / area) if area > 0 else first["centroid"]
        m["prov"] = sorted(p for i in members for p in recs[i]["prov"])
        m["members"] = members
        out.append(m)
    return out


def curve_key(er):
    k = [er["curve"]]
    if "direction" in er:
        k.append(tuple(round(x / 1e-6) for x in canonical_sign(er["direction"])))
    if "centre" in er:
        k.append(tuple(round(x / 1e-3) for x in er["centre"]))
        k.append(round(er["radius"] / 1e-3))
    return tuple(k)


def merge(doc):
    require(doc, "merge", ["read", "normalise"])
    recs, erecs = doc["raw"]["faces"], doc["raw"]["edges"]
    atol = EPS / doc["normalise"]["scale_L_mm"]              # angular tolerance (spec 5.3)

    # faces: adjacent, on the same surface, across a smooth edge
    uf = UnionFind(len(recs))
    for er in erecs:
        if len(er["faces"]) == 2 and er["convexity"] == "smooth":
            a, b = er["faces"]
            if same_surface(recs[a], recs[b], atol):
                uf.union(a, b)
    roots = sorted({uf.find(i) for i in range(len(recs))})
    groups = [[i for i in range(len(recs)) if uf.find(i) == r] for r in roots]
    gid = {i: k for k, g in enumerate(groups) for i in g}
    faces = merged_faces(recs, groups)

    # edges between merged faces; drop interior ones; merge edges between the
    # same pair of faces on the same curve
    dropped = {"interior": [], "split_vertices": []}
    by_pair = {}
    for r, er in enumerate(erecs):
        fs = tuple(sorted({gid[i] for i in er["faces"]}))
        if len(er["faces"]) == 2 and len(fs) == 1:
            dropped["interior"].extend(er["prov"])           # interior after merging
            continue
        by_pair.setdefault((fs, curve_key(er), er["convexity"]), []).append(r)
    edges = []
    for (fs, _, conv), rs in sorted(by_pair.items(), key=lambda kv: (kv[0][0], str(kv[0][1:]))):
        ers = [erecs[r] for r in rs]
        e = {k: v for k, v in ers[0].items() if k not in EDGE_RAW_ONLY}
        e["length"] = sum(x["length"] for x in ers)
        if "dihedral" in e:
            e["dihedral"] = sum(x.get("dihedral", 0) for x in ers) / len(ers)
        e["faces"] = list(fs)
        e["prov"] = sorted(p for x in ers for p in x["prov"])
        e["members"] = rs
        e["recognised_from"] = next((x["recognised_from"] for x in ers if "recognised_from" in x), None)
        edges.append(e)

    # vertices: end points of the surviving edges
    vkey, vertices = {}, []
    for k, e in enumerate(edges):
        for r in e["members"]:
            for q in erecs[r]["vertex_points"]:
                p = tuple(round(x / EPS) for x in q)
                if p not in vkey:
                    vkey[p] = len(vertices)
                    vertices.append({"point": mul(p, EPS), "edges": set(), "pieces": set()})
                vertices[vkey[p]]["edges"].add(k)
                vertices[vkey[p]]["pieces"].add((k, r))
    # a vertex inside a merged edge (between two of its pieces, on no other
    # edge) only marks where the original split was, e.g. a seam crossing a
    # circle: dropped; a closed chain keeps one, like an unsplit circle
    interior = [len(v["edges"]) == 1 and len(v["pieces"]) >= 2 for v in vertices]
    keep = [not x for x in interior]
    for k in range(len(edges)):
        own = [i for i, v in enumerate(vertices) if v["edges"] == {k}]
        if own and not any(keep[i] for i in own) and \
                not any(keep[i] for i, v in enumerate(vertices) if k in v["edges"]):
            keep[min(own, key=lambda i: vertices[i]["point"])] = True
    dropped["split_vertices"] = [None] * sum(1 for x in keep if not x)
    vertices = [{"point": v["point"], "edges": sorted(v["edges"])} for v, x in zip(vertices, keep) if x]
    for k, e in enumerate(edges):
        e["vertices"] = sorted(i for i, v in enumerate(vertices) if k in v["edges"])

    # bodies and shells
    bodies = [{"kind": b["kind"],
               "shells": [{"outer": sh["outer"], "faces": sorted({gid[i] for i in sh["raw_faces"]})}
                          for sh in b["shells"]]}
              for b in doc["raw"]["bodies"]]
    if not bodies:
        bodies.append({"kind": doc["read"]["mass"]["kind"],
                       "shells": [{"outer": True, "faces": list(range(len(faces)))}]})

    doc["merge"] = {"face_of_raw": [gid[i] for i in range(len(recs))], "dropped": dropped}
    doc["graph"] = {"faces": faces, "edges": edges, "vertices": vertices, "bodies": bodies}
    doc["stages"].append("merge")
    return doc


if __name__ == "__main__":
    from canon.stage import cli
    cli(merge, sys.argv[1:])
