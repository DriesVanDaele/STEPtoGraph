# Pattern selection: held-out evaluation

Pool `experimental_results/2026-12-24_pattern_filtering/5_group_r10.json.gz` (1223 classes; steps applied: filter_tautologies, filter_growth, group_duplicates). Similarity: Jaccard over the chosen classes. Random: mean of 5 draws.

## Protocol: parts

| selector | natural size | acc@nat | acc@1 | acc@2 | acc@5 | acc@10 | acc@20 | acc@50 | acc@100 | acc@200 | map@nat | map@1 | map@2 | map@5 | map@10 | map@20 | map@50 | map@100 | map@200 | rho@nat | rho@1 | rho@2 | rho@5 | rho@10 | rho@20 | rho@50 | rho@100 | rho@200 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| random | – |  | 0.082 | 0.129 | 0.305 | 0.481 | 0.632 | 0.796 | 0.873 | 0.941 |  | 0.070 | 0.103 | 0.221 | 0.350 | 0.459 | 0.596 | 0.671 | 0.739 |  | 0.049 | 0.082 | 0.146 | 0.186 | 0.238 | 0.264 | 0.271 | 0.280 |
| mdl | 7 | 0.841 | 0.091 | 0.182 | 0.682 | 0.882 | 0.948 | 0.957 | 0.952 | 0.961 | 0.753 | 0.089 | 0.170 | 0.588 | 0.774 | 0.788 | 0.797 | 0.788 | 0.759 | 0.115 | 0.015 | 0.037 | 0.088 | 0.127 | 0.141 | 0.163 | 0.189 | 0.267 |
| fl | – |  | 0.091 | 0.159 | 0.327 | 0.443 | 0.636 | 0.795 | 0.850 | 0.961 |  | 0.079 | 0.125 | 0.244 | 0.329 | 0.485 | 0.618 | 0.667 | 0.766 |  | 0.074 | 0.125 | 0.132 | 0.160 | 0.210 | 0.261 | 0.283 | 0.291 |
| pairs | – |  | 0.091 | 0.182 | 0.670 | 0.884 | 0.964 | 0.964 | 0.964 | 0.961 |  | 0.087 | 0.153 | 0.496 | 0.690 | 0.787 | 0.816 | 0.832 | 0.812 |  | 0.021 | 0.082 | 0.178 | 0.212 | 0.243 | 0.257 | 0.272 | 0.280 |
| cover | – |  | 0.091 | 0.182 | 0.611 | 0.845 | 0.905 | 0.964 | 0.961 | 0.961 |  | 0.074 | 0.133 | 0.400 | 0.604 | 0.670 | 0.760 | 0.786 | 0.782 |  | 0.134 | 0.152 | 0.224 | 0.267 | 0.285 | 0.291 | 0.289 | 0.289 |
| all | 1223 | 0.961 |  |  |  |  |  |  |  |  | 0.761 |  |  |  |  |  |  |  |  | 0.287 |  |  |  |  |  |  |  |  |

## Protocol: families

| selector | natural size | map@nat | map@1 | map@2 | map@5 | map@10 | map@20 | map@50 | map@100 | map@200 | p1@nat | p1@1 | p1@2 | p1@5 | p1@10 | p1@20 | p1@50 | p1@100 | p1@200 | rho@nat | rho@1 | rho@2 | rho@5 | rho@10 | rho@20 | rho@50 | rho@100 | rho@200 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| random | – |  | 0.128 | 0.165 | 0.307 | 0.369 | 0.456 | 0.657 | 0.710 | 0.779 |  | 0.142 | 0.183 | 0.371 | 0.486 | 0.623 | 0.867 | 0.946 | 0.999 |  | 0.026 | 0.077 | 0.183 | 0.208 | 0.268 | 0.287 | 0.294 | 0.294 |
| mdl | 6 | 0.645 | 0.222 | 0.301 | 0.655 | 0.687 | 0.808 | 0.824 | 0.808 | 0.802 | 0.778 | 0.224 | 0.305 | 0.778 | 0.804 | 0.994 | 1.000 | 1.000 | 0.994 | 0.187 | 0.044 | 0.108 | 0.176 | 0.287 | 0.296 | 0.301 | 0.303 | 0.303 |
| fl | – |  | 0.203 | 0.311 | 0.418 | 0.551 | 0.645 | 0.768 | 0.755 | 0.750 |  | 0.205 | 0.341 | 0.534 | 0.673 | 0.835 | 1.000 | 1.000 | 1.000 |  | 0.087 | 0.164 | 0.245 | 0.251 | 0.299 | 0.303 | 0.300 | 0.299 |
| pairs | – |  | 0.245 | 0.254 | 0.535 | 0.726 | 0.785 | 0.778 | 0.790 | 0.819 |  | 0.245 | 0.312 | 0.646 | 0.952 | 0.997 | 1.000 | 0.994 | 1.000 |  | 0.000 | 0.176 | 0.239 | 0.281 | 0.282 | 0.285 | 0.289 | 0.293 |
| cover | – |  | 0.215 | 0.378 | 0.538 | 0.701 | 0.699 | 0.804 | 0.831 | 0.825 |  | 0.214 | 0.388 | 0.695 | 0.978 | 0.966 | 1.000 | 1.000 | 1.000 |  | 0.065 | 0.171 | 0.286 | 0.284 | 0.287 | 0.296 | 0.295 | 0.294 |
| all | 1223 | 0.807 |  |  |  |  |  |  |  |  | 1.000 |  |  |  |  |  |  |  |  | 0.296 |  |  |  |  |  |  |  |  |

