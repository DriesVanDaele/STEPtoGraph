"""Scaling with the number of patterns, on the plain description (no hand-written patterns).

    PYTHONPATH=$PWD python experimental_results/2026-12-26_role_selection/scaling/run_scaling.py roles
    PYTHONPATH=$PWD python experimental_results/2026-12-26_role_selection/scaling/run_scaling.py train [--curves role,random] [--seeds 0 1 2] [--ks 5 10 20 50 100]

roles: the roles of the role-aware selection's 100 candidates (../select/selection.json)
and of 100 random distinct candidates (the floor; random.Random(0) over the role-level
distinct candidates) on all 440 parts. train: for each curve, k and seed, the prefix of
length k (nested sets) as roles with measures on the 'entities' source, trained on the
'fit' families and evaluated on the validation families.
"""
import argparse
import json
import random
import subprocess
import sys
from argparse import Namespace
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
HERE = Path(__file__).resolve().parent
SEL = HERE.parent / "select"


def curves():
    sel = json.loads((SEL / "selection.json").read_text())
    role = [c["index"] for c in sel["classes"]]
    import relational.role_select as R
    B = R.build(SEL)
    rnd = sorted(B["feats"])
    random.Random(0).shuffle(rnd)
    return {"role": role, "random": rnd[:100]}


def programs(ids, stem):
    pat = [l for l in (SEL / "cand_patterns.pl").read_text().splitlines() if l.startswith("pattern(")]
    cls = [l for l in (SEL / "cand_clauses.pl").read_text().splitlines() if l.startswith(("clause(", "def("))]
    want = set(ids)
    p = [l for l in pat if l[8:].split(",")[0] in want]
    c = [l for l in cls if l.startswith("def(") or l[7:].split(",")[0] in want]
    (HERE / f"{stem}_patterns.pl").write_text("\n".join(p) + "\n")
    (HERE / f"{stem}_clauses.pl").write_text("\n".join(c) + "\n")
    return len(p), sum(1 for l in c if l.startswith("clause("))


def _attach(a):
    prog, mode, files = a
    return subprocess.run(["swipl", str(REPO / "relational" / "attach_measures.pl"), "--", str(prog), mode,
                           *map(str, files)], capture_output=True, text=True, check=True).stdout


def read_blocks(text, out):
    cur = None
    for line in text.splitlines():
        if line.startswith("# "):
            cur = line[2:]
            out.setdefault(cur, [])
        elif line:
            out[cur].append(line)


def roles(jobs):
    from relational.select_matcher import fact_files
    _, files = fact_files("all")
    cs = curves()
    (HERE / "curves.json").write_text(json.dumps(cs, indent=1))
    ids = sorted(set(cs["role"]) | set(cs["random"]))
    n_p, n_c = programs(ids, "all")
    print(f"{n_p} patterns, {n_c} clauses", flush=True)
    blocks = {}
    for prog, mode in ((HERE / "all_patterns.pl", "--roles"), (HERE / "all_clauses.pl", "--clauses")):
        chunks = [files[k::jobs * 3] for k in range(jobs * 3)]
        with ProcessPoolExecutor(jobs) as ex:
            for t in ex.map(_attach, [(prog, mode, c) for c in chunks]):
                read_blocks(t, blocks)
        print(f"{mode} done", flush=True)
    with open(HERE / "roles_all.txt", "w") as fh:
        for f in map(str, files):
            fh.write(f"# {f}\n" + "".join(l + "\n" for l in blocks.get(f, [])))


def subset(ids, path):
    want = set(ids)
    import gzip
    src_path = HERE / "roles_all.txt"
    opener = (lambda: open(src_path)) if src_path.exists() else (lambda: gzip.open(str(src_path) + ".gz", "rt"))
    with opener() as src, open(path, "w") as dst:
        for line in src:
            if line.startswith("# ") or line.split("|")[0].split(":")[0] in want:
                dst.write(line)


def train(which, seeds, ks):
    from relational.select_matcher import run
    cs = json.loads((HERE / "curves.json").read_text())
    for name in which:
        for k in ks:
            ids = cs[name][:k]
            for s in seeds:
                out = HERE / f"{name}_k{k}_s{s}"
                if (out / "result.json").exists():
                    continue
                out.mkdir(exist_ok=True)
                subset(ids, out / "roles.txt")
                a = Namespace(sources="entities", roles=out / "roles.txt", role_measures=True, instances=None,
                              mode="add", steps=200, seed=s, train_split="fit", eval_split="val")
                res = {"curve": name, "k": k, "seed": s, "ids": ids}
                res.update(run(a, out))
                (out / "result.json").write_text(json.dumps(res, indent=1))
                print(f"{name} k={k} s={s}: mAP {res['map']:.3f} P@1 {res['p1']:.3f} rho {res['rho']:.3f}", flush=True)


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd", choices=["roles", "train"])
    ap.add_argument("--jobs", type=int, default=5)
    ap.add_argument("--curves", default="role,random")
    ap.add_argument("--seeds", type=int, nargs="*", default=[0, 1, 2])
    ap.add_argument("--ks", type=int, nargs="*", default=[5, 10, 20, 50, 100])
    a = ap.parse_args()
    if a.cmd == "roles":
        roles(a.jobs)
    else:
        train(a.curves.split(","), a.seeds, a.ks)
