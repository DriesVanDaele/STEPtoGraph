import sys, json, time
from types import SimpleNamespace
import numpy as np, torch
sys.path.insert(0, ".")
from relational import deeplog_sim as ds
import re
from pathlib import Path
files = sorted(str(f) for f in Path("data/nist_pmi/canon").rglob("*.pl"))
names = [Path(f).stem.replace("nist_", "").replace("_asme1", "") for f in files]
model, meta = ds.load_model(sys.argv[1])
pats = None if meta.get("patterns_set", "struct") == "all" else ds.STRUCT
case = [re.match(r"[a-z]+_\d+", n).group(0) for n in names]
for best in (False, True):
    opts = ds.parts_options(SimpleNamespace(best=best), meta)
    t = time.time()
    parts = ds.Parts(files, pats, vocab=model.patterns, **opts)
    m = ds.fit_model(model, parts)
    with torch.no_grad():
        S = ds.match_sim(m, parts, range(parts.n)).numpy()
    a, b, c = names.index("ctc_01_ap203"), names.index("ctc_01_ap242-e1"), names.index("ftc_06_ap242-e2")
    # retrieval: for every file, are files of its own test case ranked first?
    ap = []
    for i in range(len(names)):
        rel = [j for j in range(len(names)) if j != i and case[j] == case[i]]
        if not rel: continue
        order = [j for j in np.argsort(-S[i]) if j != i]
        hits, prec = 0, []
        for k, j in enumerate(order, 1):
            if j in rel: hits += 1; prec.append(hits / k)
        ap.append(np.mean(prec))
    rank = 1 + sum(S[a][j] > S[a][b] for j in range(len(names)) if j not in (a, b))
    print(f"best={best}: {time.time()-t:.0f}s  sim(ap203,ap242-e1) {S[a][b]:.3f}  sim(ap203,ftc06) {S[a][c]:.3f}  "
          f"rank of ap242-e1 from ap203 {rank}/31   same-test-case mAP {np.mean(ap):.3f}")
