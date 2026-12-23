import json, sys
import numpy as np
from sklearn.metrics import average_precision_score
d = json.load(open(sys.argv[1]))
names = d["after"]["names"]; assert names == d["before"]["names"]
case = np.array(d["after"]["case"]); geo = np.array(d["after"]["geometry"])
n = len(names)
def ap(sim, labels, q):
    o = np.array([i for i in range(n) if i != q]); rel = labels[o] == labels[q]
    return average_precision_score(rel, sim[q, o]) if rel.any() else None
for m in d["after"]["sim"]:
    print(f"\n=== {m}")
    sb, sa = np.array(d["before"]["sim"][m]), np.array(d["after"]["sim"][m])
    for lab_name, lab in (("case", case), ("geometry", geo)):
        qs = [q for q in range(n) if (lab == lab[q]).sum() > 1]
        b = [ap(sb, lab, q) for q in qs]; a = [ap(sa, lab, q) for q in qs]
        print(f"  {lab_name}: mAP {np.mean(b):.3f} -> {np.mean(a):.3f}")
        if lab_name == "case":
            for q, x, y in zip(qs, b, a):
                if abs(x - y) > 1e-6:
                    o = [i for i in range(n) if i != q]
                    rb = sorted(o, key=lambda i: -sb[q, i])[:4]; ra = sorted(o, key=lambda i: -sa[q, i])[:4]
                    print(f"    {names[q]:22s} AP {x:.3f} -> {y:.3f}  top before: {[names[i] for i in rb]}")
                    print(f"    {'':22s}                top after:  {[names[i] for i in ra]}")
