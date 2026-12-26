# Mined patterns without the hand-written ones: validation split, role-aware selection, Popper, scaling (2026-12-25/26)

**The aim.** The final approach should not contain hand-written patterns. So:
- the vocabulary (hand-written patterns + face context) stays as a **reference row**;
- the candidates are the **plain description** (`entities` source: surface and adjacency rows) plus **mined** patterns (Warmr, Claudien, Popper).

Four steps, in the order agreed:
1. a validation split;
2. a selection that works at the level where patterns are used (roles), with rediscovery of the face context as the acceptance test;
3. Popper on targets that do not come from us;
4. performance as a function of the number of patterns.

Everything below is on the **validation families**. No new test-family numbers were taken.

> **Corrected 2026-12-26: role-column bug.** `Parts.load_roles` (relational/deeplog_sim.py)
> took the role columns from the roles occurring in the files being read. Training read the
> training families, similarity the evaluation families. Where the two sets differed, the
> columns shifted at evaluation: the trained λ and σ of column k were applied to another role.
> The more patterns, the larger the difference (k = 50: 162 roles in the fit families, 104 in
> the validation families). Training itself was consistent, so no model had to be retrained:
> - `deeplog_sim train` now stores the training's role columns in the model (`role_columns`),
>   and later reads use them: a role a part lacks counts 0, a role never seen in training is
>   left out;
> - `reevaluate_role_columns.py` gave every existing role model its training columns and
>   re-evaluated the 40 models whose lists had differed, here and in
>   2026-12-25_growth_roles and 2026-12-25_claudien_roles. Two models whose lists coincided
>   were re-run as a check and reproduce their numbers exactly.
>
> The tables below are corrected. Each result.json keeps the earlier numbers under
> `before_role_column_fix`. **The main conclusion that changed:** the ρ collapse with many
> patterns (finding 2 as first written) was this bug.

## 1. Validation split

- `simbench/families/data.py`: `VAL_FAMILIES = (collar, pocket_plate, u_channel, washer)`. These are 4 of the 14 training families, drawn once with `random.Random(0).sample(sorted(train), 4)`.
- `load_parts(root, split)` accepts two new splits:
  - `fit`: the 10 other training families;
  - `val`: the 4 validation families.
- `deeplog_sim train --train-split {train,fit}` chooses the training families.
- `select_matcher` has `--train-split` and `--eval-split {test,val}`. Its result.json records both. With eval-split val, the similarity matrix is written as `sim_val.npy`.
- Reference rows, fit → val, 3 seeds (`val_reference/`):

| configuration | mAP | rank ρ | collar | pocket_plate | u_channel | washer |
|---|---|---|---|---|---|---|
| plain description | 0.962 ± 0.000 | 0.389 ± 0.002 | 1.00 / 0.13 | 0.86 / 0.40 | 1.00 / 0.55 | 0.99 / 0.47 |
| vocabulary (hand-written) | 0.964 ± 0.000 | **0.462 ± 0.001** | 1.00 / 0.25 | 0.86 / 0.48 | 1.00 / 0.60 | 1.00 / 0.52 |
| description + MDL-20 Warmr roles | 0.935 ± 0.002 | 0.369 ± 0.002 | 1.00 / 0.12 | 0.74 / 0.40 | 1.00 / 0.49 | 1.00 / 0.47 |

The per-family columns give mAP / ρ. P@1 is 1.000 throughout.

- mAP is near its ceiling on these families. The comparison is in ρ, where the hand-written vocabulary leads by 0.07, mostly in collar.
- **The validation split disagrees with the test split on MDL-20.** On the 8 test families (trained on all 14), description + MDL-20 Warmr roles equalled the vocabulary (0.962 / 0.462). Here it is *below* the plain description. Possible reasons:
  - 4 families is a small and specific sample: pocket_plate alone moves mAP by 0.13;
  - training on 10 instead of 14 families.

  Either way, **one 4-family validation set is too small to decide between methods** (see Next steps: cross-validation).

