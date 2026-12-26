"""Selecting mined patterns by the matcher itself: each candidate's solo gain in
within-family ranking, scored per training family, so that any cross-validation fold
selects from its own training families only.

    python -m relational.matcher_select roles OUT --pool DIR [--per-family 10] [--jobs 4]
    python -m relational.matcher_select score OUT [--jobs 4]
    python -m relational.matcher_select select OUT --exclude collar,pocket_plate,... --k 50 --out SEL.json

Why: the stand-in of relational/role_select.py (exact signatures of binned role counts,
objective mAP + rho) cannot see measurements, which carry the gain of e.g. parallel planar
faces with their separations, and its mAP term rewards patterns that separate the selection
families, which overfits them (2026-12-26_role_selection, diagnostics A-D). Here the score
is the similarity the method is evaluated with:

  * candidates: the pool of role_select's candidates step (POOL/cand_patterns.pl: Warmr
    queries; POOL/cand_clauses.pl: Claudien clauses), unchanged;
  * roles: attach_measures.pl --roles --role-stats (per entity: instances, and each value's
    minimum, median and maximum) on the first PER_FAMILY parts of each of the 14 training
    families, with role_select's inference limit (a candidate over it is dropped);
  * score: per candidate and training family, the within-family Spearman rho
    (simbench.families.evaluate.rank_scores) of the UNTRAINED matcher (every lambda 0.5,
    sigma 0.3: no parameter is fitted to any family) on the plain description plus that
    candidate's roles, minus the description's own rho on that family; also mAP-free:
    only pairs within a family are compared (deeplog_sim similarity --pairs);
  * select: rank the candidates by their mean gain over the families not excluded (a
    fold's training families), drop candidates whose role lines are identical to an
    earlier one's (the same feature), take the top k. No family-discrimination term.

Written: OUT/roles_*.txt.gz, OUT/parts.json, OUT/scores.json ({candidate: {family: rho}},
"__description__" the base), SEL.json in select_matcher's selection format plus the
patterns file of the selected candidates.
"""
import argparse
import gzip
import hashlib
import json
import subprocess
import tempfile
import time
from collections import defaultdict
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
FAMILIES = ROOT / "simbench" / "families"
ATTACH = ROOT / "relational" / "attach_measures.pl"


def scoring_parts(per_family, offset=0):
    from simbench.families.data import load_parts
    by = defaultdict(list)
    for p in load_parts(FAMILIES / "models", "train"):
        by[p["family"]].append(p)
    return [p for f in sorted(by) for p in by[f][offset:offset + per_family]]


def part_file(p):
    return FAMILIES / "canon" / Path(p["file"]).with_suffix(".pl")


def _attach(args):
    prog, mode, limit, files = args
    cmd = ["swipl", str(ATTACH), "--", str(prog), mode, "--role-stats", f"--limit={limit}", *map(str, files)]
    return subprocess.run(cmd, capture_output=True, text=True, check=True).stdout


def roles(out, pool, per_family, limit, jobs, offset=0):
    out.mkdir(parents=True, exist_ok=True)
    parts = scoring_parts(per_family, offset)
    files = [part_file(p) for p in parts]
    (out / "parts.json").write_text(json.dumps({"per_family": per_family, "offset": offset, "limit": limit,
                                                "pool": str(pool),
                                                "parts": [str(f) for f in files]}))
    t0 = time.time()
    for prog, mode, name in ((pool / "cand_patterns.pl", "--roles", "roles_patterns.txt.gz"),
                             (pool / "cand_clauses.pl", "--clauses", "roles_clauses.txt.gz")):
        if (out / name).exists():
            continue
        chunks = [files[k::jobs * 2] for k in range(jobs * 2)]
        with ProcessPoolExecutor(jobs) as ex:
            res = list(ex.map(_attach, [(prog, mode, limit, c) for c in chunks]))
        # one block per part: the chunks' "# FILE" blocks, in the parts' order
        blocks = {}
        for txt in res:
            cur = None
            for line in txt.splitlines(keepends=True):
                if line.startswith("# "):
                    cur = line[2:].strip()
                    blocks[cur] = [line]
                elif cur is not None:
                    blocks[cur].append(line)
        with gzip.open(out / name, "wt") as fh:
            for f in files:
                fh.write("".join(blocks[str(f)]))
        print(f"{name}: {time.time() - t0:.0f} s", flush=True)


def candidate_lines(out):
    """{candidate: {file: [lines]}} and the candidates over the limit (in some part)."""
    files = json.loads((out / "parts.json").read_text())["parts"]
    lines, over = defaultdict(lambda: defaultdict(list)), set()
    for name in ("roles_patterns.txt.gz", "roles_clauses.txt.gz"):
        if not (out / name).exists():
            continue
        cur = None
        with gzip.open(out / name, "rt") as fh:
            for line in fh:
                if line.startswith("# "):
                    cur = line[2:].strip()
                    continue
                f = line.split("|")
                if len(f) > 1 and f[1].strip() == ">":
                    over.add(f[0])
                    continue
                lines[f[0].split(":")[0]][cur].append(line)
    return files, lines, over


_W = {}


