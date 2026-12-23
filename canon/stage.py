"""The document the stages of the canonical representation pass on (any env).

    read  ->  normalise  ->  merge  ->  reference  ->  write
    (canon.read needs OpenCascade; the others are plain Python)

A stage takes the document and returns it with its own section added (and,
for normalise, the positions it transforms); doc["stages"] lists the stages
applied. Every element a stage makes names the elements it came from (a
canonical face its raw faces, a vertex its edges, ...), and every face and
edge carries the STEP entities it came from (prov): provenance is in the data
itself, and canon.write turns it into the readable pipeline log.

canon.extract chains the stages in one process. Each stage also runs on its
own, from the previous stage's document on disk:

    python -m canon.read FILE.step -o OUT.read.json
    python -m canon.normalise OUT.read.json -o OUT.normalise.json
    ...

A document is JSON (OUT.json). The raw triangulation, which only the viewer
needs, is written once, next to canon.read's document (OUT.read.mesh.npz);
later documents point to that file (raw_mesh_file) instead of copying it.
"""

import argparse
import json
import os
import sys
from pathlib import Path

import numpy as np

STAGES = ("read", "normalise", "merge", "reference")


def _mesh_path(path):
    p = Path(path)
    return p.with_name(p.name[:-len(".json")] + ".mesh.npz" if p.name.endswith(".json") else p.name + ".mesh.npz")


def save(doc, path):
    """Write a document (JSON); its raw mesh (npz) the first time, else a
    pointer to the mesh file already written."""
    path = Path(path).resolve()
    path.parent.mkdir(parents=True, exist_ok=True)
    out = {k: v for k, v in doc.items() if k not in ("raw_mesh", "_raw_mesh_at")}
    if doc.get("raw_mesh") is not None:
        at = doc.get("_raw_mesh_at")
        if at is None or not Path(at).exists():
            at = _mesh_path(path)
            np.savez_compressed(at, **doc["raw_mesh"])
            doc["_raw_mesh_at"] = str(at)
        out["raw_mesh_file"] = os.path.relpath(at, path.parent)
    path.write_text(json.dumps(out))


def load(path):
    """A document written by save(), with its raw mesh."""
    path = Path(path).resolve()
    doc = json.loads(path.read_text())
    rel = doc.pop("raw_mesh_file", None)
    if rel is not None:
        at = (path.parent / rel).resolve()
        with np.load(at) as z:
            doc["raw_mesh"] = {k: z[k] for k in z.files}
        doc["_raw_mesh_at"] = str(at)
    return doc


def require(doc, stage, needs):
    """Check that the stages a stage builds on have run, in order."""
    missing = [s for s in needs if s not in doc.get("stages", [])]
    if missing:
        raise ValueError(f"{stage} needs the output of {', '.join(missing)} (has: {doc.get('stages')})")
    if stage in doc["stages"]:
        raise ValueError(f"{stage} has already been applied")


def cli(fn, argv, reads_step=False):
    """Command line of one stage: input (a STEP file for canon.read, else the
    previous stage's document) -> output document."""
    ap = argparse.ArgumentParser(description=sys.modules[fn.__module__].__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("input")
    ap.add_argument("-o", "--out", required=True, help="output document (.json; a raw mesh goes next to it)")
    args = ap.parse_args(argv)
    doc = fn(args.input) if reads_step else fn(load(args.input))
    save(doc, args.out)
    print(f"{doc['stages'][-1]}: {args.out}")
