"""Expressibility of the hand-written patterns: relearn them with Popper from
the background knowledge (relational/primitives.pl).

    ~/.venvs/popper/bin/python -m relational.popper_tasks [--out DIR] [--timeout 600]

(Popper 5, clingo and janus_swi live in ~/.venvs/popper; run with
PYTHONPATH at the repository root.)

Examples come from the frozen hand-written set (relational/patterns_handwritten.pl):
the faces (or face pairs) of its instances are positive, the other faces (or
pairs of the same kind) of the same parts negative. The background
knowledge is the ground model of the primitives (relational/ground.pl) of
all parts at once, entities prefixed by their part, with constants flattened
into unary predicates (surface_cylinder(F), side_concave(F), ...) and edge
counts as n_smooth_edges(F, N), n_convex_edges(F, N) with zero/1 and
at_least_two/1 (Popper has no negation and no aggregates: counts are how
the primitives give it "no tangent edge").

Targets (the pattern's numbers are dropped; they are not part of the
definition):

  hole/1, boss/1, fillet/1     faces of hole(R), boss(R), fillet(S, R)
  blind_floor/2                hole and floor of hole_end(blind, R), learned
                               with the learned hole/1 in the background
                               knowledge (a learned pattern as a primitive)
  same_family/2                two members of one family(Kind, N, R)

Not attempted, because the hand-written definitions need what this language
lacks: circular_pattern and linear_pattern (aggregates over sets of faces:
congruence classes, points on a circle or a line), bevel (counting the edges
that satisfy a condition), plane_gap (consecutive planes: no plane in
between, negation), hole_end(through) (a hole without a floor, negation).

Each target: learn on training parts, then precision and recall of the
learned program on test parts, against the hand-written instances.
"""
import argparse
import json
import random
import re
import subprocess
import sys
import time
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GROUND = ROOT / "relational" / "ground.pl"
FROZEN = ROOT / "relational" / "patterns_handwritten.pl"

CONSTS = {"surface": ["plane", "cylinder", "cone", "sphere", "torus", "bspline"],
          "side": ["convex", "concave"],
          "convexity": ["convex", "concave", "smooth"],
          "curve": ["line", "circle", "ellipse"]}
RELS = {"face_edge": ("face", "edge"), "adjacent": ("face", "face", "edge"),
        "coaxial": ("face", "face"), "parallel": ("face", "face"), "perpendicular": ("face", "face"),
        "coplanar": ("face", "face"), "congruent": ("face", "face"), "same_radius": ("face", "face"),
        "smaller_radius": ("face", "face")}


def bias_spec():
    out = [("face", ["face"]), ("edge", ["edge"])]
    out += [(p, ["face" if p in ("surface", "side") else "edge", "const"]) for p in CONSTS]
    out += [(p, list(ts)) for p, ts in RELS.items()]
    out += [("edge_count", ["face", c, "const"]) for c in ("smooth", "convex", "concave")]
    return out


def ground_parts(parts):
    spec = ROOT / "relational" / ".popper_bias.pl"
    spec.write_text("".join(f"bias({p}, [{', '.join(ts)}]).\n" for p, ts in bias_spec()))
    atoms = {}
    for k in range(0, len(parts), 20):
        out = subprocess.run(["swipl", str(GROUND), "--", str(spec), *parts[k:k + 20]],
                             capture_output=True, text=True, check=True).stdout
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
    """Popper background facts of one part, entities prefixed."""
    q = lambda e: f"{prefix}_{e}"
    out = []
    for p, args in atoms:
        if p in ("face", "edge"):
            out.append(f"{p}({q(args[0])}).")
        elif p in CONSTS:
            if args[1] in CONSTS[p]:
                out.append(f"{p}_{args[1]}({q(args[0])}).")
        elif p == "edge_count":
            if args[1] in ("smooth", "convex", "concave"):
                out.append(f"n_{args[1]}_edges({q(args[0])},{args[2]}).")
        elif p in RELS:
            if len(set(args[:2])) < 2:
                continue
            out.append(f"{p}({','.join(q(a) for a in args)}).")
    return out


BK_RULES = """
zero(0).
at_least_two(N) :- number(N), N >= 2.
"""


