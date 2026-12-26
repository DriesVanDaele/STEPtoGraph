#!/bin/bash
# grouped 4-fold CV of the hand-written patterns (without face context) and group ablations, seed 0, one at a time
cd "$(dirname "$0")/../.."
E=experimental_results/2026-12-26_encoding_cv
cv() { name=$1; shift; PYTHONPATH=$PWD ~/anaconda3/envs/smartem/bin/python -m relational.cross_validate --out $E/$name "$@" > $E/$name.log 2>&1; echo "$name: $(tail -1 $E/$name.log)"; }
cv hw_patterns --sources entities,experimental_results/2026-12-26_role_selection/diagnostics/patterns_no_context/patterns_no_context.pl
cv hw_without_plane_gap --sources entities,experimental_results/2026-12-26_role_selection/diagnostics/drop_one/programs/without_plane_gap.pl
cv hw_without_holes --sources entities,experimental_results/2026-12-26_role_selection/diagnostics/drop_one/programs/without_holes.pl
cv hw_without_coaxial --sources entities,experimental_results/2026-12-26_role_selection/diagnostics/drop_one/programs/without_coaxial.pl
cv hw_without_repetition --sources entities,experimental_results/2026-12-26_role_selection/diagnostics/drop_one/programs/without_repetition.pl
echo done
