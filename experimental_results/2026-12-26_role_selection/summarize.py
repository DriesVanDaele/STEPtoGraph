"""Tables of the validation runs (mean +- sd over seeds) -> summary.json and stdout (markdown)."""
import glob
import json
import re
from collections import defaultdict
from pathlib import Path

import numpy as np

D = Path(__file__).resolve().parent
rows = defaultdict(list)
for p in sorted(glob.glob(str(D / "**" / "result.json"), recursive=True)):
    r = json.load(open(p))
    if r.get("eval_split") != "val":
        continue
    name = re.sub(r"_s\d+$", "", str(Path(p).parent.relative_to(D)))
    rows[name].append(r)
out = {}
print("| configuration | seeds | mAP | P@1 | rho | " + " | ".join(sorted(next(iter(rows.values()))[0]["per_family_rho"])) + " |")
for name, rs in sorted(rows.items()):
    m = np.array([r["map"] for r in rs]); h = np.array([r["rho"] for r in rs]); p1 = np.array([r["p1"] for r in rs])
    fams = sorted(rs[0]["per_family_rho"])
    pf = {f: (float(np.mean([r["per_family_map"][f] for r in rs])), float(np.mean([r["per_family_rho"][f] for r in rs])))
          for f in fams}
    out[name] = {"seeds": len(rs), "map": [float(m.mean()), float(m.std())], "p1": float(p1.mean()),
                 "rho": [float(h.mean()), float(h.std())], "per_family": pf}
    print(f"| {name} | {len(rs)} | {m.mean():.3f} ± {m.std():.3f} | {p1.mean():.3f} | {h.mean():.3f} ± {h.std():.3f} | "
          + " | ".join(f"{pf[f][0]:.2f} / {pf[f][1]:.2f}" for f in fams) + " |")
(D / "summary.json").write_text(json.dumps(out, indent=1))
