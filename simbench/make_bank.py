"""Build the similarity test bank from test_corpus/.

    python -m simbench.make_bank [--corpus test_corpus] [--out simbench/bank]
                                 [--max-entities 20000] [--seed 0]
                                 [--drop-classes presentation,views,product,units,positioning]

For every original STEP file (duplicates removed, at most --max-entities
instances) it writes:

  originals/<name>              the file itself
  variants/<name>.reser.stp     same model, new instance ids and shuffled
                                order, plus a random rigid translation for
                                single-part files: the same shape written
                                differently
  variants/<name>.drop-C.stp    the instances that the class filter
                                (step2graph_cli.pl --drop=C) leaves out are
                                removed, references to them become $, then
                                re-serialised. One per class C in
                                --drop-classes, if the file has any instance
                                to remove. For appearance or metadata classes
                                this is the same shape as an export without
                                that information; for structural classes
                                (e.g. positioning) it is a deliberately
                                damaged copy that shows how much a method
                                relies on that class.

and manifest.csv with columns: file, kind (original|reser|drop-C), original,
family. The family is the source document (ABC: Onshape document id; Fusion
360: assembly prefix); parts of the same design count as related.

Entity classes: see entity_classes.csv and step_classes.pl.
"""

import argparse
import csv
import hashlib
import os
import random
import re
import subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from . import steptext

REPO = Path(__file__).resolve().parent.parent
CLI = REPO / "step2graph_cli.pl"
ABC = re.compile(r"^\d{8}_([0-9a-f]{24})_step_\d+")
F360 = re.compile(r"^(\d+_[0-9a-f]{8})_\d+")
DEFAULT_DROP = "presentation,views,product,units,positioning"


def family(name):
    if m := ABC.match(name):
        return "abc:" + m.group(1)
    if m := F360.match(name):
        return "f360:" + m.group(1)
    return "single:" + name


def parses(path):
    """True if the Prolog parser accepts the file (variants must stay valid)."""
    r = subprocess.run(["swipl", str(CLI), str(path), "/dev/null"],
                       capture_output=True, text=True)
    return r.returncode == 0


def dropped_by_class(path, classes):
    """{class: set of instance ids that --drop=class removes}."""
    r = subprocess.run(["swipl", str(CLI), f"--dropped={','.join(classes)}", str(path)],
                       capture_output=True, text=True, check=True)
    out = {}
    for line in r.stdout.splitlines():
        cls, _, ids = line.partition(":")
        out[cls.strip()] = {int(i) for i in ids.split()}
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--corpus", default=str(REPO / "test_corpus"))
    ap.add_argument("--out", default=str(REPO / "simbench" / "bank"))
    ap.add_argument("--max-entities", type=int, default=20000)
    ap.add_argument("--drop-classes", default=DEFAULT_DROP)
    ap.add_argument("--seed", type=int, default=0)
    args = ap.parse_args()
    rng = random.Random(args.seed)
    drop_classes = [c for c in args.drop_classes.split(",") if c]
    out = Path(args.out)
    (out / "originals").mkdir(parents=True, exist_ok=True)
    (out / "variants").mkdir(parents=True, exist_ok=True)

    seen, rows, stats = {}, [], {"too_big": 0, "duplicate": 0, "invalid": 0}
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
        if drop_classes:
            for cls, ids in dropped_by_class(path, drop_classes).items():
                if ids and len(ids) < len(step.instances):
                    variants.append((f"drop-{cls}", steptext.renumber_shuffle(
                        steptext.remove_instances(step, ids), rng)))
        for kind, var in variants:
            vpath = out / "variants" / f"{Path(name).stem}.{kind}.stp"
            vpath.write_text(var.render())
            rows.append((f"variants/{vpath.name}", kind, name, fam))

    # every variant must still be accepted by the parser
    variant_rows = [r for r in rows if r[1] != "original"]
    with ThreadPoolExecutor(os.cpu_count()) as pool:
        ok = list(pool.map(lambda r: parses(out / r[0]), variant_rows))
    for r, good in zip(variant_rows, ok):
        if not good:
            stats["invalid"] += 1
            print(f"  invalid variant (parser rejects it), dropped: {r[0]}")
            (out / r[0]).unlink()
            rows.remove(r)

    with open(out / "manifest.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["file", "kind", "original", "family"])
        w.writerows(rows)
    kinds = {}
    for r in rows:
        kinds[r[1]] = kinds.get(r[1], 0) + 1
    fams = {}
    for r in rows:
        if r[1] == "original":
            fams[r[3]] = fams.get(r[3], 0) + 1
    multi = sum(1 for n in fams.values() if n > 1)
    print(f"\n{kinds}; {len(fams)} families, {multi} with 2+ members; skipped: {stats}")
    print(f"manifest: {out / 'manifest.csv'}")


if __name__ == "__main__":
    main()
