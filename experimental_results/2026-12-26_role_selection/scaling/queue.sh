#!/bin/bash
cd "$(dirname "$0")/../../.."
S=experimental_results/2026-12-26_role_selection/scaling/run_scaling.py
P="env PYTHONPATH=$PWD $HOME/anaconda3/envs/smartem/bin/python $S train"
$P --curves role,random --seeds 0
$P --curves role --seeds 1 2
$P --curves random --seeds 1 2
