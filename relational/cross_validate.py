"""Grouped 4-fold cross-validation of a matcher configuration over the 14 training families.

    python -m relational.cross_validate --out DIR [--sources entities] [--roles R.txt
        [--role-measures]] [--instances I.txt] [--seed 0] [--folds 0,1,2,3]

Fold K (simbench.families.data.CV_FOLDS) trains on the training families outside it
(split cvK-fit) and evaluates on its own families (cvK-val), with relational.select_matcher's
run (the same matcher options). Each training family is evaluated once over the folds, so the
score is per family: mAP and rank rho over the 14 families, their means, and per fold.
Written: DIR/foldK/{model.json, sim_cvK-val.npy, result.json} and DIR/cv.json.

Roles and instances files must cover all 440 parts (select_matcher.attach / attach_roles
write them so). The mean over the 14 families weighs every family alike; folds of 3 or 4
families are not averaged first.
"""
import argparse
import json
from argparse import Namespace
from pathlib import Path

import numpy as np

from relational.select_matcher import run
from simbench.families.data import CV_FOLDS


def cross_validate(out, sources="entities", roles=None, role_measures=False, instances=None,
                   seed=0, steps=200, folds=range(len(CV_FOLDS)), log=print, role_counts_measured=False,
                   role_encoding=None, role_values=False):
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    per_map, per_rho, fold_res = {}, {}, {}
    for k in folds:
        d = out / f"fold{k}"
        d.mkdir(exist_ok=True)
        rf = d / "result.json"
        if rf.exists():
            res = json.loads(rf.read_text())
        else:
            a = Namespace(sources=sources, roles=roles, role_measures=role_measures, instances=instances,
                          role_counts_measured=role_counts_measured, role_encoding=role_encoding,
                          role_values=role_values,
                          mode="add", steps=steps, seed=seed, train_split=f"cv{k}-fit", eval_split=f"cv{k}-val")
            res = {"fold": k, "families": list(CV_FOLDS[k]), "seed": seed, "sources": sources,
                   "roles": str(roles) if roles else None, "role_measures": role_measures,
                   "role_counts_measured": role_counts_measured, "role_encoding": role_encoding, "role_values": role_values, "instances": str(instances) if instances else None}
            res.update(run(a, d))
            rf.write_text(json.dumps(res, indent=1))
        log(f"fold {k} ({', '.join(CV_FOLDS[k])}): mAP {res['map']:.3f} rho {res['rho']:.3f}")
        fold_res[k] = {"map": res["map"], "rho": res["rho"]}
        per_map.update(res["per_family_map"])
        per_rho.update(res["per_family_rho"])
    summary = {"folds": fold_res, "families": len(per_map),
               "map": float(np.mean(list(per_map.values()))), "rho": float(np.mean(list(per_rho.values()))),
               "per_family_map": per_map, "per_family_rho": per_rho,
               "setting": {"sources": sources, "roles": str(roles) if roles else None,
                           "role_measures": role_measures, "role_counts_measured": role_counts_measured,
                           "role_encoding": role_encoding, "role_values": role_values,
                           "instances": str(instances) if instances else None,
                           "seed": seed, "steps": steps}}
    (out / "cv.json").write_text(json.dumps(summary, indent=1))
    log(f"CV over {len(per_map)} families: mAP {summary['map']:.3f} rho {summary['rho']:.3f}")
    return summary


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--out", required=True)
    ap.add_argument("--sources", default="entities")
    ap.add_argument("--roles", default=None)
    ap.add_argument("--role-measures", action="store_true")
    ap.add_argument("--instances", default=None)
    ap.add_argument("--role-counts-measured", action="store_true")
    ap.add_argument("--role-encoding", default=None, choices=["count", "presence", "fraction"])
    ap.add_argument("--role-values", action="store_true")
    ap.add_argument("--seed", type=int, default=0)
    ap.add_argument("--steps", type=int, default=200)
    ap.add_argument("--folds", default="0,1,2,3")
    a = ap.parse_args()
    cross_validate(a.out, a.sources, a.roles, a.role_measures, a.instances, a.seed, a.steps,
                   [int(k) for k in a.folds.split(",")], log=lambda s: print(s, flush=True),
                   role_counts_measured=a.role_counts_measured, role_encoding=a.role_encoding,
                   role_values=a.role_values)


if __name__ == "__main__":
    main()
