# Encoding of a mined pattern, and grouped cross-validation (2026-12-26)

Steps 1-2 of the plan agreed on 12-26 (after 2026-12-26_role_selection, diagnostics A-D).

## Grouped 4-fold cross-validation (`relational/cross_validate.py`)

- `simbench/families/data.py`: `CV_FOLDS`. Fold 0 = the validation families (collar, pocket_plate, u_channel, washer); folds 1-3 = the other 10 training families, `random.Random(0).shuffle(sorted(...))`, cut 4/3/3:
  - fold 1: hinge, profile, ribbed_plate, shaft;
  - fold 2: hole_plate, knob, lid;
  - fold 3: flange, pulley, tube.
- Splits `cvK-fit` (train on the training families outside fold K) and `cvK-val` (evaluate on fold K), accepted by `deeplog_sim train --train-split` and `select_matcher --train-split / --eval-split`.
- `python -m relational.cross_validate --out DIR [--sources ...] [--roles R --role-measures] [--instances I]`: 4 trainings (select_matcher.run, the usual matcher options, 200 steps, seed 0); the score is per family (each training family is evaluated once), mean over the 14 families. Fold 0 reproduces the earlier fit → val runs exactly.
- The test families are not touched.

## The parallel-planes pattern under four encodings, cross-validated (`queue.sh`)

