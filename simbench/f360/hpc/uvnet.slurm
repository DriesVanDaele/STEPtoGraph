#!/bin/bash -l
#SBATCH --job-name=f360-uvnet
#SBATCH --clusters=wice
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=9
#SBATCH --gpus-per-node=1
#SBATCH --time=48:00:00
#SBATCH --output=f360-uvnet-%j.log
# UV-Net segmentation as its README trains it (100 epochs, batch 64, best
# validation checkpoint), on graphs built from the same s2.0.0 STEP files,
# then per-face test predictions (simbench/f360/uvnet_predict.py).
#   sbatch --account=$ACCOUNT --partition=$PARTITION uvnet.slurm
set -euo pipefail
source "$SLURM_SUBMIT_DIR/config.sh"
export DGLBACKEND=pytorch
activate uv_net
cd "$BASE/UV-Net"
nvidia-smi -L
python segmentation.py train --dataset fusiongallery --dataset_path "$DATA" \
    --max_epochs 100 --batch_size 64 --gpus 1 --num_workers 8 --experiment_name f360
CKPT=$(ls -t results/f360/*/*/best.ckpt | head -1)
echo "best checkpoint: $CKPT"
python "$CODE/simbench/f360/uvnet_predict.py" --uvnet "$BASE/UV-Net" --data "$DATA" \
    --checkpoint "$CKPT" --out "$PRED/uvnet"
