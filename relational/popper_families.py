"""Popper on family targets: learned definitions as patterns for the matcher.

    PYTHONPATH=$PWD ~/.venvs/popper/bin/python -m relational.popper_families OUT_DIR \
        [--per-family 6] [--timeout 600] [--families ...] [--no-pi] [--noisy]
    PYTHONPATH=$PWD ~/.venvs/popper/bin/python -m relational.popper_families --patterns OUT_DIR

The previous Popper experiment (relational/popper_tasks.py) relearned the
hand-written patterns: as features they would bring the hand-written set back
through the supervision. Here the targets are the families themselves, the
supervision Claudien's rules also use: for each 'fit' family X (the training
families minus simbench.families.data.VAL_FAMILIES), learn fam(P) true for
X's parts and false for the other fit families' parts.

Language: Warmr's and Claudien's (the same primitives: surface, side,
convexity and curve as flattened unary predicates, the face and edge
relations, equal_length and same_area), plus part_face(P, F) and
part_edge(P, E) to reach a part's entities. Popper runs with predicate
invention (enable_pi): an invented predicate is a new intermediate concept
over entities. A program may have several clauses (disjunction).

Learning uses the first per-family parts of each fit family; the program is
then tested (precision, recall on the part level) on the other parts of the
fit families. OUT/<family>/{bk,exs,bias}.pl, OUT/results.json.

--patterns turns the programs into patterns for attach_measures.pl --roles:
each clause of fam, with invented predicates unfolded (they are not
recursive here), minus its part literals, is a conjunctive pattern over
entities; so is each invented predicate's clause. OUT/patterns.pl,
OUT/patterns.json (pattern id, family, origin, query).
"""
import argparse
import json
import re
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FAMILIES = ROOT / "simbench" / "families"

CONSTS = {"surface": ["plane", "cylinder", "cone", "torus"], "side": ["convex", "concave"],
          "convexity": ["convex", "concave", "smooth"], "curve": ["line", "circle"]}
RELS = {"face_edge": ("face", "edge"), "adjacent": ("face", "face", "edge"),
        "coaxial": ("face", "face"), "parallel": ("face", "face"), "perpendicular": ("face", "face"),
        "coplanar": ("face", "face"), "congruent": ("face", "face"), "same_radius": ("face", "face"),
        "smaller_radius": ("face", "face"), "same_area": ("face", "face"), "equal_length": ("edge", "edge")}


def bias_spec():
    out = [("face", ["face"]), ("edge", ["edge"])]
    out += [(p, ["face" if p in ("surface", "side") else "edge", "const"]) for p in CONSTS]
    out += [(p, list(ts)) for p, ts in RELS.items()]
    return out


def ground_parts(files):
    import subprocess
    spec = ROOT / "relational" / ".popper_fam_bias.pl"
    spec.write_text("".join(f"bias({p}, [{', '.join(ts)}]).\n" for p, ts in bias_spec()))
    atoms = {}
    for k in range(0, len(files), 20):
        out = subprocess.run(["swipl", str(ROOT / "relational" / "ground.pl"), "--", str(spec),
                              *map(str, files[k:k + 20])], capture_output=True, text=True, check=True).stdout
        cur = None
        for line in out.splitlines():
            if line.startswith("# "):
                cur = atoms.setdefault(line[2:], [])
            elif line:
                p, *args = line.split("\t")
                cur.append((p, args))
    spec.unlink()
    return atoms


def bk_facts(atoms, prefix):
    q = lambda e: f"{prefix}_{e}"
    out = set()
    for p, args in atoms:
        if p in ("face", "edge"):
            out.add(f"part_{p}({prefix},{q(args[0])}).")
        elif p in CONSTS:
            if args[1] in CONSTS[p]:
                out.add(f"{p}_{args[1]}({q(args[0])}).")
        elif p in RELS and len(set(args[:2])) == 2:
            out.add(f"{p}({','.join(q(a) for a in args)}).")
    return out


def body_preds():
    out = [("part_face", ("part", "face")), ("part_edge", ("part", "edge"))]
    for p, cs in CONSTS.items():
        t = "face" if p in ("surface", "side") else "edge"
        out += [(f"{p}_{c}", (t,)) for c in cs]
    return out + list(RELS.items())


def tup(ts):
    return f"({ts[0]},)" if len(ts) == 1 else f"({','.join(ts)})"


def bias_text(pi, max_vars, max_body):
    lines = ["head_pred(fam,1).", "type(fam,(part,))."]
    for p, ts in body_preds():
        lines += [f"body_pred({p},{len(ts)}).", f"type({p},{tup(ts)})."]
    lines += [f"max_vars({max_vars}).", f"max_body({max_body})."]
    if pi:
        lines.append("enable_pi.")
    return "\n".join(lines) + "\n"


