#!/bin/bash
# waits for queue_ablation.sh, then CV of the consecutive/2 pattern as roles with --role-stats
cd "$(dirname "$0")/../.."
while pgrep -f queue_ablation.sh >/dev/null; do sleep 60; done
PYTHONPATH=$PWD ~/anaconda3/envs/smartem/bin/python -m relational.cross_validate --out experimental_results/2026-12-26_encoding_cv/cons_roles_stats --sources entities --roles experimental_results/2026-12-26_encoding_cv/consecutive/roles.txt --role-measures > experimental_results/2026-12-26_encoding_cv/cons_roles_stats.log 2>&1
tail -1 experimental_results/2026-12-26_encoding_cv/cons_roles_stats.log
