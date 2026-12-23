# Background knowledge made explicit: relational/primitives.pl (2026-12-23)

Step 1 of the pattern-learning plan: the patterns become definitions over an
explicit set of elementary predicates. Learned patterns will use this set too,
and nothing else.

## What changed

| file | role |
|---|---|
| `relational/primitives.pl` (new) | the background knowledge: reads the canonical facts and exports 72 elementary predicates; the only code that reads the facts |
| `relational/patterns.pl` | only pattern definitions and their helpers (hole, blind, congruent_group, rings, line runs), written over the primitives; same CLI and output format |
| `relational/patterns_handwritten.pl` (new, read-only) | the hand-written set as it was, frozen: the reference for rediscovery and for comparing performance; runnable side by side |
| `relational/explain.pl` | the meta-interpreter follows calls into the primitives (each clause in its own module), so proofs and why-nots go down to the elementary checks; meta-predicates (`classes/3`) are called as is |
| `relational/explain.py`, `viewer/logic.js` | the logic tab lists a pattern's helpers (patterns.pl) and its background knowledge (primitives.pl) separately |
| `viewer/build.py` | `--logic-only`: refresh the proofs and rule sources without a rebuild (1 min for all three collections) |

The background knowledge is meant to be general and elementary, not small. It
includes everything meaningful the canonical representation holds, whether or
not today's patterns use it:

- **Entities:** face, edge, vertex, shell, body, and the reference elements
  axis, direction, plane, centre.
- **Readings:**
  - faces: surface, side, kind, area, centroid, normal, offset, radius,
    minor/major radius, semi_angle;
  - edges: curve, convexity, dihedral, edge_length;
  - points and vectors: point, vector.
- **Topology:** face_edge, edge_faces, adjacent, edge_vertex, degree,
  shell_face, body_shell, outer, inner, body_kind.
- **Reference:** axis_of, plane_of, centre_of, direction_of, orientation.
- **Relations:** coaxial, coplanar, concentric, parallel, perpendicular, congruent.
- **Counts:** edge_count, total_area.
- **Grouping:** classes(Relation, Items, Classes).
- **Point sets:** mean, height, on_circle, evenly_spaced, regular_polygon,
  on_line, param, gaps, equal_gaps.
- **Numbers:** scale, tol, near, rel, vector arithmetic, parallel_vectors.

No primitive knows a design feature. Fifteen are not used by the hand-written
patterns yet; they are what a learner has beyond them: vertex, centre,
major_radius, semi_angle, curve, edge_length, point, edge_vertex, degree,
outer, centre_of, coaxial/2, coplanar, concentric, perpendicular.

Not in the representation, so not in the background knowledge:
- the loops of a face;
- edge orientation within a loop;
- PMI, colours and layers (kept apart by canon/content.py).

Three rules are now written over more general primitives than before:
- `blind` uses `adjacent` instead of edge_faces with a case split;
- `same_family` uses `parallel` (a shared direction node) instead of comparing
  the axes' direction nodes;
- the old `on_circle` (which also required equal spacing) is now
  `regular_polygon = on_circle ∧ evenly_spaced`.

## Verification

`scripts/compare_programs.py`, frozen against new, over every canonical file
(`raw/equivalence.txt`):

| collection | files | identical (instances and support) | instances | time old / new |
|---|---|---|---|---|
| synthetic | 56 | 56 | 4,317 | 6.4 s / 5.8 s |
| NIST | 32 | 32 | 30,039 | 4.7 s / 4.7 s |
| families | 440 | 440 | 33,719 | 7.2 s / 8.0 s |
| ABC bank and altered copies | 997 | 997 | 119,403 | 68.7 s / 73.2 s |

So every similarity number computed from the patterns is unchanged.

Explanations were compared on 198 files (synthetic, NIST, every fourth family part):
- the same instances with the same support;
- the same missing patterns;
- every why-not ends at the same failing check.

Proofs have 1% more steps (117,744 vs 116,517), from the extra level of named
primitives. On the 528 viewer models, after `build --logic-only`, instances and
why-nots are again identical, and the logic tab renders both lists.
