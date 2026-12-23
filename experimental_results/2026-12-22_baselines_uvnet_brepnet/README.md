# UV-Net / BRepNet baselines vs. our similarity methods (2026-12-22)

First direct comparison with the learned B-rep encoders UV-Net and BRepNet, on our two
similarity benchmarks. Summary tables with seed statistics: `summary.md`. Raw evaluator output:
`raw/`.

## Question

Does our canonical representation + relational match similarity (DeepLog joint match) rank
CAD parts better than embeddings from the established learned B-rep encoders, when those
encoders are trained for the same task on the same data?

## Benchmarks

- **Families** (`simbench/families`): 22 parametric part templates × 20 random variants =
  440 parts, each exported as STEP under a random pose. 14 families are used for training
  (train split), 8 are held out (test split: bolt, cam, gear, hex_nut, housing, l_bracket,
  pillow_block, z_bracket; 160 parts). Two tasks:
  - *family*: every part queries all other parts of the split; relevant = same family.
    mAP and P@1.
  - *rank*: every part queries the other parts of its own family. The truth is the design
    distance: Euclidean distance over the template parameters, each standardised within the
    family, with positive reals on a log scale. Metric: Spearman ρ between similarity and
    minus design distance, averaged over queries.
- **Synthetic** (`simbench/synthetic`): 13 groups, 56 models, built so that notions of
  similarity disagree. Metric: for every triplet (A, B, C) that a notion decides, does the
  method also rank B or C as closer to A? Notions:
  - geometry: volume of the symmetric difference over the union;
  - topology: counts of faces, edges, vertices, shells and solids;
  - surfaces: faces per surface type;
  - edits: number of design parameters that differ.

  50% is chance.

The **test split** of the families benchmark is the fair comparison: every trained method
(ours and the networks) was trained on the train families only. The "all" split includes
those training families and is reported for completeness only.

## Methods

Ours (evaluated locally):
- `joint-match` = `deeplog:match:match_joint_s{0,1,2}`: DeepLog match similarity with joint
  face/edge correspondence and per-copy orbit values (`relational/deeplog_sim.py`). Models
  are `relational/deeplog_match_joint_s{0,1,2}.json`, trained on the families train split
  with family-softmax + rank loss.
- `rel-log` (relational pattern kernel, log-damped counts), `wl3-canon` (Weisfeiler-Lehman
  on the canonical graph), `d2` (shape distribution): untrained reference points.

Baselines (embeddings from `simbench/baselines/nets.py`; cosine similarity via the `emb:`
method):
- `uvnet`: UV-Net (UV-grids, NNConv), 128-d graph embedding.
- `brepnet`: BRepNet, repository default inputs (face/coedge grids). Face embeddings are
  pooled mean+max into a 168-d part embedding.
- `brepnet-feat`: BRepNet with the paper's hand-crafted face/edge/coedge features.
- `*_untrained`: same architecture, random weights (steps = 0), as a floor.
- `brepnet_f360`: BRepNet's released Fusion 360 segmentation checkpoint
  (`pretrained_s2.0.0_extended_step_uv_net_features_0816_183419.ckpt`), zero-shot.

Training of the baselines matched ours:
- the same family-softmax + rank loss (rank weight 4);
- batches of 8 families × 6 parts;
- 1000 steps, lr 1e-3;
- random-rotation augmentation;
- seeds 0, 1 and 2.

Trained on wICE (VSC, gpu_p100) with `simbench/f360/hpc/families.slurm`. The embeddings
are in `simbench/baselines/emb/*.npz`, each with its settings in `meta`.

Coverage: BRepNet cannot encode the 3 two-solid parts of the synthetic group two_blocks
(UV-Net can). They get a zero embedding, which affects that group only.

## Main results (test split; seeds: mean [min, max])

| method | family mAP | rank ρ |
|---|---|---|
| joint-match (ours) | **0.939** [0.934, 0.943] | **0.466** [0.465, 0.466] |
| UV-Net | 0.851 [0.829, 0.876] | 0.270 [0.250, 0.293] |
| BRepNet, hand-crafted features | 0.870 [0.839, 0.890] | 0.318 [0.277, 0.345] |
| BRepNet, grids | 0.577 [0.518, 0.626] | 0.210 [0.182, 0.228] |
| BRepNet, F360 checkpoint (zero-shot) | 0.476 | 0.075 |

Synthetic agreement (geometry / topology / surfaces / edits): joint-match 57/77/86/90%.
UV-Net averages 45/78/73/75 and BRepNet-feat 45/81/86/74. Single baseline runs reach 86%
(topology) and 90% (surfaces), but none exceeds 51% on geometry or 82% on edits.

## Observations

1. **Within-family ranking** is where the gap is largest: ρ 0.47 vs. at most 0.35. Our
   ranking is also stable across seeds (±0.000), unlike the networks (±0.02–0.03).
2. **Training to separate families hurts BRepNet's fine ranking.** Untrained BRepNet-feat
   reaches ρ 0.391, trained 0.318. Most of its within-family signal comes from the
   hand-crafted features.
3. **The networks are nearly blind to small edits.** In the synthetic group edge_finish
   (sharp vs. 0.5/2 mm chamfers), the network distances are about 0.0–0.1 while ours are
   about 1.9. See `raw/syn.log`.
4. **"all" split:** UV-Net's family mAP (0.903) is slightly above ours (0.893), while its
   rank ρ stays lower (0.38 vs. 0.47). That split includes the training families, so it
   measures fit as much as generalisation.
5. **The Fusion 360 segmentation checkpoint does not transfer** to part similarity
   (mAP 0.48, ρ 0.08), close to the untrained floors.

## Reproduce

Code at commit 324fbd6, plus the uncommitted `emb:` support in both evaluators (smartem env):

```
M=$(cat experimental_results/2026-12-22_baselines_uvnet_brepnet/raw/methods.txt)
python -m simbench.families.evaluate --methods "$M" --split test --out fam_test.csv
python -m simbench.families.evaluate --methods "$M" --split all  --out fam_all.csv
python -m simbench.synthetic.evaluate --methods "$M" --out syn.csv
```

## Still open

The Fusion 360 Gallery segmentation comparison is in `simbench/f360/`: label transfer
through our joint correspondences vs. trained BRepNet/UV-Net. It waits for Autodesk to
restore its S3 downloads (Fusion360GalleryDataset issue #113).
