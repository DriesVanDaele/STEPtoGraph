#!/bin/bash
# (1) roles with measurements, seed 0; (2) seeds 1 and 2 of the main rows. One DeepLog run at a time.
cd "$(dirname "$0")/../.."
D=experimental_results/2026-12-25_growth_roles
FULL=experimental_results/2026-12-25_pattern_selection/baselines/selection_mdl.json
R1=$D/select_r1
M="env PYTHONPATH=$PWD $HOME/anaconda3/envs/smartem/bin/python -m relational.select_matcher"
E="--k 20 --sources entities --attach-timeout 1800"
$M $FULL $E --refine all --role-measures --out $D/full_mdl20_roles_m
$M $FULL $E --refine single --role-measures --out $D/full_mdl20_single_m
$M $R1/selection_mdl.json $E --refine all --role-measures --out $D/r1_mdl20_roles_m
$M $R1/selection_cover.json $E --refine all --role-measures --out $D/r1_cover20_roles_m
for s in 1 2; do
  S=$D/seeds
  $M --base --sources entities --seed $s --out $S/desc_s$s
  $M --base --sources entities,patterns --seed $s --out $S/desc_hand_s$s
  $M --base --seed $s --out $S/vocabulary_s$s
  $M $R1/selection_cover.json $E --refine none --seed $s --out $S/r1_cover20_inst_s$s
  $M $FULL $E --refine all --seed $s --out $S/full_mdl20_roles_s$s
  $M $FULL $E --refine single --seed $s --out $S/full_mdl20_single_s$s
  $M $R1/selection_cover.json $E --refine all --role-measures --seed $s --out $S/r1_cover20_roles_m_s$s
done
