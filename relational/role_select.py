"""Role-aware selection of mined patterns and clauses for the DeepLog match.

    python -m relational.role_select candidates OUT_DIR [--max-lits 3] [--max-body 2]
    python -m relational.role_select roles OUT_DIR [--per-family 8] [--limit 2000000] [--jobs 6]
    python -m relational.role_select select OUT_DIR [--k 100] [--shortlist 400] [--refresh 10] [--jobs 6]

The matcher uses a pattern through its roles: per face and edge, how many of
the pattern's instances it takes part in, in each role (attach_measures.pl
--roles; for a clause the body's roles, split by whether the head holds,
--clauses). Selecting by part-level presence (select_eval) cannot see that:
"has a concave edge" and "concave edges per face" have the same part set, so
Warmr puts them in one class and keeps the shorter query, while as roles they
are different descriptions (the second is the hand-written face context). This
selection works at the level where patterns are used.

candidates: every reduced query of Warmr's complete output with at most
max-lits literals (experimental_results/2026-12-24_warmr/raw/queries.json.gz;
not the presence classes) and every Claudien clause kept in a 'fit' family
(the training families minus simbench.families.data.VAL_FAMILIES) with at most
max-body literals besides its type literals. OUT/cand_patterns.pl,
OUT/cand_clauses.pl, OUT/candidates.json.

roles: their roles on per-family parts of the fit families (the first
per-family parts of each), with an inference limit per candidate and part:
a candidate over the limit on any part is dropped (growth). OUT/roles_*.txt.

select: greedy forward selection under a surrogate of the matcher on those
parts, using only fit families and their labels:

  - an entity's signature: its plain description (entities.pl: surface type
    and side; the adjacency's face kinds and convexity), refined by the
    selected candidates' role counts, binned as floor(log2(1 + count));
  - two parts' similarity: the multiset Jaccard of their entities' signatures
    (sum of minimum counts over sum of maximum counts), the matcher's pairing
    of identically described entities without measurements;
  - the objective: family mAP + within-family rank rho (as the matcher is
    trained for: the family softmax and the rank loss).

Candidates with identical binned role counts on every entity (up to the
order of their roles) are one candidate (role-level equivalence; the
shortest kept). Ties (once no candidate changes the objective) are broken
by each candidate's objective as the only addition to the base. Each step adds the candidate with the largest objective
among a shortlist (the best single additions, refreshed every refresh
steps; the objective is not submodular, so this is a heuristic). OUT/
selection.json in select_eval's format (classes with index, query, kind),
OUT/select.log, OUT/report.md (with where the face-context patterns
face_edge + convexity rank: the rediscovery check).
"""
import argparse
import gzip
import json
import math
import subprocess
import time
from collections import defaultdict
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
WARMR = ROOT / "experimental_results" / "2026-12-24_warmr" / "raw" / "queries.json.gz"
FAMILIES = ROOT / "simbench" / "families"
ATTACH = ROOT / "relational" / "attach_measures.pl"


def body(lits):
    return ", ".join(f"{p}({', '.join(a)})" for p, a in lits)


# --------------------------------------------------------------------------
#   candidates
# --------------------------------------------------------------------------

def candidates(out, max_lits, max_body):
    from relational.claudien_program import CLAUSES, program
    from simbench.families.data import VAL_FAMILIES
    man = json.loads((FAMILIES / "models" / "manifest.json").read_text())
    fit = {f["name"] for f in man["families"] if f["split"] == "train" and f["name"] not in VAL_FAMILIES}
    w = json.load(gzip.open(WARMR))
    qs = [q for q in w["queries"] if q["reduced"] and 1 <= len(q["literals"]) <= max_lits
          and not all(p in ("face", "edge") for p, _ in q["literals"])]
    cands, lines = [], []
    for k, q in enumerate(qs):
        lits = [(p, a) for p, a in q["literals"] if p not in ("face", "edge")] or q["literals"]
        cid = f"w{k}"
        lines.append(f"pattern({cid}, ({body(lits)})).")
        cands.append({"id": cid, "kind": "warmr", "query": q["query"], "literals": len(lits)})
    (out / "cand_patterns.pl").write_text("\n".join(lines) + "\n")
    cl = json.loads(CLAUSES.read_text())["clauses"]
    nt = lambda r: sum(1 for p, _ in r["body"] if p not in ("face", "edge"))
    keep = [r for r in cl if nt(r) <= max_body and
            (set(r["kept_in"]) & fit or (r["kept_general"] and set(r["families"]) & fit))]
    ids = [f"q{k}" for k in range(len(keep))]
    (out / "cand_clauses.pl").write_text(program(keep, ids))
    for r, cid in zip(keep, ids):
        cands.append({"id": cid, "kind": "claudien", "query": r["clause"],
                      "literals": len(r["body"]) + len(r["head"] or [])})
    (out / "candidates.json").write_text(json.dumps({"fit": sorted(fit), "max_lits": max_lits,
                                                     "max_body": max_body, "candidates": cands}))
    print(f"{len(qs)} Warmr queries, {len(keep)} Claudien clauses -> {out}")


