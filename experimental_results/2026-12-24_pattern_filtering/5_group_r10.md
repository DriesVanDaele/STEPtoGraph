# Near-duplicate groups (Jaccard over parts >= 0.95, complete linkage)

Input experimental_results/2026-12-24_pattern_filtering/4_growth_r10.json.gz: 1663 classes -> 1223 groups (879 singletons, largest 7, mean size 1.36).

| group size | groups |
|---|---|
| 1 | 879 |
| 2 | 283 |
| 3 | 40 |
| 4 | 13 |
| 5 | 3 |
| 6 | 4 |
| 7 | 1 |

## The 10 largest groups

- `?- perpendicular(F0, F1), side(F0, concave), smaller_radius(F1, F2).` (82 parts, 7 classes, min Jaccard 0.9634); e.g.
  - `?- adjacent(F0, F1, E0), convexity(E0, convex), perpendicular(F0, F2), smaller_radius(F2, F0).` (81 parts)
  - `?- curve(E0, circle), equal_length(E0, E1), face_edge(F0, E0), perpendicular(F0, F1), smaller_radius(F1, F0).` (81 parts)
  - `?- perpendicular(F0, F1), side(F0, concave), side(F2, concave), smaller_radius(F2, F1).` (81 parts)
- `?- adjacent(F0, F1, E0), congruent(F0, F2), surface(F1, cylinder).` (279 parts, 6 classes, min Jaccard 0.9534); e.g.
  - `?- adjacent(F0, F1, E0), parallel(F0, F1), same_area(F0, F2), surface(F1, cylinder).` (275 parts)
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), parallel(F1, F2), surface(F1, cylinder).` (274 parts)
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), surface(F1, cylinder).` (271 parts)
- `?- adjacent(F0, F1, E0), congruent(F0, F2), side(F1, concave).` (266 parts, 6 classes, min Jaccard 0.9511); e.g.
  - `?- adjacent(F0, F1, E0), parallel(F0, F1), same_area(F0, F2), side(F1, concave).` (262 parts)
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), parallel(F1, F2), side(F1, concave).` (261 parts)
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), side(F1, concave).` (258 parts)
- `?- side(F0, concave), smaller_radius(F0, F1).` (226 parts, 6 classes, min Jaccard 0.9513); e.g.
  - `?- convexity(E0, convex), face_edge(F0, E0), side(F1, concave), smaller_radius(F1, F0).` (225 parts)
  - `?- convexity(E0, convex), curve(E0, circle), face_edge(F0, E0), side(F1, concave), smaller_radius(F1, F0).` (224 parts)
  - `?- adjacent(F0, F1, E0), parallel(F0, F2), side(F2, concave), smaller_radius(F2, F1).` (223 parts)
- `?- side(F0, concave), smaller_radius(F1, F0).` (151 parts, 6 classes, min Jaccard 0.9801); e.g.
  - `?- adjacent(F0, F1, E0), convexity(E0, convex), side(F0, concave), smaller_radius(F2, F0).` (150 parts)
  - `?- curve(E0, circle), equal_length(E0, E1), face_edge(F0, E0), side(F0, concave), smaller_radius(F1, F0).` (150 parts)
  - `?- face_edge(F0, E0), face_edge(F1, E0), side(F0, concave), side(F2, concave), smaller_radius(F1, F2).` (150 parts)
- `?- smaller_radius(F0, F1).` (247 parts, 5 classes, min Jaccard 0.9676); e.g.
  - `?- convexity(E0, convex), face_edge(F0, E0), smaller_radius(F1, F0).` (246 parts)
  - `?- convexity(E0, convex), curve(E0, circle), face_edge(F0, E0), smaller_radius(F1, F0).` (245 parts)
  - `?- adjacent(F0, F1, E0), smaller_radius(F0, F2), surface(F0, cylinder), surface(F1, plane).` (243 parts)
- `?- adjacent(F0, F1, E0), parallel(F0, F2), smaller_radius(F1, F2).` (238 parts, 5 classes, min Jaccard 0.958); e.g.
  - `?- adjacent(F0, F1, E0), parallel(F0, F2), smaller_radius(F1, F2), surface(F0, plane), surface(F1, cylinder).` (234 parts)
  - `?- adjacent(F0, F1, E0), convexity(E0, convex), parallel(F0, F2), smaller_radius(F2, F0).` (233 parts)
  - `?- adjacent(F0, F1, E0), convexity(E0, convex), parallel(F0, F2), smaller_radius(F2, F1).` (232 parts)
- `?- coaxial(F0, F1), perpendicular(F0, F2), side(F2, concave).` (69 parts, 5 classes, min Jaccard 0.9571); e.g.
  - `?- parallel(F0, F1), perpendicular(F0, F2), smaller_radius(F0, F1), smaller_radius(F2, F3).` (68 parts)
  - `?- coaxial(F0, F1), perpendicular(F0, F2), smaller_radius(F2, F3).` (68 parts)
  - `?- coaxial(F0, F1), perpendicular(F0, F2), same_radius(F2, F3).` (68 parts)
- `?- curve(E0, circle).` (408 parts, 4 classes, min Jaccard 0.951); e.g.
  - `?- convexity(E0, convex), curve(E0, circle), equal_length(E0, E1), face_edge(F0, E0), surface(F0, plane).` (399 parts)
  - `?- adjacent(F0, F1, E0), surface(F0, cylinder), surface(F1, plane).` (397 parts)
  - `?- adjacent(F0, F1, E0), convexity(E0, convex), surface(F0, cylinder), surface(F1, plane).` (388 parts)
- `?- side(F0, concave).` (368 parts, 4 classes, min Jaccard 0.9577); e.g.
  - `?- curve(E0, circle), face_edge(F0, E0), same_area(F0, F1).` (374 parts)
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), curve(E0, circle), parallel(F0, F2).` (372 parts)
  - `?- face_edge(F0, E0), face_edge(F1, E0), parallel(F0, F2), same_area(F0, F2), side(F1, concave).` (359 parts)