def _score(task):
    """(candidate, {family: rho}) of the untrained matcher on the description plus the
    candidate's roles (task: (candidate, roles text or None))."""
    from relational.select_matcher import OPTIONS, deeplog_python
    from simbench.families.evaluate import rank_scores
    cid, text = task
    with tempfile.TemporaryDirectory(dir=_W["tmp"]) as d:
        extra = []
        if text is not None:
            (Path(d) / "roles.txt").write_text(text)
            extra = ["--roles", str(Path(d) / "roles.txt"), "--role-measures"]
        subprocess.run([deeplog_python(), "-m", "relational.deeplog_sim", "similarity", *OPTIONS,
                        "--sources", "entities", *extra, "--pairs", _W["pairs_file"], "--out", f"{d}/p.npy",
                        *_W["files"]], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                       cwd=ROOT)
        v = np.load(f"{d}/p.npy")
    n = len(_W["files"])
    S = np.zeros((n, n))
    for (i, j), s in zip(_W["pairs"], v):
        S[i, j] = S[j, i] = s
    np.fill_diagonal(S, 1.0)
    _, per = rank_scores(S, _W["parts"], _W["fam"])
    return cid, per


def score(out, jobs):
    import multiprocessing as mp
    files, lines, over = candidate_lines(out)
    from relational.select_matcher import fact_files
    meta = {str(f): p for p, f in zip(*fact_files("all"))}
    parts = [meta[f] for f in files]
    fam = np.array([p["family"] for p in parts])
    pairs = [[i, j] for i in range(len(files)) for j in range(i + 1, len(files)) if fam[i] == fam[j]]
    tmp = Path(tempfile.mkdtemp(prefix="matcher_select_", dir="/tmp/claude-1001"))
    (tmp / "pairs.json").write_text(json.dumps(pairs))
    _W.update({"files": files, "parts": parts, "fam": fam, "pairs": pairs,
               "pairs_file": str(tmp / "pairs.json"), "tmp": str(tmp)})
    sf = out / "scores.json"
    scores = json.loads(sf.read_text()) if sf.exists() else {}
    todo = []
    if "__description__" not in scores:
        todo.append(("__description__", None))
    for cid in sorted(lines, key=lambda c: (c[0], int(c[1:]) if c[1:].isdigit() else c)):
        if cid in over or cid in scores:
            continue
        todo.append((cid, "".join(f"# {f}\n" + "".join(lines[cid].get(f, [])) for f in files)))
    print(f"{len(lines)} candidates with roles, {len(over)} over the limit, {len(todo)} to score", flush=True)
    t0, done = time.time(), 0
    with ProcessPoolExecutor(jobs, mp_context=mp.get_context("fork")) as ex:
        for cid, per in ex.map(_score, todo, chunksize=1):
            scores[cid] = per
            done += 1
            if done % 50 == 0 or done == len(todo):
                sf.write_text(json.dumps(scores))
                print(f"{done}/{len(todo)} scored, {time.time() - t0:.0f} s", flush=True)
    sf.write_text(json.dumps(scores))


def select(out, exclude, k, sel_out):
    from relational.select_matcher import fact_files  # noqa: F401  (same environment as score)
    scores = json.loads((out / "scores.json").read_text())
    base = scores["__description__"]
    fams = sorted(f for f in base if f not in exclude)
    files, lines, over = candidate_lines(out)
    pool = Path(json.loads((out / "parts.json").read_text())["pool"])
    cands = {c["id"]: c for c in json.loads((pool / "candidates.json").read_text())["candidates"]}
    gain = {c: float(np.mean([s[f] - base[f] for f in fams])) for c, s in scores.items() if c != "__description__"}
    seen, ranked = {}, []
    for c in sorted(gain, key=lambda c: (-gain[c], cands[c]["literals"], c)):
        key = hashlib.sha1("".join(f + l[len(c):] for f in files for l in lines[c].get(f, [])).encode()).hexdigest()
        if key in seen:
            seen[key]["equivalent"].append(c)
            continue
        rec = {"index": c, "query": cands[c]["query"], "kind": cands[c]["kind"], "gain": gain[c],
               "per_family": {f: scores[c][f] - base[f] for f in fams}, "equivalent": []}
        seen[key] = rec
        ranked.append(rec)
    sel = {"selector": "matcher_select", "natural": k, "families": fams, "excluded": sorted(exclude),
           "classes": ranked[:k], "ranked": [r["index"] for r in ranked]}
    Path(sel_out).write_text(json.dumps(sel, indent=1))
    return sel


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    sub = ap.add_subparsers(dest="cmd", required=True)
    r = sub.add_parser("roles")
    r.add_argument("out")
    r.add_argument("--pool", required=True)
    r.add_argument("--per-family", type=int, default=10)
    r.add_argument("--offset", type=int, default=0, help="skip the first OFFSET parts of each family")
    r.add_argument("--limit", type=int, default=2_000_000)
    r.add_argument("--jobs", type=int, default=4)
    s = sub.add_parser("score")
    s.add_argument("out")
    s.add_argument("--jobs", type=int, default=4)
    t = sub.add_parser("select")
    t.add_argument("out")
    t.add_argument("--exclude", default="")
    t.add_argument("--k", type=int, default=50)
    t.add_argument("--out", dest="sel_out", required=True)
    a = ap.parse_args()
    if a.cmd == "roles":
        roles(Path(a.out), Path(a.pool), a.per_family, a.limit, a.jobs, a.offset)
    elif a.cmd == "score":
        score(Path(a.out), a.jobs)
    else:
        select(Path(a.out), set(filter(None, a.exclude.split(","))), a.k, a.sel_out)


if __name__ == "__main__":
    main()
