"""Run two pattern programs over canonical fact files and compare their output.

    python compare_programs.py OLD.pl NEW.pl DIR... [--jobs 8]

Per file: identical, or the instances only one program derives. Also the
total wall time of each program (chunks of 20 files, run in parallel).
"""
import argparse
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path


def run(program, files, jobs):
    chunks = [files[k:k + 20] for k in range(0, len(files), 20)]
    def one(chunk):
        return subprocess.run(["swipl", program, "--", *chunk], capture_output=True, text=True).stdout
    t = time.time()
    with ThreadPoolExecutor(jobs) as ex:
        text = "".join(ex.map(one, chunks))
    out, cur = {}, None
    for line in text.splitlines():
        if line.startswith("# "):
            cur = out.setdefault(line[2:], [])
        elif cur is not None:
            cur.append(line)
    return out, time.time() - t


ap = argparse.ArgumentParser()
ap.add_argument("old"); ap.add_argument("new"); ap.add_argument("dirs", nargs="+")
ap.add_argument("--jobs", type=int, default=8)
a = ap.parse_args()
for d in a.dirs:
    files = sorted(str(p) for p in Path(d).rglob("*.pl"))
    old, t_old = run(a.old, files, a.jobs)
    new, t_new = run(a.new, files, a.jobs)
    same = sum(old.get(f) == new.get(f) for f in files)
    missing = [f for f in files if f not in old or f not in new]
    insts = sum(len(old.get(f, [])) for f in files)
    print(f"{d}: {same}/{len(files)} identical, {insts} instances, "
          f"time old {t_old:.1f}s new {t_new:.1f}s, no output: {len(missing)}")
    for f in files:
        if old.get(f) != new.get(f) and f not in missing:
            o, n = set(old[f]), set(new[f])
            print(f"  {f}: only old {sorted(o - n)[:3]} ({len(o - n)}), only new {sorted(n - o)[:3]} ({len(n - o)})")
    for f in missing[:5]:
        print(f"  no output: {f}")
