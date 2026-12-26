"""Matcher-based selection of mined patterns (relational/matcher_select.py), evaluated per
cross-validation fold.

    PYTHONPATH=$PWD python experimental_results/2026-12-26_matcher_select/run.py select
    PYTHONPATH=$PWD python experimental_results/2026-12-26_matcher_select/run.py roles [--jobs 3]
    PYTHONPATH=$PWD python experimental_results/2026-12-26_matcher_select/run.py train --curves matcher,random \
        --folds 0 --ks 5 10 20 50 [--seed 0]

select: per fold K, the candidates ranked by their mean solo gain over the training families
outside fold K (matcher_select select, top SPARE); and one random order of the scored
candidates (random.Random(0)), the floor. roles: their roles (--roles / --clauses with
--role-stats, inference limit as in scoring) on all 440 parts; a candidate over the limit in
any part is dropped from every list (curves.json then holds the lists without them). train:
for each curve, fold, k: the first k as roles with measures on the 'entities' source,
trained on cvK-fit, evaluated on cvK-val (the matcher curve of fold K uses fold K's own
selection: nothing of fold K's families is seen before evaluation).
"""
import argparse
import gzip
import json
import random
import subprocess
from argparse import Namespace
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
POOL = REPO / "experimental_results" / "2026-12-26_role_selection" / "select"
SPARE = 120
LIMIT = 2_000_000


def select():
    from relational.matcher_select import select as msel
    from simbench.families.data import CV_FOLDS
    lists = {}
    for k, fold in enumerate(CV_FOLDS):
        sel = msel(HERE, set(fold), SPARE, HERE / f"selection_fold{k}.json")
        lists[f"matcher_fold{k}"] = [c["index"] for c in sel["classes"]]
        print(f"fold {k}: top 5 {[(c['index'], round(c['gain'], 3)) for c in sel['classes'][:5]]}", flush=True)
    scored = sorted(c for c in json.loads((HERE / "scores.json").read_text()) if c != "__description__")
    random.Random(0).shuffle(scored)
    lists["random"] = scored[:SPARE]
    (HERE / "lists.json").write_text(json.dumps(lists, indent=1))


def programs(ids, stem):
    pat = [l for l in (POOL / "cand_patterns.pl").read_text().splitlines() if l.startswith("pattern(")]
    cls = [l for l in (POOL / "cand_clauses.pl").read_text().splitlines() if l.startswith(("clause(", "def("))]
    want = set(ids)
    p = [l for l in pat if l[8:].split(",")[0] in want]
    c = [l for l in cls if l.startswith("def(") or l[7:].split(",")[0] in want]
    (HERE / f"{stem}_patterns.pl").write_text("\n".join(p) + "\n")
    (HERE / f"{stem}_clauses.pl").write_text("\n".join(c) + "\n")
    return len(p), sum(1 for l in c if l.startswith("clause("))


def _attach(a):
    prog, mode, files = a
    return subprocess.run(["swipl", str(REPO / "relational" / "attach_measures.pl"), "--", str(prog), mode,
                           "--role-stats", f"--limit={LIMIT}", *map(str, files)],
                          capture_output=True, text=True, check=True).stdout


def roles(jobs):
    from relational.select_matcher import fact_files
    _, files = fact_files("all")
    lists = json.loads((HERE / "lists.json").read_text())
    ids = sorted({c for v in lists.values() for c in v})
    n_p, n_c = programs(ids, "all")
    print(f"{n_p} patterns, {n_c} clauses", flush=True)
    blocks, over = {}, set()
    for prog, mode in ((HERE / "all_patterns.pl", "--roles"), (HERE / "all_clauses.pl", "--clauses")):
        chunks = [files[k::jobs * 3] for k in range(jobs * 3)]
        with ProcessPoolExecutor(jobs) as ex:
            for t in ex.map(_attach, [(prog, mode, c) for c in chunks]):
                cur = None
                for line in t.splitlines():
                    if line.startswith("# "):
                        cur = line[2:]
                        blocks.setdefault(cur, [])
                    elif line:
                        f = line.split("|")
                        if len(f) > 1 and f[1] == ">":
                            over.add(f[0])
                        else:
                            blocks[cur].append(line)
        print(f"{mode} done", flush=True)
    with gzip.open(HERE / "roles_all.txt.gz", "wt") as fh:
        for f in map(str, files):
            fh.write(f"# {f}\n" + "".join(l + "\n" for l in blocks.get(f, []) if l.split("|")[0].split(":")[0] not in over))
    curves = {name: [c for c in v if c not in over] for name, v in lists.items()}
    (HERE / "curves.json").write_text(json.dumps({"over_limit": sorted(over), **curves}, indent=1))
    print(f"over the limit somewhere: {len(over)}", flush=True)


def subset(ids, path):
    want = set(ids)
    with gzip.open(HERE / "roles_all.txt.gz", "rt") as src, open(path, "w") as dst:
        for line in src:
            if line.startswith("# ") or line.split("|")[0].split(":")[0] in want:
                dst.write(line)


def train(which, folds, ks, seed):
    from relational.select_matcher import run
    cs = json.loads((HERE / "curves.json").read_text())
    for name in which:
        for fold in folds:
            ids_all = cs[f"matcher_fold{fold}"] if name == "matcher" else cs["random"]
            for k in ks:
                ids = ids_all[:k]
                out = HERE / "runs" / f"{name}_fold{fold}_k{k}_s{seed}"
                if (out / "result.json").exists():
                    continue
                out.mkdir(parents=True, exist_ok=True)
                subset(ids, out / "roles.txt")
                a = Namespace(sources="entities", roles=out / "roles.txt", role_measures=True, instances=None,
                              mode="add", steps=200, seed=seed, train_split=f"cv{fold}-fit",
                              eval_split=f"cv{fold}-val")
                res = {"curve": name, "fold": fold, "k": k, "seed": seed, "ids": ids}
                res.update(run(a, out))
                (out / "result.json").write_text(json.dumps(res, indent=1))
                (out / "roles.txt").unlink()
                print(f"{name} fold {fold} k={k} s={seed}: mAP {res['map']:.3f} rho {res['rho']:.3f}", flush=True)


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd", choices=["select", "roles", "train"])
    ap.add_argument("--jobs", type=int, default=3)
    ap.add_argument("--curves", default="matcher,random")
    ap.add_argument("--folds", type=int, nargs="*", default=[0])
    ap.add_argument("--ks", type=int, nargs="*", default=[5, 10, 20, 50])
    ap.add_argument("--seed", type=int, default=0)
    a = ap.parse_args()
    if a.cmd == "select":
        select()
    elif a.cmd == "roles":
        roles(a.jobs)
    else:
        train(a.curves.split(","), a.folds, a.ks, a.seed)
