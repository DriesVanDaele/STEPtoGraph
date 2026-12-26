# Selecting mined patterns with the matcher itself (2026-12-26/27)

Step 4 of the plan (after 2026-12-26_encoding_cv: mined patterns enter as roles with
`--role-stats`; grouped 4-fold cross-validation over the training families).

## Method (`relational/matcher_select.py`, `run.py`)

- **Pool:** unchanged, role_select's candidates (2026-12-26_role_selection/select: 2223 Warmr queries ≤ 3 literals, 2535 Claudien clauses ≤ 2 body literals).
- **Roles:** `attach_measures.pl --roles/--clauses --role-stats --limit=2e6` on the first 10 parts of each of the 14 training families (140 parts; `parts.json`). 1541 candidates over the inference limit in some part are dropped; 3142 scored.
- **Score:** per candidate and training family, the within-family Spearman ρ of the **untrained** matcher (all λ = 0.5, σ = 0.3: nothing fitted to any family) on the description plus that candidate's roles, minus the description's own ρ. Only within-family pairs are compared (`deeplog_sim similarity --pairs`, ~2-10 s per candidate). No family-discrimination (mAP) term. Checked: the untrained matcher reproduces a 0-step-trained model exactly (0.463 on val for the parallel-planes pattern).
- **Select (per fold):** rank by the mean gain over the fold's training families only, drop candidates with identical role lines, top k (`selection_foldK.json`). Random floor: one random order of the scored candidates (`random.Random(0)`).
- **Evaluate:** roles of the selected candidates on all 440 parts (`roles_all.txt.gz`; 23 more candidates over the limit somewhere, dropped from all lists: `curves.json`), roles with measures on `entities`, trained on cvK-fit, evaluated on cvK-val; fold K's matcher curve uses fold K's own selection.

## Results

Cross-validated (each fold's own selection; seed 0; per-family means over the 14 training families):

| selection | mAP | ρ | ρ per fold 0 / 1 / 2 / 3 |
|---|---|---|---|
| matcher-scored top 10 | 0.911 | **0.422** | 0.341 / 0.457 / 0.466 / 0.441 |
| random 10 | 0.933 | **0.444** | 0.406 / 0.468 / 0.438 / 0.466 |
| random 50 | 0.909 | **0.451** | 0.421 / 0.480 / 0.452 / 0.452 |
| plain description | 0.938 | 0.435 | 0.391 / 0.489 / 0.438 / 0.421 |
| vocabulary (reference) | 0.942 | 0.488 | 0.460 / 0.552 / 0.474 / 0.454 |

The matcher-scored top 50 was stopped after fold 0's k = 10 had shown the failure (no result kept). The matcher-scored top 10 for fold 0 are near-identical coaxial patterns (w1053, w831, w844, …); their mean gain comes almost entirely from one family (pulley, +0.30 to +0.35; zero on most others).

**Do candidate gains transfer between families?** (`scores.json`, `reliability/`)
- Correlation over the 3142 candidates between their gains on two different families: **mean −0.002** (per family −0.10 to +0.06).
- Leave-one-family-out within each fold's training families, for seven ranking statistics (mean, median, trimmed mean, sign count, minimum, mean − sd, lower quartile): the held-out family's mean gain of the top 10 or top 50 is around zero for every statistic, in every fold (−0.03 to +0.04, no statistic consistently positive).
- **Reliability within a family** (`reliability/`: 283 random Warmr candidates re-scored on the other 10 parts of each family, parts 10-19): same-family correlation of gains between the two part sets mean **0.30** (pulley 0.89, pocket_plate 0.68, washer 0.65, … but lid −0.58, ribbed_plate −0.75); cross-family 0.03; the mean gain over families correlates 0.51 between the part sets.

## Findings

1. **Supervised selection of single patterns fails under cross-validation:** the matcher-scored top 10 (0.422) is below the plain description (0.435) and below random sets (0.444-0.451); random sets lose mAP as k grows (0.909 at k = 50).
2. **A pattern's usefulness for within-family ranking is family-specific.** It is measurable within a family (moderately reliable across disjoint parts of it), but a candidate's gain on one family says nothing about its gain on another (correlation ≈ 0). Selecting individual patterns by their effect on the training families therefore cannot generalise to new families, whatever the statistic; the mean is dominated by single families (pulley) and its top picks hurt a new fold (fold 0: 0.341 against the description's 0.391 and random's 0.406).
3. This explains the earlier results in hindsight: the stand-in selection of 2026-12-26_role_selection overfitted, and random sets did as well as or better than any supervised order.
4. lid and ribbed_plate have strongly *negative* reliability between their first and last 10 parts: within those families a pattern that helps on one half hurts on the other (the halves presumably differ in which parameters vary). Not followed up.
5. **Consequence for the approach.** Choosing patterns by their measured effect on the training families is not a sound route to generality on these data. What generalises has to come from the *kind* of description, decided without per-family feedback: the language (which relations exist, at which level: face or carrier) and the encoding. That is what the hand-written vocabulary is: a few generic concepts, not a selection. See 2026-12-26_encoding_cv for the follow-up (the primitive relations of the language as roles, without mining or selection).
