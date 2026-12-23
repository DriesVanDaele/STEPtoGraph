"""The NIST MBE PMI test cases as a benchmark collection (data/nist_pmi).

Each test part is exported several ways: AP242 with semantic PMI (editions 1-3),
AP203 with graphical PMI, AP203 geometry only (files with revision letters rb,
rc, rd, which may be other revisions of the part). Canonical representations
come from canon.extract into data/nist_pmi/canon (same tree as the STEP files).

Ground truth, two labels per file:

  case      the test case of the file name (ctc_01, ftc_06, stc_06, ...)
  geometry  the same, except that stc_06, 07, 09 and 10 join ftc_06, 07, 09 and 10:
            the same geometry (volumes agree to 0.1%) with other PMI. stc_08 is
            a different part (volume 388k vs 504k mm3).

Not merged, but noted: ctc_03 has the face counts of ctc_01 at 1/44 of its
volume, i.e. very likely ctc_01 scaled by about 1/3.5. Scale-invariant methods
see the same shape, so confusing the two is not an error of shape.
"""

import json
import re
from collections import Counter
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
HERE = REPO / "data" / "nist_pmi"
ROOT = HERE / "NIST-PMI-STEP-Files"
CANON = HERE / "canon"

FORMATS = [("-e1-tg", "AP242 ed. 1, tessellated geometry"), ("ap242-e1", "AP242 ed. 1, semantic PMI"),
           ("ap242-e2", "AP242 ed. 2, semantic PMI"), ("ap242-e3", "AP242 ed. 3, semantic PMI"),
           ("ap203", "AP203, graphical PMI")]
SAME_GEOMETRY = {"stc_06": "ftc_06", "stc_07": "ftc_07", "stc_09": "ftc_09", "stc_10": "ftc_10"}


def canon_signature(cj):
    faces = [n for n in cj["nodes"] if n["type"] == "face"]
    return {"faces": len(faces), "edges": sum(n["type"] == "edge" for n in cj["nodes"]),
            "solids": sum(n["type"] == "body" and n.get("attrs", {}).get("kind") == "solid" for n in cj["nodes"]),
            "surface_types": dict(Counter(f["attrs"].get("surface", "?").upper() for f in faces))}


def load_models():
    """Models with a canonical representation, in manifest format: name, file (relative
    to ROOT), mesh (canonical mesh, absolute), design {test case, geometry}, export
    {format}, signature, volume. Sorted by test case."""
    models = []
    for f in sorted(ROOT.rglob("*.stp")):
        rel = f.relative_to(ROOT)
        cj = CANON / rel.with_suffix(".json")
        if not cj.exists():
            print(f"nist: no canonical representation of {rel}, left out")
            continue
        case = re.match(r"nist_([a-z]+_\d+)", f.stem).group(1)
        fmt = next((t for k, t in FORMATS if k in f.stem), None)
        if fmt is None:
            fmt = f"AP203, geometry only (revision {f.stem.rsplit('_', 1)[-1][1:]})"
        meta = json.loads(cj.read_text())
        models.append({"name": f.stem.replace("nist_", "").replace("_asme1", ""), "file": str(rel),
                       "mesh": str(CANON / rel.with_suffix(".mesh.npz")),
                       "design": {"test case": case, "geometry": SAME_GEOMETRY.get(case, case)},
                       "export": {"format": fmt}, "signature": canon_signature(meta),
                       "volume": meta["meta"]["volume"]})
    models.sort(key=lambda m: (m["design"]["test case"], m["name"]))
    return models
