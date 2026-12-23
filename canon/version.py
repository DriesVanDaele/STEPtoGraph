"""Which extractor version wrote the canonical files (any env).

    python -m canon.version DIR ...      count canonical files per version, list outdated ones

Reads the JSON files that canon/extract.py writes (not *.content.json). A file is
outdated when its version is below canon.EXTRACTOR_VERSION; re-extract it with
python -m canon.extract (cadquery env).
"""

import json
import sys
from collections import Counter
from pathlib import Path

from canon import EXTRACTOR_VERSION, extractor_version


def versions(root):
    """{json path: extractor version} for the canonical files below root."""
    out = {}
    for p in sorted(Path(root).rglob("*.json")):
        if p.name.endswith(".content.json"):
            continue
        try:
            meta = json.loads(p.read_text()).get("meta")
        except (OSError, ValueError):
            continue
        if isinstance(meta, dict) and "scale_L" in meta:
            out[p] = extractor_version(meta)
    return out


def main(argv):
    for root in argv or ["."]:
        v = versions(root)
        old = [p for p, x in v.items() if x < EXTRACTOR_VERSION]
        counts = ", ".join(f"v{k}: {n}" for k, n in sorted(Counter(v.values()).items())) or "no canonical files"
        print(f"{root}: {counts} (current v{EXTRACTOR_VERSION}){f', {len(old)} outdated' if old else ''}")
        for p in old[:5]:
            print(f"   {p}")
        if len(old) > 5:
            print(f"   ... and {len(old) - 5} more")


if __name__ == "__main__":
    main(sys.argv[1:])
