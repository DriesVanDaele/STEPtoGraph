# Diagnosis: DeepLog match misses two exports of the same NIST part (2026-12-23)

## Observation (viewer, NIST group)

Match similarity (deeplog:match:match_joint_s0) between A = ctc_01_ap203 and:

| B | what it is | similarity |
|---|---|---|
| ftc_06_ap242-e2 | a different part | -0.539 |
| ctc_01_ap242-e1 | the same part, another export | -0.918 |

From ap203, the match ranks ap242-e1 13th of its 31 neighbours. Every rel-* kernel ranks it
2nd, and chamfer-norm and d2 rank it 1st. The relational kernels use the same pattern
instances, so the miss is in how the match scores pairs, not in the representation.

## What differs between the two files

- The solid has the same volume to within 0.01% (14,642,824 vs 14,644,823 mm³), and the
  main faces have identical areas.
- ap203 (identical to the geometry-only revision "rd" file) has 32 extra tiny faces,
  3–77 mm², most likely the engraved "NIST" lettering, plus a few faces split
  differently. In total: 139 vs 105 faces, 80/57 vs 56/47 planes/cylinders.
- As a result, ap203 has 70 orbit rows of adjacency(cylinder, plane) and 75 of
  adjacency(plane, plane). ap242-e1 has 39 and 49.

## Mechanism (probe.py, deeplog env)

Per type, the similarity is (log Z(A,B) − mean of the self log Z) / mean instance count,
where log Z sums over all partial one-to-one matchings.

1. **Unify is barely selective for adjacency instances.** 77–100% of all row pairs score
   above the unmatched baseline (unify > ε², ε = 0.21). The best assignment reaches
   perfect unify (gain 3.16 = −2 log ε) for most rows, even against the unrelated ftc_06.
   A cylinder–plane edge at 90° looks the same in every mechanical part.
2. **So log Z mostly counts.** It grows with the number of matchable rows and the number
   of equally good matchings (entropy). For adjacency(cylinder, plane):
   - log Z(ap203, ap203) = 207, log Z(ap203, ftc06) = 203: an unrelated part with a
     similar row count scores nearly the self-value;
   - log Z(ap203, ap242) = 69, capped by ap242's 39 rows, against a self-mean of 155.
3. **Every instance weighs the same.** The 32 lettering faces of a few mm² and their
   edges count as much as the main faces.

## Candidate fixes

The first fix was tested and adopted: see [2026-12-23_match_best_matching](../2026-12-23_match_best_matching/README.md).

- **Score the best matching instead of the sum over matchings** (max-product /
  assignment). This removes the entropy term, and the marginals stay available for the
  explanation.
- **Make adjacency unify informative.** Include the incident faces' size or area share,
  or the joint face-pairing factor in the score.
- **Weight instances by their area share**, so that small details count less. Whether
  engraved text should matter is a design choice: for visual similarity it shouldn't, for
  manufacturing it might.
