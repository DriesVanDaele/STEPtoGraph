# Experimental results

One folder per experiment, named `<date>_<topic>`, each with a README (question, setup,
results, observations, how to reproduce), generated summary tables and the raw evaluator
output.

- [2026-12-22_baselines_uvnet_brepnet](2026-12-22_baselines_uvnet_brepnet/README.md):
  UV-Net / BRepNet vs. our joint match similarity on the families and synthetic benchmarks
- [2026-12-23_nist_ctc01_match_miss](2026-12-23_nist_ctc01_match_miss/README.md):
  why the DeepLog match ranks two exports of NIST ctc_01 far apart (diagnosis; fixed by the best matching, next entry)
- [2026-12-23_match_best_matching](2026-12-23_match_best_matching/README.md):
  best matching instead of the sum over matchings: fixes the NIST miss, better or equal everywhere; new NIST benchmark
- [2026-12-23_step_content](2026-12-23_step_content/README.md):
  what the STEP files carry beyond the B-rep (only NIST has PMI etc.); viewer tab; validation
  properties exposed geometry outside the solid in NIST canonical representations (fixed)
- [2026-12-23_abc_bank_match](2026-12-23_abc_bank_match/README.md):
  ABC bank with the match models: best on robustness tasks (narrowly); family task does not separate methods
- [2026-12-23_canon_stages](2026-12-23_canon_stages/README.md):
  canonical representation split into stages (identical output on all 1525 files, same speed); old families/ABC files give the same patterns
- [2026-12-23_nist_case_label](2026-12-23_nist_case_label/README.md):
  the match's NIST case-label "drop" was a 1e-12 tie; chamfer's lead is sampling noise; d2 on NIST geometry is 0.984 over seeds (above the match); tie rule unified in mAP
- [2026-12-23_primitives](2026-12-23_primitives/README.md):
  background knowledge made explicit (relational/primitives.pl, 72 predicates); hand-written patterns frozen; new patterns.pl identical on all 1525 files
- [2026-12-23_claudien](2026-12-23_claudien/README.md):
  Claudien prototype over ground models of the background knowledge; 2417 clauses on the families benchmark, generator design rules recovered (cam eccentric, washer concentric, ...); redundancy pruning by bounded chase (about 4x fewer); size comparisons added (7827 clauses, all families gain distinctive rules; housing wall thickness still out of reach)
- [2026-12-23_popper](2026-12-23_popper/README.md):
  Popper relearns hole, boss and same_family exactly from the primitives (test P/R 1.0); blind_floor and fillet fit by shortcuts; set-level patterns (rings, rows, groups) need aggregate primitives
- [2026-12-24_claudien_crosscheck](2026-12-24_claudien_crosscheck/README.md):
  our Claudien vs the DTAI implementation (bitbucket antondries/claudien) on its 4 toy problems; every intended rule found, all differences are language choices (disjunctive/ternary heads, reflexive literals); ours 100-1000x faster; fixed run-to-run nondeterminism in claudien.py; rerun after the faithful version: Bongard misses down to 7, all language choices (reflexive literals, variables in constant positions, functional attributes)
- [2026-12-24_claudien_faithful](2026-12-24_claudien_faithful/README.md):
  Claudien made faithful to De Raedt & Dehaspe 1997: existential heads became defined predicates in B, disjunctive and `=` heads (both in the paper), strict validity, no substitution cap; a brute-force verifier finds 0 unsound / 0 missed / 0 redundant clauses, and planted errors are caught; full families run: 19249 clauses (10715 disjunctions, 62 EGDs), 3.9 h, 3.9 GB; the 0.95 run's design rules survive strictly
- [2026-12-24_warmr](2026-12-24_warmr/README.md):
  Warmr (Dehaspe & Toivonen 1999) with key = part over the Claudien bias; the paper's step (ii) loses reduced queries under theta-subsumption (all triangles), fixed by deduplicating variants only; brute-force verifier exact (0 unsound / 0 missing); full run up to 5 literals: 198903 reduced frequent queries in only 3069 distinct part sets, 1 h 54 min; minfreq hardly prunes; presence patterns single out 8 of 22 families; closed classes (104695 closed, 27938 generators, brute-force checked); ranking one at a time is worse than random (redundancy), a greedy MDL set of 6-7 patterns gives 81% held-out 1-NN accuracy over 22 families (all 3069 classes: 96%)
- [2026-12-24_pattern_filtering](2026-12-24_pattern_filtering/README.md):
  label-free filtering of the Warmr pool in separate modules (patternset / filter_tautologies / simplify_bk); 1 tautology, 0 contradictions; simplifying with B + Claudien's general rules shortens 9096 of 27394 closed queries (literals −7.4%) but, as completeness predicts, no representative; 1713 of 3068 classes "explained" by geometry; near-duplicates (Jaccard ≥ 0.95 for 2043 classes) are what remains to shrink the pool
- [2026-12-25_pattern_selection](2026-12-25_pattern_selection/README.md):
  selection harness (parts folds + the benchmark's held-out families; presence-Jaccard and the DeepLog matcher with attached measurements); greedy MDL, submodular coverage (facility location, family pairs, design triples), near-duplicate grouping (3068 → 1906) + stability-selected L1; 10–20 classes match the whole pool by presence; grouping matters only for lasso (redundancy, not dilution); 20 mined patterns alone in the matcher reach mAP 0.83–0.86 / ρ 0.42 on held-out families (base 0.962 / 0.462, UV-Net 0.851 / 0.270); instance growth (chained smaller_radius) blocks some selections, so it must become a selection cost
- [2026-12-25_entities_split](2026-12-25_entities_split/README.md):
  the plain face/edge description (relational/entities.pl) split from the hand-written patterns (patterns.pl, incl. the face context as face_context); relational/vocabulary.pl composes the frozen vocabulary, byte-identical on all 1525 files; three-way matcher comparison: description alone 0.939 / ρ 0.418, + hand-written 0.944 / 0.444 (context on the face: 0.962 / 0.462), + 20 mined 0.916–0.923 / 0.442–0.443; patterns (hand or mined) add the same ρ, mined lower mAP through huge instance counts (gear, housing)
- [2026-12-25_growth_roles](2026-12-25_growth_roles/README.md):
  instance-growth filter (relational/filter_growth.py: instances ≤ faces + edges on each family's largest part; 3068 → 714 classes, 579 groups; bound 10: 1663) and mined patterns as roles of faces and edges (attach_measures --roles, deeplog_sim --roles); filtered selections as instances 0.933–0.940 / ρ 0.44 (unfiltered 0.916–0.923), unfiltered mdl as roles 0.958 / 0.436, single-face roles 0.917 / 0.451; mined ≈ hand-written patterns, none reaches the old base (context on the faces, 0.962 / 0.462); follow-up: roles + measures (means of the patterns' values per role), 3 seeds: unfiltered mdl20 as roles + measures 0.962 ± 0.002 / 0.462 ± 0.002, equal to the old base
- [2026-12-25_claudien_features](2026-12-25_claudien_features/README.md):
  Claudien's per-family clauses (train-family owned, 9447 → 721 groups) as presence features (relational/claudien_features.py); families protocol mAP 0.810 at k=10 and 0.855 at k=20 (fl), against 0.705/0.775 for growth-filtered Warmr; adding Warmr complements does not help (not a negation effect); ρ unchanged ≈ 0.30
