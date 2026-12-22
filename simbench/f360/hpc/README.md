# Fusion 360 Gallery segmentation on wICE

This compares our similarity and correspondences with BRepNet and UV-Net on
the Fusion 360 Gallery segmentation dataset (s2.0.0: 35,680 STEP parts, 8
face labels). The task is to label every face of the test parts with the
modelling operation that made it (extrude side or end, cut side or end,
fillet, chamfer, revolve side or end).

- **BRepNet** and **UV-Net** are trained on the labels, as their authors do.
- **Ours** is not trained on the labels. Each test part's faces take the
  labels of the faces they are paired with in its most similar training parts
  (`simbench/f360/transfer.py`). The match model is the one trained on our
  families benchmark. So this tests how sensible both our similarity ranking
  and our face correspondences are on varied real designs.

The score follows BRepNet: face accuracy, and mean IoU over the classes,
accumulated over all test faces. There are two tables:
- the parts every pipeline could read (the fair comparison);
- all test parts, where a part a pipeline could not read gets the majority
  class.

## Steps

1. **Copy the code** to `$VSC_DATA/STEPtoGraph`. Either clone it after
   committing and pushing, or copy only what the jobs need:

   ```
   rsync -a --exclude .git --exclude 'simbench/*/models' --exclude 'simbench/*/canon' \
       --exclude 'simbench/*/graphs*' --exclude viewer/data \
       STEPtoGraph/ <vsc-id>@login.hpc.kuleuven.be:'$VSC_DATA/STEPtoGraph/'
   ```

   The jobs use `canon/`, `relational/` (including
   `deeplog_match_joint_s0.json`) and `simbench/f360/`.
2. **Edit `config.sh`.** Set `ACCOUNT` to your credit account. If the
   ~45 GB of data and intermediate files don't fit your `$VSC_DATA` quota
   (`myquota`), point `ROOT` to `$VSC_SCRATCH`.
3. **Run `bash setup.sh` on a login node** (it needs internet). It installs
   Miniforge in `$VSC_DATA`, then:
   - creates three environments: `stepsim` (ours), and `brepnet` and `uv_net`
     (the authors' own environment files, with CUDA 11 builds);
   - clones the two baseline repositories;
   - downloads and unzips the dataset (3.2 GB).

   It ends with an import check per environment. This step is the most
   likely to need a fix, because the baselines pin 2021 package versions.
   If it fails, send me the output.
4. **Run `bash submit.sh`** from this folder. It submits:
   - `prepare.slurm`: each method's preprocessing of the STEP files;
   - then, side by side, each on one GPU's share of a `gpu_p100` node (9
     cores):

   | job | what it does | expected time |
   |---|---|---|
   | `ours.slurm` | patterns, shortlist, matching (CPU only) and scores | about 5 h |
   | `brepnet.slurm` | trains BRepNet for 200 epochs, then predicts the test faces | up to 2 days |
   | `uvnet.slurm` | trains UV-Net for 100 epochs, then predicts the test faces | up to 2 days |

   All the jobs can be resubmitted after a time-out. Finished parts are
   skipped, and the networks restart training from scratch.
5. **Score.** When everything has finished, run `bash score.sh` on a login
   node. It takes seconds and writes `$WORK/scores.txt` and
   `$WORK/scores.json`. Please send those back, together with:
   - the job logs (`f360-*.log`);
   - `$WORK/canon.log`;
   - the shortlist and pairs (`$WORK/shortlist.json`, `$WORK/pairs/`, about
     a few hundred MB), which let us inspect the correspondences in the
     viewer.

## Notes

- **Ours runs on the CPU.** It uses the GPU partition only because that is
  where the allocation is; the batch partition (72 cores per node) would
  finish its matching in about an hour.
- **Rejected parts.** Every pipeline rejects some parts: non-manifold bodies,
  failed conversions, or a face count that doesn't match the labels. The
  coverage line in the score output says how many each one read.
- **Larger parts take longer to match.** The time per pair grows with the
  number of faces. Parts with thousands of faces dominate the matching time.
