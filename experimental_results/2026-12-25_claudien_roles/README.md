# Claudien's clauses in the matcher: satisfied and violated body roles (2026-12-25)

Follows [2026-12-25_claudien_features](../2026-12-25_claudien_features/README.md): by presence,
Claudien's per-family clauses separated the held-out families better than Warmr's queries (mAP
0.855 vs 0.775 at k=20). This experiment tests how they do inside the DeepLog match, through the
role mechanism of [2026-12-25_growth_roles](../2026-12-25_growth_roles/README.md) (option A, as
agreed with the user). Option B, rule truth as a part-level term, serves as a yardstick.

## Method

A clause `H :- B` describes the faces and edges by the solutions of its body B. For each
role of B and each entity, it counts the solutions in which the entity plays the role, split
into those where the head holds (**sat**) and those where it fails (**viol**). Each count comes
with the means of the body's values over those solutions. Like the pattern roles, these are
appended to the entity's surface or adjacency instance (`deeplog_sim --roles --role-measures`):
- counts as structure;
- means as measurements;
- one role name per clause, role and outcome (`cK:rR:sat`, `cK:rR:viol`).

A constraint `false :- B` has only violations. The satisfied counts carry what any ∃-pattern
of the body would. What only a ∀∃ clause adds is the violations: they are zero throughout the
family a clause was mined in, and they localise where another part breaks the regularity.

- **`relational/attach_measures.pl --clauses`**: reads `clause(Id, Body, Head)` and
  `def(Name, V, Definition)` terms.
  - Bodies are evaluated as `claudien.py` does: θ-subsumption (distinct variables may share an
    entity), relations only between distinct entities.
  - Heads may be a literal, a disjunction, `X = Y`, or a defined `ex_*` atom (its definition
    existential, from `claudien.DEFS`).
  - A role is a variable up to the automorphisms of the whole clause, since a head can break a
    symmetry of the body.
  - Type literals `face(V)`, `edge(V)` are allowed in bodies.
- **`relational/claudien_program.py`**: writes such a program from a `select_eval` selection
  over a clause pool, with definitions for the `ex_*` atoms used.
- **`select_matcher`**: a clause selection enters only as roles (`--refine all`).
- **Check:** on all 440 family parts and the 20 selected clauses, whether the body has a
  solution and whether a solution violates the head agree with `claudien.check` in all
  8,800 (part, clause) pairs. Constraints are compared on presence: `check` reports them as
  present, not violated.

**Selection:** the first 20 of facility location (fl) on the grouped training-family clause pool
(`select_claudien/selection_fl.json`; presence mAP 0.855 at k=20). Clause roles on all 440
parts take about 80 s. Matcher setting as before: seed 0–2, 200 steps, 8 held-out families.

## Results (families benchmark, held-out families; 3 seeds, mean ± sd)

> **Corrected 2026-12-26 (role-column bug).** Until 2026-12-26, `Parts.load_roles` took the
> role columns from the roles found in the files being read. Where the test families had a
> different set of roles than the training families, the columns shifted at evaluation and the
> trained λ, σ were applied to other roles. The fl-20 clause rows (73 roles in training, a
> different 73 on test) were affected; the MDL-20 rows (the same 40 roles on both sides) were
> not. The trained models were valid; they were re-evaluated with the training's columns
> (`../2026-12-26_role_selection/reevaluate_role_columns.py`). The tables below give the
> corrected numbers; each result.json keeps the earlier ones under `before_role_column_fix`.

| configuration | mAP | P@1 | rank ρ |
|---|---|---|---|
| description only | 0.940 ± 0.000 | 1.000 | 0.419 ± 0.002 |
| vocabulary (hand-written; current best until now) | 0.962 ± 0.000 | 1.000 | 0.462 ± 0.002 |
| description + MDL-20 Warmr roles with measures | 0.962 ± 0.002 | 1.000 | 0.462 ± 0.002 |
| **description + fl-20 Claudien clause roles** | **0.967 ± 0.001** | 0.998 | 0.422 ± 0.003 (was 0.968 / 0.415) |
| **vocabulary + fl-20 Claudien clause roles** | **0.974 ± 0.002** | 1.000 | 0.447 ± 0.002 (was 0.968 / 0.431) |
| **vocabulary + MDL-20 Warmr roles with measures** | **0.970 ± 0.002** | **1.000** | **0.473 ± 0.003** |

**Yardstick B** (seed 0, no fitted weight: per-query standardised similarities, added with equal
weight): vocabulary 0.962 / 0.462; rule truth alone (Jaccard over the 20 clauses) 0.855 /
0.268; vocabulary + rule truth 0.910 / 0.432. As a separate part-level term, the rules lower
both.

Per family (seed 0, mAP / ρ):

