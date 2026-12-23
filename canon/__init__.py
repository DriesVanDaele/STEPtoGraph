"""Canonical representation of STEP parts: a chain of stages (canon/extract.py
runs it; canon/stage.py describes what the stages pass on).

EXTRACTOR_VERSION is written into every canonical file (meta extractor_version),
so that files written by an older extractor can be found (python -m canon.version
DIR ...) instead of inferred. Raise it whenever a change to a stage (canon/read.py,
normalise.py, merge.py, reference.py, write.py) can change the output, and say
what changed below. Files without the stamp predate versioning (version 0).

  0  before 2026-12-23: no stamp. Files from 2026-12-21 (families, ABC bank)
     have no provenance (prov holds another numbering) and no pipeline log;
     they keep vertices that only mark where an edge was split.
  1  2026-12-23: provenance and pipeline log; split vertices dropped; when a
     shape has solids, only the solids (meta outside_solids).
     2026-12-23 later: split into stages (no change to the graph, the facts or
     the mesh; the pipeline log lists normalisation before merging, the
     order in which they run).
"""

EXTRACTOR_VERSION = 1


def extractor_version(meta):
    """The extractor version a canonical file's meta records (0: before stamping)."""
    return int(meta.get("extractor_version", 0))
