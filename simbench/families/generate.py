"""Generate the families benchmark (run in the `cadquery` env).

    ~/anaconda3/envs/cadquery/bin/python -m simbench.families.generate
        [--out simbench/families/models] [--variants 20] [--test 8] [--seed 0] [--jobs N]

For each template of templates.py (one family per template) it samples
--variants parameter sets, builds and checks each part (one valid solid),
puts it in a random pose (rotation about a random axis, translation) and
writes

  <out>/<family>/<family>_<k>.step   the part
  <out>/<family>/<family>_<k>.npz    its triangulation, for point-cloud methods

and <out>/manifest.json: per family its split (train or test; --test
families are held out, chosen with --seed) and per part its parameters,
pose, B-rep signature and volume.

Labels: family (the design idea) for retrieval; the parameters give graded
similarity within a family (design edit distance, as the synthetic
benchmark's "edits" notion).
"""

import argparse
import json
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent


def make_part(job):
    """Worker: build, pose and export one part; returns its manifest entry or an error."""
    import cadquery as cq
    from .templates import TEMPLATES
    family, k, seed, out = job
    sample, build = TEMPLATES[family]
    rng = np.random.default_rng(seed)
    for attempt in range(20):
        params = sample(rng)
        try:
            shape = build(params)
            if shape.isValid() and len(shape.Solids()) == 1 and shape.Volume() > 0:
                break
        except Exception:
            pass
    else:
        return {"error": f"{family}_{k}: no valid part in 20 attempts"}
    axis = rng.normal(size=3)
    axis = (axis / np.linalg.norm(axis)).tolist()
    angle = float(rng.uniform(0, 360))
    shift = rng.uniform(-100, 100, 3).tolist()
    posed = shape.rotate(cq.Vector(0, 0, 0), cq.Vector(*axis), angle).translate(cq.Vector(*shift))
    name = f"{family}_{k:02d}"
    step = Path(out) / family / f"{name}.step"
    step.parent.mkdir(parents=True, exist_ok=True)
    posed.exportStep(str(step))
    bb = posed.BoundingBox()
    v, f = posed.tessellate(1e-3 * bb.DiagonalLength, 0.1)
    np.savez_compressed(step.with_suffix(".npz"), vertices=np.array([p.toTuple() for p in v]),
                        faces=np.array(f, dtype=np.int64))
    return {"name": name, "family": family, "file": f"{family}/{name}.step", "mesh": f"{family}/{name}.npz",
            "params": params, "pose": {"axis": axis, "angle": angle, "translate": shift},
            "signature": {"faces": len(shape.Faces()), "edges": len(shape.Edges()),
                          "surface_types": dict(Counter(fc.geomType() for fc in shape.Faces()))},
            "volume": shape.Volume()}


def main():
    from .templates import TEMPLATES
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out", default=str(HERE / "models"))
    ap.add_argument("--variants", type=int, default=20)
    ap.add_argument("--test", type=int, default=8, help="families held out for testing")
    ap.add_argument("--seed", type=int, default=0)
    ap.add_argument("--jobs", type=int, default=None)
    args = ap.parse_args()
    names = sorted(TEMPLATES)
    rng = np.random.default_rng(args.seed)
    test = set(rng.choice(names, args.test, replace=False).tolist())
    jobs = [(f, k, args.seed * 1_000_003 + 1000 * i + k, args.out)
            for i, f in enumerate(names) for k in range(args.variants)]
    with ProcessPoolExecutor(args.jobs) as pool:
        parts = list(pool.map(make_part, jobs))
    errors = [p["error"] for p in parts if "error" in p]
    for e in errors:
        print("FAILED", e)
    families = []
    for f in names:
        ps = [p for p in parts if p.get("family") == f]
        families.append({"name": f, "split": "test" if f in test else "train", "parts": ps})
        faces = [p["signature"]["faces"] for p in ps]
        print(f"{f:<14} {'test ' if f in test else 'train'} {len(ps):>3} parts, faces {min(faces)}-{max(faces)}")
    Path(args.out).mkdir(parents=True, exist_ok=True)
    (Path(args.out) / "manifest.json").write_text(json.dumps({"families": families}, indent=1))
    print(f"{sum(len(f['parts']) for f in families)} parts, {len(errors)} failures; "
          f"test families: {', '.join(sorted(test))}")


if __name__ == "__main__":
    main()
