"""Generate the synthetic similarity benchmark (run in the `cadquery` env).

    ~/anaconda3/envs/cadquery/bin/python -m simbench.synthetic.generate [--out simbench/synthetic/models]

For each model of each group in shapes.py it writes

  <out>/<group>/<model>.step   the exported model
  <out>/<group>/<model>.npz    its triangulation (vertices, faces) in the
                               exported frame, for point-cloud methods

and <out>/manifest.json with, per group, the models' parameters, B-rep
signatures and the pairwise geometric ground truth.

Ground truth (all within a group; see evaluate.py for how it is used):

  geometry    vol(A xor B) / vol(A or B) of the designs in their own frame,
              before the export transforms: pose, scale, NURBS conversion and
              face splitting do not count, a mirror image does
  topology    counts of faces, edges, vertices, shells, solids
  surfaces    faces per surface type (plane, cylinder, B-spline, ...)
  edits       design parameters that differ (export parameters do not count)
"""

import argparse
import json
from collections import Counter
from pathlib import Path

import cadquery as cq
import numpy as np

from .shapes import GROUPS, apply_export

HERE = Path(__file__).resolve().parent


def signature(shape):
    return {
        "faces": len(shape.Faces()), "edges": len(shape.Edges()),
        "vertices": len(shape.Vertices()), "shells": len(shape.Shells()),
        "solids": len(shape.Solids()),
        "surface_types": dict(Counter(f.geomType() for f in shape.Faces())),
    }


def mesh(shape):
    bb = shape.BoundingBox()
    v, f = shape.tessellate(1e-3 * bb.DiagonalLength, 0.1)
    return np.array([p.toTuple() for p in v]), np.array(f, dtype=np.int64)


def xor_ratio(a, b):
    va, vb = a.Volume(), b.Volume()
    try:
        vi = a.intersect(b).Volume()
    except Exception:
        return None
    union = va + vb - vi
    return max(0.0, (va + vb - 2 * vi) / union) if union > 0 else None


def check_readback(shape, step):
    """The exported file must read back as the shape that was written: valid,
    same volume (or area, for sheets). Exports can break silently, e.g. a
    trimmed face whose loops cross the surface's seam."""
    back = cq.importers.importStep(str(step)).val()
    want, got = shape.Volume(), back.Volume()
    if want <= 1e-9:
        want, got = shape.Area(), back.Area()
    if not back.isValid() or abs(got - want) > 1e-3 * max(abs(want), 1e-9):
        raise RuntimeError(f"{step}: reads back {'invalid' if not back.isValid() else 'changed'} "
                           f"({got:.4g} instead of {want:.4g})")


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out", default=str(HERE / "models"))
    args = ap.parse_args()
    out = Path(args.out)
    manifest = {"groups": []}
    for g in GROUPS:
        print(f"{g.name}:", flush=True)
        (out / g.name).mkdir(parents=True, exist_ok=True)
        designs, models = [], []
        for m in g.models:
            design = g.build(m.design)
            shape = apply_export(design, m.export)
            step = out / g.name / f"{m.name}.step"
            shape.exportStep(str(step))
            check_readback(shape, step)
            v, f = mesh(shape)
            np.savez_compressed(out / g.name / f"{m.name}.npz", vertices=v, faces=f)
            sig = signature(shape)
            designs.append(design)
            models.append({"name": m.name, "file": str(step.relative_to(out)),
                           "mesh": str(step.with_suffix(".npz").relative_to(out)),
                           "design": m.design, "export": m.export, "signature": sig,
                           "volume": design.Volume()})
            print(f"  {m.name:<22} {sig['faces']:>4} faces {sig['edges']:>5} edges  "
                  f"{dict(sorted(sig['surface_types'].items()))}", flush=True)
        n = len(designs)
        geo = [[0.0] * n for _ in range(n)]
        for i in range(n):
            for j in range(i + 1, n):
                geo[i][j] = geo[j][i] = xor_ratio(designs[i], designs[j])
        manifest["groups"].append({"name": g.name, "note": g.note, "models": models,
                                   "geometry": geo,
                                   "sweep": list(g.sweep) if g.sweep else None})
    (out / "manifest.json").write_text(json.dumps(manifest, indent=1))
    print(f"manifest: {out / 'manifest.json'}")


if __name__ == "__main__":
    main()
