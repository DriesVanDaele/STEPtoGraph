"""plain description + the HAND-WRITTEN face context (patterns.pl face_context: convex, concave,
smooth edges and curved neighbours per face) entered as roles, fit -> val, 3 seeds: the same
information the vocabulary puts on the surface row, through the role pathway. Compared with
the mined face-context unit (../face_context) and the vocabulary."""
import json
from argparse import Namespace
from pathlib import Path
from relational.select_matcher import run
D = Path("experimental_results/2026-12-26_role_selection/diagnostics/handwritten_context")
for s in (0, 1, 2):
    out = D / f"entities_s{s}"
    if (out / "result.json").exists():
        continue
    out.mkdir(exist_ok=True)
    a = Namespace(sources="entities", roles=D / "roles.txt", role_measures=True, instances=None, mode="add",
                  steps=200, seed=s, train_split="fit", eval_split="val")
    res = {"seed": s, "roles": str(a.roles)}
    res.update(run(a, out))
    (out / "result.json").write_text(json.dumps(res, indent=1))
    print(f"seed {s}: mAP {res['map']:.3f} P@1 {res['p1']:.3f} rho {res['rho']:.3f}  "
          + " ".join(f"{f}: {res['per_family_map'][f]:.2f}/{res['per_family_rho'][f]:.2f}" for f in sorted(res['per_family_map'])), flush=True)
