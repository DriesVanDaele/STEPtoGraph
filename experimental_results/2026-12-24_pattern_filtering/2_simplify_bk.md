# Simplification with B and Claudien's general rules

Input experimental_results/2026-12-24_pattern_filtering/1_tautologies.json.gz; theory: B and 1801 kept general rules (635 usable as chase rules). 3068 classes, 27394 closed queries checked (at most 20 per class), 4101 s.

| | closed queries | literals |
|---|---|---|
| as mined | 27394 | 136969 |
| reduced (same instances) | 6914 shorter | 129661 |
| core (same parts) | 9096 shorter | 126796 |

Explained (every checked closed query follows from a generator): 1713 of 3068 classes; 16383 of 27394 closed queries. Representatives with a shorter core: 0 (expected 0, see the module). Chases out of time (1.0 s): 1069 (nothing is concluded from them).

## Examples

- class ?- congruent(F0, F1). (430 parts, not explained)
  - closed:  ?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), face_edge(F0, E0), face_edge(F1, E0).
  - reduced: ?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex).
  - core:    ?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex).
- class ?- congruent(F0, F1), congruent(F0, F2), congruent(F1, F3), parallel(F2, F3). (429 parts, not explained)
  - closed:  ?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), face_edge(F0, E0), parallel(F0, F2).
  - reduced: ?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), parallel(F0, F2).
  - core:    ?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), parallel(F0, F2).
- class ?- curve(E0, circle). (408 parts, not explained)
  - closed:  ?- adjacent(F0, F1, E0), convexity(E0, convex), curve(E0, circle), curve(E1, circle), equal_length(E0, E1).
  - reduced: ?- adjacent(F0, F1, E0), convexity(E0, convex), curve(E1, circle), equal_length(E0, E1).
  - core:    ?- convexity(E0, convex), curve(E1, circle), equal_length(E0, E1).
- class ?- congruent(F0, F1), parallel(F0, F2), parallel(F0, F3), parallel(F2, F3). (406 parts, not explained)
  - closed:  ?- congruent(F0, F1), parallel(F0, F2), parallel(F0, F3), parallel(F2, F3), same_area(F0, F1).
  - reduced: ?- congruent(F0, F1), parallel(F0, F2), parallel(F0, F3), parallel(F2, F3).
  - core:    ?- congruent(F0, F1), parallel(F0, F2), parallel(F0, F3), parallel(F2, F3).
- class ?- congruent(F0, F1), parallel(F0, F2), parallel(F1, F2). (405 parts, not explained)
  - closed:  ?- congruent(F0, F1), face_edge(F0, E0), parallel(F0, F1), parallel(F0, F2), parallel(F1, F2).
  - reduced: ?- congruent(F0, F1), face_edge(F0, E0), parallel(F0, F2), parallel(F1, F2).
  - core:    ?- congruent(F0, F1), parallel(F0, F2), parallel(F1, F2).
- class ?- adjacent(F0, F1, E0), surface(F0, cylinder), surface(F1, plane). (397 parts, not explained)
  - closed:  ?- adjacent(F0, F1, E0), curve(E0, circle), face_edge(F0, E0), surface(F0, cylinder), surface(F1, plane).
  - reduced: ?- adjacent(F0, F1, E0), curve(E0, circle), surface(F0, cylinder), surface(F1, plane).
  - core:    ?- adjacent(F0, F1, E0), curve(E0, circle), surface(F0, cylinder), surface(F1, plane).
- class ?- adjacent(F0, F1, E0), congruent(F0, F2), parallel(F1, F2). (394 parts, not explained)
  - closed:  ?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), face_edge(F0, E0), parallel(F1, F2).
  - reduced: ?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), parallel(F1, F2).
  - core:    ?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), parallel(F1, F2).
- class ?- congruent(F0, F1), surface(F0, plane). (390 parts, not explained)
  - closed:  ?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), face_edge(F0, E0), surface(F0, plane).
  - reduced: ?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), surface(F0, plane).
  - core:    ?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), surface(F0, plane).
- class ?- congruent(F0, F1), congruent(F0, F2), congruent(F1, F3), parallel(F0, F2), surface(F3, plane). (388 parts, not explained)
  - closed:  ?- adjacent(F0, F1, E0), congruent(F0, F2), face_edge(F0, E0), parallel(F0, F2), surface(F0, plane).
  - reduced: ?- adjacent(F0, F1, E0), congruent(F0, F2), parallel(F0, F2), surface(F0, plane).
  - core:    ?- congruent(F0, F2), parallel(F0, F2), surface(F0, plane).
- class ?- adjacent(F0, F1, E0), convexity(E0, convex), surface(F0, cylinder), surface(F1, plane). (388 parts, not explained)
  - closed:  ?- adjacent(F0, F1, E0), convexity(E0, convex), face_edge(F0, E0), surface(F0, cylinder), surface(F1, plane).
  - reduced: ?- adjacent(F0, F1, E0), convexity(E0, convex), surface(F0, cylinder), surface(F1, plane).
  - core:    ?- adjacent(F0, F1, E0), convexity(E0, convex), surface(F0, cylinder), surface(F1, plane).
- class ?- adjacent(F0, F1, E0), convexity(E0, convex), convexity(E1, convex), equal_length(E0, E1), parallel(F0, F1). (388 parts, explained)
  - closed:  ?- adjacent(F0, F1, E0), convexity(E0, convex), convexity(E1, convex), curve(E0, circle), equal_length(E0, E1).
  - reduced: ?- adjacent(F0, F1, E0), convexity(E0, convex), convexity(E1, convex), curve(E0, circle), equal_length(E0, E1).
  - core:    ?- convexity(E0, convex), convexity(E1, convex), curve(E0, circle), equal_length(E0, E1).
- class ?- adjacent(F0, F1, E0), congruent(F0, F2), surface(F1, plane). (385 parts, explained)
  - closed:  ?- adjacent(F0, F1, E0), congruent(F0, F2), face_edge(F0, E0), face_edge(F1, E0), surface(F1, plane).
  - reduced: ?- adjacent(F0, F1, E0), congruent(F0, F2), surface(F1, plane).
  - core:    ?- adjacent(F0, F1, E0), congruent(F0, F2), surface(F1, plane).
- class ?- adjacent(F0, F1, E0), congruent(F0, F2), parallel(F0, F2), surface(F1, plane). (384 parts, explained)
  - closed:  ?- adjacent(F0, F1, E0), congruent(F0, F2), face_edge(F0, E0), parallel(F0, F2), surface(F1, plane).
  - reduced: ?- adjacent(F0, F1, E0), congruent(F0, F2), parallel(F0, F2), surface(F1, plane).
  - core:    ?- adjacent(F0, F1, E0), congruent(F0, F2), parallel(F0, F2), surface(F1, plane).
- class ?- adjacent(F0, F1, E0), equal_length(E0, E1), face_edge(F0, E1), surface(F0, plane). (376 parts, explained)
  - closed:  ?- adjacent(F0, F1, E0), equal_length(E0, E1), face_edge(F0, E0), face_edge(F0, E1), surface(F0, plane).
  - reduced: ?- adjacent(F0, F1, E0), equal_length(E0, E1), face_edge(F0, E1), surface(F0, plane).
  - core:    ?- adjacent(F0, F1, E0), equal_length(E0, E1), face_edge(F0, E1), surface(F0, plane).
- class ?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), surface(F1, plane). (375 parts, explained)
  - closed:  ?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), face_edge(F0, E0), surface(F1, plane).
  - reduced: ?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), surface(F1, plane).
  - core:    ?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), surface(F1, plane).
