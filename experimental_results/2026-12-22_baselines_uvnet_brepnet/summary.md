# Summary tables (generated from raw/*.csv)

Seed variants (_s0, _s1, _s2) are aggregated as mean ± std over seeds and [min, max]; single runs are reported as is.

## Families benchmark, split = test

| method | n | family_map | rank_rho |
|---|---|---|---|
| joint-match | 3 | 0.939 ± 0.004 [0.934, 0.943] | 0.466 ± 0.000 [0.465, 0.466] |
| rel-log | 1 | 0.846 | 0.297 |
| wl3-canon | 1 | 0.912 | 0.236 |
| d2 | 1 | 0.524 | 0.247 |
| uvnet | 3 | 0.851 ± 0.020 [0.829, 0.876] | 0.270 ± 0.018 [0.250, 0.293] |
| uvnet_untrained | 1 | 0.550 | 0.077 |
| brepnet | 3 | 0.577 ± 0.045 [0.518, 0.626] | 0.210 ± 0.020 [0.182, 0.228] |
| brepnet_untrained | 1 | 0.435 | 0.114 |
| brepnet-feat | 3 | 0.870 ± 0.022 [0.839, 0.890] | 0.318 ± 0.029 [0.277, 0.345] |
| brepnet-feat_untrained | 1 | 0.748 | 0.391 |
| brepnet_f360 | 1 | 0.476 | 0.075 |

## Families benchmark, split = all

| method | n | family_map | rank_rho |
|---|---|---|---|
| joint-match | 3 | 0.893 ± 0.001 [0.891, 0.894] | 0.468 ± 0.002 [0.466, 0.470] |
| rel-log | 1 | 0.711 | 0.340 |
| wl3-canon | 1 | 0.767 | 0.294 |
| d2 | 1 | 0.330 | 0.280 |
| uvnet | 3 | 0.903 ± 0.008 [0.893, 0.911] | 0.380 ± 0.010 [0.370, 0.394] |
| uvnet_untrained | 1 | 0.383 | 0.142 |
| brepnet | 3 | 0.496 ± 0.037 [0.447, 0.536] | 0.211 ± 0.030 [0.173, 0.245] |
| brepnet_untrained | 1 | 0.246 | 0.105 |
| brepnet-feat | 3 | 0.792 ± 0.021 [0.762, 0.811] | 0.316 ± 0.018 [0.291, 0.333] |
| brepnet-feat_untrained | 1 | 0.730 | 0.388 |
| brepnet_f360 | 1 | 0.335 | 0.108 |

## Synthetic benchmark: agreement with each notion over all triplets it decides (%, 50 = chance)

| method | n | geometry | topology | surfaces | edits |
|---|---|---|---|---|---|
| joint-match | 3 | 57 ± 0 [57, 57] | 77 ± 0 [77, 78] | 86 ± 0 [85, 86] | 90 ± 0 [90, 90] |
| rel-log | 1 | 54 | 77 | 76 | 85 |
| wl3-canon | 1 | 48 | 81 | 82 | 76 |
| d2 | 1 | 69 | 49 | 49 | 62 |
| uvnet | 3 | 45 ± 1 [44, 46] | 78 ± 3 [75, 81] | 73 ± 2 [71, 76] | 75 ± 2 [72, 77] |
| uvnet_untrained | 1 | 45 | 75 | 67 | 80 |
| brepnet | 3 | 44 ± 2 [41, 45] | 74 ± 2 [72, 77] | 67 ± 1 [65, 68] | 73 ± 1 [72, 74] |
| brepnet_untrained | 1 | 45 | 82 | 71 | 82 |
| brepnet-feat | 3 | 45 ± 4 [41, 51] | 81 ± 5 [73, 86] | 86 ± 5 [79, 90] | 74 ± 1 [74, 75] |
| brepnet-feat_untrained | 1 | 46 | 72 | 83 | 79 |
| brepnet_f360 | 1 | 50 | 86 | 80 | 77 |