def body_preds():
    out = []
    for p, cs in CONSTS.items():
        t = "face" if p in ("surface", "side") else "edge"
        out += [(f"{p}_{c}", (t,)) for c in cs]
    out += list(RELS.items())
    out += [(f"n_{c}_edges", ("face", "num")) for c in ("smooth", "convex", "concave")]
    out += [("zero", ("num",)), ("at_least_two", ("num",))]
    return out


def tup(ts):
    return f"({ts[0]},)" if len(ts) == 1 else f"({','.join(ts)})"


def bias_text(head, head_types, extra=(), max_vars=5, max_body=6):
    lines = [f"head_pred({head},{len(head_types)}).", f"type({head},{tup(head_types)})."]
    for p, ts in list(body_preds()) + list(extra):
        lines += [f"body_pred({p},{len(ts)}).", f"type({p},{tup(ts)})."]
    lines += [f"max_vars({max_vars}).", f"max_body({max_body})."]
    return "\n".join(lines) + "\n"


def frozen_instances(parts):
    out = subprocess.run(["swipl", str(FROZEN), "--", *parts], capture_output=True, text=True, check=True).stdout
    res, cur = defaultdict(list), None
    for line in out.splitlines():
        if line.startswith("# "):
            cur = res[line[2:]]
        elif line:
            f = line.split("|")
            cur.append((f[0], f[1:-1], f[-1][1:].split("+")))
    return res


def examples(inst, faces, prefix, hole_set):
    """{target: (positives, negatives)} of one part (atoms as text)."""
    q = lambda e: f"{prefix}_{e}"
    pos = defaultdict(set)
    for name, args, sup in inst:
        if name in ("hole", "boss", "fillet"):
            pos[name].add((sup[0],))
        elif name == "hole_end" and args[0] == "blind":
            h = [s for s in sup if s in hole_set]
            fl = [s for s in sup if s not in hole_set]
            if h and fl:
                pos["blind_floor"].add((h[0], fl[0]))
        elif name == "family":
            for a in sup:
                for b in sup:
                    if a != b:
                        pos["same_family"].add((a, b))
    out = {}
    for t in ("hole", "boss", "fillet"):
        out[t] = ([(q(f),) for (f,) in pos[t]], [(q(f),) for f in faces if (f,) not in pos[t]])
    out["blind_floor"] = ([tuple(map(q, p)) for p in pos["blind_floor"]],
                          [(q(h), q(g)) for h in hole_set for g in faces if g != h and (h, g) not in pos["blind_floor"]])
    cyl = sorted(hole_set | {f for (f,) in pos["boss"]})
    out["same_family"] = ([tuple(map(q, p)) for p in pos["same_family"]],
                          [(q(a), q(b)) for a in cyl for b in cyl if a != b and (a, b) not in pos["same_family"]])
    return out


TARGETS = {"hole": ("face",), "boss": ("face",), "fillet": ("face",),
           "blind_floor": ("face", "face"), "same_family": ("face", "face")}


def write_task(d, target, bk, pos, neg, extra_bk="", extra_preds=()):
    d.mkdir(parents=True, exist_ok=True)
    (d / "bk.pl").write_text(":- style_check(-discontiguous).\n" + BK_RULES + extra_bk + "\n".join(sorted(bk)) + "\n")
    (d / "exs.pl").write_text("".join(f"pos({target}({','.join(a)})).\n" for a in pos) +
                              "".join(f"neg({target}({','.join(a)})).\n" for a in neg))
    (d / "bias.pl").write_text(bias_text(target, TARGETS[target], extra_preds))


def learn(d, timeout):
    """Popper on the task folder d, in a fresh process (Popper keeps state between
    calls in one process and then fails on the next task); the program as text
    (or None) and its score."""
    import multiprocessing as mp
    with mp.get_context("spawn").Pool(1) as pool:
        return pool.apply(_learn, (d, timeout))


def _learn(d, timeout):
    from popper.util import Settings, format_prog, order_prog
    from popper.loop import popper
    s = Settings(bk_file=str(d / "bk.pl"), ex_file=str(d / "exs.pl"), bias_file=str(d / "bias.pl"),
                 timeout=timeout, verbosity=0)
    prog, score = popper(s)
    if prog is None:
        return None, score
    return format_prog(order_prog(prog)), score


