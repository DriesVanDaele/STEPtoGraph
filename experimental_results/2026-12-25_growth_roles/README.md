# Instance growth as a filter, and mined patterns as roles of faces and edges (2026-12-25)

Follows [2026-12-25_entities_split](../2026-12-25_entities_split/README.md). There, mined
patterns added to the plain face/edge description raised within-family ranking (ρ) as
much as the hand-written ones, but lowered family mAP (0.939 to 0.916–0.923). The loss
was in gear and housing, through patterns with 10⁵–10⁶ instances.

The user asked for two things:
1. instance growth as a selection criterion;
2. mined patterns that refine the description of faces (and edges), as the
   hand-written face context does, instead of being separate instances.

## (1) `relational/filter_growth.py`: instances at most the part's entities

A label-free pattern-set step. Per class, it takes the representative query (the
shortest code, as the selectors use) and counts its instances on the largest part of
each family (22 parts). It uses `attach_measures.pl --count=LIMIT`, which counts
instances as the matcher sees them (distinct entities, one per automorphism orbit)
under a deterministic inference limit of 20M per query and part. The class is kept if,
on every sampled part, instances ≤ max-ratio × (faces + edges).

The bound of 1 means a pattern may describe each entity about once, not every tuple of
entities. Superlinear patterns fail it: chained `smaller_radius`, `equal_length` among a
gear's edges, coplanar or congruent pairs. So do linear patterns with a large constant,
which is why bound 10 was run as well. The counts are stored
(`4_growth_counts.json`) and can be re-thresholded without recounting (`--counts`).

| bound | classes kept (of 3068) | over the inference limit | groups (Jaccard ≥ 0.95) |
|---|---|---|---|
| 1 | 714 | 439 | 579 |
| 10 | 1663 | 439 | 1223 |

The median class has 3.9 instances per entity on its family's largest part; 10% have
over 100; the maximum is 1541. Counting took 15 min (6 processes). Files:
`../2026-12-24_pattern_filtering/4_growth{,_r10}.{json.gz,md}`,
`5_group{,_r10}.json.gz`.

**Presence harness, families protocol, mAP** (`select_r1/`, `select_r10/`; unfiltered
values from 2026-12-25_pattern_selection):

| selector | k=10 | k=20 | k=50 | all |
|---|---|---|---|---|
| mdl: unfiltered / bound 10 / bound 1 | 0.698 / 0.687 / 0.705 | 0.807 / 0.808 / 0.741 | 0.820 / 0.824 / 0.768 | 0.815 / 0.807 / 0.788 |
| pairs | 0.803 / 0.726 / 0.681 | 0.801 / 0.785 / 0.738 | 0.797 / 0.778 / 0.786 | |
| cover | 0.601 / 0.701 / 0.648 | 0.754 / 0.699 / 0.775 | 0.812 / 0.804 / 0.813 | |

By presence alone, bound 1 costs a few hundredths at small k, and bound 10 costs
nothing. The whole pool keeps its value: 579 groups give 0.788, against 0.815 for 3068
classes.

## (2) Roles: patterns describe the entities the matcher aligns

`attach_measures.pl --roles` gives, per pattern, role and entity, the number of
instances in which the face or edge plays that role. A role is a variable up to the
pattern's automorphisms: in `parallel(F0, F1)` both faces play one role. This is what
the hand-written face context is: its counts are instances of `face_edge(F, E),
convexity(E, c)` with the face in role F.

`deeplog_sim --roles FILE` appends, to every face's `surface` instance and every edge's
`adjacency` instance, one value per role of its type: log(1 + count), as structure. The
role counts thus take part in deciding which faces and edges pair, and through the
joint matching, the edges follow the faces. Edge roles are needed because some patterns
have no face variable at all, for example `convexity(E0, concave), equal_length(E0, E1)`.

`select_matcher --refine`:
- `single`: only patterns with one face variable become roles (101 of the 3068
  classes, 3 of mdl's 20, 1 of pairs');
- `all`: every selected pattern becomes roles, and there are no separate instances.

Both checks passed:
- `--count` equals the attached instance counts for all patterns on the test parts;
- the role counts per pattern sum to instances × variables per role.

## Matcher results

All runs on the plain description (`--sources entities`): seed 0, 200 steps, the 8
held-out families, k = 20.

