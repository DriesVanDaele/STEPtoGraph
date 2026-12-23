#!/bin/bash
# old and new code over every collection; old: the saved pre-refactor extract.py, one process per file
cd /home/driesvd/Downloads/STEPtoGraph
S=/tmp/claude-1001/s/826142381151/scratchpad/reext/full
CQ=~/anaconda3/envs/cadquery/bin/python
OLD=/tmp/claude-1001/s/826142381151/scratchpad/reext/extract_old.py
for spec in "simbench/synthetic/models syn" "data/nist_pmi/NIST-PMI-STEP-Files nist" "simbench/families/models fam" "simbench/bank/originals abc" "simbench/bank/variants var"; do
  set -- $spec
  start=$(date +%s)
  $CQ -m canon.extract --tree "$1" --out "$S/new/$2" --jobs 3 > "$S/new_$2.log" 2>&1
  echo "new $2: $(( $(date +%s) - start )) s, $(tail -1 $S/new_$2.log)"
  if [ "$2" = fam ] || [ "$2" = abc ] || [ "$2" = var ]; then
    start=$(date +%s)
    find "$1" -type f \( -iname "*.step" -o -iname "*.stp" \) | sort | while read f; do
      rel="${f#$1/}"; echo "$f"; echo "$S/old/$2/${rel%.*}"; done | \
      xargs -d '\n' -P 3 -n 2 sh -c 'mkdir -p "$(dirname "$1")"; PYTHONPATH=$PWD timeout 1800 '"$CQ $OLD"' "$0" -o "$1" > /dev/null 2>&1 || echo "old failed: $0"' > "$S/old_$2.log" 2>&1
    echo "old $2: $(( $(date +%s) - start )) s, $(wc -l < $S/old_$2.log) failures"
  fi
done
echo ALL DONE