## 2. Role-aware selection (`relational/role_select.py`, `select/`)

**Why.** All earlier selectors (MDL, fl, pairs, cover) work on part-level presence, and Warmr's classes are formed on part sets. Take "has a concave edge" and "concave edges per face":
- as presence features they are identical (same part set), so they fall in one class and the shorter query represents it;
- as roles they differ, and the second is the hand-written face context.

This selection scores candidates by what they give the matcher: their roles.

### Method

- **Candidates (4758):**
  - every reduced Warmr query with ≤ 3 literals besides type literals, from the complete output `2026-12-24_warmr/raw/queries.json.gz` (2223), not the presence classes;
  - every Claudien clause kept in a fit family, with ≤ 2 body literals besides type literals (2535).
- **Roles** (`attach_measures.pl --roles` / `--clauses`) are computed on the first 8 parts of each fit family (80 parts).
  - A new option, `--limit=N`, prints `Id|>` for a candidate whose roles on a part exceed N inferences. That is the growth bound, here 2·10⁶.
  - A candidate over the limit on any part is dropped (1529 of them).
- **Role-level equivalence:** two candidates are the same feature if they partition the entities identically by binned role counts, floor(log2(1 + count)). The shortest one is kept. This leaves 1752 distinct candidates.
  - Example: `face_edge(F0,E0), convexity(E0,concave)` is role-equivalent to `adjacent(F0,F1,E0), convexity(E0,concave)` (concave edges per face). Warmr's presence classes had merged it with "has a concave edge".
- **Surrogate of the matcher** (fit families only, with their labels):
  - each entity's signature is its plain-description row, refined by the selected candidates' binned role counts;
  - two parts' similarity is the multiset Jaccard of their signatures, i.e. pairing identically described entities, without measurements;
  - the objective is family mAP + within-family ρ, the two terms the matcher is trained on.
- **Greedy forward selection**, all candidates evaluated at every step (9 ms per evaluation). Ties are broken by each candidate's objective as the only addition to the base.

### Results (`select/select.log`, `select/report.md`, `select/selection.json`)

- **Objective:** 1.204 (mAP 0.791, ρ 0.412) → 1.441 (mAP 0.929, ρ 0.512) after about 20 candidates: 13 Warmr patterns and 7 Claudien rules.
  - The first picks are coaxial/radius configurations, congruent coplanar faces, and same-area parallel faces.
  - Among the rules: a disjunctive rule on cylinder edges, and `ex_*` ("there is a …") rules.
- **Saturation:** after about 21 candidates, nothing changes the objective any more. The rest of the 100 are ordered by individual gain only.
- **Rediscovery fails.** None of the three face-context patterns (concave/convex/smooth edges per face), nor their role-level equivalents, is in the first 100.
  - Alone, the concave one ranks 225th of 1752.
  - A relative is picked at step 16: concave *circular* edges per face.
  - The hand-written face context gives the three counts *together*. Each count alone is a weak feature under this surrogate.

## 3. Popper on family targets (`relational/popper_families.py`, `popper/`)

The earlier Popper experiment learned the hand-written patterns. Using its output would bring them back through the supervision. Here the target is the family, the same supervision Claudien's rules have.

**Set-up:**
- For each fit family X, learn `fam(P)` true for X's parts and false for the other fit families' parts.
- Language: Warmr's and Claudien's (flattened constants, the face/edge relations, `equal_length`, `same_area`), plus `part_face(P,F)` and `part_edge(P,E)`.
- Bias: 6 variables, 6 body literals.
- Data: learned on 6 parts per family, tested on the other 14 per family.

**Predicate invention** (`enable_pi`) **hangs** in Popper 5's generator (git main) at hypothesis size 3, even with 4 variables and 4 literals, and ignores its timeout. Popper invents a predicate only when that shortens the program, and short single clauses already separate the families. So the runs are without invention (`--no-pi`).

