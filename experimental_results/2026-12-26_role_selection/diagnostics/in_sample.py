"""Training-family (fit) scores of trained models, against their validation scores: does a
configuration fit the training families better while generalising worse?"""
import json, subprocess
from pathlib import Path
import numpy as np
from relational.select_matcher import deeplog_python, fact_files
from simbench.families.evaluate import rank_scores, scores
R = Path("experimental_results/2026-12-26_role_selection")
RUNS = ["val_reference/desc_s0", "val_reference/vocabulary_s0", "scaling/role_k5_s0", "scaling/role_k20_s0",
        "scaling/role_k50_s0", "scaling/role_k100_s0", "scaling/random_k50_s0", "scaling/random_k100_s0"]
parts, files = fact_files("fit")
fam = np.array([p["family"] for p in parts])
out = R / "diagnostics" / "in_sample.json"
res = json.loads(out.read_text()) if out.exists() else {}
for run in RUNS:
    if run in res:
        continue
    simf = R / run / "sim_fit.npy"
    subprocess.run([deeplog_python(), "-m", "relational.deeplog_sim", "similarity", "--model", str(R / run / "model.json"),
                    "--out", str(simf), *map(str, files)], stdout=subprocess.DEVNULL, check=True)
    sim = np.load(simf)
    m, p1, per = scores(sim, fam)
    rho, per_rho = rank_scores(sim, parts, fam)
    val = json.loads((R / run / "result.json").read_text())
    res[run] = {"fit": {"map": float(m), "rho": float(rho), "per_family_map": per, "per_family_rho": per_rho},
                "val": {"map": val["map"], "rho": val["rho"]}}
    out.write_text(json.dumps(res, indent=1))
    print(f"{run:28s} fit mAP {m:.3f} rho {rho:.3f} | val mAP {val['map']:.3f} rho {val['rho']:.3f}", flush=True)
