"""Remove classes whose patterns have more instances than a part has entities
(pattern-filtering step; label-free).

    python -m relational.filter_growth IN OUT [--max-ratio 1.0] [--sample largest|all]
                                       [--limit 20000000] [--jobs 6] [--report R.md]
                                       [--counts C.json]

A class enters the similarity through its representative query (the
shortest code, as relational/select_eval.py and group_duplicates.py choose
it), and the matcher compares that query's instances (relational/
attach_measures.pl). The instance count of a query can grow much faster than
the part: a query that chains a relation over k variables has up to n^k
instances among n related entities (chained smaller_radius among the
cylinders, equal_length among a gear's edges, ...). Such a query stops
describing parts and starts counting tuples: it costs time (attaching
measurements to 20 such classes took hours) and accuracy (in the matcher a
pattern with 10^5-10^6 instances outweighs the rest of a part,
2026-12-25_entities_split).

The bound: on every sampled part, a class's instances are at most max-ratio
times the part's faces plus edges, the entities instances are made of: a
pattern may describe each entity once or a few times, not every tuple of
them. Counting takes at most --limit inferences per query and part
(deterministic); a query that exceeds it fails the bound. Instances are
counted as attach_measures.pl counts them (distinct entities, one per
automorphism orbit).

Sample: largest = per family the part with the most faces + edges (22 parts:
growth shows on the largest parts); all = every part.

Added to every class record: growth_ratio (max over the sample of instances
/ (faces + edges); null when the limit was hit), instances_max, and
growth_part (the part of the max). Report: OUT minus its suffixes, plus .md.
The counts (every class, every sampled part) go to OUT minus its suffixes
plus _counts.json; --counts C.json reads them back instead of counting
again, to apply another bound to the same counts.
"""
import argparse
import os
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from relational import patternset as PS
from relational.kernel import parse_instances
from relational.rank_patterns import code_length

REPO = Path(__file__).resolve().parent.parent
ATTACH = REPO / "relational" / "attach_measures.pl"


def representative(rec):
    return min(rec["generators"], key=lambda q: (code_length(PS.parse(q), 5), q))


def body(q):
    return q.strip()[2:].strip().rstrip(".")


def sizes(parts):
    """{part: faces + edges}, from the facts."""
    out = {}
    for p in parts:
        txt = Path(p).read_text()
        out[p] = txt.count("node(f") + txt.count("node(e")
    return out


def sample(parts, how):
    if how == "all":
        return list(parts)
    size = sizes(parts)
    best = {}
    for p in parts:
        fam = Path(p).parent.name
        if fam not in best or size[p] > size[best[fam]]:
            best[fam] = p
    return sorted(best.values())


