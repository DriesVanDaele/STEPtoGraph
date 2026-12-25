"""Pattern step: simplify queries with the background knowledge and Claudien's rules.

    python -m relational.simplify_bk IN.json OUT.json [--clauses CLAUSES.json]
           [--max-closed 20] [--jobs 7] [--budget 1.0] [--limit N]

IN is a pattern set (relational/patternset.py). The theory is Claudien's B
(the defined predicates, both directions) and the general rules Claudien
kept, those valid in every part (experimental_results/2026-12-24_claudien_
faithful/raw/clauses.json, kept_general), as relational/entail.py uses them:
rules with an atomic head; disjunctive and equality heads are not used.

Why only the closed queries change. Every rule holds in every part, so a
query and its simplification hold in the same parts. WARMR enumerates every
frequent query and a class holds all queries with one part set, so a simpler
equivalent of a query is already in its class: the class's shortest query
(its representative) and its generators (minimal queries) cannot be
simplified, and the selection steps, which see representatives, are not
changed. The closed queries (maximal) are: a closed query is a generator
plus everything else that holds in the same parts, and the theory tells
which of that follows from geometry and which only co-occurs in this data.

Per class, for each of its first --max-closed closed queries:

  reduced   the literals the rest entails removed one at a time, only those
            whose variables occur in the rest: the same substitutions, so the
            same instances and measurements (attach_measures.pl), fewer
            literals to read;
  core      likewise, also removing literals with variables of their own
            (entailed through existential rules, e.g. ex_coaxial__surface_
            cylinder), as long as the query stays connected: the same parts,
            not the same instances. The core is the closed query's content
            the theory does not explain;
  explained the closed query follows from one of the class's generators and
            the theory (the generator's chase contains an image of it): the
            class is held together by geometry, not by coincidence.

The chase is bounded (entail.saturate: a few rounds, a time budget), so it is
sound, not complete: a literal is only removed if it follows, a class only
called explained if it does; "not explained" means "not shown to be". The
result is order dependent where literals entail each other (a query
irredundant either way): literals with constants are tried first, then by
arity, so that a relation is kept over the type literal it implies.

Adds to each class: closed_checked (number), closed_reduced and closed_core
(texts, aligned with closed[:closed_checked]), explained_closed (number of
those that follow from a generator) and explained (all of them do).
"""

import argparse
import time
from multiprocessing import Pool
from pathlib import Path

from relational import entail
from relational import patternset as P

ROOT = Path(__file__).resolve().parent.parent
CLAUSES = ROOT / "experimental_results" / "2026-12-24_claudien_faithful" / "raw" / "clauses.json"

THEORY = None
BUDGET = 1.0


def load_theory(path):
    import json
    from relational import claudien as C
    recs = json.load(open(path))["clauses"]
    lits = lambda ls: tuple((p, tuple(a)) for p, a in ls)
    rules = [(lits(r["body"]), lits(r["head"]), r.get("head_type") or "atom")
             for r in recs if r["general"] and r["kind"] == "rule" and r.get("kept_general")]
    return [c for c in C.background_theory() + rules if entail.axiom(c)], len(rules)


def vars_of(lits):
    return set(entail.vars_of(lits))


def connected(lits):
    if not lits:
        return False
    vs = [vars_of([l]) for l in lits]
    seen, todo = set(vs[0]), [0]
    done = {0}
    while todo:
        i = todo.pop()
        for j, v in enumerate(vs):
            if j not in done and v & seen:
                done.add(j)
                seen |= v
                todo.append(j)
    return len(done) == len(lits)


CACHE = {}
TIMEOUTS = 0


def chase(lits):
    """The facts of the frozen query after the theory's rules fired (cached per
    class; None when the chase ran out of time: then nothing follows from it).
    The chase only adds facts, so whatever its early-stopping goal test would
    find holds in the final facts too."""
    global TIMEOUTS
    key = tuple(sorted(lits))
    if key not in CACHE:
        try:
            facts, frozen, _ = entail.saturate(key, THEORY, budget=BUDGET)
            CACHE[key] = (facts, frozen)
        except entail.OutOfTime:
            CACHE[key] = None
            TIMEOUTS += 1
    return CACHE[key]


def entails_fixed(rest, lit):
    """rest |- lit, lit's variables those of rest (same substitutions)."""
    c = chase(rest)
    return c is not None and any(True for _ in entail.matches((lit,), c[0], c[1]))


def entails_query(premise, query):
    """premise |- query as a whole (an image of query in premise's chase)."""
    c = chase(premise)
    return c is not None and any(True for _ in entail.matches(entail.with_types(query), c[0]))


def order(lits):
    """Removal order: literals with constants first, then by arity."""
    return sorted(lits, key=lambda l: (-sum(not entail.is_var(a) for a in l[1]), len(l[1]), l))


def reduce_query(q, existential):
    q = list(q)
    changed = True
    while changed:
        changed = False
        for lit in order(q):
            rest = [l for l in q if l != lit]
            if not rest or not connected(rest):
                continue
            own = not vars_of([lit]) <= vars_of(rest)
            if own and not existential:
                continue
            ok = entails_query(rest, q) if own else entails_fixed(rest, lit)
            if ok:
                q = rest
                changed = True
                break
    return tuple(sorted(q))


