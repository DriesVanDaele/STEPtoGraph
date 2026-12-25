# Pattern selection: held-out evaluation

Pool `experimental_results/2026-12-25_claudien_features/warmr_r1_claudien.json.gz` (1300 classes; steps applied: filter_tautologies, filter_growth, group_duplicates, claudien_features, group_duplicates, union). Similarity: Jaccard over the chosen classes. Random: mean of 5 draws.

## Protocol: families

| selector | natural size | map@nat | map@1 | map@2 | map@5 | map@10 | map@20 | map@50 | map@100 | map@200 | p1@nat | p1@1 | p1@2 | p1@5 | p1@10 | p1@20 | p1@50 | p1@100 | p1@200 | rho@nat | rho@1 | rho@2 | rho@5 | rho@10 | rho@20 | rho@50 | rho@100 | rho@200 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| random | – |  | 0.146 | 0.216 | 0.326 | 0.470 | 0.655 | 0.774 | 0.798 | 0.801 |  | 0.152 | 0.245 | 0.398 | 0.614 | 0.856 | 0.995 | 0.995 | 0.997 |  | 0.071 | 0.117 | 0.166 | 0.263 | 0.275 | 0.297 | 0.298 | 0.299 |
| mdl | 6 | 0.520 | 0.245 | 0.322 | 0.465 | 0.701 | 0.708 | 0.804 | 0.753 | 0.794 | 0.593 | 0.245 | 0.324 | 0.512 | 0.812 | 0.820 | 0.994 | 0.994 | 0.988 | 0.154 | 0.000 | 0.086 | 0.154 | 0.191 | 0.189 | 0.300 | 0.304 | 0.303 |
| fl | – |  | 0.120 | 0.137 | 0.397 | 0.557 | 0.802 | 0.803 | 0.820 | 0.814 |  | 0.119 | 0.158 | 0.460 | 0.708 | 1.000 | 1.000 | 0.995 | 0.994 |  | -0.007 | 0.047 | 0.206 | 0.226 | 0.299 | 0.300 | 0.307 | 0.304 |
| pairs | – |  | 0.225 | 0.316 | 0.563 | 0.757 | 0.806 | 0.804 | 0.809 | 0.813 |  | 0.225 | 0.337 | 0.699 | 0.957 | 1.000 | 1.000 | 1.000 | 1.000 |  | 0.003 | 0.162 | 0.194 | 0.287 | 0.292 | 0.298 | 0.292 | 0.297 |
| cover | – |  | 0.188 | 0.233 | 0.537 | 0.699 | 0.746 | 0.812 | 0.850 | 0.842 |  | 0.191 | 0.269 | 0.729 | 0.941 | 0.969 | 1.000 | 1.000 | 1.000 |  | 0.140 | 0.219 | 0.282 | 0.305 | 0.298 | 0.301 | 0.310 | 0.307 |
| all | 1300 | 0.818 |  |  |  |  |  |  |  |  | 1.000 |  |  |  |  |  |  |  |  | 0.303 |  |  |  |  |  |  |  |  |

Selections on the 14 train families (first 10, or up to the natural size):

- **mdl** (6 natural):
  - `ex_parallel__side_convex(F0) :- face(F0), same_area(F0, F1).`
  - `coaxial(F0, F1) :- face(F0), same_radius(F0, F1).`
  - `ex_adjacent__side_concave(F1) :- face(F0), coaxial(F0, F1), side(F0, concave).`
  - `ex_perpendicular__side_concave(F0) :- face(F0), coplanar(F0, F1).`
  - `?- adjacent(F0, F1, E0), smaller_radius(F0, F1).`
  - `ex_adjacent__convexity_convex(F0) :- face(F0).`
- **fl** (– natural):
  - `false :- edge(E0), curve(E0, ellipse).`
  - `?- coaxial(F0, F1), convexity(E0, concave), face_edge(F0, E0), parallel(F0, F2), smaller_radius(F1, F2).`
  - `?- coaxial(F0, F1), congruent(F2, F3), parallel(F2, F3), perpendicular(F0, F2), side(F0, convex).`
  - `congruent(F0, F1) ; side(F1, convex) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).`
  - `convexity(E0, convex) ; side(F0, convex) ; side(F1, convex) :- face(F0), face_edge(F0, E0), face_edge(F1, E0), perpendicular(F0, F1).`
  - `?- side(F0, convex), surface(F0, cone).`
  - `?- coaxial(F0, F1), convexity(E0, concave), face_edge(F2, E0), perpendicular(F0, F2), side(F0, concave).`
  - `?- adjacent(F0, F1, E0), convexity(E0, concave), perpendicular(F0, F2), perpendicular(F1, F2), side(F2, convex).`
  - `same_radius(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1).`
  - `?- convexity(E0, concave), face_edge(F0, E0), surface(F0, cylinder).`
- **pairs** (– natural):
  - `false :- face(F0), perpendicular(F0, F1), perpendicular(F0, F2), perpendicular(F1, F2).`
  - `?- convexity(E0, concave), curve(E1, circle), face_edge(F0, E0), face_edge(F0, E1).`
  - `ex_adjacent__side_convex(F1) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).`
  - `ex_perpendicular__side_concave(F0) :- face(F0), congruent(F0, F1), congruent(F0, F2), congruent(F1, F2).`
  - `ex_perpendicular__side_concave(F1) :- face(F0), congruent(F0, F1), surface(F0, plane).`
  - `ex_coaxial__side_concave(F1) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave), surface(F0, plane).`
  - `ex_adjacent__surface_cylinder(F1) :- face(F2), congruent(F0, F1), parallel(F0, F2), side(F2, concave).`
  - `parallel(F0, F1) ; surface(F1, cylinder) ; surface(F0, plane) :- face(F0), face_edge(F0, E0), face_edge(F1, E0).`
  - `congruent(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).`
  - `same_radius(F0, F1) ; smaller_radius(F1, F0) ; side(F1, convex) :- face(F0), parallel(F0, F1), same_area(F1, F2), side(F0, concave).`
- **cover** (– natural):
  - `parallel(F0, F1) ; surface(F1, cylinder) ; surface(F0, plane) :- face(F0), face_edge(F0, E0), face_edge(F1, E0).`
  - `F0 = F2 :- face(F0), parallel(F0, F1), same_radius(F1, F2), surface(F0, cylinder).`
  - `congruent(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).`
  - `coaxial(F0, F2) ; smaller_radius(F0, F1) :- face(F0), parallel(F0, F1), side(F0, convex), smaller_radius(F2, F1).`
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), surface(F0, plane), surface(F1, cylinder).`
  - `ex_adjacent__side_convex(F1) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).`
  - `ex_congruent__surface_plane(F0) :- face(F0), convexity(E0, concave), face_edge(F0, E0).`
  - `ex_smaller_radius_inv__side_concave(F1) :- face(F0), coaxial(F0, F1), side(F0, convex).`
  - `surface(F0, plane) ; surface(F1, plane) ; surface(F2, plane) :- face(F0), parallel(F0, F1), parallel(F0, F2), parallel(F1, F2).`
  - `ex_perpendicular__side_concave(F0) :- face(F0), congruent(F0, F1), curve(E0, line), face_edge(F0, E0).`
