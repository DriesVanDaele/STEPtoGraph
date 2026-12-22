"""UV-Net and BRepNet as similarity baselines (baselines env).

    python -m simbench.baselines.nets features --net uvnet|brepnet [--workers 6]
    python -m simbench.baselines.nets train --net uvnet|brepnet|brepnet-feat
        [--steps 1000] [--seed 0] [--no-rotate] --out simbench/baselines/emb/NAME.npz
    python -m simbench.baselines.nets pretrained --out simbench/baselines/emb/brepnet_f360.npz

Both networks come from their authors' repositories, unchanged, cloned next to
this repo (../baselines/UV-Net, ../baselines/BRepNet, or $BASELINES):

  uvnet         UV-Net (Jayaraman et al. 2021): face and edge UV-grids
                (points, normals, trimming mask / points, tangents), CNN
                encoders, NNConv message passing; its 128-d graph embedding
                (the classification encoder without the classifier head).
  brepnet       BRepNet (Lambourne et al. 2021), repository defaults: UV-Net
                style face and coedge grids, winged-edge kernel, 5 layers of
                84 filters. Part embedding = mean and max of the face
                embeddings (BRepNet is a per-face segmentation network).
  brepnet-feat  BRepNet with the paper's hand-crafted features instead of
                grids (surface/curve type, area, length, convexity, ...).

Training uses the families train split and the same objective, batches and
design-distance targets as our DeepLog model (relational/deeplog_sim.py train,
relational/soft_kernel.py batch_loss): cosine similarity / learned
temperature, family softmax plus within-family rank loss (weight 4), 8
families x 6 parts per batch. The networks see parts in arbitrary poses
(the benchmark poses them randomly), so by default every training sample is
randomly rotated (grids are not rotation invariant; our method is). --steps 0
gives the untrained (random-weight) network as a floor. `pretrained` embeds
with the BRepNet checkpoint shipped in its repository (Fusion 360 Gallery
segmentation, zero-shot).

Output: an .npz with `keys` (STEP paths relative to this repo) and `emb`,
for every part of the families and synthetic benchmarks; the evaluators read
it as method emb:PATH (cosine similarity).
"""

import argparse
import json
import os
import sys
from multiprocessing import Pool
from pathlib import Path
from types import SimpleNamespace

import numpy as np

REPO = Path(__file__).resolve().parents[2]
BASE = Path(os.environ.get("BASELINES", REPO.parent / "baselines"))
UVNET, BREPNET = BASE / "UV-Net", BASE / "BRepNet"
CACHE = REPO / "simbench" / "baselines" / "cache"
FAMILIES = REPO / "simbench" / "families" / "models"
SYNTHETIC = REPO / "simbench" / "synthetic" / "models"
F360_STATS = BREPNET / "example_files" / "feature_standardization" / "s2.0.0_step_all_features.json"
F360_CKPT = BREPNET / "example_files" / "pretrained_models" / "pretrained_s2.0.0_extended_step_uv_net_features_0816_183419.ckpt"


def benchmark_keys():
    """STEP paths (relative to REPO) of every families and synthetic part."""
    fams = json.loads((FAMILIES / "manifest.json").read_text())["families"]
    keys = [str((FAMILIES / p["file"]).relative_to(REPO)) for f in fams for p in f["parts"]]
    groups = json.loads((SYNTHETIC / "manifest.json").read_text())["groups"]
    keys += [str((SYNTHETIC / m["file"]).relative_to(REPO)) for g in groups for m in g["models"]]
    return keys


# --------------------------------------------------------------------------
# features (each network's own pipeline)

def uvnet_path(key):
    return CACHE / "uvnet" / Path(key).with_suffix(".bin")


def brepnet_path(key):
    return CACHE / "brepnet" / Path(key).with_suffix(".npz")


def uvnet_one(key):
    sys.path.insert(0, str(UVNET))
    import dgl
    from occwl.io import load_step
    from process.solid_to_graph import build_graph
    out = uvnet_path(key)
    if out.exists():
        return key, True
    try:
        solid = load_step(str(REPO / key))[0]
        g = build_graph(solid, 10, 10, 10)
        out.parent.mkdir(parents=True, exist_ok=True)
        dgl.data.utils.save_graphs(str(out), [g])
        return key, True
    except Exception as e:                       # noqa: BLE001 - report and go on
        return key, f"{type(e).__name__}: {e}"


def brepnet_one(key):
    sys.path.insert(0, str(BREPNET))
    from pipeline.extract_brepnet_data_from_step import BRepNetExtractor
    out = brepnet_path(key)
    if out.exists():
        return key, True
    try:
        out.parent.mkdir(parents=True, exist_ok=True)
        schema = json.loads((BREPNET / "feature_lists" / "all.json").read_text())
        BRepNetExtractor(REPO / key, out.parent, schema).process()
        return key, True if out.exists() else "rejected by the BRepNet pipeline"
    except Exception as e:                       # noqa: BLE001
        return key, f"{type(e).__name__}: {e}"


