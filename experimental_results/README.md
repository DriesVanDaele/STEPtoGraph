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