def fit_parts():
    from simbench.families.data import load_parts
    return load_parts(FAMILIES / "models", "fit")


def part_file(p):
    return FAMILIES / "canon" / Path(p["file"]).with_suffix(".pl")


def _learn(d, timeout, noisy):
    from popper.util import Settings, format_prog, order_prog
    from popper.loop import popper
    s = Settings(bk_file=str(d / "bk.pl"), ex_file=str(d / "exs.pl"), bias_file=str(d / "bias.pl"),
                 timeout=timeout, verbosity=0, noisy=noisy)
    prog, score = popper(s)
    if prog is None:
        return None, None
    return format_prog(order_prog(prog)), [int(x) for x in score]


def learn(d, timeout, noisy):
    import multiprocessing as mp
    with mp.get_context("spawn").Pool(1) as pool:
        return pool.apply(_learn, (d, timeout, noisy))


def evaluate(program, bk_lines, parts_pos, parts_neg):
    """Part-level precision and recall of fam/1 in swipl."""
    import subprocess
    path = ROOT / "relational" / ".popper_fam_eval.pl"
    path.write_text(":- style_check(-discontiguous).\n:- style_check(-singleton).\n:- dynamic " +
                    ", ".join(f"{p}/{len(ts)}" for p, ts in body_preds()) + ".\n" +
                    "\n".join(sorted(bk_lines)) + "\n" + program + "\n")
    # per part at most 10^8 inferences; a part over the limit counts as not covered (reported)
    goal = ("forall(member(P, [" + ",".join(parts_pos + parts_neg) + "]), "
            "(call_with_inference_limit(once(fam(P)), 100000000, R) -> "
            "(R == inference_limit_exceeded -> format('limit ~w~n', [P]) ; writeln(P)) ; true))")
    out = subprocess.run(["swipl", "-q", "-g", goal, "-t", "halt", str(path)], capture_output=True, text=True)
    path.unlink()
    lines = out.stdout.splitlines()
    limited = [l.split()[1] for l in lines if l.startswith("limit ")]
    got = {l for l in lines if not l.startswith("limit ")}
    tp, fp = len(got & set(parts_pos)), len(got & set(parts_neg))
    return {"tp": tp, "fp": fp, "fn": len(parts_pos) - tp,
            "precision": tp / (tp + fp) if tp + fp else None, "recall": tp / len(parts_pos),
            "over_limit": limited}


def run(out, per_family, timeout, families, pi, noisy, max_vars, max_body):
    parts = fit_parts()
    fams = sorted({p["family"] for p in parts})
    pid = lambda p: Path(p["file"]).stem
    learn_parts = [p for f in fams for p in [q for q in parts if q["family"] == f][:per_family]]
    held = [p for p in parts if p not in learn_parts]
    t0 = time.time()
    atoms = ground_parts([part_file(p) for p in parts])
    bk = {pid(p): bk_facts(atoms[str(part_file(p))], pid(p)) for p in parts}
    print(f"ground {len(parts)} parts: {time.time() - t0:.0f} s", flush=True)
    learn_bk = set().union(*(bk[pid(p)] for p in learn_parts))
    held_bk = set().union(*(bk[pid(p)] for p in held))
    resp = out / "results.json"
    results = json.loads(resp.read_text()) if resp.exists() else {}
    for f in families or fams:
        d = out / f
        d.mkdir(parents=True, exist_ok=True)
        (d / "bk.pl").write_text(":- style_check(-discontiguous).\n" + "\n".join(sorted(learn_bk)) + "\n")
        (d / "exs.pl").write_text("".join(f"{'pos' if p['family'] == f else 'neg'}(fam({pid(p)})).\n"
                                          for p in learn_parts))
        (d / "bias.pl").write_text(bias_text(pi, max_vars, max_body))
        t1 = time.time()
        prog, score = learn(d, timeout, noisy)
        secs = time.time() - t1
        r = {"program": prog, "score": score, "seconds": round(secs, 1), "pi": pi, "noisy": noisy,
             "timeout": timeout, "max_vars": max_vars, "max_body": max_body, "per_family": per_family}
        if prog:
            r["learn"] = evaluate(prog, learn_bk, [pid(p) for p in learn_parts if p["family"] == f],
                                  [pid(p) for p in learn_parts if p["family"] != f])
            r["held_out"] = evaluate(prog, held_bk, [pid(p) for p in held if p["family"] == f],
                                     [pid(p) for p in held if p["family"] != f])
        results[f] = r
        resp.write_text(json.dumps(results, indent=1))
        print(f"{f}: {secs:.0f} s  {r.get('held_out')}\n{prog}", flush=True)


