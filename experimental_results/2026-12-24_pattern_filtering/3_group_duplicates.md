# Near-duplicate groups (Jaccard over parts >= 0.95, complete linkage)

Input experimental_results/2026-12-24_pattern_filtering/1_tautologies.json.gz: 3068 classes -> 1906 groups (1177 singletons, largest 12, mean size 1.61).

| group size | groups |
|---|---|
| 1 | 1177 |
| 2 | 515 |
| 3 | 105 |
| 4 | 56 |
| 5 | 28 |
| 6 | 10 |
| 7 | 5 |
| 8 | 7 |
| 9 | 1 |
| 10 | 1 |
| > 10 | 1 |

## The 10 largest groups

- `?- parallel(F0, F1), side(F0, convex), smaller_radius(F1, F2).` (230 parts, 12 classes, min Jaccard 0.9582); e.g.
  - `?- adjacent(F0, F1, E0), parallel(F0, F2), smaller_radius(F1, F2).` (238 parts)
  - `?- parallel(F0, F1), smaller_radius(F2, F0), surface(F1, cylinder).` (237 parts)
  - `?- convexity(E0, convex), face_edge(F0, E0), parallel(F0, F1), smaller_radius(F2, F0), surface(F1, cylinder).` (236 parts)
- `?- coaxial(F0, F1), side(F0, concave), smaller_radius(F2, F0).` (117 parts, 10 classes, min Jaccard 0.9664); e.g.
  - `?- coaxial(F0, F1), parallel(F0, F2), side(F2, concave), smaller_radius(F3, F0), smaller_radius(F3, F2).` (118 parts)
  - `?- parallel(F0, F1), side(F0, concave), side(F1, convex), smaller_radius(F2, F0), smaller_radius(F3, F1).` (117 parts)
  - `?- parallel(F0, F1), side(F0, concave), smaller_radius(F1, F2), smaller_radius(F2, F3).` (117 parts)
- `?- same_area(F0, F1), smaller_radius(F0, F2).` (170 parts, 9 classes, min Jaccard 0.9529); e.g.
  - `?- convexity(E0, convex), face_edge(F0, E0), same_area(F1, F2), smaller_radius(F1, F0).` (169 parts)
  - `?- convexity(E0, convex), curve(E0, circle), face_edge(F0, E0), same_area(F1, F2), smaller_radius(F1, F0).` (168 parts)
  - `?- parallel(F0, F1), same_radius(F0, F2), side(F1, concave), smaller_radius(F1, F3).` (168 parts)
- `?- congruent(F0, F1), same_radius(F0, F2).` (277 parts, 8 classes, min Jaccard 0.9544); e.g.
  - `?- convexity(E0, convex), convexity(E1, convex), equal_length(E0, E1), face_edge(F0, E0), same_radius(F0, F1).` (285 parts)
  - `?- parallel(F0, F1), same_radius(F0, F2), same_radius(F2, F3), surface(F1, cylinder), surface(F3, cylinder).` (281 parts)
  - `?- congruent(F0, F1), parallel(F0, F2), same_radius(F2, F3).` (280 parts)
- `?- side(F0, concave), smaller_radius(F0, F1).` (226 parts, 8 classes, min Jaccard 0.9513); e.g.
  - `?- convexity(E0, convex), face_edge(F0, E0), side(F1, concave), smaller_radius(F1, F0).` (225 parts)
  - `?- parallel(F0, F1), parallel(F0, F2), side(F1, concave), smaller_radius(F3, F2).` (225 parts)
  - `?- curve(E0, circle), equal_length(E0, E1), face_edge(F0, E0), side(F1, concave), smaller_radius(F1, F0).` (225 parts)
- `?- same_radius(F0, F1), smaller_radius(F0, F2).` (173 parts, 8 classes, min Jaccard 0.9538); e.g.
  - `?- convexity(E0, convex), face_edge(F0, E0), same_radius(F1, F2), smaller_radius(F1, F0).` (172 parts)
  - `?- convexity(E0, convex), curve(E0, circle), face_edge(F0, E0), same_radius(F1, F2), smaller_radius(F1, F0).` (171 parts)
  - `?- parallel(F0, F1), same_radius(F0, F2), smaller_radius(F0, F3), surface(F1, cylinder).` (171 parts)
- `?- congruent(F0, F1), smaller_radius(F0, F2).` (165 parts, 8 classes, min Jaccard 0.9699); e.g.
  - `?- congruent(F0, F1), convexity(E0, convex), face_edge(F2, E0), smaller_radius(F0, F2).` (164 parts)
  - `?- parallel(F0, F1), parallel(F0, F2), side(F0, concave), side(F1, concave), smaller_radius(F2, F3).` (164 parts)
  - `?- congruent(F0, F1), convexity(E0, convex), curve(E0, circle), face_edge(F2, E0), smaller_radius(F0, F2).` (163 parts)
- `?- coaxial(F0, F1), smaller_radius(F0, F2), smaller_radius(F3, F0).` (134 parts, 8 classes, min Jaccard 0.9565); e.g.
  - `?- coaxial(F0, F1), smaller_radius(F2, F0), smaller_radius(F3, F1).` (138 parts)
  - `?- coaxial(F0, F1), parallel(F0, F2), side(F1, convex), smaller_radius(F3, F0), smaller_radius(F3, F2).` (138 parts)
  - `?- coaxial(F0, F1), convexity(E0, convex), face_edge(F2, E0), smaller_radius(F2, F0), smaller_radius(F2, F1).` (137 parts)
- `?- perpendicular(F0, F1), side(F0, concave), smaller_radius(F1, F2).` (82 parts, 8 classes, min Jaccard 0.9634); e.g.
  - `?- adjacent(F0, F1, E0), convexity(E0, convex), perpendicular(F0, F2), smaller_radius(F2, F0).` (81 parts)
  - `?- curve(E0, circle), equal_length(E0, E1), face_edge(F0, E0), perpendicular(F0, F1), smaller_radius(F1, F0).` (81 parts)
  - `?- perpendicular(F0, F1), side(F0, concave), side(F2, concave), smaller_radius(F2, F1).` (81 parts)
- `?- congruent(F0, F1), perpendicular(F0, F2), smaller_radius(F1, F2).` (75 parts, 8 classes, min Jaccard 0.96); e.g.
  - `?- perpendicular(F0, F1), same_radius(F0, F2), smaller_radius(F3, F1).` (76 parts)
  - `?- perpendicular(F0, F1), perpendicular(F0, F2), side(F0, concave), smaller_radius(F1, F2).` (75 parts)
  - `?- convexity(E0, convex), face_edge(F0, E0), perpendicular(F0, F1), same_area(F1, F2), smaller_radius(F1, F0).` (74 parts)