| family | time | program | held-out P / R |
|---|---|---|---|
| hinge | 7 s | `part_face(P,F), perpendicular(F,G), smaller_radius(F,G)` | 1.00 / 1.00 |
| knob | 6 s | `part_face(P,F), adjacent(F,G,E), smaller_radius(G,F), congruent(G,H)` | 1.00 / 1.00 |
| lid | 6 s | `part_edge(P,E), adjacent(F,G,E), parallel(F,G), coplanar(F,H)` | 1.00 / 1.00 |
| profile | 57 s | `part_edge(P,E), convexity_convex(E), adjacent(F,G,E), coplanar(H,F), coplanar(G,I)` | 1.00 / 1.00 |
| pulley | 3 s | `part_face(P,F), smaller_radius(F,G), same_area(F,G)` | 1.00 / 1.00 |
| ribbed_plate | 5 s | `part_face(P,F), congruent(F,G), coplanar(F,H), coplanar(G,H)` | 0.88 / 1.00 |
| shaft | timeout | two clauses (radius chain on a convex face; a face between a plane and a convex face via a concave edge) | 1.00 / 0.93 |
| flange | timeout | `part_face(P,F), surface_cone(F), congruent(F,G)` (incomplete) | 1.00 / 0.36 |
| hole_plate | timeout | `part_face(P,F), side_convex(F), congruent(F,H), perpendicular(F,G)` (incomplete) | 1.00 / 0.36 |
| tube | timeout | none (no consistent program found) | |

- The programs become **10 patterns** (`popper/patterns.pl`), via `--patterns`: each clause with its part literals dropped.
- They are rare: 5837 role lines over all 440 parts.
- **Description + Popper roles** (with measures), fit → val, 3 seeds: **0.964 ± 0.000 / ρ 0.377 ± 0.000** (corrected; first 0.379). That is the description's mAP, and ρ slightly below the description's 0.389.
- Popper's minimal *discriminating* programs are the wrong kind of feature for within-family ranking. They are a few rare configurations that say "which family", not "how this part varies".

## 4. Scaling with the number of patterns (`scaling/`)

- **Curves:** nested prefixes (k = 5, 10, 20, 50, 100) of the role-aware selection, and of a random order over the 1752 distinct candidates (the floor; `random.Random(0)`).
- **Setting:** roles with measures on the plain description, fit → val.
- **Seeds:** role-aware with 3 seeds. Random with 1 seed: seeds differ by ≤ 0.004 in ρ, so the random curve's seeds 1–2 were dropped for time.

Corrected (first reported values in brackets):

| k | role-aware mAP | role-aware ρ | random mAP | random ρ |
|---|---|---|---|---|
| 0 (description) | 0.962 | 0.389 ± 0.002 | | |
| 5 | 0.964 ± 0.000 (0.964) | **0.414 ± 0.003** (0.406) | 0.960 | 0.370 |
| 10 | 0.958 ± 0.002 (0.963) | 0.399 ± 0.001 (0.394) | 0.960 | 0.373 |
| 20 | 0.924 ± 0.005 (0.964) | 0.403 ± 0.004 (0.393) | 0.964 (0.973) | 0.365 (0.370) |
| 50 | 0.923 ± 0.004 (0.964) | 0.404 ± 0.003 (0.348) | 0.963 (0.964) | **0.439** (0.414) |
| 100 | 0.934 ± 0.002 (0.964) | 0.393 ± 0.002 (0.368) | 0.917 (0.917) | 0.438 (0.397) |
| vocabulary (reference) | 0.964 | 0.462 ± 0.001 | | |

The mAP drop of the role-aware curve from k = 20 is pocket_plate alone (0.86 → 0.69–0.74).

**Diagnostic: counts only** (the same prefixes without the measurement columns, seed 0, corrected):

