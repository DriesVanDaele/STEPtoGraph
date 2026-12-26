#!/bin/bash
# folds 2 and 3 of the nested CV once folds 0 and 1 are done (memory: two at a time), then the summary
cd "$(dirname "$0")/../../.."
while pgrep -f "nested_cv .*--folds [01]" >/dev/null; do sleep 60; done
for k in 2 3; do
  PYTHONPATH=$PWD nice ~/anaconda3/envs/smartem/bin/python -m relational.cross_validate --out experimental_results/2026-12-26_encoding_cv/nested_cv --sources entities --roles experimental_results/2026-12-26_encoding_cv/nested/roles_values.txt --role-measures --role-values --folds $k > experimental_results/2026-12-26_encoding_cv/nested_cv_fold$k.log 2>&1 &
done
wait
PYTHONPATH=$PWD ~/anaconda3/envs/smartem/bin/python -m relational.cross_validate --out experimental_results/2026-12-26_encoding_cv/nested_cv --sources entities --roles experimental_results/2026-12-26_encoding_cv/nested/roles_values.txt --role-measures --role-values > experimental_results/2026-12-26_encoding_cv/nested_cv.log 2>&1
