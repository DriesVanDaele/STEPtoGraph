import sys, math
from types import SimpleNamespace
import numpy as np, torch
sys.path.insert(0, ".")
from relational import deeplog_sim as ds
C = "data/nist_pmi/canon/"
files = {"ap203": C + "AP203 with PMI/nist_ctc_01_asme1_ap203.pl", "ap242": C + "nist_ctc_01_asme1_ap242-e1.pl",
         "ftc06": C + "nist_ftc_06_asme1_ap242-e2.pl"}
model, meta = ds.load_model("relational/deeplog_match_joint_s0.json")
pats = None if meta.get("patterns_set", "struct") == "all" else ds.STRUCT
parts = ds.Parts(list(files.values()), pats, vocab=model.patterns, **ds.parts_options(SimpleNamespace(), meta))
m = ds.fit_model(model, parts)
K = {k: i for i, k in enumerate(files)}
print("eps", math.exp(m.log_eps.item()), "log eps", m.log_eps.item())
print("instance counts", {k: parts.count[i].item() for k, i in K.items()})
with torch.no_grad():
    S = ds.match_sim(m, parts, range(3))
print("sim", S.numpy().round(3))
for t in sorted(set(parts.groups[0]) & set(parts.groups[1])):
    name, sym = parts.type_key[t]
    if name != "adjacency" or len(parts.groups[0][t]) < 20: continue
    print("\ntype", name, sym)
    def lz(a, b):
        return ds.group_logz(m, parts, a, b, t)[0].item()
    for a, b in [("ap203", "ap203"), ("ap242", "ap242"), ("ftc06", "ftc06"), ("ap203", "ap242"), ("ap203", "ftc06")]:
        i, j = K[a], K[b]
        ra, rb = parts.groups[i].get(t, []), parts.groups[j].get(t, [])
        print(f"  logZ({a},{b}) = {lz(i, j):9.2f}   rows {len(ra)} x {len(rb)}  instances {sum(len(parts.members[i][int(r)]) for r in ra)} x {sum(len(parts.members[j][int(r)]) for r in rb)}")
    for a, b in [("ap203", "ap242"), ("ap203", "ftc06")]:
        i, j = K[a], K[b]
        ra, rb = parts.groups[i][t], parts.groups[j][t]
        with torch.no_grad():
            st, size = ds.structure_size(m, parts, parts.tok[i, ra][None], parts.tok[j, rb][None], parts.meas[i, ra][None])
        lv = (torch.log(st.clamp(min=1e-300)) - 2 * m.log_eps)[0].detach().numpy()
        from scipy.optimize import linear_sum_assignment
        r, c = linear_sum_assignment(np.maximum(lv, 0), maximize=True)
        g = lv[r, c]
        print(f"  {a} vs {b}: log(st/eps^2) matrix {lv.shape}; best assignment gains: >0 {np.sum(g>0)}, mean {g[g>0].mean():.2f}, "
              f"quantiles {np.quantile(g, [0.1, .5, .9]).round(2)}; entries > 0: {np.mean(lv > 0):.2%}, mean positive entry {lv[lv>0].mean():.2f}")
        sz = None if size is None else size[0].detach().numpy()
        if sz is not None:
            print(f"     size factor matrix: shape {sz.shape}, quantiles {np.quantile(sz, [0.1, .5, .9]).round(3)}")
    for k, i in K.items():
        rows = parts.groups[i][t]
        print(f"  {k}: copies per orbit {sorted((len(parts.members[i][int(r)]) for r in rows), reverse=True)[:25]}")