def features(args):
    keys = benchmark_keys()
    fn = uvnet_one if args.net == "uvnet" else brepnet_one
    if args.net == "uvnet":
        import dgl                               # noqa: F401 - once, before the workers: on
                                                 # first use DGL writes ~/.dgl, a race in a pool
    with Pool(args.workers) as pool:
        res = pool.map(fn, keys, chunksize=1)
    bad = [(k, r) for k, r in res if r is not True]
    print(f"{args.net}: {len(keys) - len(bad)}/{len(keys)} parts converted")
    for k, r in bad:
        print(f"  failed {k}: {r}")


# --------------------------------------------------------------------------
# networks

def random_rotation(rng):
    """Uniform random rotation (QR of a Gaussian matrix; no scipy version needed)."""
    q, r = np.linalg.qr(rng.standard_normal((3, 3)))
    q = q * np.sign(np.diag(r))
    if np.linalg.det(q) < 0:
        q[:, 0] = -q[:, 0]
    return q.astype(np.float32)


def device():
    import torch
    return torch.device("cuda" if torch.cuda.is_available() else "cpu")


def rotate_triples(x, R, triples, dim):
    """Rotate the xyz channel triples (starting channels) of x along dim."""
    import torch
    R = torch.as_tensor(R, dtype=x.dtype, device=x.device)
    x = x.clone()
    for c in triples:
        sl = [slice(None)] * x.dim()
        sl[dim] = slice(c, c + 3)
        v = x[tuple(sl)].movedim(dim, -1)
        x[tuple(sl)] = (v @ R.T).movedim(-1, dim)
    return x


class UVNetData:
    def __init__(self, keys):
        sys.path.insert(0, str(UVNET))
        import torch
        from dgl.data.utils import load_graphs
        from datasets.util import center_and_scale_uvgrid
        self.g = {}
        for k in keys:
            p = uvnet_path(k)
            if not p.exists():
                continue
            g = load_graphs(str(p))[0][0]
            # a part without edges (one closed face, e.g. a sphere): UV-Net's converter
            # stores a shapeless empty array and its loader skips the part; we keep it
            if g.edata["x"].dim() != 3:
                g.edata["x"] = torch.zeros((g.num_edges(), 10, 6), dtype=g.ndata["x"].dtype)
            g.ndata["x"], c, s = center_and_scale_uvgrid(g.ndata["x"], return_center_scale=True)
            g.edata["x"][..., :3] -= c
            g.edata["x"][..., :3] *= s
            g.ndata["x"] = g.ndata["x"].type(torch.float32)
            g.edata["x"] = g.edata["x"].type(torch.float32)
            self.g[k] = g

    def batch(self, keys, rng=None):
        import dgl
        gs = []
        for k in keys:
            g = self.g[k]
            if rng is not None:                  # a new graph: DGL 0.6 has no clone()
                R = random_rotation(rng)
                u, v = g.edges()
                h = dgl.graph((u, v), num_nodes=g.num_nodes())
                h.ndata["x"] = rotate_triples(g.ndata["x"], R, (0, 3), -1)    # points, normals
                h.edata["x"] = rotate_triples(g.edata["x"], R, (0, 3), -1)    # points, tangents
                g = h
            gs.append(g)
        return dgl.batch(gs).to(device())


def uvnet_model():
    sys.path.insert(0, str(UVNET))
    import torch
    from uvnet.encoders import UVNetCurveEncoder, UVNetGraphEncoder, UVNetSurfaceEncoder

    class UVNetEmbed(torch.nn.Module):
        """UVNetClassifier without its classifier head (uvnet/models.py)."""
        dim = 128

        def __init__(self):
            super().__init__()
            self.curv_encoder = UVNetCurveEncoder(in_channels=6, output_dims=64)
            self.surf_encoder = UVNetSurfaceEncoder(in_channels=7, output_dims=64)
            self.graph_encoder = UVNetGraphEncoder(64, 64, 128)

        def forward(self, g):
            hc = self.curv_encoder(g.edata["x"].permute(0, 2, 1))
            hs = self.surf_encoder(g.ndata["x"].permute(0, 3, 1, 2))
            return self.graph_encoder(g, hs, hc)[1]
    return UVNetEmbed()