# --------------------------------------------------------------------------
#   roles
# --------------------------------------------------------------------------

def selection_parts(per_family):
    from simbench.families.data import load_parts
    parts = load_parts(FAMILIES / "models", "fit")
    by = defaultdict(list)
    for p in parts:
        by[p["family"]].append(p)
    return [p for f in sorted(by) for p in by[f][:per_family]]


def part_file(p):
    return FAMILIES / "canon" / Path(p["file"]).with_suffix(".pl")


def _attach(args):
    prog, mode, limit, files = args
    cmd = ["swipl", str(ATTACH), "--", str(prog), mode, f"--limit={limit}", *map(str, files)]
    return subprocess.run(cmd, capture_output=True, text=True, check=True).stdout


def roles(out, per_family, limit, jobs):
    parts = selection_parts(per_family)
    files = [part_file(p) for p in parts]
    t0 = time.time()
    for prog, mode, name in ((out / "cand_patterns.pl", "--roles", "roles_patterns.txt"),
                             (out / "cand_clauses.pl", "--clauses", "roles_clauses.txt")):
        chunks = [files[k::jobs * 2] for k in range(jobs * 2)]
        with ProcessPoolExecutor(jobs) as ex:
            res = list(ex.map(_attach, [(prog, mode, limit, c) for c in chunks]))
        (out / name).write_text("".join(res))
        print(f"{name}: {time.time() - t0:.0f} s", flush=True)
    (out / "roles_parts.json").write_text(json.dumps({"per_family": per_family, "limit": limit,
                                                      "parts": [str(f) for f in files]}))


# --------------------------------------------------------------------------
#   select
# --------------------------------------------------------------------------

def read_roles(path, codes_of, over):
    """codes_of[cid][(file, entity)] = {role: count}; over: candidates over the limit."""
    cur = None
    path = Path(path)
    if not path.exists() and path.with_name(path.name + ".gz").exists():
        path = path.with_name(path.name + ".gz")
    with (gzip.open(path, "rt") if path.suffix == ".gz" else open(path)) as fh:
        for line in fh:
            line = line.rstrip("\n")
            if line.startswith("# "):
                cur = line[2:]
                continue
            if not line:
                continue
            f = line.split("|")
            if f[1] == ">":
                over.add(f[0])
                continue
            role = f[0]
            cid = role.split(":")[0]
            ent = f[-1][1:]
            codes_of[cid].setdefault((cur, ent), {})[role[len(cid):]] = int(f[1])


def build(out):
    meta = json.loads((out / "roles_parts.json").read_text())
    files = meta["parts"]
    from relational.kernel import derive
    base = derive(files, support=True, programs=("entities",))
    ents, base_sig, part_of = [], [], []
    for pi, f in enumerate(files):
        for inst, sup in base[f]:
            ents.append((f, sup[0]))
            base_sig.append(inst[0] + "|" + "|".join(a for a in inst[1:] if not _isnum(a)))
            part_of.append(pi)
    index = {e: k for k, e in enumerate(ents)}
    codes_of, over = defaultdict(dict), set()
    for name in ("roles_patterns.txt", "roles_clauses.txt"):
        read_roles(out / name, codes_of, over)
    cands = {c["id"]: c for c in json.loads((out / "candidates.json").read_text())["candidates"]}
    # per candidate: an int code per entity (0: no role), binned counts
    feats, seen = {}, {}
    for cid in sorted(cands, key=lambda c: (cands[c]["literals"], c)):
        if cid in over or cid not in codes_of:
            continue
        rolenames = sorted({r for d in codes_of[cid].values() for r in d})
        tup = {}
        for e, d in codes_of[cid].items():
            if e in index:
                tup[index[e]] = tuple(int(math.log2(1 + d.get(r, 0))) for r in rolenames)
        if not tup:
            continue
        # role-level equivalence: the same partition of the entities by binned counts
        book, code = {}, np.zeros(len(ents), dtype=np.int32)
        for k, t in tup.items():
            code[k] = book.setdefault(t, len(book) + 1)
        key = canonical_partition(code)
        if key in seen:
            cands[seen[key]].setdefault("equivalent", []).append(cid)
            continue
        seen[key] = cid
        feats[cid] = code
    bs = {s: k for k, s in enumerate(sorted(set(base_sig)))}
    return {"files": files, "part_of": np.array(part_of), "base": np.array([bs[s] for s in base_sig]),
            "feats": feats, "cands": cands, "over": over}


