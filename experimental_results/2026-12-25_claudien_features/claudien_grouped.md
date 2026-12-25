# Near-duplicate groups (Jaccard over parts >= 0.95, complete linkage)

Input experimental_results/2026-12-25_claudien_features/claudien_train.json.gz: 9447 classes -> 721 groups (230 singletons, largest 600, mean size 13.1).

| group size | groups |
|---|---|
| 1 | 230 |
| 2 | 120 |
| 3 | 61 |
| 4 | 44 |
| 5 | 23 |
| 6 | 39 |
| 7 | 25 |
| 8 | 22 |
| 9 | 10 |
| 10 | 8 |
| > 10 | 139 |

## The 10 largest groups

- `false :- face(F0), surface(F0, sphere).` (432 parts, 600 classes, min Jaccard 0.956); e.g.
  - `ex_adjacent__surface_plane(F0) :- face(F0), curve(E0, line), face_edge(F0, E0).` (432 parts)
  - `parallel(F0, F1) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle).` (432 parts)
  - `false :- face(F0), perpendicular(F0, F1), same_radius(F0, F2), same_radius(F1, F2).` (425 parts)
- `ex_adjacent__surface_plane(F0) :- face(F0), surface(F0, cylinder).` (417 parts, 443 classes, min Jaccard 0.9664); e.g.
  - `false :- face(F0), same_radius(F0, F1), surface(F0, cone), surface(F1, cone).` (417 parts)
  - `parallel(F0, F2) ; surface(F2, cylinder) :- face(F0), parallel(F0, F1), parallel(F1, F2), side(F0, concave).` (417 parts)
  - `ex_adjacent_edge__surface_cylinder(E0) :- face(F0), face_edge(F0, E0), side(F0, concave).` (417 parts)
- `false :- face(F0), surface(F0, torus).` (423 parts, 426 classes, min Jaccard 0.9509); e.g.
  - `surface(F0, cone) ; surface(F0, cylinder) ; surface(F0, plane) :- face(F0).` (423 parts)
  - `surface(F0, cone) ; surface(F0, cylinder) :- face(F0), side(F0, convex).` (423 parts)
  - `curve(E0, line) ; surface(F1, cone) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).` (423 parts)
- `same_area(F0, F1) ; surface(F1, cylinder) :- face(F0), side(F0, convex), smaller_radius(F0, F1).` (432 parts, 293 classes, min Jaccard 0.9722); e.g.
  - `same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1).` (432 parts)
  - `smaller_radius(F2, F0) ; side(F0, concave) ; surface(F2, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F1), surface(F0, cylinder).` (432 parts)
  - `same_radius(F0, F1) ; smaller_radius(F1, F0) ; side(F0, concave) :- face(F0), parallel(F0, F1), same_radius(F1, F2), surface(F0, cylinder).` (432 parts)
- `false :- edge(E0), curve(E0, ellipse).` (439 parts, 259 classes, min Jaccard 0.9636); e.g.
  - `ex_equal_length(E0) :- face(F0), congruent(F0, F1), face_edge(F0, E0).` (439 parts)
  - `ex_adjacent_edge__surface_plane(E2) :- edge(E0), convexity(E0, concave), equal_length(E0, E1), equal_length(E1, E2).` (438 parts)
  - `false :- face(F0), adjacent(F0, F1, E0), curve(E0, line), same_radius(F0, F1).` (438 parts)
- `ex_adjacent__surface_plane(F0) :- face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2).` (432 parts, 242 classes, min Jaccard 0.9514); e.g.
  - `same_radius(F0, F2) ; side(F0, convex) ; side(F1, convex) :- face(F2), coaxial(F0, F1), parallel(F0, F2), surface(F2, cylinder).` (428 parts)
  - `same_radius(F0, F2) ; side(F1, convex) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2), side(F0, concave).` (428 parts)
  - `same_radius(F1, F2) ; side(F1, convex) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F1, F2), side(F0, concave).` (428 parts)
- `F1 = F2 :- face(F0), same_area(F0, F1), same_area(F0, F2), surface(F0, plane).` (328 parts, 238 classes, min Jaccard 0.9552); e.g.
  - `F1 = F2 :- face(F0), congruent(F0, F1), congruent(F0, F2), surface(F0, plane).` (328 parts)
  - `F1 = F2 :- face(F1), congruent(F0, F1), congruent(F0, F2), surface(F1, plane).` (328 parts)
  - `F1 = F2 :- face(F0), congruent(F0, F1), same_area(F0, F2), surface(F0, plane).` (328 parts)
- `false :- face(F0), concentric(F0, F1).` (436 parts, 220 classes, min Jaccard 0.9587); e.g.
  - `curve(E0, circle) ; curve(E0, line) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0).` (430 parts)
  - `curve(E0, circle) ; curve(E0, line) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).` (430 parts)
  - `smaller_radius(F1, F0) ; curve(E0, circle) ; curve(E0, line) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).` (431 parts)
- `ex_adjacent__surface_plane(F0) :- face(F0), side(F0, concave).` (409 parts, 181 classes, min Jaccard 0.9516); e.g.
  - `ex_adjacent_edge__surface_cylinder(E1) :- edge(E0), curve(E0, circle), equal_length(E0, E1).` (405 parts)
  - `surface(F0, cylinder) :- face(F0), side(F0, concave).` (409 parts)
  - `adjacent(F0, F1, E0) ; surface(F1, cylinder) :- face(F0), face_edge(F0, E0), face_edge(F1, E0), side(F0, concave).` (409 parts)
- `ex_congruent__side_concave(F1) :- face(F0), side(F0, concave), smaller_radius(F1, F0).` (412 parts, 142 classes, min Jaccard 0.9569); e.g.
  - `smaller_radius(F1, F0) ; side(F1, convex) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).` (415 parts)
  - `smaller_radius(F0, F1) ; side(F0, convex) :- face(F0), parallel(F0, F1), smaller_radius(F2, F1), surface(F0, cylinder).` (415 parts)
  - `smaller_radius(F0, F1) :- face(F0), parallel(F0, F1), side(F0, concave), smaller_radius(F2, F1).` (415 parts)
