# Pattern selection: held-out evaluation

Pool `experimental_results/2026-12-25_claudien_features/claudien_grouped.json.gz` (721 classes; steps applied: claudien_features, group_duplicates). Similarity: Jaccard over the chosen classes. Random: mean of 5 draws.

## Protocol: families

| selector | natural size | map@nat | map@1 | map@2 | map@5 | map@10 | map@20 | map@50 | map@100 | map@200 | p1@nat | p1@1 | p1@2 | p1@5 | p1@10 | p1@20 | p1@50 | p1@100 | p1@200 | rho@nat | rho@1 | rho@2 | rho@5 | rho@10 | rho@20 | rho@50 | rho@100 | rho@200 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| random | – |  | 0.161 | 0.234 | 0.434 | 0.662 | 0.773 | 0.817 | 0.825 | 0.829 |  | 0.174 | 0.257 | 0.540 | 0.860 | 0.965 | 0.996 | 0.998 | 0.997 |  | 0.039 | 0.092 | 0.235 | 0.278 | 0.285 | 0.301 | 0.301 | 0.300 |
| mdl | 6 | 0.523 | 0.245 | 0.322 | 0.520 | 0.578 | 0.712 | 0.716 | 0.796 | 0.816 | 0.593 | 0.245 | 0.324 | 0.593 | 0.701 | 0.844 | 0.891 | 0.994 | 0.994 | 0.104 | 0.000 | 0.086 | 0.104 | 0.148 | 0.219 | 0.288 | 0.300 | 0.304 |
| fl | – |  | 0.119 | 0.193 | 0.575 | 0.810 | 0.855 | 0.844 | 0.845 | 0.842 |  | 0.119 | 0.195 | 0.639 | 0.946 | 0.989 | 1.000 | 1.000 | 1.000 |  | 0.000 | 0.086 | 0.171 | 0.229 | 0.268 | 0.289 | 0.298 | 0.302 |
| pairs | – |  | 0.225 | 0.371 | 0.627 | 0.790 | 0.819 | 0.859 | 0.843 | 0.846 |  | 0.225 | 0.388 | 0.749 | 0.960 | 0.994 | 1.000 | 1.000 | 1.000 |  | 0.003 | 0.097 | 0.137 | 0.295 | 0.297 | 0.299 | 0.302 | 0.304 |
| cover | – |  | 0.188 | 0.233 | 0.507 | 0.693 | 0.808 | 0.824 | 0.831 | 0.844 |  | 0.191 | 0.269 | 0.680 | 0.932 | 1.000 | 1.000 | 1.000 | 1.000 |  | 0.140 | 0.219 | 0.288 | 0.302 | 0.296 | 0.300 | 0.312 | 0.311 |
| all | 721 | 0.822 |  |  |  |  |  |  |  |  | 1.000 |  |  |  |  |  |  |  |  | 0.301 |  |  |  |  |  |  |  |  |

Selections on the 14 train families (first 10, or up to the natural size):

- **mdl** (6 natural):
  - `ex_parallel__side_convex(F0) :- face(F0), same_area(F0, F1).`
  - `coaxial(F0, F1) :- face(F0), same_radius(F0, F1).`
  - `ex_adjacent__side_concave(F1) :- face(F0), coaxial(F0, F1), side(F0, concave).`
  - `ex_perpendicular__side_concave(F0) :- face(F0), coplanar(F0, F1).`
  - `ex_adjacent__convexity_convex(F0) :- face(F0).`
  - `ex_adjacent__surface_plane(F0) :- face(F0), side(F0, convex).`
- **fl** (– natural):
  - `false :- face(F0), surface(F0, sphere).`
  - `ex_equal_length__convexity_convex(E0) :- edge(E0), curve(E0, circle).`
  - `convexity(E0, convex) :- edge(E0), curve(E0, line).`
  - `same_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).`
  - `ex_coaxial__side_concave(F0) :- face(F0), parallel(F0, F1), side(F1, concave), surface(F0, cylinder).`
  - `false :- edge(E0), convexity(E0, concave), equal_length(E0, E1).`
  - `surface(F0, cylinder) :- face(F0), side(F0, convex).`
  - `false :- face(F0), perpendicular(F0, F1).`
  - `congruent(F0, F2) ; same_radius(F0, F1) :- face(F2), congruent(F0, F1), parallel(F0, F2), surface(F2, plane).`
  - `coplanar(F0, F2) ; same_radius(F0, F2) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).`
- **pairs** (– natural):
  - `false :- face(F0), perpendicular(F0, F1), perpendicular(F0, F2), perpendicular(F1, F2).`
  - `convexity(E0, convex) ; side(F0, convex) ; surface(F1, plane) :- face(F0), face_edge(F0, E0), parallel(F0, F1).`
  - `ex_adjacent__side_convex(F1) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).`
  - `ex_perpendicular__side_concave(F0) :- face(F0), congruent(F0, F1), congruent(F0, F2), congruent(F1, F2).`
  - `ex_adjacent_edge__surface_cylinder(E0) :- edge(E0), convexity(E0, concave).`
  - `ex_perpendicular__side_concave(F0) :- face(F0), congruent(F0, F1), curve(E0, line), face_edge(F0, E0).`
  - `ex_equal_length__curve_line(E1) :- face(F0), convexity(E0, concave), face_edge(F0, E0), face_edge(F0, E1).`
  - `face_edge(F0, E1) :- face(F0), equal_length(E0, E1), face_edge(F0, E0), side(F0, convex).`
  - `ex_adjacent__side_convex(F1) :- face(F0), congruent(F0, F1), side(F0, concave).`
  - `ex_adjacent__curve_line(F2) :- face(F0), congruent(F0, F1), parallel(F0, F2), surface(F0, plane).`
- **cover** (– natural):
  - `parallel(F0, F1) ; surface(F1, cylinder) ; surface(F0, plane) :- face(F0), face_edge(F0, E0), face_edge(F1, E0).`
  - `F0 = F2 :- face(F0), parallel(F0, F1), same_radius(F1, F2), surface(F0, cylinder).`
  - `congruent(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).`
  - `coaxial(F0, F2) ; smaller_radius(F0, F1) :- face(F0), parallel(F0, F1), side(F0, convex), smaller_radius(F2, F1).`
  - `ex_congruent__surface_plane(F0) :- face(F0), convexity(E0, concave), face_edge(F0, E0).`
  - `congruent(F0, F1) ; smaller_radius(F1, F0) ; side(F1, convex) :- face(F0), parallel(F0, F1), same_area(F1, F2), surface(F0, cylinder).`
  - `ex_smaller_radius_inv__side_concave(F1) :- face(F0), coaxial(F0, F1), side(F0, convex).`
  - `ex_adjacent__side_convex(F1) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).`
  - `surface(F0, plane) ; surface(F1, plane) ; surface(F2, plane) :- face(F0), parallel(F0, F1), parallel(F0, F2), parallel(F1, F2).`
  - `ex_adjacent__surface_cylinder(F0) :- face(F0), surface(F0, plane).`
