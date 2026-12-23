"""Stage 4 of the canonical representation: shared reference nodes (any env).

    python -m canon.reference IN.merge.json -o OUT.json

Makes explicit what faces and edges share (spec S5, level L2), so that the
patterns can ask "on one axis", "parallel", "on one circle" without comparing
numbers themselves:

  directions  plane normals, cylinder / cone / torus axes and circle axes,
              up to sign, clustered within EPS / L (angle)
  axes        lines of cylinders, cones, tori and circles: one direction
              cluster, within EPS of each other
  planes      planar faces with one direction and offset (within EPS)
  centres     centres of spheres, tori and circles, within EPS

Each reference node lists the faces and edges on it (links), as (kind, index)
with kind "f" or "e". Clusters are formed greedily in a sorted order, so the
result is deterministic.
"""

import sys

from canon.geom import EPS, canonical_sign, cluster, dot, line_distance, norm, sub
from canon.stage import require


def reference(doc):
    require(doc, "reference", ["read", "normalise", "merge"])
    faces, edges = doc["graph"]["faces"], doc["graph"]["edges"]
    atol = EPS / doc["normalise"]["scale_L_mm"]

    dir_items = []                                       # (owner, direction)
    for k, f in enumerate(faces):
        if "normal" in f:
            dir_items.append((("f", k), canonical_sign(f["normal"])))
        if "axis_dir" in f:
            dir_items.append((("f", k), canonical_sign(f["axis_dir"])))
    for k, e in enumerate(edges):
        if e["curve"] == "circle":
            dir_items.append((("e", k), canonical_sign(e["direction"])))
    dir_items.sort(key=lambda it: tuple(round(x, 6) for x in it[1]))
    dcl, dreps = cluster([d for _, d in dir_items], lambda a, b: abs(dot(a, b)) > 1 - atol)
    dir_of = {}
    for (owner, d), c in zip(dir_items, dcl):
        dir_of.setdefault(owner, []).append(c)

    axis_items = []                                      # (owner, dir cluster, point)
    for k, f in enumerate(faces):
        if "axis_dir" in f:
            axis_items.append((("f", k), dir_of[("f", k)][-1], f["axis_point"]))
    for k, e in enumerate(edges):
        if e["curve"] == "circle":
            axis_items.append((("e", k), dir_of[("e", k)][-1], e["centre"]))
    axis_items.sort(key=lambda it: (it[1], tuple(round(x, 6) for x in it[2])))
    acl, areps = cluster([(d, p) for _, d, p in axis_items],
                         lambda a, b: a[0] == b[0] and line_distance(a[1], b[1], dreps[a[0]]) < EPS)

    plane_items = []                                     # (owner, dir cluster, signed offset)
    for k, f in enumerate(faces):
        if f["surface"] == "plane":
            dc = dir_of[("f", k)][0]
            off = f["offset"] * (1 if dot(f["normal"], dreps[dc]) > 0 else -1)
            plane_items.append((("f", k), dc, off))
    plane_items.sort(key=lambda it: (it[1], round(it[2], 6)))
    pcl, preps = cluster([(d, o) for _, d, o in plane_items],
                         lambda a, b: a[0] == b[0] and abs(a[1] - b[1]) < EPS)

    centre_items = []
    for k, f in enumerate(faces):
        if "centre" in f:
            centre_items.append((("f", k), f["centre"]))
    for k, e in enumerate(edges):
        if e["curve"] == "circle":
            centre_items.append((("e", k), e["centre"]))
    centre_items.sort(key=lambda it: tuple(round(x, 6) for x in it[1]))
    ccl, creps = cluster([p for _, p in centre_items], lambda a, b: norm(sub(a, b)) < EPS)

    doc["reference"] = {
        "directions": dreps, "axes": [(d, p) for d, p in areps], "planes": preps, "centres": creps,
        "dir_links": [(o, c) for (o, _), c in zip(dir_items, dcl)],
        "axis_links": [(o, c) for (o, _, _), c in zip(axis_items, acl)],
        "plane_links": [(o, c) for (o, _, _), c in zip(plane_items, pcl)],
        "centre_links": [(o, c) for (o, _), c in zip(centre_items, ccl)],
    }
    doc["stages"].append("reference")
    return doc


if __name__ == "__main__":
    from canon.stage import cli
    cli(reference, sys.argv[1:])