Selections on the 14 train families (first 10, or up to the natural size):

- **mdl** (6 natural):
  - `?- perpendicular(F0, F1), side(F0, concave).`
  - `?- coaxial(F0, F1), side(F0, concave), smaller_radius(F2, F1).`
  - `?- convexity(E0, concave), curve(E1, circle), face_edge(F0, E0), face_edge(F0, E1).`
  - `?- congruent(F0, F1), surface(F0, cylinder).`
  - `?- congruent(F0, F1), parallel(F0, F2), side(F2, concave), surface(F1, plane).`
  - `?- side(F0, convex), smaller_radius(F0, F1).`
- **fl** (– natural):
  - `?- smaller_radius(F0, F1), smaller_radius(F1, F2).`
  - `?- adjacent(F0, F1, E0), perpendicular(F0, F2), perpendicular(F1, F2), side(F2, convex).`
  - `?- side(F0, convex), surface(F0, cone).`
  - `?- adjacent(F0, F1, E0), convexity(E0, smooth), perpendicular(F0, F2), perpendicular(F1, F2), side(F2, concave).`
  - `?- convexity(E0, concave), face_edge(F0, E0), parallel(F0, F1), smaller_radius(F0, F2), smaller_radius(F1, F2).`
  - `?- adjacent(F0, F1, E0), convexity(E0, smooth), perpendicular(F0, F2), smaller_radius(F2, F0).`
  - `?- convexity(E0, concave), face_edge(F0, E0), perpendicular(F0, F1).`
  - `?- adjacent(F0, F1, E0), curve(E0, line), curve(E1, circle), face_edge(F0, E1), side(F1, concave).`
  - `?- adjacent(F0, F1, E0), convexity(E0, concave), perpendicular(F0, F2), perpendicular(F1, F2), side(F2, convex).`
  - `?- adjacent(F0, F1, E0), convexity(E0, concave), perpendicular(F0, F2), side(F2, convex), surface(F1, plane).`
- **pairs** (– natural):
  - `?- adjacent(F0, F1, E0), curve(E0, line), perpendicular(F0, F2), perpendicular(F1, F2).`
  - `?- convexity(E0, concave), curve(E1, circle), face_edge(F0, E0), face_edge(F0, E1).`
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), curve(E0, circle), side(F1, concave).`
  - `?- curve(E0, line), face_edge(F0, E0), parallel(F0, F1), side(F1, concave).`
  - `?- congruent(F0, F1), parallel(F0, F2), parallel(F0, F3), same_radius(F2, F3), surface(F0, plane).`
  - `?- side(F0, concave), smaller_radius(F1, F0).`
  - `?- curve(E0, circle), equal_length(E0, E1), face_edge(F0, E0), face_edge(F0, E1), same_area(F0, F1).`
  - `?- adjacent(F0, F1, E0), convexity(E0, concave), parallel(F0, F2), same_area(F0, F2).`
  - `?- congruent(F0, F1), parallel(F0, F2), surface(F1, plane), surface(F2, cylinder).`
  - `?- adjacent(F0, F1, E0), equal_length(E0, E1), face_edge(F0, E1), side(F1, convex).`
- **cover** (– natural):
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), curve(E0, circle), side(F1, convex).`
  - `?- convexity(E0, concave), face_edge(F0, E0), parallel(F0, F1), same_radius(F1, F2).`
  - `?- smaller_radius(F0, F1), smaller_radius(F1, F2), surface(F1, cylinder).`
  - `?- congruent(F0, F1), parallel(F0, F2), same_area(F2, F3), side(F0, concave), surface(F2, plane).`
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), side(F1, concave), surface(F0, plane), surface(F1, cylinder).`
  - `?- adjacent(F0, F1, E0), perpendicular(F0, F2), perpendicular(F1, F2), surface(F2, cylinder).`
  - `?- coaxial(F0, F1), smaller_radius(F0, F2), smaller_radius(F2, F3).`
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), parallel(F1, F2), surface(F1, plane).`
  - `?- adjacent(F0, F1, E0), coaxial(F0, F1).`
  - `?- curve(E0, line), face_edge(F0, E0), surface(F0, cylinder).`
