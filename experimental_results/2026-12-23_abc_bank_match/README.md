# ABC bank with the DeepLog match (2026-12-23)

## Question

How do the DeepLog match models (joint, and best matching since 2026-12-23) do on the
ABC bank, the one set of real-world files that we did not generate ourselves? Until now
the bank was evaluated only with the kernel methods (rel-log etc., 2026-12-21).

## Setup

- `simbench/bank`: 169 originals from ABC (Onshape documents).
- Robustness tasks, where the query is a modified copy of an original and the target is
  the original:
  - re-serialised copy: new ids, shuffled order;
  - copies with one class of STEP entities removed: positioning, presentation, product,
    units, views.
- Family task: retrieve the other parts of the same Onshape document. 149 queries in 13
  families.
- Metadata is dropped for every method (`--drop presentation,views,product,units`), so the
  family task cannot use document fingerprints (see the 2026-12-21 finding).
- New in `simbench/evaluate.py`: `deeplog:` methods. Similarity is computed only for the
  needed pairs (every file vs the gallery) through `deeplog_client.similarity_pairs`.
  Files without a canonical representation score −1e9.
- Methods: `raw/methods.txt` (3 seeds each of `match_joint` and `match_best`). Run time 44
  min in all, 5–8 min per DeepLog model.

## Results (`raw/bank.log`)

Top-1 (MRR in the log); family mAP / P@1:

| method | reser | −positioning | −presentation | −product | −units | −views | family mAP | family P@1 |
|---|---|---|---|---|---|---|---|---|
| wl3 (parser graph) | 73.4% | 17.0% | 74.1% | 74.1% | 74.1% | 100% | 0.434 | **0.685** |
| wl3-canon | 72.2% | 0% | 73.5% | 73.5% | 70.5% | 100% | 0.401 | 0.551 |
| rel-log | 94.1% | 0% | 95.8% | 95.8% | 95.2% | 100% | 0.425 | 0.634 |
| rel-log+wl3-canon | 94.1% | 0% | 95.8% | 95.8% | 95.2% | 100% | 0.435 | 0.679 |
| match_joint (s0–s2) | **94.7%** | 0% | **96.4%** | **96.4%** | 94.9% | 100% | 0.417 | 0.664–0.671 |
| match_best (s0–s2) | **94.7%** | 0% | **96.4%** | **96.4%** | **95.5–96.1%** | 100% | **0.436** | 0.638–0.651 |

## Observations

- **Robustness:** the match models are the best methods on every task, narrowly
  (+0.6 points over rel-log). The remaining reser misses are mostly true duplicate parts in
  the bank (2026-12-21 finding), so the ceiling is close.
- **The best matching helps on −units** (95.5–96.1% vs joint 94.9%) and is equal elsewhere.
  Seeds agree.
- **−positioning: 0% for every canonical method.** Without cartesian points the copies
  have no geometry, so OpenCascade cannot read a shape. Only the parser graph (wl3, 17%)
  sees anything. This is expected and not a fault of the methods.
- **Family task:**
  - best matching has the highest mAP (0.436), level with rel-log+wl3-canon (0.435) and
    parser wl3 (0.434);
  - its P@1 is lower (0.64–0.65 vs 0.68).
  - "Same Onshape document" is a weak notion of similarity: a document holds unrelated
    parts (bolts, plates, housings). All methods sit near 0.43 mAP, so this task does not
    separate them. Families, synthetic and NIST remain the informative benchmarks.
- The bank is not affected by the 2026-12-23 canonical fix for geometry outside solids
  (no bank file mixes a solid with extra faces or edges), so these numbers stand.

## Reproduce

```
python -m simbench.evaluate --methods "$(cat raw/methods.txt)" \
    --drop presentation,views,product,units --out bank.csv
```