# --------------------------------------------------------------------------
#   programs -> patterns
# --------------------------------------------------------------------------

LIT = re.compile(r"(\w+)\(([^()]*)\)")


def parse_prog(text):
    """[(head (pred, args), [body (pred, args)])]"""
    out = []
    for cl in text.strip().split("\n"):
        cl = cl.strip().rstrip(".")
        if not cl:
            continue
        h, _, b = cl.partition(":-")
        hl = LIT.findall(h)[0]
        out.append(((hl[0], hl[1].replace(" ", "").split(",")),
                    [(p, a.replace(" ", "").split(",")) for p, a in LIT.findall(b)]))
    return out


def unfold(body, defs, fresh):
    """Replace invented literals by their (single or each) definition; list of bodies."""
    bodies = [[]]
    for p, args in body:
        if p in defs:
            alts = []
            for (_, hargs), dbody in defs[p]:
                n = next(fresh)
                sub = dict(zip(hargs, args))
                ren = lambda v: sub.get(v, f"{v}_{n}")
                for ub in unfold([(q, [ren(v) for v in a]) for q, a in dbody], defs, fresh):
                    alts.append(ub)
            bodies = [b + a for b in bodies for a in alts]
        else:
            bodies = [b + [(p, args)] for b in bodies]
    return bodies


def to_pattern(body):
    """Flattened literals -> the primitives' literals, part literals dropped, variables renamed."""
    lits, names = [], {}
    kind = {}
    for p, args in body:
        if p in ("part_face", "part_edge"):
            kind[args[1]] = p[5]
    for p, args in body:
        for c, cs in CONSTS.items():
            if p.startswith(c + "_") and p[len(c) + 1:] in cs:
                kind[args[0]] = "f" if c in ("surface", "side") else "e"
        if p in RELS:
            for a, t in zip(args, RELS[p]):
                kind[a] = t[0]
    for p, args in body:
        if p in ("part_face", "part_edge"):
            continue
        r = lambda v: names.setdefault(v, f"{kind.get(v, 'f').upper()}{sum(1 for x in names if kind.get(x, 'f') == kind.get(v, 'f'))}")
        hit = None
        for c, cs in CONSTS.items():
            if p.startswith(c + "_") and p[len(c) + 1:] in cs:
                hit = f"{c}({r(args[0])}, {p[len(c) + 1:]})"
        lits.append(hit or f"{p}({', '.join(r(a) for a in args)})")
    lone = [v for v in kind if v not in names]
    for v in lone:   # an entity only reached through part_face/part_edge: keep it as a type literal
        lits.append(f"{'face' if kind[v] == 'f' else 'edge'}({names.setdefault(v, kind[v].upper() + 'x' + str(len(names)))})")
    return sorted(set(lits))


def patterns(out):
    import itertools
    res = json.loads((out / "results.json").read_text())
    pats, seen = [], {}
    for f, r in sorted(res.items()):
        if not r.get("program"):
            continue
        prog = parse_prog(r["program"])
        defs = {}
        for h, b in prog:
            if h[0] != "fam":
                defs.setdefault(h[0], []).append((h, b))
        fresh = itertools.count()
        items = [("fam", b) for h, b in prog if h[0] == "fam"] + [(h[0], b) for h, b in prog if h[0] != "fam"]
        for origin, b in items:
            for ub in unfold(b, defs, fresh):
                lits = to_pattern(ub)
                if not lits:
                    continue
                q = ", ".join(lits)
                if q in seen:
                    seen[q]["families"].append(f)
                    continue
                rec = {"id": f"p{len(pats)}", "families": [f], "origin": origin, "query": q}
                seen[q] = rec
                pats.append(rec)
    (out / "patterns.pl").write_text("".join(f"pattern({p['id']}, ({p['query']})).\n" for p in pats))
    (out / "patterns.json").write_text(json.dumps(pats, indent=1))
    print(f"{len(pats)} patterns -> {out / 'patterns.pl'}")


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("out")
    ap.add_argument("--per-family", type=int, default=6)
    ap.add_argument("--timeout", type=float, default=600)
    ap.add_argument("--families", nargs="*")
    ap.add_argument("--no-pi", action="store_true")
    ap.add_argument("--noisy", action="store_true")
    ap.add_argument("--max-vars", type=int, default=6)
    ap.add_argument("--max-body", type=int, default=6)
    ap.add_argument("--patterns", action="store_true", help="only turn results.json into patterns")
    a = ap.parse_args()
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    if a.patterns:
        patterns(out)
    else:
        run(out, a.per_family, a.timeout, a.families, not a.no_pi, a.noisy, a.max_vars, a.max_body)


if __name__ == "__main__":
    main()
