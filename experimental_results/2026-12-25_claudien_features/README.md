# Claudien's per-family clauses as presence features (2026-12-25)

Until now only Warmr's classes were candidates in the selection harness
([2026-12-25_pattern_selection](../2026-12-25_pattern_selection/README.md)). Claudien's clauses
were used only as background theory in simplify_bk (the 1801 general ones). The roughly 17,000
per-family rules sat unused. They are ∀∃ regularities ("every concave face
parallel to a plane is coaxial with ..."), which no Warmr ∃-query expresses. This experiment adds
them as candidates, by presence, in the same harness (families protocol).

## `relational/claudien_features.py`

- **Input:** `2026-12-24_claudien_faithful/raw/clauses.json` (19,249 clauses).
- **Candidates:** clauses kept by the redundancy step in a family they were mined in, and only if
  one of those families is a training family of the benchmark split, so `--owners train`
  is the default. A clause mined in a test family alone exists *because* it holds there: it
  would hand the selectors that family's label. That leaves 11,113 candidates.
- **Feature:** Claudien's semantics, the clause true in the part as an interpretation. A rule is
  true unless violated (a body solution without the head), vacuous truth included. A constraint
  `false :- B` is true when B has no solution. Evaluated with `claudien.check` on all 440 parts.
  This took 30 min with 3 processes. Re-evaluating 300 random clauses on 3 families reproduced the
  stored per-family results exactly (0 of 900 mismatches).
- **Dropped:** 1,666 clauses true in every part or in none, which leaves 9,447. Grouping near-duplicates
  (Jaccard ≥ 0.95, `group_duplicates`) gives 721 groups (230 singletons, largest 600). Per-family
  regularities come in large sets of equivalent clauses.
- **Code length:** rank_patterns' code over body and head literals, with the clause's own
  predicates (type literals, ex_* atoms, =) counted, plus 1 bit for rule or constraint.
  `select_eval` and `group_duplicates` read a class's `clause` and `code_bits` in place of
  query generators.

Only the families protocol is meaningful. The clauses were mined on all 20 parts of each family,
so in the parts protocol a held-out part's own family rules are guaranteed to hold on it.

## Results (presence-Jaccard, families protocol: 14 train, 8 test families)

mAP by selection size k (ρ ≈ 0.30 throughout, as for Warmr):

| pool | selector | k=5 | k=10 | k=20 | k=50 | k=100 | all |
|---|---|---|---|---|---|---|---|
| Warmr, bound 1 (579 groups) | best of mdl/pairs/cover | 0.592 | 0.705 | 0.775 | 0.813 | 0.821 | 0.788 |
| Warmr + complements (control, 1158) | best | 0.592 | 0.705 | 0.782 | 0.782 | 0.794 | 0.764 |
| **Claudien, train-owned (721 groups)** | fl | 0.575 | **0.810** | **0.855** | 0.844 | 0.845 | 0.822 |
| | pairs | **0.627** | 0.790 | 0.819 | **0.859** | 0.843 | |
| | random (mean of 5) | 0.434 | 0.662 | 0.773 | 0.817 | 0.825 | |
| union Warmr + Claudien (1300) | pairs | 0.563 | 0.757 | 0.806 | 0.804 | 0.809 | 0.818 |
| | cover | 0.537 | 0.699 | 0.746 | 0.812 | 0.850 | |

(Unfiltered Warmr, 3068 classes: pairs k=10 0.803, mdl k=20 0.807, cover k=100 0.861.)

Top picks (fl, Claudien pool):
- `false :- face(F0), surface(F0, sphere).`
- `ex_equal_length__convexity_convex(E0) :- edge(E0), curve(E0, circle).` (every circular edge has
  an equally long convex edge)
- `convexity(E0, convex) :- edge(E0), curve(E0, line).`
- `same_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).`
- `surface(F0, cylinder) :- face(F0), side(F0, convex).`

## Findings

1. **Claudien's regularities discriminate families better than Warmr's queries.** At k = 10–20
   they reach 0.81–0.86, against 0.70–0.78 for the growth-filtered Warmr pool and 0.80–0.81 for
   the unfiltered one. Twenty random Claudien groups (0.773) match the best Warmr selection of
   twenty. The test families were never mined, so this is transfer of regularities
   learned on other families.
2. **It is not the negation.** Constraints such as "no sphere" are complements of Warmr queries,
   and Jaccard treats shared absence differently from shared presence. Adding the complement of
   every Warmr class does not help (0.782 at k=20, 0.764 with all). The gain is in the ∀∃ and
   disjunctive form.
3. **In the union the selectors prefer clauses** (18 of pairs' first 20, 13 of mdl's). They do not
   beat Claudien alone, which mostly reflects the greedy objectives, not the features.
4. **Within-family ranking is unchanged** (ρ ≈ 0.30). Presence says which regularities a part
   satisfies, not how big it is. ρ comes from the matcher's measurements.

## Open: clauses in the matcher

A ∃-query has instances, and the role mechanism now feeds them to the matcher
([2026-12-25_growth_roles](../2026-12-25_growth_roles/README.md)). A clause `H :- B` has no
instances of its own. The natural candidates, to discuss:
- per entity, the body solutions in which it takes part, split into those that satisfy the head
  and those that violate it (roles of B, as for patterns, with a satisfied/violated flag);
- or only the clause's truth per part, as a part-level feature beside the matching.

## Files

- `claudien_train.json.gz` (+ `features.log`): the 9,447 features.
- `claudien_grouped.{json.gz,md}`: 721 groups.
- `warmr_r1_claudien.json.gz`: the union with `2026-12-24_pattern_filtering/5_group.json.gz`.
- `warmr_r1_complements.json.gz`: the control.
- `select_claudien/`, `select_union/`, `select_warmr_neg/`: harness results (results.json,
  report.md, selection_*.json).

```
python -m relational.claudien_features experimental_results/2026-12-24_claudien_faithful/raw/clauses.json $D/claudien_train.json.gz --jobs 3
python -m relational.group_duplicates $D/claudien_train.json.gz $D/claudien_grouped.json.gz
python -m relational.select_eval $D/claudien_grouped.json.gz --selectors random,mdl,fl,pairs,cover,all --protocols families --out $D/select_claudien
```
