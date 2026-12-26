#!/bin/bash
# drop-one ablation of the hand-written patterns (without face_context), fit -> val, seed 0;
# two runs at a time
cd "$(dirname "$0")/../../../.."
D=experimental_results/2026-12-26_role_selection/diagnostics/drop_one
run() { PYTHONPATH=$PWD ~/anaconda3/envs/smartem/bin/python -m relational.select_matcher --base \
  --sources entities,$D/programs/without_$1.pl --train-split fit --eval-split val --seed 0 --out $D/without_$1 \
  > $D/without_$1.log 2>&1; echo "without $1: $(grep 'families: mAP' $D/without_$1.log)"; }
set -- bevel body boss circular_pattern coaxial family fillet hole hole_end linear_pattern plane_gap
while [ $# -gt 0 ]; do
  run $1 & [ $# -gt 1 ] && run $2 &
  wait; shift; [ $# -gt 0 ] && shift
done
echo done
