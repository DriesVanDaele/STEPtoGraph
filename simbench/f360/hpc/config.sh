# Settings for the Fusion 360 Gallery jobs on wICE; every script sources this file.
# Edit ACCOUNT (your Slurm credit account) before submitting anything.

export ACCOUNT=lp_CHANGE_ME
export PARTITION=gpu_p100           # 4 x P100 per node, at most 9 cores and 45 GB per GPU

export CODE=$VSC_DATA/STEPtoGraph   # a copy of this repository
export BASE=$VSC_DATA/baselines     # UV-Net and BRepNet, cloned by setup.sh
export CONDA_DIR=$VSC_DATA/miniforge3

# data and intermediate files, ~45 GB in all: if your $VSC_DATA quota is
# short (check with myquota), use $VSC_SCRATCH and copy $WORK/scores.json
# and the logs back afterwards
export ROOT=$VSC_DATA/f360
export DATA=$ROOT/s2.0.0            # the unzipped dataset
export WORK=$ROOT/work              # our canonical graphs, patterns, pairs, scores
export PRED=$ROOT/predictions       # the networks' per-face test predictions

export MODEL=$CODE/relational/deeplog_match_joint_s0.json   # our match model (families-trained)

activate() {                        # activate <env> (conda's scripts trip over set -u)
    set +u
    source "$CONDA_DIR/etc/profile.d/conda.sh"
    conda activate "$1"
    set -u
}