| | bolt | cam | gear | hex_nut | housing | l_bracket | pillow_block | z_bracket |
|---|---|---|---|---|---|---|---|---|
| vocabulary | 1.00 / 0.44 | 1.00 / 0.49 | 0.99 / 0.62 | 1.00 / 0.34 | 1.00 / 0.41 | 0.71 / 0.54 | 1.00 / 0.37 | 1.00 / 0.49 |
| + MDL-20 roles | 1.00 / 0.44 | 1.00 / 0.49 | 0.99 / 0.64 | 1.00 / 0.34 | 0.99 / 0.40 | 0.81 / 0.53 | 1.00 / 0.42 | 1.00 / 0.51 |
| + fl-20 clause roles (corrected) | 1.00 / 0.44 | 1.00 / 0.53 | 0.99 / 0.49 | 1.00 / 0.33 | 1.00 / 0.33 | 0.80 / 0.48 | 1.00 / 0.47 | 1.00 / 0.48 |

## Findings

1. **Clause roles separate families better.** mAP rises to 0.967 on the plain description and
   0.974 on the vocabulary (corrected), the highest mAP so far. Most of the gain is in l_bracket
   (0.71 → 0.80–0.81), the one family the vocabulary confuses.
2. **But they cost within-family ranking.** Corrected, ρ is 0.422 (description; 0.419 without)
   and 0.447 (vocabulary; 0.462 without): the loss is smaller than first reported (0.415, 0.431)
   but remains, concentrated in gear (0.62 → 0.49) and housing (0.41 → 0.33). A
   likely cause, not yet tested: the fl selection favours clauses whose bodies are many-to-many
   relations among faces (`parallel(F0, F1)`, `same_area`, `congruent`). Per face, their
   solution counts grow with repetitive design parameters such as a gear's tooth count. As
   structure, those counts make same-family parts with different counts pair less well instead
   of grading them. The Warmr selection (MDL, chosen for compression) has fewer such bodies.
3. **New best: vocabulary + MDL's 20 Warmr patterns as roles with measures: 0.970 / 0.473.** It
   is above the vocabulary on both measures by more than the seed spread (≤ 0.003). It gains in
   l_bracket (mAP), pillow_block, gear and z_bracket (ρ). Mined patterns do add to the
   hand-written description, not only replace it.
4. **Part-level rule truth (option B) hurts** when added without a fitted weight. The regularities
   pay off only where they describe the aligned entities.
5. **Growth matters for clauses too.** pairs' first 20 clauses include bodies with huge solution
   sets: triangles of equally long edges, of congruent faces. Their roles exceeded Prolog's 1 GB
   stack on the families (run `pairs20_entities_s0` failed, nothing to report). Clauses need the
   growth bound of `filter_growth.py`, applied to their bodies, before they are selected.

## Follow-up: Warmr and Claudien roles together

Vocabulary + MDL-20 Warmr roles + fl-20 clause roles: the two role files merged per part
(`both/roles.txt`, 40 + 74 roles), the same setting, 3 seeds (`both/run.py`, `both/s*`).

| configuration | mAP | P@1 | rank ρ |
|---|---|---|---|
| vocabulary + MDL-20 Warmr roles | **0.970 ± 0.002** | 1.000 | **0.473 ± 0.003** |
| vocabulary + fl-20 clause roles | 0.974 ± 0.002 | 1.000 | 0.447 ± 0.002 |
| vocabulary + both | 0.966 ± 0.001 | 1.000 | 0.455 ± 0.001 (was 0.968 / 0.440) |

Per family (seed 0, corrected, mAP / ρ): gear 0.95 / 0.50, housing 0.98 / 0.37, l_bracket
0.81 / 0.51, pillow_block 1.00 / 0.48, z_bracket 1.00 / 0.49; the other families as before.

6. **The clause roles' ρ cost carries over to the combination.** With the Warmr roles present,
   adding the clauses brings no mAP (0.966 vs 0.970) and costs 0.018 in ρ (corrected; first
   reported 0.033), mostly in gear (ρ 0.64 → 0.50, mAP 0.99 → 0.95) and housing. The clauses' family separation is already provided by the Warmr
   roles. Their counts, in their current form, harm within-family ranking whatever they are
   combined with. The best configuration stays vocabulary + MDL-20 Warmr roles.

## Next

- Apply the growth bound to clause bodies, then rerun the selection (pairs, cover) and the
  matcher.
- Test the cause in finding 2. Score the clause roles' counts as measurements instead of
  structure, or keep only the violation roles (the part a ∀∃ clause adds), then check whether ρ
  recovers while mAP stays.
- Run vocabulary + MDL-20 roles on the synthetic and NIST benchmarks and the ABC bank. That
  needs roles computed for those parts.

## Files

- `queue.sh`, `run.log`: the runs.
- `fl20_entities_s*`, `fl20_vocabulary_s*`, `mdl20_vocabulary_s*`: each has `result.json`,
  `model.json`, `sim_test.npy`, `clauses.pl` or `role_patterns.pl`, and `roles.txt`.
- `summary.json`: the table above.
- `yardstick_B.json`: option B.
