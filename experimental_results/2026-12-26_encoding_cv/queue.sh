#!/bin/bash
# grouped 4-fold CV (relational/cross_validate.py), seed 0, two configurations at a time
cd "$(dirname "$0")/../.."
E=experimental_results/2026-12-26_encoding_cv
cv() { name=$1; shift; PYTHONPATH=$PWD ~/anaconda3/envs/smartem/bin/python -m relational.cross_validate --out $E/$name "$@" > $E/$name.log 2>&1; echo "$name: $(tail -1 $E/$name.log)"; }
cv description --sources entities &
cv vocabulary --sources vocabulary &
wait
cv par_roles_mean --sources entities --roles experimental_results/2026-12-26_role_selection/diagnostics/mined_parallel/roles_mean/roles.txt --role-measures &
cv par_roles_stats --sources entities --roles experimental_results/2026-12-26_role_selection/diagnostics/mined_parallel/roles_stats/roles.txt --role-measures &
wait
cv par_instances --sources entities --instances experimental_results/2026-12-26_role_selection/diagnostics/mined_parallel/instances.txt &
cv plane_gap --sources entities,experimental_results/2026-12-26_role_selection/diagnostics/drop_one/programs/only_plane_gap.pl &
wait
echo done
