#!/bin/bash
# Claudien clauses as satisfied/violated roles (option A), 3 seeds; one DeepLog run at a time.
cd "$(dirname "$0")/../.."
D=experimental_results/2026-12-25_claudien_roles
CL=experimental_results/2026-12-25_claudien_features/select_claudien
MDL=experimental_results/2026-12-25_pattern_selection/baselines/selection_mdl.json
M="env PYTHONPATH=$PWD $HOME/anaconda3/envs/smartem/bin/python -m relational.select_matcher"
O="--k 20 --refine all --role-measures --attach-timeout 1800"
for s in 0 1 2; do
  $M $CL/selection_fl.json $O --sources entities --seed $s --out $D/fl20_entities_s$s
  $M $CL/selection_fl.json $O --sources vocabulary --seed $s --out $D/fl20_vocabulary_s$s
  $M $MDL $O --sources vocabulary --seed $s --out $D/mdl20_vocabulary_s$s
done
$M $CL/selection_pairs.json $O --sources entities --seed 0 --out $D/pairs20_entities_s0