def evaluate(program, bk, pos, neg, target, arity, extra_bk=""):
    """Precision and recall of the program on (pos, neg), by running it in swipl."""
    path = ROOT / "relational" / ".popper_eval.pl"
    path.write_text(":- style_check(-discontiguous).\n:- style_check(-singleton).\n" + BK_RULES + extra_bk +
                    "\n".join(bk) + "\n" + program + "\n")
    vs = ",".join(f"X{i}" for i in range(arity))
    goal = (f"forall(({target}({vs})), (format(\"~w\", [{target}({vs})]), nl))")
    out = subprocess.run(["swipl", "-q", "-g", goal, "-t", "halt", str(path)], capture_output=True, text=True)
    path.unlink()
    got = {l.strip() for l in out.stdout.splitlines() if l.strip()}
    P = {f"{target}({','.join(a)})" for a in pos}
    N = {f"{target}({','.join(a)})" for a in neg}
    tp = len(got & P)
    fp = len(got & N)
    return {"tp": tp, "fp": fp, "fn": len(P - got), "precision": tp / (tp + fp) if tp + fp else None,
            "recall": tp / len(P) if P else None}


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--out", default=str(ROOT / "experimental_results" / "popper"))
    ap.add_argument("--timeout", type=float, default=600)
    ap.add_argument("--train", type=int, default=3, help="parts per family for training")
    ap.add_argument("--targets", nargs="*", default=list(TARGETS), help="targets to learn (others are kept from results.json)")
    a = ap.parse_args()
    out = Path(a.out)
    fam = sorted((ROOT / "simbench" / "families" / "canon").glob("*/*.pl"))
    syn = sorted((ROOT / "simbench" / "synthetic" / "canon").rglob("*.pl"))
    by = defaultdict(list)
    for p in fam:
        by[p.parent.name].append(str(p))
    train = [p for ps in by.values() for p in ps[:a.train]] + [str(p) for p in syn[::2]]
    test = [p for ps in by.values() for p in ps[10:10 + a.train]] + [str(p) for p in syn[1::2]]
    data = {}
    for split, parts in (("train", train), ("test", test)):
        t0 = time.time()
        atoms = ground_parts(parts)
        inst = frozen_instances(parts)
        bk, ex = [], defaultdict(lambda: ([], []))
        for k, p in enumerate(parts):
            pre = f"p{k}"
            bk += bk_facts(atoms[p], pre)
            faces = [args[0] for q, args in atoms[p] if q == "face"]
            holes = {s[0] for n, _, s in inst[p] if n == "hole"}
            for t, (ps, ns) in examples(inst[p], faces, pre, holes).items():
                ex[t][0].extend(ps)
                ex[t][1].extend(ns)
        data[split] = (bk, ex)
        print(f"{split}: {len(parts)} parts, {len(bk)} facts, "
              f"{ {t: (len(p), len(n)) for t, (p, n) in ex.items()} } ({time.time() - t0:.0f}s)", flush=True)

    rng = random.Random(0)
    res_path = out / "results.json"
    results = json.loads(res_path.read_text()) if res_path.exists() else {}
    learned_bk = (results.get("hole", {}).get("program") or "") + "\n"
    for target in TARGETS:
        if target not in a.targets:
            continue
        bk, ex = data["train"]
        pos, neg = ex[target]
        if len(neg) > 20000:
            neg = rng.sample(neg, 20000)
        extra_bk, extra_preds = "", ()
        if target == "blind_floor":
            extra_bk, extra_preds = learned_bk, [("hole", ("face",))]
        d = out / target
        write_task(d, target, bk, pos, neg, extra_bk, extra_preds)
        t0 = time.time()
        try:
            prog, score = learn(d, a.timeout)
            err = None
        except Exception as e:                       # Popper itself fails now and then: record it, go on
            prog, err = None, f"{type(e).__name__}: {e}"
        secs = time.time() - t0
        rec = {"program": prog, "seconds": round(secs, 1), "train": {"pos": len(pos), "neg": len(neg)}}
        if err:
            rec["error"] = err
        if prog:
            tbk, tex = data["test"]
            rec["test"] = evaluate(prog, tbk, *tex[target], target, len(TARGETS[target]), extra_bk)
            rec["train_fit"] = evaluate(prog, bk, pos, neg, target, len(TARGETS[target]), extra_bk)
            if target == "hole":
                learned_bk = prog + "\n"
        results[target] = rec
        print(f"\n== {target} ({secs:.0f}s)\n{prog or err}\n  train {rec.get('train_fit')}\n  test  {rec.get('test')}", flush=True)
        res_path.write_text(json.dumps(results, indent=1))


if __name__ == "__main__":
    main()