Pattern (mined language, Warmr's w1925): `parallel(F0, F1), surface(F0, plane), surface(F1, plane)`, with parallel/2's separation (measures.pl). Sources: plain description (`entities`) plus:
- `par_instances`: the pattern as instances (one row per pair, its separation);
- `par_roles_mean`: as roles, per face log(1 + instances) and the mean separation (the encoding of all mined patterns so far);
- `par_roles_stats`: as roles with the separations' minimum, median and maximum (`attach_measures.pl --role-stats`, new);
- `plane_gap`: the hand-written plane_gap (consecutive parallel plane carriers, the gap) as instances, the reference.

Within-family rank ρ per family (mean over the 14 at the bottom; mAP is 0.933-0.942 for all):

| family | description | vocabulary | plane_gap | par_instances | par_roles_mean | par_roles_stats |
|---|---|---|---|---|---|---|
| collar | 0.133 | 0.239 | 0.269 | 0.249 | 0.273 | 0.266 |
| flange | 0.380 | 0.405 | 0.436 | 0.431 | 0.407 | 0.406 |
| hinge | 0.535 | 0.528 | 0.521 | 0.522 | 0.508 | 0.497 |
| hole_plate | 0.551 | 0.536 | 0.565 | 0.563 | 0.560 | 0.561 |
| knob | 0.418 | 0.429 | 0.417 | 0.418 | 0.416 | 0.415 |
| lid | 0.344 | 0.455 | 0.374 | 0.351 | 0.317 | 0.310 |
| pocket_plate | 0.400 | 0.482 | 0.445 | 0.436 | 0.388 | 0.418 |
| profile | 0.487 | 0.560 | 0.500 | 0.537 | 0.561 | 0.566 |
| pulley | 0.398 | 0.412 | 0.468 | 0.440 | 0.448 | 0.453 |
| ribbed_plate | 0.381 | 0.471 | 0.417 | 0.448 | 0.455 | 0.476 |
| shaft | 0.552 | 0.649 | 0.622 | 0.443 | 0.445 | 0.462 |
| tube | 0.486 | 0.545 | 0.483 | 0.483 | 0.544 | 0.542 |
| u_channel | 0.563 | 0.602 | 0.615 | 0.627 | 0.674 | 0.704 |
| washer | 0.467 | 0.518 | 0.514 | 0.513 | 0.526 | 0.524 |
| **mean ρ** | **0.435** | **0.488** | **0.475** | **0.461** | **0.466** | **0.471** |
| mean mAP | 0.938 | 0.942 | 0.933 | 0.939 | 0.940 | 0.940 |

Per fold (ρ): description 0.391 / 0.489 / 0.438 / 0.421; vocabulary 0.460 / 0.552 / 0.474 / 0.454; plane_gap 0.461 / 0.515 / 0.452 / 0.462; par_roles_stats 0.478 / 0.500 / 0.428 / 0.467.

## Findings

1. **Roles are not the problem; roles with a summary of the distribution are the best encoding of this pattern.** par_roles_stats 0.471 > par_roles_mean 0.466 > par_instances 0.461, against the description's 0.435. The earlier guess (2026-12-26_role_selection, finding 13: "as roles the individual distances are averaged away") was wrong: the single fit → val run (instances 0.456) had misled. Decision: mined patterns enter as roles with `--role-stats` (minimum, median, maximum per value: a fixed, generic summary of the distribution).
2. **The nested match is deferred.** The plan's gate: build it if a summary recovers most of the gap. The summary reaches 0.471 against the hand-written plane_gap's 0.475 on this pattern; the headroom a nested match could still add on it is small. It stays the principled option for later if multi-valued patterns need it.
3. **The vocabulary's lead is not one pattern across folds.** On fold 0 plane_gap carried all of it (drop-one ablation); cross-validated, plane_gap reaches 0.475 of the vocabulary's 0.488, and families differ: lid (+0.11 for the vocabulary over the description) and pocket_plate gain from something else; shaft gains as much from plane_gap (0.622) as from the vocabulary, but not from the face-level mined pattern (0.44-0.46, below the description). So one validation split was too narrow for the ablation's conclusion, as feared.
4. **Shaft: carrier level and order matter.** plane_gap (whole plane carriers, consecutive only) gives shaft 0.622; every face-level parallel-pair encoding loses against the description (0.552). A shaft has many coplanar annular faces and step faces along its axis; pairing every face with every parallel face mixes all step lengths, consecutive carriers give the steps themselves. This is where Hilbert's order (between/3, implemented 12-26, optional) and carrier-level patterns could matter (plan step 5).
5. **Cross-validation is needed**: fold-level ρ varies by up to 0.1 between folds for one configuration, and the ranking of configurations changes between folds (par_roles_stats is best on fold 0, below the description on fold 2).

## Step 5: order relations, and the primitive relations as roles (no mining, no selection)

After the selection result (2026-12-26_matcher_select: a pattern's usefulness does not transfer between families, so selecting single patterns by their effect cannot generalise), the question became which *kinds* of description generalise.

**New relation `consecutive/2`** (`relational/primitives.pl`): two faces on distinct parallel planes with no plane of the part between them, the neighbour relation of Hilbert's order (between/3), as adjacent/3 is the neighbour relation of the topology. measures.pl: separation (as parallel/2); symmetric. In the miners' language with `--with consecutive` (claudien.EXTRA_REL); brute-force verifiers pass with `--with between,consecutive` (verify_claudien on u_channel/pocket_plate, 3 variables, body 2; verify_warmr on 44 parts, 2 literals).

**Configurations** (all roles with `--role-stats`, counts as structure, plain description underneath):
- `cons_roles_stats`: the one-literal pattern consecutive(F0, F1);
- `par_cons_roles_stats`: parallel planar faces + consecutive;
- `primitives_roles_stats`: **every geometric relation of the language as a one-literal pattern** (`primitives/patterns.pl`: coaxial, parallel, perpendicular, coplanar, concentric, congruent, same_radius, smaller_radius, same_area, between, consecutive; equal_length dropped, over the inference limit on 12 parts). No mining, no selection, nothing hand-combined.

| family | description | vocabulary | hw_patterns | par_roles_stats | cons_roles_stats | par_cons_roles_stats | primitives_roles_stats |
|---|---|---|---|---|---|---|---|
| collar | 0.133 | 0.239 | 0.246 | 0.266 | 0.279 | 0.271 | 0.189 |
| flange | 0.380 | 0.405 | 0.388 | 0.406 | 0.400 | 0.404 | 0.388 |
| hinge | 0.535 | 0.528 | 0.530 | 0.497 | 0.498 | 0.486 | 0.427 |
| hole_plate | 0.551 | 0.536 | 0.572 | 0.561 | 0.559 | 0.560 | 0.538 |
| knob | 0.418 | 0.429 | 0.432 | 0.415 | 0.396 | 0.410 | 0.425 |
| lid | 0.344 | 0.455 | 0.444 | 0.310 | 0.342 | 0.341 | 0.422 |
| pocket_plate | 0.400 | 0.482 | 0.483 | 0.418 | 0.467 | 0.449 | 0.425 |
| profile | 0.487 | 0.560 | 0.519 | 0.566 | 0.573 | 0.575 | 0.567 |
| pulley | 0.398 | 0.412 | 0.391 | 0.453 | 0.459 | 0.452 | 0.613 |
| ribbed_plate | 0.381 | 0.471 | 0.421 | 0.476 | 0.408 | 0.504 | 0.494 |
| shaft | 0.552 | 0.649 | 0.699 | 0.462 | 0.612 | 0.477 | 0.466 |
| tube | 0.486 | 0.545 | 0.543 | 0.542 | 0.538 | 0.538 | 0.543 |
| u_channel | 0.563 | 0.602 | 0.667 | 0.704 | 0.563 | 0.702 | 0.707 |
| washer | 0.467 | 0.518 | 0.515 | 0.524 | 0.522 | 0.524 | 0.545 |
| **mean ρ** | **0.435** | **0.488** | **0.489** | **0.471** | **0.473** | **0.478** | **0.482** |
| mean mAP | 0.938 | 0.942 | 0.938 | 0.940 | 0.943 | 0.943 | 0.938 |

Per fold (ρ): primitives 0.466 / 0.488 / 0.462 / 0.515; vocabulary 0.460 / 0.552 / 0.474 / 0.454; par_cons 0.486 / 0.510 / 0.437 / 0.465.

**Role counts as measurements instead of structure** (`deeplog_sim --role-counts-measured`, new): primitives 0.462 (vs 0.482), par_cons 0.468 (vs 0.478). Counts stay structure.

**Ablation of the hand-written patterns, cross-validated** (without face context; `queue_ablation.sh`): all 0.489; without plane_gap 0.455; without hole + hole_end 0.486; without coaxial 0.489. without family + circular_pattern + linear_pattern 0.491.

### Findings (step 5)

6. **The primitive relations of the language, each as a role with the distribution of its measurement, reach the vocabulary's level without any hand-written pattern, mining or selection:** ρ 0.482 against the vocabulary's 0.488 and the hand-written patterns' 0.489 (description 0.435); better than the vocabulary in 6 of 14 families; per-family differences vary a lot (sd 0.09), so the gap of 0.006 is within noise. This is the most principled configuration so far: what is fixed in advance is only the language (geometric relations, Hilbert's order) and the encoding (roles: per entity, how often it takes part in each relation, and the minimum/median/maximum of the relation's quantity).
7. **consecutive/2 recovers shaft** (0.612; parallel pairs 0.462, plane_gap 0.622): order matters where a part's planes form a sequence. But combined with other relations shaft falls back (par_cons 0.477, primitives 0.466). It is not parallel/2 alone: without parallel (primitives_no_parallel) shaft stays at 0.463. An untrained diagnostic on shaft's 20 parts (description 0.490, consecutive alone 0.552) shows two relations that each undo consecutive's gain when added to it: between/3 (0.425) and parallel/2 (0.462); the others leave it (0.54-0.56). Both have role counts that grow with the number of planes in a sequence (how many planes lie between, how many are parallel), which is a design parameter of a shaft (its number of steps): as structure, such counts split the pairing of corresponding faces between shafts with different step counts. This is the earlier concern about counts that scale with the design, now located; a principled fix (counts relative to the part, or order positions instead of counts) is open. The interplay of role counts in the pairing is the open encoding issue (making them measurements is worse overall).
8. **Of the hand-written patterns only plane_gap matters across folds** (−0.034 without it); holes, coaxial, the repetition patterns: ≤ 0.003 each.

### Second seed and one exploratory variant

| configuration | ρ seed 0 | ρ seed 1 | mean |
|---|---|---|---|
| vocabulary | 0.488 | 0.489 | 0.488 |
| primitives (all relations) | 0.482 | 0.475 | 0.479 |
| primitives without parallel/2 (`primitives_no_parallel`) | 0.487 | 0.486 | 0.486 |

Seeds differ by up to 0.007 here (more than on the single split). Dropping parallel/2 was tried *after* seeing these folds (to test the shaft hypothesis, which it refuted); its 0.486 is therefore an exploratory number chosen on the evaluation families, not a validated improvement. In Hilbert's foundations parallelism is a defined notion rather than a primitive (incidence, order, congruence are), which would be the principled argument for leaving it out, but that argument came after the result.

### Option D (presence as structure, count as measurement): see presence/README.md

Untrained screen: presence is mean-neutral (0.461 vs count 0.467) and does **not** recover shaft. The cause is not the counts but **global** quantities: parallel's median/maximum separation and between/3 (in any encoding); nearest separations and consecutive are harmless. Removing the global quantities helps shaft, hinge, collar and costs u_channel, pulley, profile: no mean gain.

### Nested match of the value lists: see nested/README.md

Exact best non-crossing alignment of each role's value lists (attach_measures/deeplog_sim --role-values), learned through the matcher's own factors. CV ρ 0.479, the same as the min/median/max summary (0.479 over two seeds), mAP 0.930 vs 0.938, ~6× slower. Hinge +0.09, knob +0.04, pulley −0.10; shaft unchanged (0.468). The summary stays.
