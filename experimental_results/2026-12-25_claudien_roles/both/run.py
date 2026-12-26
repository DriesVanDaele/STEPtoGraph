"""vocabulary + MDL-20 Warmr roles + fl-20 Claudien clause roles (merged roles.txt), seeds 0-2."""
import json, sys
from argparse import Namespace
from pathlib import Path
from relational.select_matcher import run
D = Path("experimental_results/2026-12-25_claudien_roles/both")
for s in (0, 1, 2):
    out = D / f"s{s}"
    out.mkdir(parents=True, exist_ok=True)
    a = Namespace(sources="vocabulary", roles=D / "roles.txt", role_measures=True, instances=None, mode="add",
                  steps=200, seed=s)
    res = {"sources": "vocabulary", "roles": str(a.roles), "role_measures": True, "seed": s, "steps": 200,
           "parts": ["mdl20_vocabulary_s0/roles.txt", "fl20_vocabulary_s0/roles.txt"]}
    res.update(run(a, out))
    (out / "result.json").write_text(json.dumps(res, indent=1))
    print(f"seed {s}: test families: mAP {res['map']:.3f}  P@1 {res['p1']:.3f}  rho {res['rho']:.3f}", flush=True)
