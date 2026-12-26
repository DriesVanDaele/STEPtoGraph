"""Re-evaluate the trained role models after the role-column fix (2026-12-26).

    PYTHONPATH=$PWD ~/anaconda3/envs/smartem/bin/python experimental_results/2026-12-26_role_selection/reevaluate_role_columns.py [--dry]

The bug: Parts.load_roles took the role columns from the roles occurring in the files
being read. Training read the training families, similarity the evaluation families;
where the two sets of roles differed, the columns shifted and the trained lambda and
sigma of a column were applied to another role. Training itself was consistent, so the
trained models stay valid: their training columns are reconstructed (the roles found in
the training split, sorted, exactly as training built them), stored in model.json as
role_columns (as deeplog_sim train now does), and the evaluation is run again. The
earlier numbers are kept in result.json under "before_role_column_fix".

Every model.json under experimental_results with roles and without role_columns gets
them; those whose lists differed are re-evaluated, and two whose lists coincided
(CHECKS) as a check that the fix reproduces their numbers.
Scaling runs whose roles.txt was removed get it back from scaling/roles_all.txt.gz.
"""
import argparse
import gzip
import json
import subprocess
import sys
from pathlib import Path

import numpy as np

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO))
from relational.deeplog_sim import Parts                       # noqa: E402
from relational.select_matcher import deeplog_python, fact_files   # noqa: E402
from simbench.families.evaluate import rank_scores, scores     # noqa: E402

CHECKS = ("mdl20_vocabulary_s0", "random_k5_s0")   # identical lists, re-evaluated to show nothing changes
SCALING = REPO / "experimental_results" / "2026-12-26_role_selection" / "scaling"


def restore_roles(run, path):
    """A scaling run's roles.txt: its prefix of curves.json from roles_all.txt.gz."""
    r = json.loads((run / "result.json").read_text())
    want = set(r["ids"]) if "ids" in r else set(json.loads((SCALING / "curves.json").read_text())[r["curve"]][:r["k"]])
    with gzip.open(SCALING / "roles_all.txt.gz", "rt") as src, open(path, "w") as dst:
        for line in src:
            if line.startswith("# ") or line.split("|")[0].split(":")[0] in want:
                dst.write(line)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dry", action="store_true")
    a = ap.parse_args()
    runs = sorted(p.parent for p in (REPO / "experimental_results").rglob("model.json"))
    for run in runs:
        mf = run / "model.json"
        m = json.loads(mf.read_text())
        if not m.get("roles") or m.get("role_columns") or not (run / "result.json").exists():
            continue
        res = json.loads((run / "result.json").read_text())
        roles = Path(m["roles"])
        roles = roles if roles.is_absolute() else REPO / roles
        if not roles.exists():
            if run.parent == SCALING or run.parent.name == "scaling":
                restore_roles(run, roles)
            else:
                print(f"{run.relative_to(REPO)}: roles file missing ({roles}), skipped", flush=True)
                continue
        train_split = m.get("setting", {}).get("train_split", "train")
        ev = res.get("eval_split", "test")
        _, train_files = fact_files(train_split)
        parts_ev, ev_files = fact_files(ev)
        _, fr, er, width = Parts.load_roles(train_files, roles)
        _, fr2, er2, _ = Parts.load_roles(ev_files, roles)
        same = (fr, er) == (fr2, er2)
        print(f"{run.relative_to(REPO)}: train {train_split} {len(fr)}+{len(er)} roles, eval {ev} "
              f"{len(fr2)}+{len(er2)}, lists {'identical' if same else 'DIFFERED'}", flush=True)
        if a.dry:
            continue
        m["role_columns"] = {"face": fr, "edge": er, "width": width}
        mf.write_text(json.dumps(m, indent=1))
        if same and run.name not in CHECKS:          # nothing changes; two are re-run as a check
            continue
        simf = run / ("sim_test.npy" if ev == "test" else f"sim_{ev}.npy")
        subprocess.run([deeplog_python(), "-m", "relational.deeplog_sim", "similarity", "--model", str(mf),
                        "--out", str(simf), *map(str, ev_files)], cwd=REPO, stdout=subprocess.DEVNULL, check=True)
        sim = np.load(simf)
        fam = np.array([p["family"] for p in parts_ev])
        mp, p1, per = scores(sim, fam)
        rho, per_rho = rank_scores(sim, parts_ev, fam)
        res["before_role_column_fix"] = {k: res[k] for k in ("map", "p1", "rho", "per_family_map", "per_family_rho")
                                         if k in res}
        res.update({"map": float(mp), "p1": float(p1), "rho": float(rho), "per_family_map": per,
                    "per_family_rho": per_rho, "role_columns_identical": same})
        (run / "result.json").write_text(json.dumps(res, indent=1))
        b = res["before_role_column_fix"]
        print(f"   mAP {b['map']:.3f} -> {mp:.3f}   rho {b['rho']:.3f} -> {rho:.3f}", flush=True)


if __name__ == "__main__":
    main()
