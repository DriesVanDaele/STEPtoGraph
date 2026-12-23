import json, sys
from pathlib import Path
import numpy as np
from simbench.nist import data
from simbench.synthetic import evaluate as ev
OLD = Path("/tmp/claude-1001/s/826142381151/scratchpad/canonfix/canon_old")
METHODS = ["deeplog:match:match_best_s0", "rel-log", "chamfer-norm"]
out = {}
for tag, canon in (("before", OLD), ("after", data.CANON)):
    data.CANON = canon
    models = data.load_models()
    group = [{"name": "nist", "models": models}]
    dist, _ = ev.method_distances(METHODS, group, data.ROOT, ["none"], {"none": []}, canon, 2048)
    out[tag] = {"names": [m["name"] for m in models],
                "case": [m["design"]["test case"] for m in models],
                "geometry": [m["design"]["geometry"] for m in models],
                "sim": {nm: (-np.asarray(dist[nm]["nist"], float)).tolist() for nm in METHODS}}
json.dump(out, open(sys.argv[1], "w"))
print("ok", len(out["before"]["names"]), len(out["after"]["names"]))
