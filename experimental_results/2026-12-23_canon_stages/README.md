# Canonical representation split into stages; sample check of the old files (2026-12-23)

## Question

1. Do the families and ABC canonical files (written 2026-12-21, before provenance tracking)
   still give the same patterns as the current extractor? That decides whether results
   reported on them are at risk.
2. Does the canonical representation give the same output after splitting
   `canon/extract.py` into stages, and at the same speed?

## 1. Sample check of the old files

40 random files (20 families, 20 ABC originals) re-extracted with the current extractor
and compared with the stored ones, ignoring provenance fields and the pipeline log:

- patterns (relational/patterns.pl, with their supporting faces): identical in 40/40;
- faces, edges, reference nodes, scale L, volume: identical;
- the only difference, in 8/40 files: 1 to 9 fewer vertices. The current extractor drops
  vertices that only mark where an edge was split (e.g. a seam crossing a circle).

The match and rel-log do not use vertices, so their reported numbers stand. types-canon
and wl3-canon count vertices and could shift slightly once these collections are
re-extracted. Re-extraction is deferred to the next change that needs it. Synthetic (56)
and NIST (32) were re-extracted in place to get the version stamp; their output was
otherwise identical.

Since this check every canonical file records `extractor_version` (canon/__init__.py), and
`python -m canon.version DIR` lists outdated files.

## 2. The refactoring

`canon/extract.py` (one 550-line function, OpenCascade objects throughout) became a chain
of stages, each a module with a command line, passing a document (canon/stage.py):

| stage | module | needs OpenCascade |
|---|---|---|
| read and measure | canon/read.py | yes |
| normalise | canon/normalise.py | no |
| merge (faces, edges, vertices, bodies) | canon/merge.py | no |
| shared reference nodes | canon/reference.py | no |
| output files and pipeline log | canon/write.py | no |

canon/extract.py chains them in one process; `--stages` saves each stage's document.
Provenance lives in the data: merged elements list their raw members, and the writer
names raw faces by the canonical face they ended up in (merge.face_of_raw).

### Verification

The pre-refactor extract.py (saved copy) and the new chain over every collection, compared
with `python -m canon.compare` (facts byte for byte, JSON graph and meta with the log
compared per stage, every mesh array):

| collection | files | facts | JSON | mesh | failures (both) |
|---|---|---|---|---|---|
| synthetic | 56 | 56 | 56 | 56 | 0 |
| NIST | 32 | 32 | 32 | 32 | 1 (ftc_08 tessellated: reader crash) |
| families | 440 | 440 | 440 | 440 | 0 |
| ABC originals | 166 | 166 | 166 | 166 | 3 (error.stp, error2.stp, test.stp) |
| ABC altered copies | 831 | 831 | 831 | 831 | 3 |

All 1525 identical. The only change in the files is the order of the pipeline log, which
now lists normalisation before merging, the order in which they run. (The old code also
centred positions before merging.)

Also checked:
- the stages chained as separate processes through files, with the plain stages in the
  smartem env (no OpenCascade): identical output (NIST ftc_09);
- canon/content.py, which uses the reader's labelling: identical output.

Timing, one process per file, 3 at a time (`raw/timings.txt`):

| collection | old | new |
|---|---|---|
| families (440) | 302 s | 273 s |
| ABC originals (169) | 142 s | 137 s |
| ABC altered copies (834) | 624 s | 622 s |

No slowdown: the chain runs in one process with nothing serialised unless `--stages` is
given.

### Fixed along the way

`canon.extract --tree` stopped after 22 of the 32 NIST files: one file (ftc_08, tessellated)
crashes OpenCascade, and the crash took the whole process pool down. Each file now runs in
a process of its own.