| k | mAP / ρ with measures | mAP / ρ counts only |
|---|---|---|
| 20 | 0.924 / 0.403 | 0.938 / 0.388 |
| 50 | 0.923 / 0.404 | 0.949 / 0.386 |

## Findings

1. **No mined configuration reaches the hand-written vocabulary on validation.** The closest are random k = 50 and 100 (ρ 0.439 and 0.438, one seed) and role-aware k = 5 (0.414), against 0.462. The hand-written lead is mostly collar (0.25 vs 0.13–0.23).
2. **ρ does not collapse with more patterns (corrected).** As first written, this finding said the role-aware curve fell below the description from k = 50; that was the role-column bug. Corrected, role-aware ρ stays at 0.39–0.41 for every k, and random ρ rises to 0.44 at k = 50–100. What does degrade is the role-aware curve's mAP from k = 20 (0.964 → 0.92–0.93), all in pocket_plate.
   - Measurement columns help: counts only give ρ 0.386–0.388 against 0.403–0.404.
   - The role-aware selection's later picks are the problem, not the number of patterns: random sets of the same size do not lose mAP (except random k = 100 in washer) and rank better.
3. **The role-aware selection beats random only at small k** (k ≤ 10: ρ +0.03). From k = 20 random is as good in ρ and better in mAP; at k = 50–100 it is clearly better in ρ (0.44 vs 0.40). The stand-in's ordering after its first few picks is worse than random.
4. **The surrogate is too coarse:**
   - exact signature equality cannot reward graded count agreement, which the matcher's log1p columns do;
   - 8 parts per family give little rank information;
   - it saturates at about 20 candidates.

   It does not rediscover the face context. Its single counts are weak alone, and the surrogate cannot see that the three together matter.
5. **Popper's family definitions don't help ranking** (ρ 0.379), and predicate invention could not be used (it hangs).
6. **The 4-family validation split is too small to rank methods reliably.** It reverses the test-split verdict on MDL-20 (that row was barely affected by the bug: one edge role).

## Diagnostics (2026-12-26, after the role-column fix; `diagnostics/`)

**A. Training-family against validation scores** (seed 0; `diagnostics/in_sample.py`, `in_sample.json`):

| model | fit mAP | fit ρ | val mAP | val ρ |
|---|---|---|---|---|
| plain description | 0.905 | 0.463 | 0.962 | 0.391 |
| vocabulary | 0.930 | 0.502 | 0.964 | 0.460 |
| role-aware k = 5 | 0.927 | 0.492 | 0.964 | 0.418 |
| role-aware k = 20 | **0.946** | 0.489 | **0.922** | 0.398 |
| role-aware k = 50 | 0.940 | 0.502 | 0.921 | 0.402 |
| role-aware k = 100 | 0.940 | 0.487 | 0.932 | 0.390 |
| random k = 50 | 0.916 | 0.502 | 0.963 | 0.439 |
| random k = 100 | 0.884 | 0.490 | 0.917 | 0.438 |

**B. What gives the vocabulary its ρ on validation** (fit → val):

| configuration | seeds | mAP | ρ | collar ρ |
|---|---|---|---|---|
| plain description | 3 | 0.962 | 0.389 ± 0.002 | 0.13 |
| + mined face-context unit as roles (w26, w27, w101; `diagnostics/face_context/`) | 3 | 0.964 | 0.401 ± 0.002 | 0.13 |
| + hand-written face context as roles (`diagnostics/handwritten_context/`) | 3 | 0.962 | 0.390 ± 0.002 | 0.13 |
| + hand-written patterns incl. face_context as its own instance (`val_reference/entities_patterns_s*`) | 3 | 0.964 | 0.462 ± 0.001 | 0.24–0.25 |
| + hand-written patterns **without** face_context (`diagnostics/patterns_no_context/`) | 2 | 0.964 | **0.479 ± 0.001** | 0.25 |
| vocabulary (face context on the surface row + hand-written patterns) | 3 | 0.964 | 0.462 ± 0.001 | 0.25 |

