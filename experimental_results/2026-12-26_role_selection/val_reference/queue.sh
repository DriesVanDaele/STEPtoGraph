#!/bin/bash
# reference rows on the validation split: fit on 10 families, evaluate on the 4 validation families
cd "$(dirname "$0")/../../.."
D=experimental_results/2026-12-26_role_selection/val_reference
M="env PYTHONPATH=$PWD $HOME/anaconda3/envs/smartem/bin/python -m relational.select_matcher"
for s in 0 1 2; do
  $M --base --sources entities --train-split fit --eval-split val --seed $s --out $D/desc_s$s
  $M --base --sources vocabulary --train-split fit --eval-split val --seed $s --out $D/vocabulary_s$s
done
