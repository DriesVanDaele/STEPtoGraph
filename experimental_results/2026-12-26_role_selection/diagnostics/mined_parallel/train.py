"""plain description + the mined-language pattern parallel(F0, F1), surface(F0, plane),
surface(F1, plane), as INSTANCES with parallel's separation (attach_measures.pl), fit -> val,
seed 0. Compared with the hand-written plane_pair (all pairs of parallel plane carriers,
../drop_one/all_plane_pairs) and plane_gap."""
import json
from argparse import Namespace
from pathlib import Path
from relational.select_matcher import attach, run
D = Path("experimental_results/2026-12-26_role_selection/diagnostics/mined_parallel")
secs, per = attach(D / "patterns.pl", D, 3000)
print("attach", round(secs, 1), per, flush=True)
out = D / "entities_s0"
out.mkdir(exist_ok=True)
a = Namespace(sources="entities", roles=None, role_measures=False, instances=D / "instances.txt", mode="add",
              steps=200, seed=0, train_split="fit", eval_split="val")
res = {"seed": 0, "instances": str(a.instances), "attach": per}
res.update(run(a, out))
(out / "result.json").write_text(json.dumps(res, indent=1))
print(f"mAP {res['map']:.3f} rho {res['rho']:.3f} " + " ".join(f"{f}: {res['per_family_map'][f]:.2f}/{res['per_family_rho'][f]:.2f}" for f in sorted(res['per_family_map'])), flush=True)
