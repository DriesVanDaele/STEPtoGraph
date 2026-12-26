"""Diagnostic: the role-aware k=50 prefix as role counts only (no measurement columns), fit -> val, seed 0."""
import json
from argparse import Namespace
from pathlib import Path
from relational.select_matcher import run
D = Path("experimental_results/2026-12-26_role_selection/scaling")
for k in (50, 20):
    out = D / f"role_counts_k{k}_s0"
    if (out / "result.json").exists():
        continue
    out.mkdir(exist_ok=True)
    a = Namespace(sources="entities", roles=D / f"role_k{k}_s0" / "roles.txt", role_measures=False, instances=None,
                  mode="add", steps=200, seed=0, train_split="fit", eval_split="val")
    res = {"curve": "role", "k": k, "seed": 0, "role_measures": False}
    res.update(run(a, out))
    (out / "result.json").write_text(json.dumps(res, indent=1))
    print(f"counts only k={k}: mAP {res['map']:.3f} P@1 {res['p1']:.3f} rho {res['rho']:.3f}", flush=True)
