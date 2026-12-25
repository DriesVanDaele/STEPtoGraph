# Pattern selection: harness, submodular selection, grouping + lasso (2026-12-25)

Follows [2026-12-24_pattern_filtering](../2026-12-24_pattern_filtering/README.md), the
label-free steps.

**Question.** Which method picks a small, readable set of Warmr classes that works for
similarity? The candidates:
- greedy MDL (from 2026-12-24_warmr);
- submodular coverage;
- near-duplicate grouping followed by L1 / stability selection.

Each is judged in one harness, by presence alone and by the DeepLog matcher with the
patterns' measurements.

## Modules

- `relational/select_eval.py`: the harness. A selector sees only the training parts
  (features, family labels, design distances, query code lengths). It returns a ranking,
  and optionally a natural size. Two protocols:
  - **parts**: 5 folds over parts, all 22 families, as rank_patterns;
  - **families**: the benchmark split. Selection is on the 14 train families;
    evaluation is among the 160 parts of the 8 held-out families.

  Metrics at budgets k: 1-NN accuracy (parts only), family mAP and P@1 (with
  simbench's tie rule), and within-family Spearman ρ against design distance. The
  similarity is Jaccard over the chosen classes' presence.
- `relational/select_baselines.py`: random, ig (one class at a time), mdl (greedy
  two-part MDL, vectorised; it picks the same classes as rank_patterns.greedy_mdl), all.
- `relational/select_submodular.py`: greedy maximisation (within 1 − 1/e of the
  optimum):
  - **fl**: facility location over class Jaccard; uses no labels;
  - **pairs**: coverage of pairs of parts from different families, 1 − 2^−n per pair;
  - **triples**: coverage of within-family design order (a, b, c) with
    d(a,b) < d(a,c), served by a class with x_a = x_b ≠ x_c;
  - **cover**: pairs + triples.

  The pair and triple gains were checked against brute force.
- `relational/group_duplicates.py`: a pattern-set step that uses no labels. It groups
  classes by complete linkage on Jaccard over parts. At t = 0.95, 3068 classes become
  1906 groups. Every member is within t of every other, so the member kept is the one
  with the shortest query code (medoid as tie-break).
  Output: `../2026-12-24_pattern_filtering/3_group_duplicates.{json.gz,md}`.
- `relational/select_lasso.py`: stability selection (Meinshausen & Bühlmann 2010) over
  L1 logistic neighbourhood selection of the family label. One vs rest (liblinear),
  50 half-subsamples, 10 penalties; natural size π ≥ 0.6, with the E[V] bound logged.
  liblinear is deprecated in sklearn 1.10; multinomial newton-cd is 20× slower here.
- `relational/select_matcher.py`: the matcher stage.
  1. Write the selection as `pattern(cI, Body)`.
  2. Run `attach_measures.pl` over all 440 parts.
  3. Train DeepLog with the `match_best` options plus the instances (`--mode add`:
     with patterns.pl's patterns; `--mode only`: the selection alone).
  4. Score the 8 test families.

  For this, `relational/deeplog_sim.py` gained `--instances` / `--no-base`:
  - attached patterns become pattern types;
  - `*N` lines enter orbits as N copies;
  - an undefined measurement (`none`) gets value 0 and a type of its own.

## Results

### Presence only (Jaccard over chosen classes), families protocol: 8 held-out families

| selector (pool) | k=5 | k=10 | k=20 | k=50 | k=100 | natural |
|---|---|---|---|---|---|---|
| random | 0.304 | 0.377 | 0.485 | 0.700 | 0.748 | |
| ig | 0.426 | 0.465 | 0.714 | 0.647 | 0.755 | |
| mdl | **0.592** | 0.698 | **0.807** | 0.820 | 0.776 | 0.600 (6) |
| fl (no labels) | 0.395 | 0.535 | 0.654 | 0.749 | 0.762 | |
| pairs | 0.480 | **0.803** | 0.801 | 0.797 | 0.799 | |
| triples | 0.297 | 0.308 | 0.699 | 0.796 | 0.843 | |
| cover | 0.484 | 0.601 | 0.754 | 0.812 | **0.861** | |
| lasso (3068) | 0.297 | 0.341 | 0.601 | 0.772 | 0.793 | 0.797 (139) |
| lasso (grouped 1906) | 0.348 | 0.631 | 0.724 | 0.787 | 0.805 | 0.795 (81) |
| all 3068 / all 1906 grouped | | | | | | 0.815 / 0.821 |

Values are family mAP. P@1 reaches 1.000 at k = 10 for pairs and at k = 20 for mdl.
Rank ρ stays between 0.28 and 0.30 for every selector from k ≈ 20 on: presence cannot
order designs within a family. Full tables, including the parts protocol, are in
`selectors/report.md`, `grouped/report.md` and `lasso_ungrouped/report.md`.

### DeepLog matcher with the patterns' measurements (families test split, seed 0, 200 steps)

| patterns | mAP | P@1 | rank ρ |
|---|---|---|---|
| patterns.pl only (base; reproduces match_best_s0) | 0.962 | 1.000 | 0.462 |
| mdl 6, alone | 0.771 | 0.915 | 0.376 |
| mdl 6 + base | 0.963 | 1.000 | 0.468 |
| mdl 20, alone | 0.830 | 1.000 | 0.420 |
| mdl 20 + base | 0.951 | 1.000 | 0.467 |
| pairs 20, alone | **0.858** | 0.994 | 0.422 |
| cover 20, alone | not run: attaching would take > 2 h (instance growth, below) | | |
| reference: UV-Net / BRepNet-feat | 0.851 / 0.870 | | 0.270 / 0.318 |

**Note (later the same day):** the "alone" rows above also leave out the plain face/edge description, which used to come from patterns.pl. See [2026-12-25_entities_split](../2026-12-25_entities_split/README.md) for the fair comparison on a shared description.

## Findings

1. **Submodular selection handles near-duplicates by itself.** On the grouped pool, fl,
   pairs and cover give the same numbers within noise. Grouping matters for **lasso**:
   on the ungrouped pool it spends its top ranks on near-copies (k = 20: mAP 0.601 vs
   0.724 grouped; parts accuracy 0.598 vs 0.834). Its natural set is also 40% larger
   for the same result (139 picks covering only 88 groups, vs 81).
   The mechanism I predicted, copies splitting a selection probability and all falling
   below the threshold, did not occur. Within a subsample, near-copies usually have
   identical columns, and L1 picks the same one every time. The cost of copies is
   redundancy, not dilution.
2. **Small sets suffice for presence.** 10–20 classes (pairs at 10, mdl at 20) match
   all 3068 classes on unseen families. cover is best at about 100 (0.861, above the
   full pool's 0.815). The extra classes in the full pool add noise to an unweighted
   Jaccard.
3. **Measurements carry the within-family signal.** The same 6 mdl classes give
   ρ 0.181 by presence and 0.376 in the matcher. With 20 they reach 0.420, against
   0.462 for the full hand-written pattern set and 0.27–0.32 for UV-Net and BRepNet.
   pairs' 20 do as well on ρ (0.422) and better on mAP (0.858 vs 0.830).
   As an addition to patterns.pl they change little: +0.006 ρ for 6, −0.011 mAP for
   20. Both are within about the seed spread of 0.004–0.01, and a single seed was
   run.
4. **Instance growth is a practical selection criterion, not just a theoretical one.**
   Of cover's first 20 classes, 6 chain `smaller_radius` two or more times. One example
   is `parallel(F0,F1), smaller_radius(F0,F2), smaller_radius(F1,F2),
   smaller_radius(F3,F0), smaller_radius(F3,F1)`, which is O(n⁴) in the number of
   cylinders. Attaching them reached 98 of 440 parts in 30 min, so the run was
   stopped. mdl's 20 classes attach in 20 s; the largest are c76 with 90k instances
   and c379 with 71k. pairs' 20 attach in 314 s, but four of them have more than 350k
   instances each, up to c475 with 1.06M. `smaller_radius`, a dense order like the excluded `smaller_area`
   and `shorter`, is the main source.
   Instance count therefore has to enter selection as a cost: per class, the count on
   a sample of large parts, under a time limit. This is the criterion planned in
   2026-12-24_warmr.

## Not done / next

- Instance-growth cost in the selectors, then rerun cover in the matcher.
- A second and third seed for the matcher runs; the differences in "+ base" are
  within noise.
- The families protocol has a single split (8 test families), so its numbers move by
  a few hundredths between neighbouring k.

## Reproduce

```
P=experimental_results/2026-12-24_pattern_filtering; D=experimental_results/2026-12-25_pattern_selection
python -m relational.group_duplicates $P/1_tautologies.json.gz $P/3_group_duplicates.json.gz --min-jaccard 0.95
python -m relational.select_eval $P/1_tautologies.json.gz --selectors random,ig,mdl,fl,pairs,triples,cover,all --out $D/selectors
python -m relational.select_eval $P/3_group_duplicates.json.gz --selectors random,mdl,fl,pairs,cover,lasso,all --out $D/grouped
python -m relational.select_eval $P/1_tautologies.json.gz --selectors lasso --out $D/lasso_ungrouped
python -m relational.select_matcher --base --out $D/matcher/base
python -m relational.select_matcher $D/baselines/selection_mdl.json [--k 20] --mode only|add --out $D/matcher/mdl6_only
```

Timing: harness 20–40 min per run (mdl forced to 200 steps, triples and cover the
slowest); matcher 5–13 min per training, longer when run alongside the harness.
`baselines/` is the first harness run (random, ig, mdl, all), identical to those rows in
`selectors/`.
