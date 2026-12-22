#!/bin/bash -l
# Run once, on a login node (needs internet): conda, the three environments,
# the two baseline repositories and the dataset (3.2 GB download).
#   bash setup.sh
set -euo pipefail
source "$(dirname "$0")/config.sh"

# download caches on scratch: pip would fill $VSC_HOME (~/.cache/pip) and
# conda's package cache $VSC_DATA (miniforge3/pkgs)
export PIP_CACHE_DIR=$VSC_SCRATCH/cache/pip
export CONDA_PKGS_DIRS=$VSC_SCRATCH/cache/conda_pkgs
mkdir -p "$PIP_CACHE_DIR" "$CONDA_PKGS_DIRS"

if [ ! -x "$CONDA_DIR/bin/conda" ]; then
    curl -L -o "$VSC_SCRATCH/miniforge.sh" \
        https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-x86_64.sh
    bash "$VSC_SCRATCH/miniforge.sh" -b -p "$CONDA_DIR"
    rm "$VSC_SCRATCH/miniforge.sh"
fi
set +u
source "$CONDA_DIR/etc/profile.d/conda.sh"

# ours: canonical extraction (OCP), patterns (SWI-Prolog), match (DeepLog, CPU)
if ! conda env list | grep -q "^stepsim "; then
    conda create -y -n stepsim -c conda-forge python=3.12 swi-prolog numpy scipy lark
    conda run -n stepsim pip install cadquery-ocp==7.9.3.1.1 pydeeplog==5.3.1 klaycircuits==0.1.2 PySDD==1.0.7
    conda run -n stepsim pip install torch --index-url https://download.pytorch.org/whl/cpu
fi

mkdir -p "$BASE"
[ -d "$BASE/BRepNet" ] || git clone https://github.com/AutodeskAILab/BRepNet.git "$BASE/BRepNet"
[ -d "$BASE/UV-Net" ] || git clone https://github.com/AutodeskAILab/UV-Net.git "$BASE/UV-Net"
# UV-Net uses np.int, which newer numpy no longer has
sed -i 's/dtype=np\.int,/dtype=np.int64,/' "$BASE/UV-Net/datasets/fusiongallery.py"

# the baselines in their authors' environments, with CUDA builds for the P100s
if ! conda env list | grep -q "^brepnet "; then
    conda env create -f "$BASE/BRepNet/environment.yml"
    conda install -y -n brepnet -c pytorch -c conda-forge pytorch=1.7.1 cudatoolkit=11.0
fi
if ! conda env list | grep -q "^uv_net "; then
    conda env create -f "$BASE/UV-Net/environment.yml"
fi

mkdir -p "$ROOT"
if [ ! -f "$DATA/train_test.json" ]; then
    # resumable (-C -): rerunning setup.sh continues an interrupted download;
    # -f: an HTTP error stops here instead of being saved as the zip
    for try in $(seq 20); do
        rc=0
        curl -fL -C - --retry 5 --retry-delay 10 -o "$ROOT/s2.0.0.zip" \
            https://fusion-360-gallery-dataset.s3-us-west-2.amazonaws.com/segmentation/s2.0.0/s2.0.0.zip || rc=$?
        [ "$rc" = 0 ] && break
        if [ "$rc" = 22 ]; then                  # an HTTP error, e.g. 403: retrying won't help
            echo "the server refused the download (see AutodeskAILab/Fusion360GalleryDataset issue #113);"
            echo "everything else is set up: rerun setup.sh once the link works again"
            exit 1
        fi
        [ "$try" = 20 ] && { echo "download failed 20 times"; exit 1; }
        echo "download interrupted at $(du -h "$ROOT/s2.0.0.zip" 2>/dev/null | cut -f1), resuming in 30 s"
        sleep 30
    done
    ls -lh "$ROOT/s2.0.0.zip"
    unzip -tq "$ROOT/s2.0.0.zip"                # check the archive before unpacking
    unzip -q "$ROOT/s2.0.0.zip" -d "$ROOT"
    rm "$ROOT/s2.0.0.zip"
fi
conda clean -y --all >/dev/null          # downloaded packages are no longer needed
echo "train / test parts: $(python3 -c "import json; d = json.load(open('$DATA/train_test.json')); print(len(d['train']), len(d['test']))")"
for e in stepsim brepnet uv_net; do
    echo "== $e"; conda run -n $e python -c "import sys; print(sys.version.split()[0])"
done
conda run -n stepsim python -c "import OCP, torch, deeplog; print('stepsim ok')"
conda run -n stepsim swipl --version
conda run -n brepnet python -c "import torch, OCC, occwl; print('brepnet ok, torch', torch.__version__)"
conda run -n uv_net python -c "import torch, dgl, occwl; print('uv_net ok, torch', torch.__version__, 'dgl', dgl.__version__)"
