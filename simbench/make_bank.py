"""Build the similarity test bank from test_corpus/.

    python -m simbench.make_bank [--corpus test_corpus] [--out simbench/bank]
                                 [--max-entities 20000] [--seed 0]

For every original STEP file (duplicates removed, at most --max-entities
instances) it writes:

  originals/<name>           the file itself
  variants/<name>.reser.stp  same model, new instance ids and shuffled order,
                             plus a random rigid translation for single-part
                             files: the same shape written differently
  variants/<name>.nopres.stp presentation (colours, styles, layers) removed,
                             then re-serialised: the same shape as a different
                             exporter setting would write it

and manifest.csv with columns: file, kind (original|reser|nopres), original,
family. The family is the source document (ABC: Onshape document id; Fusion
360: assembly prefix); parts of the same design count as related.
"""

import argparse
import csv
import hashlib
import random
import re
import subprocess
from pathlib import Path

from . import steptext

REPO = Path(__file__).resolve().parent.parent
ABC = re.compile(r"^\d{8}_([0-9a-f]{24})_step_\d+")
F360 = re.compile(r"^(\d+_[0-9a-f]{8})_\d+")


def family(name):
    if m := ABC.match(name):
        return "abc:" + m.group(1)
    if m := F360.match(name):
        return "f360:" + m.group(1)
    return "single:" + name


def parses(path):
    """True if the Prolog parser accepts the file (variants must stay valid)."""
    r = subprocess.run(["swipl", str(REPO / "step2graph_cli.pl"), str(path), "/dev/null"],
                       capture_output=True, text=True)
    return r.returncode == 0


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--corpus", default=str(REPO / "test_corpus"))
    ap.add_argument("--out", default=str(REPO / "simbench" / "bank"))
    ap.add_argument("--max-entities", type=int, default=20000)
    ap.add_argument("--seed", type=int, default=0)
    args = ap.parse_args()
    rng = random.Random(args.seed)
    out = Path(args.out)
    (out / "originals").mkdir(parents=True, exist_ok=True)
    (out / "variants").mkdir(parents=True, exist_ok=True)

    seen, rows, stats = {}, [], {"too_big": 0, "duplicate": 0, "no_nopres": 0, "invalid": 0}
    files = sorted(p for p in Path(args.corpus).rglob("*") if p.suffix.lower() in {".stp", ".step"})
    for path in files:
        text = path.read_text(errors="replace")
        digest = hashlib.sha1(text.encode()).hexdigest()
        if digest in seen:
            stats["duplicate"] += 1
            print(f"  duplicate: {path} = {seen[digest]}")
            continue
        if len(re.findall(r"^\s*#\d+\s*=", text, re.M)) > args.max_entities:
            stats["too_big"] += 1
            continue
        try:
            step = steptext.parse(text)
        except ValueError as e:
            print(f"  skipped {path}: {e}")
            continue
        if len(step.instances) > args.max_entities:
            stats["too_big"] += 1
            continue
        seen[digest] = path
        name = path.name
        (out / "originals" / name).write_text(text)
        fam = family(name)
        rows.append((f"originals/{name}", "original", name, fam))

        reser = steptext.renumber_shuffle(step, rng)
        if sum(i.type == "PRODUCT" for i in step.instances) == 1:
            reser = steptext.translate(reser, [rng.uniform(-500, 500) for _ in range(3)])
        variants = [("reser", reser)]
        nopres = steptext.strip_presentation(step)
        if nopres is None:
            stats["no_nopres"] += 1
        else:
            variants.append(("nopres", steptext.renumber_shuffle(nopres, rng)))
        for kind, var in variants:
            vpath = out / "variants" / f"{Path(name).stem}.{kind}.stp"
            vpath.write_text(var.render())
            if parses(vpath):
                rows.append((f"variants/{vpath.name}", kind, name, fam))
            else:
                stats["invalid"] += 1
                print(f"  invalid variant (parser rejects it), dropped: {vpath}")
                vpath.unlink()

    with open(out / "manifest.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["file", "kind", "original", "family"])
        w.writerows(rows)
    kinds = {k: sum(r[1] == k for r in rows) for k in ("original", "reser", "nopres")}
    fams = {}
    for r in rows:
        if r[1] == "original":
            fams[r[3]] = fams.get(r[3], 0) + 1
    multi = sum(1 for n in fams.values() if n > 1)
    print(f"\n{kinds}; {len(fams)} families, {multi} with 2+ members; skipped: {stats}")
    print(f"manifest: {out / 'manifest.csv'}")


if __name__ == "__main__":
    main()