def count(reps, parts, limit, jobs):
    """{class index: {part: count or None}} and {part: faces + edges}, by attach_measures --count."""
    chunks = [list(range(i, len(reps), jobs)) for i in range(jobs)]
    out, size = {}, {}

    def run(idx):
        with tempfile.NamedTemporaryFile("w", suffix=".pl", delete=False) as fh:
            for i in idx:
                fh.write(f"pattern(c{i}, ({body(reps[i])})).\n")
            pat = fh.name
        try:
            res = subprocess.run(["swipl", str(ATTACH), "--", pat, f"--count={limit}", *parts],
                                 capture_output=True, text=True, check=True).stdout
        finally:
            os.unlink(pat)
        return parse_instances(res)

    with ThreadPoolExecutor(jobs) as ex:
        for res in ex.map(run, chunks):
            for part, lines in res.items():
                for d in lines:
                    if d[0] == "size":
                        size[part] = int(d[1]) + int(d[2])
                    else:
                        out.setdefault(int(d[0][1:]), {})[part] = None if d[1] == ">" else int(d[1])
    return out, size


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("inp")
    ap.add_argument("out")
    ap.add_argument("--max-ratio", type=float, default=1.0)
    ap.add_argument("--sample", default="largest", choices=["largest", "all"])
    ap.add_argument("--limit", type=int, default=20_000_000)
    ap.add_argument("--jobs", type=int, default=6)
    ap.add_argument("--report", default=None)
    ap.add_argument("--counts", default=None, help="counts of an earlier run (same input and sample)")
    a = ap.parse_args()
    ps = PS.load(a.inp)
    cls = ps["classes"]
    reps = [representative(c) for c in cls]
    parts = sample(ps["parts"], a.sample)
    out = Path(a.out)
    stem = out.name.split(".")[0]
    if a.counts:
        import json
        d = json.loads(Path(a.counts).read_text())
        assert d["input"] == a.inp and d["parts"] == parts and d["limit"] == a.limit, "counts of another run"
        counts, size = {int(k): v for k, v in d["counts"].items()}, d["size"]
    else:
        import json
        counts, size = count(reps, parts, a.limit, a.jobs)
        (out.parent / f"{stem}_counts.json").write_text(json.dumps(
            {"input": a.inp, "parts": parts, "limit": a.limit, "size": size, "counts": counts}))
    kept, removed = [], []
    for i, (c, q) in enumerate(zip(cls, reps)):
        cs = counts.get(i, {})
        if any(v is None for v in cs.values()):
            ratio, nmax, part = None, None, next(p for p, v in cs.items() if v is None)
        else:
            part = max(cs, key=lambda p: cs[p] / size[p])
            ratio, nmax = cs[part] / size[part], max(cs.values())
        rec = dict(c)
        rec.update({"growth_ratio": None if ratio is None else round(ratio, 4), "instances_max": nmax,
                    "growth_part": Path(part).stem, "growth_query": q})
        (kept if ratio is not None and ratio <= a.max_ratio else removed).append(rec)
    ps["classes"] = kept
    summary = {"classes_in": len(cls), "kept": len(kept), "removed": len(removed),
               "limit_hit": sum(r["growth_ratio"] is None for r in removed), "sample_parts": len(parts)}
    PS.add_step(ps, "filter_growth", {"max_ratio": a.max_ratio, "sample": a.sample, "limit": a.limit}, summary)
    PS.save(ps, a.out)
    print(summary)
    report = Path(a.report) if a.report else out.with_name(stem + ".md")
    ratios = sorted(r["growth_ratio"] for r in kept + removed if r["growth_ratio"] is not None)
    q = lambda f: ratios[min(int(f * len(ratios)), len(ratios) - 1)]      # noqa: E731
    L = [f"# Instance growth (instances <= {a.max_ratio} x (faces + edges) on every sampled part)\n",
         f"Input {a.inp}: {len(cls)} classes; sample: {a.sample} ({len(parts)} parts); "
         f"limit {a.limit:,} inferences per query and part.\n",
         f"Kept {len(kept)}, removed {len(removed)} ({summary['limit_hit']} over the inference limit).\n",
         f"Ratio quantiles (classes within the limit): 50% {q(.5):.3f}, 75% {q(.75):.3f}, 90% {q(.9):.3f}, "
         f"99% {q(.99):.2f}, max {ratios[-1]:.1f}.\n",
         "## Largest ratios among the removed\n"]
    for r in sorted(removed, key=lambda r: -(r["growth_ratio"] or 1e9))[:15]:
        g = "over the limit" if r["growth_ratio"] is None else f"ratio {r['growth_ratio']:.1f}, {r['instances_max']:,} instances"
        L.append(f"- `{r['growth_query']}` ({g}, {r['growth_part']}; {r['frequency']} parts)")
    L.append("\n## Kept, closest to the bound\n")
    for r in sorted(kept, key=lambda r: -r["growth_ratio"])[:10]:
        L.append(f"- `{r['growth_query']}` (ratio {r['growth_ratio']:.2f}, {r['instances_max']:,} instances, {r['growth_part']})")
    report.write_text("\n".join(L) + "\n")


if __name__ == "__main__":
    main()
