# Pattern selection: held-out evaluation

Pool `experimental_results/2026-12-25_claudien_features/warmr_r1_complements.json.gz` (1158 classes; steps applied: filter_tautologies, filter_growth, group_duplicates, complements). Similarity: Jaccard over the chosen classes. Random: mean of 5 draws.

## Protocol: families

| selector | natural size | map@nat | map@1 | map@2 | map@5 | map@10 | map@20 | map@50 | map@100 | map@200 | p1@nat | p1@1 | p1@2 | p1@5 | p1@10 | p1@20 | p1@50 | p1@100 | p1@200 | rho@nat | rho@1 | rho@2 | rho@5 | rho@10 | rho@20 | rho@50 | rho@100 | rho@200 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| random | – |  | 0.162 | 0.180 | 0.230 | 0.412 | 0.489 | 0.616 | 0.705 | 0.755 |  | 0.167 | 0.198 | 0.283 | 0.520 | 0.641 | 0.828 | 0.935 | 0.994 |  | 0.037 | 0.074 | 0.154 | 0.205 | 0.232 | 0.303 | 0.305 | 0.305 |
| mdl | 6 | 0.446 | 0.181 | 0.274 | 0.446 | 0.705 | 0.711 | 0.769 | 0.760 | 0.793 | 0.567 | 0.183 | 0.315 | 0.567 | 0.905 | 0.926 | 0.988 | 0.994 | 0.994 | 0.230 | 0.154 | 0.220 | 0.230 | 0.246 | 0.244 | 0.306 | 0.307 | 0.309 |
| fl | – |  | 0.188 | 0.241 | 0.285 | 0.400 | 0.530 | 0.753 | 0.765 | 0.766 |  | 0.189 | 0.261 | 0.353 | 0.513 | 0.711 | 0.994 | 0.994 | 0.994 |  | 0.113 | 0.113 | 0.168 | 0.226 | 0.304 | 0.298 | 0.304 | 0.308 |
| pairs | – |  | 0.181 | 0.274 | 0.592 | 0.693 | 0.744 | 0.751 | 0.781 | 0.794 |  | 0.183 | 0.315 | 0.756 | 0.907 | 0.975 | 0.976 | 0.976 | 0.994 |  | 0.154 | 0.220 | 0.244 | 0.246 | 0.302 | 0.299 | 0.298 | 0.301 |
| cover | – |  | 0.215 | 0.348 | 0.445 | 0.648 | 0.782 | 0.782 | 0.794 | 0.788 |  | 0.214 | 0.370 | 0.547 | 0.903 | 0.981 | 0.981 | 0.981 | 0.981 |  | 0.065 | 0.135 | 0.232 | 0.287 | 0.295 | 0.299 | 0.305 | 0.304 |
| all | 1158 | 0.764 |  |  |  |  |  |  |  |  | 0.994 |  |  |  |  |  |  |  |  | 0.313 |  |  |  |  |  |  |  |  |

Selections on the 14 train families (first 10, or up to the natural size):

- **mdl** (6 natural):
  - `?- coaxial(F0, F1), side(F0, concave).`
  - `?- convexity(E0, concave), curve(E1, circle), face_edge(F0, E0), face_edge(F0, E1).`
  - `?- curve(E0, circle), face_edge(F0, E0), same_area(F0, F1), surface(F1, plane).`
  - `?- curve(E0, line).`
  - `?- coplanar(F0, F1).`
  - `?- coplanar(F0, F1), curve(E0, circle), face_edge(F0, E0).`
- **fl** (– natural):
  - `false :- adjacent(F0, F1, E0), convexity(E0, concave), perpendicular(F0, F2), perpendicular(F1, F2), side(F2, convex).`
  - `?- coaxial(F0, F1), convexity(E0, concave), face_edge(F0, E0), smaller_radius(F1, F2).`
  - `?- coaxial(F0, F1), congruent(F2, F3), parallel(F2, F3), perpendicular(F0, F2), side(F0, convex).`
  - `?- side(F0, convex), surface(F0, cone).`
  - `?- coaxial(F0, F1), convexity(E0, concave), face_edge(F2, E0), perpendicular(F0, F2), side(F0, concave).`
  - `?- adjacent(F0, F1, E0), convexity(E0, concave), perpendicular(F0, F2), perpendicular(F1, F2), side(F2, convex).`
  - `?- convexity(E0, concave), face_edge(F0, E0), face_edge(F1, E0), parallel(F0, F1), surface(F0, cylinder).`
  - `?- face_edge(F0, E0), face_edge(F1, E0), perpendicular(F0, F2), same_radius(F1, F2), surface(F0, cylinder).`
  - `?- coaxial(F0, F1), convexity(E0, concave), equal_length(E0, E1), face_edge(F0, E0), surface(F1, cone).`
  - `false :- adjacent(F0, F1, E0), convexity(E0, concave), parallel(F0, F1), smaller_radius(F2, F0).`
- **pairs** (– natural):
  - `?- coaxial(F0, F1), side(F0, concave).`
  - `?- convexity(E0, concave), curve(E1, circle), face_edge(F0, E0), face_edge(F0, E1).`
  - `?- curve(E0, circle), face_edge(F0, E0), same_area(F0, F1), surface(F1, plane).`
  - `?- parallel(F0, F1), side(F0, concave), side(F1, concave), surface(F0, cylinder), surface(F1, cylinder).`
  - `?- convexity(E0, concave), convexity(E1, convex), curve(E1, line), face_edge(F0, E0), face_edge(F0, E1).`
  - `?- curve(E0, line), face_edge(F0, E0), surface(F0, cylinder).`
  - `?- coaxial(F0, F1), smaller_radius(F0, F2), smaller_radius(F1, F3), smaller_radius(F2, F3).`
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), side(F1, concave), surface(F0, plane), surface(F1, cylinder).`
  - `?- adjacent(F0, F1, E0), convexity(E0, concave), perpendicular(F0, F2), perpendicular(F1, F2), side(F2, concave).`
  - `false :- convexity(E0, concave), curve(E1, circle), face_edge(F0, E0), face_edge(F0, E1).`
- **cover** (– natural):
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), side(F1, convex), surface(F0, plane).`
  - `?- adjacent(F0, F1, E0), side(F2, concave), smaller_radius(F0, F2), surface(F0, cylinder), surface(F1, plane).`
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), side(F1, concave), surface(F0, plane), surface(F1, cylinder).`
  - `?- convexity(E0, concave), curve(E1, circle), face_edge(F0, E0), face_edge(F0, E1).`
  - `?- coaxial(F0, F1), smaller_radius(F0, F2), smaller_radius(F2, F3), surface(F0, cylinder), surface(F1, cylinder).`
  - `?- adjacent(F0, F1, E0), coaxial(F0, F1).`
  - `?- parallel(F0, F1), side(F0, concave), side(F1, concave), surface(F0, cylinder), surface(F1, cylinder).`
  - `?- convexity(E0, concave), convexity(E1, convex), curve(E1, line), face_edge(F0, E0), face_edge(F0, E1).`
  - `?- curve(E0, line), face_edge(F0, E0), surface(F0, cylinder).`
  - `?- parallel(F0, F1), smaller_radius(F0, F2), smaller_radius(F1, F2), smaller_radius(F3, F0), smaller_radius(F3, F1).`