def work(args):
    global TIMEOUTS
    k, gens, closed, rep = args
    CACHE.clear()
    TIMEOUTS = 0
    gq = [P.parse(g) for g in gens]
    red, core, expl = [], [], 0
    rep_core = len(reduce_query(P.parse(rep), True)) < len(P.parse(rep))   # check: expected False
    for c in closed:
        cq = P.parse(c)
        red.append(P.text(reduce_query(cq, False)))
        core.append(P.text(reduce_query(cq, True)))
        expl += any(entails_query(g, cq) for g in gq)
    return k, red, core, expl, rep_core, TIMEOUTS


def init(theory, budget):
    global THEORY, BUDGET
    THEORY, BUDGET = theory, budget


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("inp")
    ap.add_argument("out")
    ap.add_argument("--clauses", default=str(CLAUSES))
    ap.add_argument("--max-closed", type=int, default=20, help="closed queries checked per class")
    ap.add_argument("--jobs", type=int, default=7)
    ap.add_argument("--budget", type=float, default=1.0, help="seconds per chase")
    ap.add_argument("--limit", type=int, help="only the first N classes (testing)")
    ap.add_argument("--report", help="markdown report (default: OUT with .md)")
    a = ap.parse_args()
    t0 = time.time()
    ps = P.load(a.inp)
    if a.limit:
        ps["classes"] = ps["classes"][:a.limit]
    theory, n_rules = load_theory(a.clauses)
    tasks = [(k, r["generators"], r["closed"][:a.max_closed], P.representative(r))
             for k, r in enumerate(ps["classes"])]
    reps_changed = timeouts = 0
    with Pool(a.jobs, initializer=init, initargs=(theory, a.budget)) as pool:
        for k, red, core, expl, rep_core, tmo in pool.imap_unordered(work, tasks, chunksize=4):
            reps_changed += rep_core
            timeouts += tmo
            r = ps["classes"][k]
            r["closed_checked"] = len(red)
            r["closed_reduced"], r["closed_core"] = red, core
            r["explained_closed"] = expl
            r["explained"] = expl == len(red)
    cls = ps["classes"]
    lits = lambda q: len(P.parse(q))
    checked = sum(r["closed_checked"] for r in cls)
    before = sum(lits(q) for r in cls for q in r["closed"][:r["closed_checked"]])
    after_r = sum(lits(q) for r in cls for q in r["closed_reduced"])
    after_c = sum(lits(q) for r in cls for q in r["closed_core"])
    summary = {"classes": len(cls), "rules": n_rules, "axioms": len(theory), "closed_checked": checked,
               "literals_closed": before, "literals_reduced": after_r, "literals_core": after_c,
               "closed_with_reduction": sum(lits(x) < lits(y) for r in cls
                                           for x, y in zip(r["closed_reduced"], r["closed"])),
               "closed_with_core_reduction": sum(lits(x) < lits(y) for r in cls
                                                for x, y in zip(r["closed_core"], r["closed"])),
               "explained_classes": sum(r["explained"] for r in cls),
               "explained_closed": sum(r["explained_closed"] for r in cls),
               "representatives_changed": reps_changed, "chase_timeouts": timeouts, "seconds": round(time.time() - t0)}
    P.add_step(ps, "simplify_bk", {"clauses": a.clauses, "max_closed": a.max_closed, "budget": a.budget,
                                   "limit": a.limit}, summary)
    P.save(ps, a.out)
    write_report(a, ps, summary)
    print(summary)


def write_report(a, ps, s):
    cls = ps["classes"]
    lines = ["# Simplification with B and Claudien's general rules\n",
             f"Input {a.inp}; theory: B and {s['rules']} kept general rules ({s['axioms']} usable as chase rules). "
             f"{s['classes']} classes, {s['closed_checked']} closed queries checked (at most {a.max_closed} per class), "
             f"{s['seconds']} s.\n",
             "| | closed queries | literals |", "|---|---|---|",
             f"| as mined | {s['closed_checked']} | {s['literals_closed']} |",
             f"| reduced (same instances) | {s['closed_with_reduction']} shorter | {s['literals_reduced']} |",
             f"| core (same parts) | {s['closed_with_core_reduction']} shorter | {s['literals_core']} |",
             "",
             f"Explained (every checked closed query follows from a generator): {s['explained_classes']} of "
             f"{s['classes']} classes; {s['explained_closed']} of {s['closed_checked']} closed queries. "
             f"Representatives with a shorter core: {s['representatives_changed']} (expected 0, see the module). "
             f"Chases out of time ({a.budget} s): {s['chase_timeouts']} (nothing is concluded from them).\n",
             "## Examples\n"]
    shown = 0
    for r in sorted(cls, key=lambda r: -r["frequency"]):
        for c, red, core in zip(r["closed"], r["closed_reduced"], r["closed_core"]):
            if len(P.parse(core)) < len(P.parse(c)) and shown < 15:
                lines += [f"- class {P.representative(r)} ({r['frequency']} parts, "
                          f"{'explained' if r['explained'] else 'not explained'})",
                          f"  - closed:  {c}", f"  - reduced: {red}", f"  - core:    {core}"]
                shown += 1
                break
    report = Path(a.report or Path(a.out).with_suffix("").with_suffix(".md"))
    report.write_text("\n".join(lines) + "\n")


if __name__ == "__main__":
    main()