7. **The role-aware selection overfits the training families.** From k = 20 it has the highest mAP on the fit families (0.946) and the lowest on validation (0.92). The stand-in chose patterns with the fit families' labels, so it picks patterns that separate exactly those families. Random sets of the same size don't (fit 0.88–0.92, val 0.92–0.96). Fit ρ is 0.49–0.50 for every model: ρ differences only appear on unseen families.
8. **On validation, the vocabulary's ρ comes from the hand-written patterns, not from the face context.** The face context adds nothing, whether mined or hand-written, as roles or (in the vocabulary) on the surface row. The hand-written patterns (hole, boss, hole_end, fillet, bevel, coaxial, family, circular/linear pattern, plane_gap, shells, body; as instances with their measurements) give all of it. Without the face context they do even better (0.479). On the test families (2026-12-25_entities_split) the face context on the surface row did add (+0.018 mAP, +0.015 ρ), so its value depends on the families.
9. **So the face context was the wrong rediscovery target.** The right targets, for these families, are the hand-written structural patterns: what they describe (a hole with its radius and depth, a family of equal holes with its count and radius, the gap between parallel planes), and how they enter the matcher (as instances with measurements).

**C. Drop-one ablation of the hand-written patterns** (base: description + hand-written patterns without face_context, 0.964 / ρ 0.478; seed 0, fit → val; `diagnostics/drop_one/`, sources in `programs/`, runner `queue.sh`). `shells` does not occur in these families.

| dropped | ρ | collar | pocket_plate | u_channel | washer |
|---|---|---|---|---|---|
| none (base) | 0.478 | 0.25 | 0.48 | 0.67 | 0.52 |
| bevel, body, boss, coaxial, fillet, linear_pattern, family, circular_pattern (each) | 0.477–0.480 | 0.25 | 0.48 | 0.66–0.67 | 0.52 |
| hole | 0.475 | 0.25 | 0.47 | 0.66 | 0.51 |
| hole_end | 0.476 | 0.25 | 0.47 | 0.66 | 0.52 |
| **plane_gap** | **0.417** | 0.13 | 0.44 | 0.61 | 0.49 |
| *only plane_gap kept* (`only_plane_gap/`) | **0.461** | 0.27 | 0.45 | 0.61 | 0.51 |

mAP is 0.963–0.964 in every run.

10. **plane_gap carries the vocabulary's ρ lead on validation.** Dropping it costs 0.061, in every family; every other pattern costs ≤ 0.003. Description + plane_gap alone (0.461) equals the full vocabulary (0.462). The other patterns together add 0.017 on top of it.
11. **What plane_gap is:** for each direction of the part, the sorted distinct offsets of its parallel planes; each pair of *consecutive* offsets gives an instance with the gap (relative to the part size) as measurement, supported by the faces on both planes. These are the part's dimensions along its main directions (thicknesses, heights, step depths) — exactly what the design parameters change.
12. **Why the miners don't find it:** "consecutive" is an aggregate (sort the offsets, take neighbours; equivalently, *no* plane in between), and the gap is a measurement between two faces that need not be adjacent or even share an edge. Warmr's and Claudien's languages are conjunctive over the face–edge graph, without aggregates or negation, and the measurements attached to mined patterns are per-entity values, not differences between entities. So this is a **mining (language) problem, not a selection problem**: no selection over the current pools can pick it.

