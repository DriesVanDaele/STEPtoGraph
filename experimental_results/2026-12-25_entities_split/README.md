# Description vs patterns: splitting entities from the hand-written patterns (2026-12-25)

Follows [2026-12-25_pattern_selection](../2026-12-25_pattern_selection/README.md).

**Question.** The matcher's base instances came from relational/patterns.pl. Besides
the 11 hand-written feature patterns, that file also produced one `surface` instance
per face and one `adjacency` instance per edge. The "mined patterns alone" runs
therefore left out the plain description of faces and edges as well, not just the
hand-written patterns. Two questions:
- What do hand-written patterns and mined patterns each add on top of the same plain
  description?
- Which part of the old base is hand-written design?

`surface` was not neutral. Besides type, side and area share, it carried four context
arguments: the face's edges by convexity, and how many neighbours are curved. These
were added by hand to tell apart faces with the same area share, so they belong to
the hand-written side. The user decided this, and the split, on 2026-12-25.

## The split

| program | instances | role |
|---|---|---|
| `relational/entities.pl` (new) | `surface(Type, Side, AreaFraction)` per face, `adjacency(KindA, KindB, Convexity)` per edge | the plain description, the matcher's node and edge labels; not patterns |
| `relational/patterns.pl` | the 11 feature patterns + `face_context(Side, Convex, Concave, Smooth, Curved)` per face | hand-written patterns |
| `relational/vocabulary.pl` (new) | `surface/7` (entities' surface + the same face's face_context), the rest as is | the frozen vocabulary, as a composition |
| `relational/emit.pl` (new) | – | the shared output format (was inside patterns.pl) |

The background knowledge (primitives.pl) is unchanged. The description stays out of
it: primitives are relations for reasoning and mining, while these are instances for
the matcher. Both are written over the primitives. `adjacency` is a fixed conjunction
of them.

Consumers:
- `relational.kernel.derive(files, programs=("vocabulary",))` runs the programs and
  concatenates their instances. The default is the frozen vocabulary, so the feature
  kernels, soft kernel, viewer and Fusion 360 transfer are unchanged.
- `deeplog_sim --sources entities[,patterns]` picks the base programs, stored in the
  model; models without the key use vocabulary.
- `select_matcher --sources`.
- Under `--soft-sides`, `face_context`'s edge counts are taken relative to the face's
  side, as surface's were, and its side is dropped, so a side flip is charged once, by
  surface.
- `explain.pl` proves composed instances through their parts. `explain.sources()`
  reads entities.pl and patterns.pl, and the surface rule lists both clauses.
- The viewer hints name the new files. `patterns_handwritten.pl` stays frozen and
  untouched.

## Verification (`check/equivalence.txt`)

- vocabulary.pl against patterns.pl as it was (HEAD 893e5d9, which equals
  patterns_handwritten.pl), byte for byte, on all 1525 files:
  - synthetic: 56 files, 4,317 instances;
  - NIST: 32 files, 30,039 instances;
  - families: 440 files, 33,719 instances;
  - ABC bank: 997 files, 119,403 instances.

  All four are identical. The instance counts also match the 2026-12-23_primitives
  table.
- Explanations, on 166 files: all instance, near-miss and failure lines are identical.
  The only change is added proof steps: each surface proof now also shows the goals of
  its face_context clause (`face(F)`, `side(F, S)` and one level inside).
- DeepLog: the base model of 2026-12-25_pattern_selection, recomputed with the new code
  on the 160 test-family parts, gives an identical similarity matrix.

## Three-way comparison

All runs use the DeepLog match options of match_best (orbits, count step, soft sides,
size cost, joint, best matching), seed 0, 200 steps on the 14 train families. Scores
are on the 8 held-out families.

