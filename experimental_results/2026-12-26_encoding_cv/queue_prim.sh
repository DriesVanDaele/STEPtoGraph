#!/bin/bash
cd "$(dirname "$0")/../.."
while pgrep -f "cross_validate --out experimental_results/2026-12-26_encoding_cv/par_cons_roles_stats" >/dev/null; do sleep 60; done
PYTHONPATH=$PWD ~/anaconda3/envs/smartem/bin/python -m relational.cross_validate --out experimental_results/2026-12-26_encoding_cv/primitives_roles_stats --sources entities --roles experimental_results/2026-12-26_encoding_cv/primitives/roles_no_eqlen.txt --role-measures > experimental_results/2026-12-26_encoding_cv/primitives_roles_stats.log 2>&1
