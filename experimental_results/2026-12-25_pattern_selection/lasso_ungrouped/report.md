# Pattern selection: held-out evaluation

Pool `experimental_results/2026-12-24_pattern_filtering/1_tautologies.json.gz` (3068 classes; steps applied: filter_tautologies). Similarity: Jaccard over the chosen classes. Random: mean of 5 draws.

## Protocol: parts

| selector | natural size | acc@nat | acc@1 | acc@2 | acc@5 | acc@10 | acc@20 | acc@50 | acc@100 | acc@200 | map@nat | map@1 | map@2 | map@5 | map@10 | map@20 | map@50 | map@100 | map@200 | rho@nat | rho@1 | rho@2 | rho@5 | rho@10 | rho@20 | rho@50 | rho@100 | rho@200 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| lasso | 63, 65, 67, 68 | 0.964 | 0.091 | 0.136 | 0.232 | 0.350 | 0.598 | 0.964 | 0.964 | 0.964 | 0.780 | 0.080 | 0.110 | 0.178 | 0.259 | 0.457 | 0.776 | 0.777 | 0.776 | 0.250 | 0.015 | 0.034 | 0.074 | 0.147 | 0.185 | 0.238 | 0.259 | 0.268 |

## Protocol: families

| selector | natural size | map@nat | map@1 | map@2 | map@5 | map@10 | map@20 | map@50 | map@100 | map@200 | p1@nat | p1@1 | p1@2 | p1@5 | p1@10 | p1@20 | p1@50 | p1@100 | p1@200 | rho@nat | rho@1 | rho@2 | rho@5 | rho@10 | rho@20 | rho@50 | rho@100 | rho@200 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| lasso | 139 | 0.797 | 0.146 | 0.186 | 0.297 | 0.341 | 0.601 | 0.772 | 0.793 | 0.798 | 0.981 | 0.150 | 0.218 | 0.420 | 0.457 | 0.711 | 1.000 | 0.988 | 0.981 | 0.291 | 0.196 | 0.196 | 0.196 | 0.207 | 0.222 | 0.278 | 0.289 | 0.289 |

Selections on the 14 train families (first 10, or up to the natural size):

- **lasso** (139 natural):
  - `?- adjacent(F0, F1, E0), parallel(F0, F2), parallel(F1, F2), surface(F2, cylinder).`
  - `?- parallel(F0, F1), surface(F0, cylinder), surface(F1, cylinder).`
  - `?- adjacent(F0, F1, E0), surface(F0, cylinder), surface(F1, plane).`
  - `?- convexity(E0, convex), curve(E0, circle), equal_length(E0, E1), face_edge(F0, E0), surface(F0, plane).`
  - `?- adjacent(F0, F1, E0), convexity(E0, convex), convexity(E1, convex), equal_length(E0, E1), parallel(F0, F1).`
  - `?- curve(E0, circle).`
  - `?- adjacent(F0, F1, E0), convexity(E0, convex), surface(F0, cylinder), surface(F1, plane).`
  - `?- congruent(F0, F1), parallel(F0, F2), parallel(F1, F2), same_area(F0, F3), surface(F3, plane).`
  - `?- face_edge(F0, E0), face_edge(F1, E0), parallel(F0, F2), same_area(F1, F2), surface(F1, plane).`
  - `?- congruent(F0, F1), surface(F0, plane).`
  - `?- parallel(F0, F1), parallel(F0, F2), parallel(F1, F2), same_area(F0, F3), surface(F0, plane).`
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), surface(F1, plane).`
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), parallel(F0, F2), surface(F1, plane).`
  - `?- congruent(F0, F1), parallel(F0, F2), parallel(F1, F2), side(F2, concave).`
  - `?- adjacent(F0, F1, E0), parallel(F0, F2), side(F2, concave), surface(F0, plane), surface(F1, cylinder).`
  - `?- side(F0, concave).`
  - `?- curve(E0, circle), face_edge(F0, E0), parallel(F0, F1), same_area(F0, F2), side(F1, concave).`
  - `?- face_edge(F0, E0), face_edge(F1, E0), parallel(F0, F2), same_area(F0, F2), side(F1, concave).`
  - `?- congruent(F0, F1), parallel(F0, F2), side(F2, concave).`
  - `?- curve(E0, line), equal_length(E0, E1).`
