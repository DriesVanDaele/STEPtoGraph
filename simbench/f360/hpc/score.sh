#!/bin/bash -l
# The score table (seconds, CPU; fine on a login node): ours, the baselines in
# transfer.py, and the networks' predictions that exist.
#   bash score.sh
set -euo pipefail
source "$(dirname "$0")/config.sh"
activate stepsim
cd "$CODE"
P=()
for net in brepnet uvnet; do
    [ -d "$PRED/$net" ] && P+=("$net=$PRED/$net")
done
python -m simbench.f360.transfer score --data "$DATA" --work "$WORK" --k 1,3,5,10 \
    ${P[@]+--predictions "${P[@]}"} | tee "$WORK/scores.txt"
