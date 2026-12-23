"""Canonical representation of a STEP part: the whole chain (cadquery env).

    python -m canon.extract FILE.step [-o OUT_STEM] [--stages]   one file
    python -m canon.extract --tree MODELS_DIR --out OUT_DIR     every .step/.stp below
                            [--jobs N] [--skip-existing]

Writes OUT_STEM.pl (Prolog facts, spec 6.2), OUT_STEM.json (the same graph,
with attributes and the pipeline log, for Python consumers) and
OUT_STEM.mesh.npz (a triangulation whose triangles carry their canonical face,
and a polyline per canonical edge, for viewers: inspection, not similarity).
Implements the part of docs/canonical_representation.md that the relational
experiment needs, as a chain of stages, each a module of its own with a
defined input and output (canon/stage.py describes the document they pass):

  canon.read       STEP file -> raw faces, edges, shells, measured (S1, S2.2, S4)
                   the only stage that needs OpenCascade
  canon.normalise  positions relative to the centre of mass; scale L (S3)
  canon.merge      split faces and edges merged; vertices; bodies (S2.3)
  canon.reference  shared direction, axis, plane and centre nodes (S5)
  canon.write      the .pl, .json and .mesh.npz files, and the pipeline log

This module runs them in one process (no serialisation between stages);
--stages also saves every stage's document (OUT_STEM.read.json, ...,
OUT_STEM.reference.json), to inspect or to re-run a later stage on its own
(python -m canon.merge OUT_STEM.normalise.json -o ...).

Provenance: every face and edge records the STEP ids it came from (prov), every
merged element its raw members, and meta["pipeline"] summarises what each
stage did, element by element where it changed something. The viewer's
pipeline view shows it. canon.EXTRACTOR_VERSION is written into every output.

Not yet: healing policy (OpenCascade's default reader repair runs, unlogged),
tolerance from the file, coedges and loops, G2 continuity and SmoothRegion,
symmetry, L3, residual L0, canonical frame rotation and full canonisation (ids
follow a deterministic sort, not a canonical form).
"""

import argparse
import os
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from canon import stage
from canon.merge import merge
from canon.normalise import normalise
from canon.read import read
from canon.reference import reference
from canon.write import write

CHAIN = (normalise, merge, reference)                   # after canon.read


def extract(path, keep=None):
    """The document of the whole chain for one STEP file. With keep (an output
    stem), every stage's document is also saved as KEEP.<stage>.json."""
    doc = read(path)
    if keep:
        stage.save(doc, f"{keep}.read.json")
    for fn in CHAIN:
        doc = fn(doc)
        if keep:
            stage.save(doc, f"{keep}.{doc['stages'][-1]}.json")
    return doc


def _extract_one(job, timeout=1800):
    """Extract one file in a process of its own, so that a reader crash
    (OpenCascade segfaults on some files) loses that file only; (path, error or
    None, seconds)."""
    p, stem = job
    t0 = time.time()
    Path(stem).parent.mkdir(parents=True, exist_ok=True)
    try:
        r = subprocess.run([sys.executable, "-m", "canon.extract", str(p), "-o", str(stem)],
                           capture_output=True, text=True, timeout=timeout,
                           cwd=Path(__file__).resolve().parent.parent)
    except subprocess.TimeoutExpired:
        return p, f"timed out after {timeout} s", time.time() - t0
    if r.returncode:
        tail = (r.stderr.strip().splitlines() or [f"reader crashed (exit {r.returncode})"])[-1]
        return p, tail, time.time() - t0
    return p, None, time.time() - t0


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("file", nargs="?")
    ap.add_argument("-o", "--out-stem")
    ap.add_argument("--stages", action="store_true", help="also save every stage's document")
    ap.add_argument("--tree")
    ap.add_argument("--out")
    ap.add_argument("--jobs", type=int, default=None, help="files at a time (default: all cores)")
    ap.add_argument("--skip-existing", action="store_true")
    args = ap.parse_args()
    if args.tree:
        root, out = Path(args.tree), Path(args.out)
        files = sorted(p for p in root.rglob("*") if p.suffix.lower() in (".step", ".stp"))
        jobs = [(p, out / p.relative_to(root).with_suffix("")) for p in files]
        if args.skip_existing:
            jobs = [(p, s) for p, s in jobs if not Path(f"{s}.json").exists()]
        fails = 0
        with ThreadPoolExecutor(args.jobs or os.cpu_count()) as pool:
            for k, (p, err, secs) in enumerate(pool.map(_extract_one, jobs), 1):
                if err:
                    fails += 1
                    print(f"FAILED {p}: {err}", file=sys.stderr, flush=True)
                elif secs > 30:
                    print(f"slow: {p} {secs:.0f} s", flush=True)
                if k % 50 == 0:
                    print(f"{k}/{len(jobs)} files, {fails} failures", flush=True)
        print(f"done, {len(jobs)} files, {fails} failures")
    else:
        stem = args.out_stem or Path(args.file).with_suffix("")
        doc = extract(args.file, keep=stem if args.stages else None)
        m = write(doc, stem)
        print(f"{len(doc['graph']['faces'])} faces ({m['faces_before_merge']} before merging), "
              f"{len(doc['graph']['edges'])} edges, L = {m['scale_L']:.3f}")


if __name__ == "__main__":
    main()
