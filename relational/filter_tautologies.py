"""Pattern filter: remove tautologies and contradictions of the data.

    python -m relational.filter_tautologies IN.json OUT.json [--report R.md]

IN is a pattern set (relational/patternset.py; WARMR's closed.json is one).
A class whose queries hold in every part is a tautology of the data, one
that holds in none a contradiction (WARMR's minimum frequency excludes those,
the filter states it rather than assuming it). Neither tells parts apart by
its presence, so both are removed.

What this does not judge: a class present in every part can still differ
between parts in its number of instances and their measurements (the
hand-written surface/7 pattern holds in every part and matters most to the
matcher). The filter is about presence, the language the miners' frequencies
and the selection steps (relational/rank_patterns.py) speak; a step that
selects for the matcher should see the removed classes again if instance
counts are to count.
"""

import argparse
from pathlib import Path

from relational import patternset as P


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("inp")
    ap.add_argument("out")
    ap.add_argument("--report", help="markdown report (default: OUT with .md)")
    a = ap.parse_args()
    ps = P.load(a.inp)
    n = P.n_parts(ps)
    keep, removed = [], []
    for r in ps["classes"]:
        (removed if r["frequency"] in (0, n) else keep).append(r)
    ps["classes"] = keep
    summary = {"classes_in": len(keep) + len(removed), "removed": len(removed),
               "tautologies": sum(r["frequency"] == n for r in removed),
               "contradictions": sum(r["frequency"] == 0 for r in removed), "classes_out": len(keep)}
    P.add_step(ps, "filter_tautologies", {}, summary)
    P.save(ps, a.out)
    lines = [f"# Tautologies and contradictions\n", f"Input {a.inp}: {summary['classes_in']} classes over {n} parts. "
             f"Removed {summary['tautologies']} tautologies (hold in all parts) and "
             f"{summary['contradictions']} contradictions (hold in none); {len(keep)} classes left.\n"]
    for r in removed:
        lines.append(f"- {P.representative(r)} (frequency {r['frequency']}, {r['queries']} queries)")
    report = Path(a.report or Path(a.out).with_suffix("").with_suffix(".md"))
    report.write_text("\n".join(lines) + "\n")
    print(f"{summary['classes_in']} -> {len(keep)} classes; report {report}")


if __name__ == "__main__":
    main()
