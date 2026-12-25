# Near-duplicate groups (Jaccard over parts >= 0.95, complete linkage)

Input experimental_results/2026-12-24_pattern_filtering/4_growth.json.gz: 714 classes -> 579 groups (464 singletons, largest 6, mean size 1.23).

| group size | groups |
|---|---|
| 1 | 464 |
| 2 | 101 |
| 3 | 10 |
| 4 | 3 |
| 6 | 1 |

## The 10 largest groups

- `?- adjacent(F0, F1, E0), convexity(E0, convex), perpendicular(F0, F2), smaller_radius(F2, F0).` (81 parts, 6 classes, min Jaccard 0.9506); e.g.
  - `?- convexity(E0, convex), curve(E0, circle), face_edge(F0, E0), perpendicular(F0, F1), smaller_radius(F1, F0).` (80 parts)
  - `?- convexity(E0, convex), face_edge(F0, E0), perpendicular(F0, F1), side(F1, concave), smaller_radius(F1, F0).` (80 parts)
  - `?- convexity(E0, convex), face_edge(F0, E0), perpendicular(F0, F1), side(F0, concave), smaller_radius(F1, F0).` (79 parts)
- `?- coaxial(F0, F1), perpendicular(F0, F2), smaller_radius(F2, F1).` (61 parts, 4 classes, min Jaccard 0.9677); e.g.
  - `?- coaxial(F0, F1), perpendicular(F0, F2), side(F2, concave), smaller_radius(F3, F0).` (62 parts)
  - `?- coaxial(F0, F1), perpendicular(F2, F3), side(F2, convex), smaller_radius(F3, F0).` (61 parts)
  - `?- perpendicular(F0, F1), side(F0, concave), smaller_radius(F1, F2), smaller_radius(F2, F3).` (60 parts)
- `?- coaxial(F0, F1), perpendicular(F0, F2), side(F0, concave), smaller_radius(F3, F0).` (52 parts, 4 classes, min Jaccard 0.9615); e.g.
  - `?- coaxial(F0, F1), perpendicular(F0, F2), side(F0, concave), smaller_radius(F3, F0), smaller_radius(F3, F1).` (51 parts)
  - `?- coaxial(F0, F1), perpendicular(F0, F2), side(F0, concave), side(F1, convex), smaller_radius(F3, F0).` (51 parts)
  - `?- coaxial(F0, F1), perpendicular(F0, F2), side(F0, concave), smaller_radius(F0, F1), smaller_radius(F3, F0).` (50 parts)
- `?- perpendicular(F0, F1), smaller_radius(F0, F2), smaller_radius(F2, F1).` (48 parts, 4 classes, min Jaccard 0.96); e.g.
  - `?- coaxial(F0, F1), perpendicular(F0, F2), side(F0, concave), side(F2, concave), smaller_radius(F3, F0).` (50 parts)
  - `?- coaxial(F0, F1), perpendicular(F0, F2), smaller_radius(F2, F0), smaller_radius(F3, F1).` (49 parts)
  - `?- coaxial(F0, F1), perpendicular(F0, F2), side(F0, convex), side(F2, concave), smaller_radius(F3, F1).` (49 parts)
- `?- curve(E0, circle).` (408 parts, 3 classes, min Jaccard 0.951); e.g.
  - `?- adjacent(F0, F1, E0), surface(F0, cylinder), surface(F1, plane).` (397 parts)
  - `?- adjacent(F0, F1, E0), convexity(E0, convex), surface(F0, cylinder), surface(F1, plane).` (388 parts)
- `?- adjacent(F0, F1, E0), congruent(F0, F2), surface(F0, plane), surface(F1, cylinder).` (245 parts, 3 classes, min Jaccard 0.951); e.g.
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), surface(F0, plane), surface(F1, cylinder).` (237 parts)
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), curve(E0, circle), surface(F0, plane), surface(F1, cylinder).` (233 parts)
- `?- adjacent(F0, F1, E0), congruent(F0, F2), side(F1, concave), surface(F0, plane).` (243 parts, 3 classes, min Jaccard 0.9506); e.g.
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), side(F1, concave), surface(F0, plane).` (235 parts)
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), curve(E0, circle), side(F1, concave), surface(F0, plane).` (231 parts)
- `?- side(F0, concave), smaller_radius(F1, F0).` (151 parts, 3 classes, min Jaccard 0.9868); e.g.
  - `?- face_edge(F0, E0), face_edge(F1, E0), side(F0, concave), side(F2, concave), smaller_radius(F1, F2).` (150 parts)
  - `?- convexity(E0, convex), face_edge(F0, E0), side(F0, concave), side(F1, concave), smaller_radius(F1, F0).` (149 parts)
- `?- convexity(E0, concave), equal_length(E0, E1), face_edge(F0, E0), surface(F0, cylinder).` (115 parts, 3 classes, min Jaccard 0.9741); e.g.
  - `?- adjacent(F0, F1, E0), convexity(E0, concave), surface(F0, cylinder), surface(F1, plane).` (116 parts)
  - `?- convexity(E0, concave), convexity(E1, convex), equal_length(E0, E1), face_edge(F0, E0), surface(F0, cylinder).` (113 parts)
- `?- adjacent(F0, F1, E0), convexity(E0, concave), equal_length(E0, E1), parallel(F0, F1).` (95 parts, 3 classes, min Jaccard 0.9688); e.g.
  - `?- convexity(E0, concave), curve(E0, circle), face_edge(F0, E0), surface(F0, cylinder).` (96 parts)
  - `?- adjacent(F0, F1, E0), convexity(E0, concave), convexity(E1, convex), equal_length(E0, E1), parallel(F0, F1).` (93 parts)
