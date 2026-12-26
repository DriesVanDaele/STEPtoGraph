#!/bin/bash
cd "$(dirname "$0")/../.."
while pgrep -f "queue_ablation.sh" >/dev/null; do sleep 60; done
PYTHONPATH=$PWD ~/anaconda3/envs/smartem/bin/python -m relational.cross_validate --out experimental_results/2026-12-26_encoding_cv/primitives_no_parallel --sources entities --roles experimental_results/2026-12-26_encoding_cv/primitives/roles_no_parallel.txt --role-measures > experimental_results/2026-12-26_encoding_cv/primitives_no_parallel.log 2>&1