def brepnet_opts(grids):
    return SimpleNamespace(
        kernel=str(BREPNET / "kernels" / "winged_edge.json"),
        input_features=str(BREPNET / "feature_lists" / "all.json"),
        num_classes=8, dropout=0.3, segment_names=str(BREPNET / "example_files" / "pretrained_models" / "segment_names.json"),
        dataset_dir=str(CACHE / "brepnet"), num_layers=5, num_mlp_layers=2, num_filters=84,
        curve_embedding_size=64, surf_embedding_size=64,
        use_face_grids=int(grids), use_edge_grids=0, use_coedge_grids=int(grids),
        use_face_features=int(not grids), use_edge_features=int(not grids), use_coedge_features=int(not grids))


class BRepNetData:
    def __init__(self, keys):
        sys.path.insert(0, str(BREPNET))
        import torch
        from dataloaders.brepnet_dataset import BRepNetDataset
        ds = BRepNetDataset.__new__(BRepNetDataset)          # its loader, without a dataset file
        ds.kernel = json.loads((BREPNET / "kernels" / "winged_edge.json").read_text())
        ds.feature_lists = json.loads((BREPNET / "feature_lists" / "all.json").read_text())
        ds.feature_standardization = json.loads(F360_STATS.read_text())["feature_standardization"]
        ds.dataset_dir = CACHE / "brepnet"
        ds.label_dir = None
        ds.bodies = [str(Path(k).with_suffix("")) for k in keys]
        self.d = {}
        for i, k in enumerate(keys):
            if not brepnet_path(k).exists():
                continue
            b = ds.load_body(i)
            self.d[k] = {n: (v.float() if torch.is_tensor(v) and v.is_floating_point() else v)
                         for n, v in b.items()}

    NAMES = ("face_features", "face_point_grids", "edge_features", "edge_point_grids",
             "coedge_features", "coedge_point_grids", "face_kernel_tensor", "edge_kernel_tensor",
             "coedge_kernel_tensor", "coedges_of_edges", "coedges_of_small_faces", "coedges_of_big_faces")

    def body(self, k, rng=None):
        b = self.d[k]
        dev = device()                           # coedges_of_big_faces is a list of tensors
        args = [[t.to(dev) for t in b[n]] if isinstance(b[n], list) else b[n].to(dev) for n in self.NAMES]
        if rng is not None:
            R = random_rotation(rng)
            args[1] = rotate_triples(args[1], R, (0, 3), 1)          # face grids: points, normals
            args[3] = rotate_triples(args[3], R, (0, 3, 6, 9), 1)    # edge grids
            args[5] = rotate_triples(args[5], R, (0, 3, 6, 9), 1)    # coedge grids: points, tangents, normals
        return args


def brepnet_model(grids, ckpt=None):
    sys.path.insert(0, str(BREPNET))
    import torch
    from models.brepnet import BRepNet

    class BRepNetEmbed(torch.nn.Module):
        dim = 2 * 84

        def __init__(self):
            super().__init__()
            opts = brepnet_opts(grids)
            if ckpt is not None:
                try:
                    saved = torch.load(ckpt, map_location="cpu", weights_only=False)
                except TypeError:                # PyTorch < 1.13: no weights_only
                    saved = torch.load(ckpt, map_location="cpu")
                o = saved["hyper_parameters"]["opts"]
                for k, v in (o.items() if isinstance(o, dict) else vars(o).items()):
                    if k.startswith(("use_", "num_", "curve_", "surf_")):
                        setattr(opts, k, v)
            self.net = BRepNet(opts)
            if ckpt is not None:
                self.net.load_state_dict(saved["state_dict"])

        def forward(self, bodies):
            out = []
            for args in bodies:
                f = self.net.create_face_embeddings(*args)
                out.append(torch.cat([f.mean(0), f.max(0).values]))
            return torch.stack(out)
    return BRepNetEmbed()


class Net:
    """Embeds a list of keys with one of the networks."""

    def __init__(self, name, keys, ckpt=None):
        self.name = name
        if name == "uvnet":
            self.data, self.model = UVNetData(keys), uvnet_model()
        else:
            self.data = BRepNetData(keys)
            self.model = brepnet_model(name == "brepnet", ckpt)
        self.keys = [k for k in keys if k in (self.data.g if name == "uvnet" else self.data.d)]
        self.model.to(device())
        for m in self.model.modules():           # Lightning modules (BRepNet's layers) keep their
            if hasattr(m, "_device"):            # own device record, used for new tensors; a plain
                m.to(device())                   # parent's .to() leaves it at the CPU

    def embed(self, keys, rng=None):
        if self.name == "uvnet":
            return self.model(self.data.batch(keys, rng))
        return self.model([self.data.body(k, rng) for k in keys])

    def embed_all(self, batch=32):
        import torch
        self.model.eval()
        with torch.no_grad():
            return np.concatenate([self.embed(self.keys[i:i + batch]).cpu().numpy()
                                   for i in range(0, len(self.keys), batch)])


