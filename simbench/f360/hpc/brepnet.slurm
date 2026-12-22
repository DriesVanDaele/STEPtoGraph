#!/bin/bash -l
#SBATCH --job-name=f360-brepnet
#SBATCH --clusters=wice
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=9
#SBATCH --gpus-per-node=1
#SBATCH --time=48:00:00
#SBATCH --output=f360-brepnet-%j.log
# BRepNet as its README trains it (repository defaults: UV-Net face/coedge
# grids, winged-edge kernel; 200 epochs, best validation checkpoint), then
# per-face test predictions (eval.test --logit_dir).
#   sbatch --account=$ACCOUNT --partition=$PARTITION brepnet.slurm
set -euo pipefail
source "$SLURM_SUBMIT_DIR/config.sh"
activate brepnet
cd "$BASE/BRepNet"
nvidia-smi -L
python -m train.train --dataset_file "$DATA/processed/dataset.json" --dataset_dir "$DATA/processed" \
    --max_epochs 200 --gpus 1 --num_workers 8 --log_dir "$ROOT/brepnet_logs"
CKPT=$(ls -t "$ROOT"/brepnet_logs/*/*/checkpoints/*.ckpt | head -1)
echo "best checkpoint: $CKPT"
mkdir -p "$PRED/brepnet"
python -m eval.test --dataset_file "$DATA/processed/dataset.json" --dataset_dir "$DATA/processed" \
    --model "$CKPT" --gpus 1 --logit_dir "$PRED/brepnet"
echo "predictions: $(ls "$PRED/brepnet" | wc -l)"
