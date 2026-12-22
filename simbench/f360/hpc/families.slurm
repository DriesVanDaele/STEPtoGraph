#!/bin/bash -l
#SBATCH --job-name=families-baselines
#SBATCH --clusters=wice
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=9
#SBATCH --gpus-per-node=1
#SBATCH --time=12:00:00
#SBATCH --output=families-baselines-%j.log
# UV-Net and BRepNet on our own benchmarks (families + synthetic, ~500 small
# parts; simbench/baselines/nets.py), each in its authors' environment:
# features, the untrained networks, 3 seeds of training on the families
# train split, and BRepNet's shipped Fusion 360 checkpoint. Writes part
# embeddings to $CODE/simbench/baselines/emb/*.npz (a few MB): copy that
# folder back; the evaluation runs locally.
# Needs only the Python environments, not the Fusion 360 data.
#   sbatch --account=$ACCOUNT --partition=$PARTITION families.slurm
# Smoke test first (5 steps, one seed, ~15 min, debug partition):
#   sbatch --account=$ACCOUNT --partition=gpu_p100_debug --time=00:45:00 \
#       --export=ALL,SMOKE=1 families.slurm
set -euo pipefail
source "$SLURM_SUBMIT_DIR/config.sh"
export BASELINES=$BASE OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK DGLBACKEND=pytorch
cd "$CODE"
E=simbench/baselines/emb
STEPS=1000; SEEDS="0 1 2"
if [ "${SMOKE:-0}" = 1 ]; then STEPS=5; SEEDS=0; E=simbench/baselines/emb_smoke; fi
mkdir -p $E
N="python -m simbench.baselines.nets"
nvidia-smi -L

echo "== UV-Net  $(date)"
activate uv_net
$N features --net uvnet --workers $SLURM_CPUS_PER_TASK
$N train --net uvnet --steps 0 --out $E/uvnet_untrained.npz
for s in $SEEDS; do
    $N train --net uvnet --steps $STEPS --seed $s --out $E/uvnet_s$s.npz
done

echo "== BRepNet  $(date)"
activate brepnet
$N features --net brepnet --workers $SLURM_CPUS_PER_TASK
$N pretrained --out $E/brepnet_f360.npz
for net in brepnet brepnet-feat; do
    $N train --net $net --steps 0 --out $E/${net}_untrained.npz
    for s in $SEEDS; do
        $N train --net $net --steps $STEPS --seed $s --out $E/${net}_s$s.npz
    done
done
ls -la $E
echo "== done  $(date)"