def _isnum(a):
    try:
        float(a)
        return True
    except ValueError:
        return False


def canonical_partition(code):
    """The partition of the entities that code induces, as bytes (labels renumbered by first occurrence)."""
    _, first, inv = np.unique(code, return_index=True, return_inverse=True)
    order = np.argsort(np.argsort(first))
    return order[inv].astype(np.int32).tobytes()


_S = {}   # the workers' state: set before the pool is forked (copy-on-write; nothing pickled)


def similarity(sig, part_of, n):
    _, s = np.unique(sig, return_inverse=True)
    C = np.zeros((n, s.max() + 1))
    np.add.at(C, (part_of, s), 1)
    tot = C.sum(1)
    mins = np.array([np.minimum(C[i], C).sum(1) for i in range(n)])
    return mins / (tot[:, None] + tot[None, :] - mins)


def prepare(parts, fam):
    """Per family: its indices and the negated design distances (as rank_scores)."""
    from simbench.families.data import design_vectors
    groups = []
    for f in sorted(set(fam)):
        idx = np.where(fam == f)[0]
        z = design_vectors([parts[i] for i in idx])
        groups.append((idx, -np.linalg.norm(z[:, None] - z[None], axis=2)))
    return groups


def objective(sim):
    """(mAP + rho, mAP, rho): family mAP with ties ranked against the query (a tie
    earns nothing), and the mean within-family Spearman rho of similarity against
    -design distance (simbench.families.evaluate.rank_scores, 0 for a constant row)."""
    from scipy.stats import rankdata
    fam, n = _S["fam"], len(_S["fam"])
    aps = []
    for q in range(n):
        o = np.array([b for b in range(n) if b != q])
        rel = fam[o] == fam[q]
        order = np.lexsort((rel, -sim[q, o]))
        hits = rel[order]
        k = np.nonzero(hits)[0]
        aps.append(np.mean(np.arange(1, len(k) + 1) / (k + 1)))
    rhos = []
    for idx, nd in _S["groups"]:
        m = len(idx)
        off = ~np.eye(m, dtype=bool)
        S = sim[np.ix_(idx, idx)][off].reshape(m, m - 1)
        D = nd[off].reshape(m, m - 1)
        rs, rd = rankdata(S, axis=1), rankdata(D, axis=1)
        rs, rd = rs - rs.mean(1, keepdims=True), rd - rd.mean(1, keepdims=True)
        den = np.sqrt((rs ** 2).sum(1) * (rd ** 2).sum(1))
        rhos += list(np.where(den > 0, (rs * rd).sum(1) / np.where(den > 0, den, 1), 0.0))
    m, r = float(np.mean(aps)), float(np.mean(rhos))
    return m + r, m, r


def _gain(cid):
    f = _S["feats"][cid].astype(np.int64)
    sig = _S["cur"] * (f.max() + 1) + f
    return cid, objective(similarity(sig, _S["part_of"], _S["n"]))


