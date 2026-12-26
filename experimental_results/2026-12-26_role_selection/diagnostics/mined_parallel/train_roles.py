"""the same pattern as train.py (parallel planar faces) entered as ROLES with measures (per face:
log(1 + instances), mean separation), fit -> val, seed 0: the current encoding of mined patterns."""
import json
from argparse import Namespace
from pathlib import Path
from relational.select_matcher import attach_roles, run
D = Path("experimental_results/2026-12-26_role_selection/diagnostics/mined_parallel")
R = D / "roles_mean"
R.mkdir(exist_ok=True)
attach_roles(D / "patterns.pl", R, 3000)
out = R / "entities_s0"
out.mkdir(exist_ok=True)
a = Namespace(sources="entities", roles=R / "roles.txt", role_measures=True, instances=None, mode="add",
              steps=200, seed=0, train_split="fit", eval_split="val")
res = {"seed": 0, "roles": str(a.roles)}
res.update(run(a, out))
(out / "result.json").write_text(json.dumps(res, indent=1))
print(f"mAP {res['map']:.3f} rho {res['rho']:.3f} " + " ".join(f"{f}: {res['per_family_map'][f]:.2f}/{res['per_family_rho'][f]:.2f}" for f in sorted(res['per_family_map'])), flush=True)
