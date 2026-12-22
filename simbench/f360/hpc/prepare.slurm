#!/bin/bash -l
#SBATCH --job-name=f360-prepare
#SBATCH --clusters=wice
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=9
#SBATCH --gpus-per-node=1
#SBATCH --time=24:00:00
#SBATCH --output=f360-prepare-%j.log
# Each method's own preprocessing of the STEP files, on 9 cores (the GPU stays
# idle; the partition hands out cores per GPU). Resumable: finished parts are
# skipped when resubmitted.
#   sbatch --account=$ACCOUNT --partition=$PARTITION prepare.slurm
set -euo pipefail
source "$SLURM_SUBMIT_DIR/config.sh"
export DGLBACKEND=pytorch
N=$SLURM_CPUS_PER_TASK
mkdir -p "$WORK"

echo "== ours: canonical representation  $(date)"
activate stepsim
cd "$CODE"
python -m canon.extract --tree "$DATA/breps/step" --out "$WORK/canon" --jobs $N --skip-existing \
    > "$WORK/canon.log" 2>&1 || true
tail -3 "$WORK/canon.log"

echo "== BRepNet: quickstart  $(date)"
if [ ! -f "$DATA/processed/dataset.json" ]; then
    activate brepnet
    cd "$BASE/BRepNet"
    python -m pipeline.quickstart --dataset_dir "$DATA" --num_workers $N
fi

echo "== UV-Net: face-adjacency graphs with UV-grids  $(date)"
activate uv_net
cd "$BASE/UV-Net"
python -m process.solid_to_graph "$DATA/breps/step" "$DATA/graph" --num_processes $N
echo "graphs: $(ls "$DATA/graph" | wc -l)"
echo "== done  $(date)"
