# NIST: why the match "dropped" on the case label after the canonical fix (2026-12-23)

Follow-up to [2026-12-23_step_content](../2026-12-23_step_content/README.md).

## Question

After the solids-only fix in the canonical representation, NIST case-label mAP went from
0.890 to 0.872 for the match (best matching), and chamfer-norm rose from 0.907 to 0.963.
Was some of the earlier separation due to the stray geometry, so that the old score
flattered us?

## Background

The two labels differ only for the four geometries that two test cases share: stc_06, 07,
09 and 10 have the same geometry as ftc_06, 07, 09 and 10 (volumes agree to 0.1%), with
different PMI. The case label counts the other case's files as wrong. So the only
decisions that separate the labels are **which of two exports of the same shape ranks
first**, a choice a shape method cannot make on shape.

## Method

Similarity matrices from the canonical files before the fix (kept copy) and after, for
deeplog:match:match_best_s0, rel-log and chamfer-norm (`scripts/perquery.py`). Then
per-query AP on both labels and the top of each changed ranking (`scripts/analyse.py`).
Chamfer-norm and d2 were also re-run with 5 sampling seeds.

## Results

Every change on the case label is one query swapping its two top results, always one
same-case and one other-case export of the same geometry. The geometry label does not
change for any method.

| method | query | top two (same case / other case) | margin, before → after |
|---|---|---|---|
| match | ftc_09_ap242-e1 | ftc_09_rd / stc_09_ap242-e3 | +7e-13 → −3.5e-11 |
| rel-log | ftc_10_rb | ftc_10_ap242-e2 / stc_10_ap242-e2 | −0.093 → +0.073 |
| chamfer-norm | ftc_07_rd, ftc_07_ap242-e2, ftc_09_rd | ... / stc_0x | ≤ 0.001 either way |

1. **The match did not drop.** Its two candidates tie to 11 significant digits: ftc_09_rd
   and stc_09_ap242-e3 have 609 pattern instances each and differ in one. The old 0.890
   came from a coin flip at 7e-13. P@1 already treated scores within 1e-9 as tied, which
   is why P@1 stayed at 0.796; mAP did not. With the same tie rule, the match scores
   **0.872 before and after**.
2. **rel-log rose for a real reason.** ftc_10_ap242-e2 had 18 faces outside the solid; they
   made it look less like its own geometry-only export (rb). After the fix the same-case
   file ranks first (0.835 → 0.854).
3. **Chamfer's rise is sampling noise.** Its margins (≤ 0.001) are about 40 times smaller
   than its resampling noise: a part sampled twice differs by 0.084 on average, spread
   0.044. Over 5 seeds:

| method | label | mAP mean (range) | P@1 mean (range) |
|---|---|---|---|
| chamfer-norm | case | 0.915 (0.870–0.963) | 0.830 (0.741–0.926) |
| chamfer-norm | geometry | 0.918 (0.908–0.924) | 0.923 (0.903–0.935) |
| d2 | case | 0.907 (0.852–0.963) | 0.815 (0.704–0.926) |
| d2 | geometry | **0.984 (0.968–1.000)** | 0.968 (0.935–1.000) |

   The reported 0.963 was chamfer's luckiest seed. On the case label all methods are
   within each other's noise.

## Conclusions

- The case label asks shape methods to tell apart exports with the same shape. Outcomes
  there are decided by float noise, by sampling, or by non-shape geometry (which the fix
  removed). It is not a meaningful test of shape similarity. Use the geometry label;
  report the case label only with that caveat.
- **d2 is better on NIST geometry than reported:** its single-seed 0.968 was low in its
  range; the mean over seeds is 0.984, above the match (0.969, deterministic). The match's
  remaining miss is ftc_11's geometry-only file, a much simpler revision of the part (6
  faces against 42), which a global shape distribution of equal volume does not notice.
  NIST tests robustness to export, where d2 is strong. The match's advantage lies in
  design-level similarity (families: rank correlation 0.46 vs UV-Net 0.27) and in its
  explanations.
- Single-seed numbers of point-cloud methods should come with their seed range.

## Changed

`simbench/evaluate.py` `retrieval`: similarities are rounded to 1e-9 before mAP and P@1,
so both use one tie rule. This only matters where scores differ by float noise. Numbers
reported before 2026-12-23 used the old rule; the NIST case-label match number is the only
known case it changed (0.890 → 0.872).
