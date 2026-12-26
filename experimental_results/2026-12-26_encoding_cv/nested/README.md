# Nested match of role value lists — method, checks, untrained screen (CV: see below)

Motivation (presence/README.md): shaft loses through *global* quantities, e.g. parallel's median/maximum separation, which jump when a step is added. A summary (min/median/max) of a face's separations to its parallel faces changes as a whole; matching the lists value by value would pair the shared gaps and charge only the extra ones.

## Method

- `attach_measures.pl --roles --role-values`: per role and entity, every instance's values (one row per instance, rows sorted on the first value; a field per value column, joined by ';'). `roles_values.txt`: the primitives patterns (equal_length dropped, as for roles_no_eqlen.txt) over all 440 parts.
- `deeplog_sim --role-values` (with --role-measures; stored in the model): each distinct list is stored once (`Parts.lists`), and the row holds a placeholder value per column with its id (identical lists, identical rows, so orbits stay right). In the size term these columns are replaced by `nested_size`: the best non-crossing alignment of the two lists,
  - an aligned pair of values weighs the columns' unify factors, Π_c λ_c + (1 − λ_c) exp(−d_c² / 2σ_c²) (the same factor, with the same learned λ, σ per column, as any value);
  - a value left without partner weighs the factors' floor Π_c λ_c: a value unlike any other;
  - identical lists weigh 1; a list one value longer than an otherwise identical one weighs λ. The count difference is charged here; the count column itself stays structure (as in the summary encoding, so the comparison isolates the summary vs the list).
- Exact dynamic programming, vectorised over all row pairs: a loop over the first list's rows, each step a cumulative maximum over the second's; differentiable (training learns λ, σ through it). Verified against brute-force optimal partial matching (crossing allowed) on random 2-value lists: max error 2e-15.
- Lists agree with the summary file: same role lines and counts, list length = count, and min/median/max computed from the lists equal roles_no_eqlen.txt everywhere.

## Untrained screen (screen.txt, screen.json)

| | stats (min/median/max) | nested |
|---|---|---|
| mean ρ, 14 families | 0.467 | 0.449 |
| shaft | 0.487 | 0.477 |

Untrained the nested match is harsher than the summary (λ = 0.5: every unaligned value halves the factor, and lists run to 54 values, against 3 factors per value for the summary), so many pairs hit the size floor; λ is learned, so the CV is the test. Similarity on the 280 training parts: 125 s against 21 s.

## Cross-validation (nested_cv/, seed 0; nested/queue.sh)

| family | description | vocabulary | stats s0 | stats s1 | nested | nested − stats (mean of seeds) |
|---|---|---|---|---|---|---|
| collar | 0.133 | 0.239 | 0.189 | 0.171 | 0.194 | +0.014 |
| flange | 0.380 | 0.405 | 0.388 | 0.391 | 0.396 | +0.007 |
| hinge | 0.535 | 0.528 | 0.427 | 0.433 | 0.521 | +0.090 |
| hole_plate | 0.551 | 0.536 | 0.538 | 0.529 | 0.530 | -0.004 |
| knob | 0.418 | 0.429 | 0.425 | 0.425 | 0.461 | +0.035 |
| lid | 0.344 | 0.455 | 0.422 | 0.416 | 0.421 | +0.003 |
| pocket_plate | 0.400 | 0.482 | 0.425 | 0.411 | 0.427 | +0.009 |
| profile | 0.487 | 0.560 | 0.567 | 0.545 | 0.556 | +0.000 |
| pulley | 0.398 | 0.412 | 0.613 | 0.611 | 0.514 | -0.098 |
| ribbed_plate | 0.381 | 0.471 | 0.494 | 0.495 | 0.471 | -0.023 |
| shaft | 0.552 | 0.649 | 0.466 | 0.438 | 0.468 | +0.016 |
| tube | 0.486 | 0.545 | 0.543 | 0.542 | 0.533 | -0.010 |
| u_channel | 0.563 | 0.602 | 0.707 | 0.690 | 0.686 | -0.013 |
| washer | 0.467 | 0.518 | 0.545 | 0.551 | 0.526 | -0.022 |
| **mean ρ** | **0.435** | **0.488** | **0.482** | **0.475** | **0.479** | +0.000 |
| mean mAP | 0.938 | 0.942 | 0.938 | 0.939 | 0.930 | |

Nested better than the summary in 8 of 14 families (differences against the mean of the summary's two seeds; sd 0.039; the summary's own seed-to-seed difference is up to 0.03 per family).

## Findings

1. **No mean gain:** ρ 0.479, the same as the summary (0.482 / 0.475 over two seeds); mAP slightly lower (0.930 against 0.938, all of it in fold 3: flange/pulley/tube 0.733 against 0.767). At about 6× the cost (training ~80 min per fold).
2. **Shaft is not recovered** (0.468 against 0.466 / 0.438): consistent with the screen in presence/, where between/3 (no values, so untouched by the nested match) hurts shaft in every encoding.
3. **Family-specific again:** hinge +0.09 (to the description's level) and knob +0.035; pulley −0.10 (its gain from the summary halves), ribbed_plate, washer −0.02. Where the summary's three numbers capture what matters (pulley: the spread of its coaxial radii and separations), a value-by-value match charging every unaligned value is harsher; where the lists' shared part matters (hinge), it helps.
4. Conclusion for the encoding: the nested match is a sound, exact and learnable comparison, but on these families it does not beat the summary on the mean; the summary stays the encoding (simpler, faster, same accuracy). Implementation kept (`--role-values` in attach_measures.pl and deeplog_sim) for later use.