# --------------------------------------------------------------------------
# training (as relational/deeplog_sim.py train)

def family_data(split):
    sys.path.insert(0, str(REPO))
    from simbench.families.data import design_vectors, load_parts
    parts = load_parts(FAMILIES, split)
    fam = np.array([p["family"] for p in parts])
    keys = [str((FAMILIES / p["file"]).relative_to(REPO)) for p in parts]
    dist = np.full((len(parts), len(parts)), np.nan)
    for f in set(fam):
        idx = np.where(fam == f)[0]
        z = design_vectors([parts[i] for i in idx])
        dist[np.ix_(idx, idx)] = np.linalg.norm(z[:, None] - z[None], axis=2)
    return keys, fam, dist


def batch_loss(S, fb, D, rank_tau=1.0):
    """relational/soft_kernel.py batch_loss on a similarity matrix S."""
    import torch
    S = S.cpu()
    same = torch.tensor(fb[:, None] == fb[None, :])
    eye = torch.eye(len(fb), dtype=torch.bool)
    S = S.masked_fill(eye, -1e9)
    logp = torch.log_softmax(S, 1)
    fam_loss = -torch.logsumexp(logp.masked_fill(~same | eye, -1e9), 1).mean()
    D = torch.tensor(D)
    inside = same & ~eye
    logp_in = torch.log_softmax(S.masked_fill(~inside, -1e9), 1)
    tgt = torch.softmax((-D / rank_tau).masked_fill(~inside, -1e9), 1)
    rank_loss = -(tgt * logp_in).masked_fill(~inside, 0).sum(1).mean()
    return fam_loss, rank_loss


def train(args):
    import torch
    torch.manual_seed(args.seed)
    keys, fam, dist = family_data("train")
    net = Net(args.net, benchmark_keys())
    ok = np.array([k in set(net.keys) for k in keys])
    print(f"{args.net}: {ok.sum()}/{len(keys)} train parts available, {len(net.keys)} parts in all, "
          f"on {device()}", flush=True)
    log_tau = torch.nn.Parameter(torch.tensor(np.log(0.1), dtype=torch.float32))
    opt = torch.optim.Adam(list(net.model.parameters()) + [log_tau], lr=args.lr)
    rng = np.random.default_rng(args.seed)
    fams = sorted(set(fam))
    for step in range(1, args.steps + 1):
        net.model.train()
        chosen = rng.choice(fams, min(8, len(fams)), replace=False)
        batch = np.concatenate([rng.choice(np.where((fam == f) & ok)[0], 6, replace=False) for f in chosen])
        e = net.embed([keys[i] for i in batch], None if args.no_rotate else rng)
        e = torch.nn.functional.normalize(e, dim=1)
        fl, rl = batch_loss((e @ e.T).cpu() / torch.exp(log_tau), fam[batch], dist[np.ix_(batch, batch)])
        opt.zero_grad()
        (fl + args.rank_weight * rl).backward()
        opt.step()
        if step % 50 == 0 or step == 1:
            print(f"step {step:>5}: family {fl.item():.3f}  rank {rl.item():.3f}  tau {log_tau.exp().item():.3f}",
                  flush=True)
    save(args.out, net, {"net": args.net, "steps": args.steps, "seed": args.seed, "rotate": not args.no_rotate,
                         "rank_weight": args.rank_weight, "lr": args.lr})


def pretrained(args):
    net = Net("brepnet", benchmark_keys(), ckpt=F360_CKPT)
    save(args.out, net, {"net": "brepnet", "checkpoint": F360_CKPT.name})


def save(out, net, meta):
    out = Path(out)
    out.parent.mkdir(parents=True, exist_ok=True)
    np.savez(out, keys=np.array(net.keys), emb=net.embed_all(), meta=json.dumps(meta))
    print(f"{len(net.keys)} embeddings -> {out}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    f = sub.add_parser("features")
    f.add_argument("--net", choices=["uvnet", "brepnet"], required=True)
    f.add_argument("--workers", type=int, default=6)
    t = sub.add_parser("train")
    t.add_argument("--net", choices=["uvnet", "brepnet", "brepnet-feat"], required=True)
    t.add_argument("--steps", type=int, default=1000)
    t.add_argument("--seed", type=int, default=0)
    t.add_argument("--lr", type=float, default=1e-3)
    t.add_argument("--rank-weight", type=float, default=4.0)
    t.add_argument("--no-rotate", action="store_true")
    t.add_argument("--out", required=True)
    p = sub.add_parser("pretrained")
    p.add_argument("--out", required=True)
    args = ap.parse_args()
    {"features": features, "train": train, "pretrained": pretrained}[args.cmd](args)


if __name__ == "__main__":
    main()
