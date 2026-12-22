"""Per-face predictions of a trained UV-Net segmentation model on the Fusion 360
Gallery test parts, in the dataset's face order (run in UV-Net's own env).

    python simbench/f360/uvnet_predict.py --uvnet PATH/UV-Net --data PATH/s2.0.0 \
        --checkpoint results/.../best.ckpt --out PRED_DIR

Writes PRED_DIR/STEM.pred (one label per face) for every test part UV-Net's
loader accepts; read by simbench.f360.transfer score --predictions. Unlike
UV-Net's own test loop it keeps the last, partial batch (drop_last there).
"""

import argparse
import sys
from pathlib import Path

import numpy as np
import torch


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--uvnet", required=True)
    ap.add_argument("--data", required=True)
    ap.add_argument("--checkpoint", required=True)
    ap.add_argument("--out", required=True)
    args = ap.parse_args()
    sys.path.insert(0, args.uvnet)
    from datasets.fusiongallery import FusionGalleryDataset
    from uvnet.models import Segmentation

    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    dev = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    model = Segmentation.load_from_checkpoint(args.checkpoint).to(dev).eval()
    data = FusionGalleryDataset(root_dir=args.data, split="test")
    with torch.no_grad():
        for sample in data.data:
            g = sample["graph"].to(dev)
            g.ndata["x"] = g.ndata["x"].permute(0, 3, 1, 2)
            g.edata["x"] = g.edata["x"].permute(0, 2, 1)
            pred = model(g).argmax(-1).cpu().numpy()
            np.savetxt(out / (sample["filename"] + ".pred"), pred, fmt="%d")
    print(f"{len(data.data)} test parts -> {out}")


if __name__ == "__main__":
    main()
