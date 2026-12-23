# Popper: can the hand-written patterns be learned from the primitives? (2026-12-23)

Step 3 of the pattern-learning plan. Can Popper learn the core definitions of the frozen
hand-written set (`relational/patterns_handwritten.pl`) from examples, over the same
background knowledge Claudien uses (`relational/primitives.pl` via `relational/ground.pl`)?
This tests the background knowledge (are the right primitives there?) before open-ended
discovery.

## Set-up

- Popper 5.0.0 (git main), clingo 5.8.3, SWI-Prolog 9.2.9. It is installed in a separate
  venv, `~/.venvs/popper`, made from the smartem env's python 3.14. The `janus_swi` package
  only builds under GCC 15 with `CFLAGS=-Wno-error=incompatible-pointer-types`.
- Script: `relational/popper_tasks.py`.
  `PYTHONPATH=$PWD ~/.venvs/popper/bin/python -m relational.popper_tasks --out experimental_results/2026-12-23_popper/tasks [--targets ...]`
- Data:
  - train: 3 parts per family (parts 00–02) plus the even synthetic parts (94 parts);
  - test: parts 10–12 per family plus the odd synthetic parts (94 parts, disjoint).
- Examples: the instances of the frozen patterns. Positives are the faces (or pairs) the
  frozen set reports. Negatives are the other faces (or, for pairs, the other pairs of
  holes and bosses).
- Background knowledge, flattened to what Popper takes (no constants as arguments):
  - `surface_cylinder(F)`, `side_concave(F)`, `convexity_smooth(E)`, `curve_circle(E)`, ...;
  - the relations of the Claudien bias, size comparisons included;
  - edge counts `n_smooth_edges(F, N)` (and convex, concave);
  - `zero(N)` and `at_least_two(N)`.
- Bias: up to 5 variables and 6 body literals. Timeout 600 s per target. Popper runs
  noise-free (perfect fit), with its default size minimisation.
- Peak memory is 0.5 GB. All five targets take about 15 minutes.
- Files: per target, `tasks/<target>/{bk,exs,bias}.pl`. `tasks/results.json` has the
  program, the time, and precision/recall on train and test. The logs are `run.log` and
  `run2.log` (see Notes).

## Results

| target | learned program | test P / R | the hand-written definition |
|---|---|---|---|
| hole | `hole(F) :- surface_cylinder(F), side_concave(F), n_smooth_edges(F, N), zero(N).` | 1.00 / 1.00 (243) | same: concave cylinder without tangent edges |
| boss | `boss(F) :- surface_cylinder(F), side_convex(F), n_smooth_edges(F, N), zero(N).` | 1.00 / 1.00 (72) | same |
| family pair | `same_family(F, G) :- same_radius(F, G), parallel(F, G).` (5 s) | 1.00 / 1.00 (1282) | same: equal radius, parallel axes |
| blind floor | `blind_floor(H, G) :- adjacent(H, G, E), n_convex_edges(G, N), zero(N).` | 1.00 / 1.00 (12) | different: concave edge to a plane whose normal is parallel to the axis |
| fillet | two clauses (below), timeout | 1.00 / 1.00 (61) | different: cylinder, torus or sphere with >= 2 tangent edges |

- **hole, boss, same_family** come back exactly, as the smallest consistent programs.
  They generalise to unseen parts without error.
- **blind_floor** fits, but by a shortcut: "the face next to the hole that has no convex
  edges". There were only 4 training positives, and on these benchmarks a hole floor is
  the only such neighbour. It would fail on a floor that meets a convex edge, e.g. a
  pocket floor with a chamfered rim. More varied examples should force the geometric
  definition, which is expressible (`adjacent`, `convexity_concave`, `surface_plane`,
  and `parallel`, since parallel compares the cylinder's axis with the plane's normal).
- **fillet** fits, but with an odd program found under the timeout:
  ```prolog
  fillet(F) :- adjacent(F, G, E), convexity_smooth(E), curve_circle(E), same_radius(G, H).
  fillet(F) :- surface_cylinder(F), n_smooth_edges(F, N), n_smooth_edges(T, N), surface_torus(T).
  ```
  The definition needs three clauses: cylinder, torus or sphere, each with
  `n_smooth_edges(F, N), at_least_two(N)`, 12 literals. Popper prefers the smaller
  program, which happens to be consistent on this data. This is the expected weakness of
  size as the only criterion; more examples or a type-level `curved(F)` primitive would
  let the intended definition win.

## What is not expressible in Popper's language (no aggregates, no negation in bodies)

| hand-written pattern | what it needs | where it can go |
|---|---|---|
| hole_end(through) | negation ("no floor") | Claudien constraints; a negation-capable learner |
| bevel | counting under a condition (>= 2 convex edges with a non-right dihedral) | a counting primitive in the BK |
| family(N), coaxial(Kinds), congruent_group | sets: groups and their size | BK aggregates such as `classes/3`; learn over group entities |
| circular_pattern, linear_pattern | sets plus geometry (on a circle, equally spaced) | BK aggregates (`regular_polygon`, `equal_gaps`) as primitives over groups |
| plane_gap | ordering of parallel planes, differences of numbers | a numeric primitive (NumSynth-style constants) |
| surface(...) / adjacency(...) | none: these are descriptors of every face/edge, not concepts | already primitive |

These patterns are expressible only once the background knowledge contains set-level
entities (groups of congruent faces, rings, rows). That matches the plan's view that
aggregates are background predicates, not learned concepts.

## Notes

- Popper keeps state between calls in one process. In the first run, every target after
  the first long one failed in a few seconds with `KeyError: ('neg_fact', (0, 0))`.
  `learn()` now runs each target in a fresh process. `run2.log` is the rerun of
  `blind_floor` and `same_family` after that fix (`--targets`).
- blind_floor could use the learned `hole/1` as extra background knowledge. It did not
  need it, because every negative pair already starts with a hole.

## Next

- More varied examples (ABC, NIST) for the shortcut cases (blind_floor, fillet).
- Group-level primitives (congruent groups, rings, rows) so the pattern-of-features
  definitions become learnable.
- MaxSynth (noisy mode) once the examples come from data rather than from the frozen set.
