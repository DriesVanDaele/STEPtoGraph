"""plain description + the mined face-context unit (w26 concave, w27 convex adjacent edges per
face, w101 smooth edges per face) as roles with measures, fit -> val, 3 seeds."""
import json
from argparse import Namespace
from pathlib import Path
from relational.select_matcher import run
D = Path("experimental_results/2026-12-26_role_selection/diagnostics/face_context")
for s in (0, 1, 2):
    out = D / f"entities_s{s}"
    if (out / "result.json").exists():
        continue
    out.mkdir(exist_ok=True)
    a = Namespace(sources="entities", roles=D / "roles.txt", role_measures=True, instances=None, mode="add",
                  steps=200, seed=s, train_split="fit", eval_split="val")
    res = {"seed": s, "roles": str(a.roles), "patterns": ["w26", "w27", "w101"]}
    res.update(run(a, out))
    (out / "result.json").write_text(json.dumps(res, indent=1))
    print(f"seed {s}: mAP {res['map']:.3f} P@1 {res['p1']:.3f} rho {res['rho']:.3f}  "
          + " ".join(f"{f}: {res['per_family_map'][f]:.2f}/{res['per_family_rho'][f]:.2f}" for f in sorted(res['per_family_map'])), flush=True)
