#!/bin/bash -l
#SBATCH --job-name=f360-ours
#SBATCH --clusters=wice
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=9
#SBATCH --gpus-per-node=1
#SBATCH --time=48:00:00
#SBATCH --output=f360-ours-%j.log
# Our label transfer (simbench/f360/transfer.py): patterns, shortlist, match
# (CPU only, 9 processes), then the score table with whatever network
# predictions exist by then (rerun score.slurm when the networks finish).
# Resumable: matched test parts are skipped when resubmitted.
#   sbatch --account=$ACCOUNT --partition=$PARTITION ours.slurm
set -euo pipefail
source "$SLURM_SUBMIT_DIR/config.sh"
N=$SLURM_CPUS_PER_TASK
activate stepsim
cd "$CODE"
export OMP_NUM_THREADS=1 MKL_NUM_THREADS=1
T="python -m simbench.f360.transfer"

echo "== derive  $(date)"
$T derive --data "$DATA" --work "$WORK" --workers $N
echo "== shortlist  $(date)"
[ -f "$WORK/shortlist.json" ] || $T shortlist --data "$DATA" --work "$WORK" --candidates 20
echo "== match  $(date)"
for i in $(seq 0 $((N - 1))); do
    $T match --data "$DATA" --work "$WORK" --model "$MODEL" --part $i --of $N > "$WORK/match_$i.log" 2>&1 &
done
wait
tail -n 2 "$WORK"/match_*.log
echo "== score  $(date)"
bash "$SLURM_SUBMIT_DIR/score.sh"