| instances | mAP | P@1 | rank ρ |
|---|---|---|---|
| **description** (entities) | 0.939 | 1.000 | 0.418 |
| description + hand-written patterns (context as its own instance) | 0.944 | 0.988 | 0.444 |
| description + hand-written, context on the face (vocabulary = old base) | **0.962** | 1.000 | **0.462** |
| description + mdl 20 (mined, with measurements) | 0.916 | 0.994 | 0.443 |
| description + pairs 20 | 0.923 | 0.994 | 0.442 |
| mdl 20 alone / pairs 20 alone (previous experiment) | 0.830 / 0.858 | 1.000 / 0.994 | 0.420 / 0.422 |
| reference: UV-Net / BRepNet-feat | 0.851 / 0.870 | | 0.270 / 0.318 |

Per family (mAP / ρ). The other five families are at mAP 1.000 in every run.

| family | description | + hand | vocabulary | + mdl 20 | + pairs 20 |
|---|---|---|---|---|---|
| gear | 0.863 / 0.55 | 0.959 / 0.60 | 0.993 / 0.62 | 0.790 / 0.60 | 0.810 / 0.56 |
| housing | 0.999 / 0.38 | 0.966 / 0.36 | 1.000 / 0.41 | 0.895 / 0.37 | 0.802 / 0.38 |
| l_bracket | 0.653 / 0.41 | 0.629 / 0.47 | 0.706 / 0.54 | 0.644 / 0.43 | 0.777 / 0.42 |

## Findings

1. **The plain description does most of the work.** It reaches mAP 0.939 and ρ 0.418
   with no patterns at all, already above UV-Net and BRepNet on both. Aligning faces
   and edges one-to-one, with their sizes, is the core of the matcher.
2. **Patterns, hand-written or mined, add the same amount to within-family ranking.**
   Hand-written add +0.026 ρ, mdl 20 +0.025, pairs 20 +0.024. Twenty mined patterns
   chosen without looking at the matcher equal the hand-written vocabulary on this
   measure.
3. **Mined patterns lower family mAP** (0.939 to 0.916–0.923), while hand-written ones
   do not (0.944). The loss is all in gear and housing. Both mined sets contain
   patterns with tens to hundreds of thousands of instances (c76, c379 in mdl;
   c475 1.06M, c228, c114 in pairs), which dominate the instance-count normalisation of
   parts with many repeated faces. This is the instance-growth issue again, now as a
   cost to accuracy and not only to time.
4. **Where the hand-written context sits matters about as much as the hand-written
   patterns.** With the context attached to each face, as in the old base, the result
   is 0.962 / 0.462. As its own instance it is 0.944 / 0.444. On the face, the context
   decides which faces pair, and the edges follow through the joint matching; as a
   separate instance it is matched independently. That placement is itself a
   hand-written design decision. Of the old base's +0.044 ρ over the description,
   about +0.026 comes from the patterns and +0.018 from attaching the context to the
   faces.

Caveats: one seed, while the spread of match_best over 3 seeds was ≤ 0.004. The
families test split has 8 families, and the mAP differences come from 2–3 of them.

## Next

- Instance-growth cost in selection (now motivated by both time and accuracy), then
  description + mined again.
- A principled version of finding 4: let mined single-face patterns (one face
  variable) refine the face description, as the hand-written context does, instead of
  being separate instances. In the mined language that is an attachment rule, not a
  special case.
- Seeds 1 and 2 for this table.

## Reproduce

```
D=experimental_results/2026-12-25_entities_split; S=experimental_results/2026-12-25_pattern_selection
python -m relational.select_matcher --base --sources entities --out $D/desc
python -m relational.select_matcher --base --sources entities,patterns --out $D/desc_hand
python -m relational.select_matcher $S/baselines/selection_mdl.json --k 20 --sources entities --out $D/desc_mdl20
python -m relational.select_matcher $S/selectors/selection_pairs.json --k 20 --sources entities --out $D/desc_pairs20
```

The vocabulary row is `$S/matcher/base`. Training took 4–6 min per run.
