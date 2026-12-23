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
