import json, glob
from collections import Counter
C = {"synthetic": "simbench/synthetic/canon", "families": "simbench/families/canon", "abc bank": "simbench/bank/canon/originals", "nist": "data/nist_pmi/canon"}
for name, root in C.items():
    fs = [json.load(open(f)) for f in glob.glob(f"{root}/**/*.content.json", recursive=True)]
    fs = [c for c in fs if "census" in c]
    have = Counter(); ent = Counter(); systems = Counter(); schema = Counter()
    for c in fs:
        for k, v in c["census"].items():
            have[k] += 1; ent[k] += v["entities"]
        p = c["pmi"]
        flags = {"named product": any(e["name"] and "Open CASCADE" not in (e["name"] or "") for e in c["products"]["entities"]),
                 "colours": bool(c["colours"]), "layers": bool(c["layers"]), "validation props": bool(c["validation"]),
                 "semantic PMI": bool(p["dimensions"] or p["tolerances"] or p["datums"]),
                 "graphic PMI": bool(p["graphical"]) or any(x.get("presentation", {}).get("polylines") for k in ("dimensions", "tolerances", "datums") for x in p[k]),
                 "saved views": bool(c["views"]), "assembly": any(t["kind"] == "assembly" for t in c["products"]["tree"])}
        for k, v in flags.items(): have["*" + k] += v
        fn = c["header"].get("file_name") or {}
        systems[(fn.get("originating_system") or fn.get("preprocessor_version") or "?")[:40]] += 1
        schema[(c["header"]["schema"] or ["?"])[0][:40]] += 1
    n = len(fs)
    print(f"== {name}: {n} files")
    print("   items:", ", ".join(f"{k[1:]} {have[k]}" for k in sorted(have) if k.startswith("*")))
    print("   classes (files / mean entities):", ", ".join(f"{k} {have[k]}/{ent[k]//max(have[k],1)}" for k in sorted(ent)))
    print("   systems:", systems.most_common(5)); print("   schema:", schema.most_common(3))
