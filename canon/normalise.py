"""Stage 2 of the canonical representation: pose and scale (any env).

    python -m canon.normalise IN.read.json -o OUT.json

Moves the part so that its centre of mass (measured by canon.read) is the
origin: every position of the raw faces and edges (centroids, axis points,
centres, apexes, edge end points) becomes relative to it, and a plane's
position becomes its offset along its normal. The scale L (radius of
gyration) is recorded, not applied: positions stay in mm, and the patterns
divide by L (relational/patterns.pl), so the stored graph stays readable in
real units.

Orientation is not yet canonical (spec S3): directions are as in the file.
The pattern vocabulary only uses quantities that do not depend on it
(radii, distances, gaps, angles, area shares, counts).

Normalisation comes before merging: the merge's tolerances then act in the
part's own frame, whatever the file's origin.
"""

import sys

from canon.geom import dot, sub
from canon.stage import require

FACE_POINTS = ("centroid", "axis_point", "centre", "apex")
EDGE_POINTS = ("centre",)


def normalise(doc):
    require(doc, "normalise", ["read"])
    mass = doc["read"]["mass"]
    c = mass["centre"]
    for f in doc["raw"]["faces"]:
        for k in FACE_POINTS:
            if k in f:
                f[k] = sub(f[k], c)
        if "plane_point" in f:                          # plane: signed offset along the outward normal
            f["offset"] = dot(sub(f.pop("plane_point"), c), f["normal"])
    for e in doc["raw"]["edges"]:
        for k in EDGE_POINTS:
            if k in e:
                e[k] = sub(e[k], c)
        e["vertex_points"] = [sub(p, c) for p in e["vertex_points"]]
    doc["normalise"] = {"centroid_mm": list(c), "scale_L_mm": mass["scale_L"], "kind": mass["kind"]}
    doc["stages"].append("normalise")
    return doc


if __name__ == "__main__":
    from canon.stage import cli
    cli(normalise, sys.argv[1:])
