"""Matcher stage of the pattern-selection harness: a selection's patterns, with
their measurements, in the DeepLog match similarity, on the families benchmark.

    python -m relational.select_matcher SELECTION.json [--k N] [--mode add|only]
                                        [--steps 200] [--seed 0] --out DIR
    python -m relational.select_matcher --base [--steps 200] [--seed 0] --out DIR

SELECTION.json is a selection written by relational/select_eval.py (made on
the 14 train families). The first k classes (default: the selector's natural
size) are used:
  1. DIR/patterns.pl: one pattern(cI, Body) per class, I the class's index in
     the pool, Body its representative query;
  2. DIR/instances.txt: relational/attach_measures.pl over all 440 family
     parts (grouped lines, *N for N instances with equal values), and
     DIR/instance_counts.json (instances per pattern and part: the growth
     criterion of 2026-12-24_warmr);
  3. DIR/model.json: relational/deeplog_sim.py train (deeplog env) with the
     options of relational/deeplog_match_best_s0.json (all patterns, orbits,
     count step, soft sides, size cost, joint, best matching; 200 steps on
     the train families) plus --instances; --mode only also leaves out
     patterns.pl's instances (--no-base): the selection alone;
  4. similarity among the 160 test-family parts, scored as
     simbench.families.evaluate does (family mAP, P@1, within-family rank
     rho against design distance): DIR/result.json.
--base runs steps 3-4 without a selection (patterns.pl only), the reference
under the same seed and steps.
"""
import argparse
import json
import os
import resource
import subprocess
import time
from pathlib import Path

import numpy as np

REPO = Path(__file__).resolve().parent.parent
FAMILIES = REPO / "simbench" / "families"
OPTIONS = ["--rule", "match", "--patterns", "all", "--orbits", "--count-step", "--soft-sides",
           "--size-cost", "--joint", "--best"]
MEM = 9 * 1024 ** 3


def limit():
    resource.setrlimit(resource.RLIMIT_AS, (MEM, MEM))


def deeplog_python():
    return os.environ.get("DEEPLOG_PYTHON", str(Path.home() / "anaconda3/envs/deeplog/bin/python"))


def body(query):
    return query.strip()[2:].strip().rstrip(".") if query.strip().startswith("?-") else query.strip().rstrip(".")


def fact_files(split):
    from simbench.families.data import load_parts
    parts = load_parts(FAMILIES / "models", split)
    return parts, [FAMILIES / "canon" / Path(p["file"]).with_suffix(".pl") for p in parts]


def attach(patterns, out, timeout):
    _, files = fact_files("all")
    t0 = time.time()
    with open(out / "instances.txt", "w") as fh:
        subprocess.run(["swipl", str(REPO / "relational" / "attach_measures.pl"), "--", str(patterns),
                        *map(str, files)], stdout=fh, check=True, timeout=timeout, preexec_fn=limit)
    secs = time.time() - t0
    from relational.kernel import parse_instances
    inst = parse_instances((out / "instances.txt").read_text(), counts=True)
    counts = {}
    for f, lst in inst.items():
        for d, n in lst:
            counts.setdefault(d[0], {}).setdefault(Path(f).stem, 0)
            counts[d[0]][Path(f).stem] += n
    (out / "instance_counts.json").write_text(json.dumps(counts))
    return secs, {p: {"total": sum(v.values()), "max": max(v.values()), "parts": len(v)} for p, v in counts.items()}


def run(args, out):
    py = deeplog_python()
    extra = []
    if args.instances:
        extra += ["--instances", str(args.instances)]
        if args.mode == "only":
            extra += ["--no-base"]
    t0 = time.time()
    with open(out / "train.log", "w") as log:
        subprocess.run([py, "-m", "relational.deeplog_sim", "train", *OPTIONS, *extra, "--steps", str(args.steps),
                        "--seed", str(args.seed), "--out", str(out / "model.json")],
                       cwd=REPO, stdout=log, stderr=subprocess.STDOUT, check=True, preexec_fn=limit)
    train_secs = time.time() - t0
    parts, files = fact_files("test")
    subprocess.run([py, "-m", "relational.deeplog_sim", "similarity", "--model", str(out / "model.json"),
                    "--out", str(out / "sim_test.npy"), *map(str, files)],
                   cwd=REPO, stdout=subprocess.DEVNULL, check=True, preexec_fn=limit)
    from simbench.families.evaluate import rank_scores, scores
    sim = np.load(out / "sim_test.npy")
    fam = np.array([p["family"] for p in parts])
    m, p1, per = scores(sim, fam)
    rho, per_rho = rank_scores(sim, parts, fam)
    return {"map": float(m), "p1": float(p1), "rho": float(rho), "per_family_map": per,
            "per_family_rho": per_rho, "train_seconds": round(train_secs, 1)}


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("selection", nargs="?")
    ap.add_argument("--base", action="store_true")
    ap.add_argument("--k", type=int, default=None)
    ap.add_argument("--mode", default="add", choices=["add", "only"])
    ap.add_argument("--steps", type=int, default=200)
    ap.add_argument("--seed", type=int, default=0)
    ap.add_argument("--attach-timeout", type=int, default=3600)
    ap.add_argument("--out", required=True)
    a = ap.parse_args()
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    res = {"steps": a.steps, "seed": a.seed}
    a.instances = None
    if not a.base:
        sel = json.loads(Path(a.selection).read_text())
        k = a.k or sel["natural"]
        classes = sel["classes"][:k]
        lines = [f"% {a.selection}: the first {k} classes ({sel['selector']})"]
        lines += [f"pattern(c{c['index']}, ({body(c['query'])}))." for c in classes]
        (out / "patterns.pl").write_text("\n".join(lines) + "\n")
        secs, per = attach(out / "patterns.pl", out, a.attach_timeout)
        print(f"attached {k} patterns in {secs:.0f} s: " + ", ".join(f"{p} {v['total']}" for p, v in per.items()),
              flush=True)
        res.update({"selection": a.selection, "selector": sel["selector"], "k": k, "mode": a.mode,
                    "patterns": {f"c{c['index']}": c["query"] for c in classes},
                    "attach_seconds": round(secs, 1), "instances": per})
        a.instances = out / "instances.txt"
    else:
        res["base"] = True
    res.update(run(a, out))
    (out / "result.json").write_text(json.dumps(res, indent=1))
    print(f"test families: mAP {res['map']:.3f}  P@1 {res['p1']:.3f}  rho {res['rho']:.3f}  "
          f"(train {res['train_seconds']:.0f} s)", flush=True)


if __name__ == "__main__":
    main()
