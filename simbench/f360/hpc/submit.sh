#!/bin/bash -l
# Submit everything (from this folder): preparation first, then ours and the
# two networks side by side, each on one GPU's share of a gpu_p100 node.
#   bash submit.sh
set -euo pipefail
source "$(dirname "$0")/config.sh"
cd "$(dirname "$0")"
S="sbatch --parsable --account=$ACCOUNT --partition=$PARTITION"
prep=$($S prepare.slurm | cut -d';' -f1)
echo "prepare: $prep"
for j in ours brepnet uvnet; do
    echo "$j: $($S --dependency=afterok:$prep $j.slurm | cut -d';' -f1)"
done
echo "watch with: squeue -M wice -u \$USER"