> **Corrected 2026-12-26 (role-column bug; see `../2026-12-26_role_selection/README.md`).** The
> role models whose test families had a different set of roles than the training families were
> evaluated with shifted columns: cover, bound 1 (46+17 roles in training, 35+16 on test) and
> pairs, bound 1 (38+19 vs 30+19). Their rows below are corrected (earlier numbers in brackets
> and in each result.json under `before_role_column_fix`); all other role rows had identical
> role lists and are unaffected.

| selection | patterns as | mAP | P@1 | rank ρ |
|---|---|---|---|---|
| none: description only | – | 0.939 | 1.000 | 0.418 |
| hand-written (context as own instance) | instances | 0.944 | 0.988 | 0.444 |
| hand-written, context on the faces (old base) | – | **0.962** | 1.000 | **0.462** |
| mdl, unfiltered | instances | 0.916 | 0.994 | 0.443 |
| mdl, unfiltered | roles (all) | **0.958** | 0.994 | 0.436 |
| mdl, unfiltered | roles for single-face patterns, rest instances | 0.917 | 1.000 | **0.451** |
| pairs, unfiltered | instances | 0.923 | 0.994 | 0.442 |
| pairs, unfiltered | roles (all) | 0.943 | 0.994 | 0.434 |
| mdl, bound 1 | instances | 0.933 | 0.994 | 0.440 |
| mdl, bound 1 | roles (all) | 0.943 | 1.000 | 0.426 |
| pairs, bound 1 | instances | 0.934 | 0.994 | 0.441 |
| pairs, bound 1 | roles (all) | 0.957 (0.926) | 0.994 | 0.437 |
| cover, bound 1 | instances | 0.940 | 0.994 | 0.442 |
| cover, bound 1 | roles (all) | 0.947 (0.935) | 0.994 | 0.438 |

Time: attaching cover's 20 took 66 s after the filter, against more than 2 h unfiltered
(stopped). Roles took 4–350 s; pairs' unfiltered 20 were the slowest. Training took
3.5–17 min.

## Findings

1. **The growth filter removes the cost of mined instances.** As instances on the
   description, filtered selections reach mAP 0.933–0.940, against 0.916–0.923
   unfiltered, with ρ unchanged at 0.440–0.442. They are then level with the
   hand-written patterns as instances (0.944 / 0.444). Selections that could not be
   used before (cover) now attach in a minute. By presence it costs little at bound 1
   and nothing at bound 10.
2. **Roles neutralise huge patterns.** On unfiltered selections, roles bring mAP from
   0.916 to 0.958 (mdl) and from 0.923 to 0.943 (pairs). A pattern with 10⁵ instances
   becomes a log count on each face instead of 10⁵ rows in the matching. On filtered
   selections, corrected for the role-column bug, roles give a higher mAP than
   instances (pairs 0.957 vs 0.934, cover 0.947 vs 0.940; mdl 0.943 vs 0.933).
3. **Roles cost a little within-family ranking** (ρ 0.426–0.439 against 0.440–0.443 as
   instances). Role counts carry no measurements, while instances carry radius ratios,
   separations and angles. The mixed variant (only single-face patterns as roles, the
   rest as instances) has the best ρ of any description-based run (0.451), with mAP at
   instance level.
4. **No mined variant reaches the old base (0.962 / 0.462).** The best mAP (0.958,
   unfiltered mdl as roles) and the best ρ (0.451, single) each come close, but not in
   one run. As before, putting the hand-written context on the faces is worth as much
   as all patterns together.

All differences between mined variants are 0.01–0.03, from one seed and 8 test
families, where match_best's seed spread was ≤ 0.004 and per-family mAP moves by up to
0.1 in gear, housing and l_bracket. Read the table as: filtered or roles ≈ hand-written
patterns > unfiltered instances. The finer order is not established.

## Follow-up: roles with measurements, and three seeds (2026-12-25, later)

