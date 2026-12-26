"""plain description + roles of the 9 families' Popper programs (10 patterns), fit -> val, 3 seeds."""
import json
from argparse import Namespace
from pathlib import Path
from relational.select_matcher import run
D = Path("experimental_results/2026-12-26_role_selection/popper")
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
    print(f"seed {s}: mAP {res['map']:.3f} P@1 {res['p1']:.3f} rho {res['rho']:.3f}", flush=True)
