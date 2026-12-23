# Match similarity: best matching instead of the sum over matchings (2026-12-23)

Follow-up to [2026-12-23_nist_ctc01_match_miss](../2026-12-23_nist_ctc01_match_miss/README.md).

## Question

The DeepLog match scores a pair per pattern type by log Z, the log of the sum over all
partial one-to-one matchings. Does scoring only the best matching fix the NIST miss
without losing anything elsewhere?

## Cause found in the code

Above 8 × 12 rows per type (smaller × larger side), log Z was not computed over
matchings at all. For tractability, the sum dropped the one-to-one constraint:
log Z ≈ Σ_i log(1 + Σ_j v_ij), so one instance counted as matched by all of its
look-alikes. NIST parts have 70 × 74 row groups for a single adjacency type. The score
then mostly reflected how many look-alike instances the two parts have, so an unrelated
part of similar complexity beat another export of the same part.

## Change

`--best` (relational/deeplog_sim.py, stored in the model):

    log Z_t = (n + m) log eps + max over matchings Σ_(i~j) log(unify(i, j) / eps²)

This is a linear assignment (scipy), exact and one-to-one at any size. The gradient
flows through the chosen pairs. The marginals become the 0/1 choice:
- under `--size-cost`, a chosen pair pays its size factor;
- under `--joint`, an edge pair needs its faces paired in the best face matching.

Everything else is unchanged. Models relational/deeplog_match_best_s{0,1,2}.json were
trained exactly like match_joint_s{0,1,2}:
- options `--patterns all --orbits --count-step --soft-sides --size-cost --joint`, plus
  `--best`;
- 200 steps, lr 0.03, rank weight 4, l2 1e-3;
- trained on the families train split, about 15 min for the 3 seeds in parallel.

## Results (3 seeds each; seed spread ≤ 0.004 everywhere)

| benchmark | joint (sum) | best | reference |
|---|---|---|---|
| families test: family mAP | 0.939 | **0.962** | UV-Net 0.851, BRepNet-feat 0.870 |
| families test: P@1 | 0.994 | **1.000** | |
| families test: rank ρ | 0.466 | 0.462 | UV-Net 0.270, BRepNet-feat 0.318 |
| families all: family mAP | 0.893 | **0.911** | UV-Net 0.903 |
| families all: rank ρ | 0.468 | **0.480** | UV-Net 0.380 |
| synthetic: geometry/topology/surfaces/edits | 57/78/86/90 | 57/78/86/90 | |
| NIST, same geometry: mAP / P@1 | 0.850 / 0.871 | **0.969 / 0.968** | rel-log 0.969 / 0.968, d2 0.968 / 0.935 |
| NIST, same test case: mAP / P@1 | 0.764 / 0.722 | **0.890 / 0.796** | chamfer-norm, d2 0.907 / 0.815; rel-log 0.835 / 0.741 |
| NIST: ctc_01/ctc_03 top-1 confusions | 2/6 | **0/6** | |

The original case: sim(ctc_01_ap203, ctc_01_ap242-e1) changes from −0.918 to −0.780, and
sim(ctc_01_ap203, ftc_06_ap242-e2) from −0.539 to −1.526. ap242-e1's rank from ap203 goes
from 13/31 to 2/31; the 1st is the identical rd file. This was measured with the
joint_s0 weights and only the scoring switched (`quick_check.py`); the trained best
models give the same picture.

## Observations

1. The fix helps exactly where groups exceed the exact limit: large parts (NIST) and,
   less often, the bigger families parts. Synthetic is unchanged because its groups stay
   small. Within-family ranking on the test split is unchanged within noise.
2. The best matching is also faster: about 2× in the NIST check, since one assignment
   replaces the compiled circuit for small groups.
3. With the same-test-case label, the shape-distribution methods (d2, chamfer-norm) are
   slightly ahead. That label counts stc/ftc pairs of the same geometry as wrong, which
   costs methods that see their sameness. The same-geometry label is the meaningful one.
4. Remaining NIST P@1 miss, shared with rel-log: ftc_11. Its geometry-only "rb" file has
   6 faces against 42 in the AP242 file, at the same volume. It is most likely a much
   simpler revision, so this is a ground-truth issue rather than a miss.

## NIST benchmark (new)

`python -m simbench.nist.evaluate [--label geometry|case]`: leave-one-out retrieval over
the 32 NIST files with a canonical representation. The tessellated ftc_08 export crashes
OpenCascade and is left out. Labels are defined in simbench/nist/data.py: stc_06/07/09/10
share their ftc counterpart's geometry (volumes within 0.1%), stc_08 does not, and
ctc_03 is very likely ctc_01 scaled by about 1/3.5 (kept apart).

## Reproduce

```
python -m relational.deeplog_sim train --rule match --patterns all --orbits --count-step \
    --soft-sides --size-cost --joint --best --seed S --out relational/deeplog_match_best_sS.json  # deeplog env
python -m simbench.families.evaluate --methods "$(cat raw/methods.txt)" --split test   # smartem env
python -m simbench.families.evaluate --methods "$(cat raw/methods.txt)" --split all
python -m simbench.synthetic.evaluate --methods "$(cat raw/methods.txt)"
python -m simbench.nist.evaluate --methods "$(cat raw/methods_nist.txt)" --label geometry
python -m simbench.nist.evaluate --methods "$(cat raw/methods_nist.txt)" --label case
```

**Update (2026-12-23, later):** the NIST numbers above predate the canonical fix for
geometry outside the solid. After the fix the geometry label is unchanged for the match
(0.969), and the case label is 0.872 (was 0.890). See
`../2026-12-23_step_content/README.md`.

**Update 2 (2026-12-23):** the case-label 0.890 above was a tie decided at 1e-12; with ties counted it is 0.872, before and after the canonical fix. d2's NIST numbers are single-seed: over 5 seeds d2 scores 0.984 (0.968–1.000) on the geometry label, above the match. See `../2026-12-23_nist_case_label/README.md`.