**Role measurements.** `attach_measures.pl --roles` now also writes, per role and entity, the mean
of each of the pattern's values over the instances in which the entity plays the role:
`Id:rK|N|mean...|@entity`. Each instance is read with the entity at the role's own variable,
averaged over the automorphisms that put it there, so the variables' names don't matter.
The counts are unchanged (identical on gear_00, 461 lines). `deeplog_sim --role-measures` and
`select_matcher --role-measures` append the means to the entity's surface or adjacency instance as
measurements, charged in the size term like an instance's measurements. Where the entity lacks the
role, or no instance defines the value, it gets the floor log 1e-4, which every such entity shares.

**Seeds 0, 1, 2** (mean ± sd; same setting as above):

| row | mAP | P@1 | rank ρ |
|---|---|---|---|
| description only | 0.940 ± 0.000 | 1.000 | 0.419 ± 0.002 |
| + hand-written patterns as instances | 0.944 ± 0.001 | 0.992 | 0.447 ± 0.003 |
| hand-written, context on the faces (old base, vocabulary) | **0.962 ± 0.000** | 1.000 | **0.462 ± 0.002** |
| cover, bound 1, instances | 0.940 ± 0.001 | 0.994 | 0.443 ± 0.001 |
| cover, bound 1, roles + measures | 0.941 ± 0.004 (0.924) | 0.998 | 0.450 ± 0.002 (0.446) |
| mdl, unfiltered, roles (counts only) | 0.953 ± 0.004 | 0.994 | 0.437 ± 0.002 |
| mdl, unfiltered, single-face roles, rest instances | 0.917 ± 0.000 | 1.000 | 0.451 ± 0.000 |
| **mdl, unfiltered, roles + measures** | **0.962 ± 0.002** | 1.000 | **0.462 ± 0.002** |

Seed 0 only, roles + measures: mdl unfiltered, single-face roles 0.916 / 0.454; mdl bound 1, all
roles 0.941 / 0.438. The measures raise ρ throughout: by +0.025 for unfiltered mdl, +0.012 for
filtered mdl, +0.007 for cover.

**Findings.**

5. **Mined patterns now match the hand-written vocabulary.** MDL's 20 Warmr patterns, as roles
   with measurements on the plain face/edge description, give 0.962 / 0.462 over three seeds. The
   hand-written patterns with the hand-written face context give the same. The seed spread is
   ≤ 0.004, so the earlier ≥ 0.01 gaps are real.
6. **Measures are what roles lacked.** Counts alone cost ρ (0.437). With the means of the
   patterns' measurements, ρ reaches the base level. Within-family ranking needs to know *how* an
   entity takes part (radius ratios, separations), not only how often.
7. **Which patterns matters.** Cover's filtered 20 as roles + measures stay at 0.941 / 0.450
   (corrected; first reported 0.924 / 0.446).
   MDL's selection, made for compression, suits the role mechanism better than cover's, made for
   pair and triple coverage by presence. The growth filter, needed for instances, is not needed
   for roles: unfiltered MDL with roles is the best row.

## Next

- Roles + measures for the Claudien clauses and for larger k (MDL's 50, Claudien's 20; see
  [2026-12-25_claudien_features](../2026-12-25_claudien_features/README.md)).
- Mined roles + measures on top of the vocabulary instead of the plain description: do they add to
  the hand-written context, or replace it?
- The other benchmarks (synthetic, NIST) with the best configuration.

## Reproduce

```
P=experimental_results/2026-12-24_pattern_filtering; D=experimental_results/2026-12-25_growth_roles
python -m relational.filter_growth $P/1_tautologies.json.gz $P/4_growth.json.gz --jobs 6
python -m relational.filter_growth $P/1_tautologies.json.gz $P/4_growth_r10.json.gz --max-ratio 10 --counts $P/4_growth_counts.json
python -m relational.group_duplicates $P/4_growth.json.gz $P/5_group.json.gz
python -m relational.select_eval $P/5_group.json.gz --selectors random,mdl,fl,pairs,cover,all --out $D/select_r1
python -m relational.select_matcher $D/select_r1/selection_cover.json --k 20 --sources entities --refine none|single|all --out $D/r1_cover20_inst
experimental_results/2026-12-25_growth_roles/queue_measures_seeds.sh      # role measures, seeds 1-2
python -m relational.select_matcher experimental_results/2026-12-25_pattern_selection/baselines/selection_mdl.json --k 20 --sources entities --refine all --role-measures --seed 1 --out $D/seeds/full_mdl20_roles_m_s1
```