**D. Is the order (Hilbert's betweenness) needed?** (seed 0, fit → val)

| description + … | mAP | ρ |
|---|---|---|
| plane_gap (consecutive parallel planes) | 0.963 | 0.461 |
| all pairs of parallel plane carriers with their distance (`drop_one/programs/all_plane_pairs.pl`) | 0.967 | 0.460 |
| mined-language pattern `parallel(F0, F1), surface(F0, plane), surface(F1, plane)` as **instances** with parallel/2's separation (`diagnostics/mined_parallel/`) | 0.963 | **0.456** |

13. **The order is not needed here; the encoding is.** All pairs do as well as consecutive ones. A pattern Warmr's existing language expresses, with the separation measures.pl already attaches to parallel/2, gets nearly all of plane_gap's gain once it enters the matcher as instances. Entered as roles (per-face counts and mean values, as all mined patterns so far), the individual distances are averaged away.

**`between/3` implemented anyway** (optional, `--with between` in claudien.py, warmr.py and both verifiers):
- `relational/primitives.pl`: between(X, Y, Z), Y's plane strictly between X's and Z's, three distinct parallel planes (Hilbert's order lifted to planes via their common normal); symmetric in X and Z. measures.pl: no value of its own (the gaps are parallel/2's), symmetric/2 now takes an argument permutation.
- Miners: relation symmetry generalised from the hard-coded adjacent/3 to an argument permutation per relation (claudien.swap/variants; Warmr, entail, verifiers, attach_measures follow); head templates and the defined predicates of B generic for any arity.
- Checks: default language unchanged — B's definitions identical, Warmr on 28 parts gives the identical 840 queries as the committed code, both brute-force verifiers give the committed code's results. With between: verify_warmr (44 parts, 2 literals) and verify_claudien (u_channel, pocket_plate, 3 variables, body 2) report sound, complete, minimal. A collision of definition names found that way (constants on the two outer planes) was fixed (ex_between__1_…, __2_…).

## Next steps (proposed, not run)

- **Cross-validation over the 14 training families** (e.g. 7 folds of 2 families, or 4 folds) instead of one 4-family validation set. It costs about 4–7× per configuration and is needed before any further method choice.
- **The encoding question is open again.** The scaling argument for changing it (finding 2 as first written) was the bug. Whether role counts should decide pairing is still worth testing, but as one option among others, judged on the diagnostics below.
- **Diagnostics:** done; see above (findings 7–9).
- **A better surrogate:** the matcher's own similarity on a small fixed model (a few steps), or graded agreement (e.g. a kernel on log1p counts) instead of exact signatures. Selection by *sets* of roles per pattern (the face context is three counts of one pattern family) would also let the three-count face context score as a unit.

## Files

- **Code:**
  - `relational/role_select.py` (candidates, roles, select);
  - `relational/popper_families.py` (learning and `--patterns`);
  - `relational/attach_measures.pl` (`--limit=N`);
  - `simbench/families/data.py` (fit/val);
  - `relational/deeplog_sim.py` (`--train-split`);
  - `relational/select_matcher.py` (`--train-split`, `--eval-split`).
- **`val_reference/`:** desc, vocabulary and mdl20, 3 seeds each; `queue.sh`, `train_roles.py`.
- **`select/`:**
  - candidates (`cand_patterns.pl`, `cand_clauses.pl`, `candidates.json`);
  - roles (`roles_patterns.txt.gz`, `roles_clauses.txt.gz`, `roles_parts.json`);
  - `select.log`, `selection.json`, `report.md`.
- **`popper/`:** per family `{bk.pl.gz, exs.pl, bias.pl}`; `results.json`, `run.log`, `patterns.pl`, `patterns.json`, `roles.txt`, `entities_s0-2/`, `train.py`.
- **`scaling/`:**
  - `run_scaling.py`, `curves.json`, `roles_all.txt.gz` (the roles of both curves' candidates on all 440 parts);
  - `{role,random}_k*_s*/`, `role_counts_k{20,50}_s0/`;
  - `counts_only.py`, `queue.sh`, `train.log`.
  - The per-run roles.txt files were removed; they are prefixes of `roles_all.txt.gz` (see `subset`).
- **Summary:** `summarize.py` → `summary.json` (all validation rows, mean ± sd).