def select(out, k, shortlist, refresh, jobs):
    B = build(out)
    parts = selection_parts(json.loads((out / "roles_parts.json").read_text())["per_family"])
    fam = np.array([p["family"] for p in parts])
    n = len(parts)
    cur = B["base"].copy()
    log = open(out / "select.log", "w")
    import multiprocessing as mp
    _S.update({"feats": B["feats"], "part_of": B["part_of"], "n": n, "fam": fam, "parts": parts,
               "groups": prepare(parts, fam)})
    o0 = objective(similarity(cur, B["part_of"], n))
    print(f"candidates {len(B['cands'])}, over the limit {len(B['over'])}, distinct at role level "
          f"{len(B['feats'])}; base objective {o0[0]:.4f} (mAP {o0[1]:.3f}, rho {o0[2]:.3f})", file=log, flush=True)
    chosen, trace, pool, ranked = [], [], list(B["feats"]), None
    for step in range(k):
        todo = [c for c in pool if c not in chosen]
        if ranked is None or step % refresh == 0:
            todo = [c for c in B["feats"] if c not in chosen]
        _S["cur"] = cur
        with ProcessPoolExecutor(jobs, mp_context=mp.get_context("fork")) as ex:
            res = dict(ex.map(_gain, todo, chunksize=16))
        if step == 0:
            alone = {c: res[c][0] for c in res}
        # ties (no candidate changes the objective once the signatures are fine enough)
        # are broken by the candidate's objective as the only addition to the base
        ranked = sorted(res, key=lambda c: (-round(res[c][0], 12), -alone.get(c, -1), c))
        if step % refresh == 0:
            pool = ranked[:shortlist]
        best = ranked[0]
        chosen.append(best)
        f = B["feats"][best].astype(np.int64)
        _, cur = np.unique(cur * (f.max() + 1) + f, return_inverse=True)
        trace.append({"step": step + 1, "id": best, "objective": res[best][0], "map": res[best][1],
                      "rho": res[best][2], "evaluated": len(todo)})
        print(f"{step + 1:3d} {best:>7} obj {res[best][0]:.4f} mAP {res[best][1]:.3f} rho {res[best][2]:.3f} "
              f"({len(todo)} evaluated)  {B['cands'][best]['query']}", file=log, flush=True)
    sel = {"selector": "role_select", "natural": k, "base_objective": o0,
           "classes": [{"index": cid, "query": B["cands"][cid]["query"], "kind": B["cands"][cid]["kind"],
                        "equivalent": B["cands"][cid].get("equivalent", [])[:20], **t}
                       for cid, t in zip(chosen, trace)]}
    (out / "selection.json").write_text(json.dumps(sel, indent=1))
    report(out, B, sel, o0)


def report(out, B, sel, o0):
    from relational.patternset import parse
    fc = [cid for cid, c in B["cands"].items() if c["kind"] == "warmr"
          and sorted(p for p, _ in parse(c["query"]) if p not in ("face", "edge")) == ["convexity", "face_edge"]]
    pos = {c["index"]: i + 1 for i, c in enumerate(sel["classes"])}
    eq = {e: c["index"] for c in sel["classes"] for e in c["equivalent"]}
    L = ["# Role-aware selection", "",
         f"Candidates: {len(B['cands'])}; over the inference limit on some part: {len(B['over'])}; "
         f"distinct at role level: {len(B['feats'])}. Base (plain description) objective {o0[0]:.4f} "
         f"(mAP {o0[1]:.3f}, rho {o0[2]:.3f}).", "",
         "## Rediscovery: the face-context patterns (face_edge + convexity)", ""]
    for cid in fc:
        c = B["cands"][cid]
        where = (f"selected at step {pos[cid]}" if cid in pos else
                 f"equivalent to {eq[cid]} (step {pos[eq[cid]]})" if cid in eq else
                 "over the limit" if cid in B["over"] else "not selected")
        L.append(f"- `{c['query']}`: {where}")
    L += ["", "## Selection", "", "| step | candidate | kind | objective | mAP | rho |", "|---|---|---|---|---|---|"]
    for i, c in enumerate(sel["classes"]):
        L.append(f"| {i + 1} | `{c['query']}` | {c['kind']} | {c['objective']:.4f} | {c['map']:.3f} | {c['rho']:.3f} |")
    (out / "report.md").write_text("\n".join(L) + "\n")


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    sub = ap.add_subparsers(dest="cmd", required=True)
    c = sub.add_parser("candidates")
    c.add_argument("out")
    c.add_argument("--max-lits", type=int, default=3)
    c.add_argument("--max-body", type=int, default=2)
    r = sub.add_parser("roles")
    r.add_argument("out")
    r.add_argument("--per-family", type=int, default=8)
    r.add_argument("--limit", type=int, default=2_000_000)
    r.add_argument("--jobs", type=int, default=6)
    s = sub.add_parser("select")
    s.add_argument("out")
    s.add_argument("--k", type=int, default=100)
    s.add_argument("--shortlist", type=int, default=400)
    s.add_argument("--refresh", type=int, default=10)
    s.add_argument("--jobs", type=int, default=6)
    a = ap.parse_args()
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    if a.cmd == "candidates":
        candidates(out, a.max_lits, a.max_body)
    elif a.cmd == "roles":
        roles(out, a.per_family, a.limit, a.jobs)
    else:
        select(out, a.k, a.shortlist, a.refresh, a.jobs)


if __name__ == "__main__":
    main()
