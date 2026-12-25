# Pattern selection: held-out evaluation

Pool `experimental_results/2026-12-24_pattern_filtering/1_tautologies.json.gz` (3068 classes; steps applied: filter_tautologies). Similarity: Jaccard over the chosen classes. Random: mean of 5 draws.

## Protocol: parts

| selector | natural size | acc@nat | acc@1 | acc@2 | acc@5 | acc@10 | acc@20 | acc@50 | acc@100 | acc@200 | map@nat | map@1 | map@2 | map@5 | map@10 | map@20 | map@50 | map@100 | map@200 | rho@nat | rho@1 | rho@2 | rho@5 | rho@10 | rho@20 | rho@50 | rho@100 | rho@200 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| random | – |  | 0.089 | 0.147 | 0.345 | 0.518 | 0.689 | 0.811 | 0.885 | 0.937 |  | 0.077 | 0.112 | 0.254 | 0.373 | 0.496 | 0.619 | 0.689 | 0.744 |  | 0.051 | 0.086 | 0.151 | 0.205 | 0.237 | 0.260 | 0.275 | 0.285 |
| ig | – |  | 0.091 | 0.136 | 0.364 | 0.464 | 0.573 | 0.695 | 0.830 | 0.900 |  | 0.091 | 0.136 | 0.353 | 0.430 | 0.510 | 0.611 | 0.708 | 0.754 |  | 0.000 | 0.000 | 0.006 | 0.045 | 0.070 | 0.107 | 0.182 | 0.228 |
| mdl | 6, 9 | 0.832 | 0.091 | 0.182 | 0.673 | 0.936 | 0.957 | 0.961 | 0.961 | 0.961 | 0.725 | 0.089 | 0.170 | 0.581 | 0.816 | 0.822 | 0.797 | 0.798 | 0.790 | 0.098 | 0.015 | 0.037 | 0.085 | 0.110 | 0.129 | 0.166 | 0.178 | 0.234 |
| all | 3068 | 0.961 | 0.050 | 0.068 | 0.159 | 0.239 | 0.318 | 0.559 | 0.848 | 0.902 | 0.773 | 0.046 | 0.053 | 0.129 | 0.178 | 0.229 | 0.418 | 0.666 | 0.706 | 0.297 | 0.003 | 0.011 | 0.034 | 0.101 | 0.143 | 0.198 | 0.225 | 0.268 |

## Protocol: families

| selector | natural size | map@nat | map@1 | map@2 | map@5 | map@10 | map@20 | map@50 | map@100 | map@200 | p1@nat | p1@1 | p1@2 | p1@5 | p1@10 | p1@20 | p1@50 | p1@100 | p1@200 | rho@nat | rho@1 | rho@2 | rho@5 | rho@10 | rho@20 | rho@50 | rho@100 | rho@200 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| random | – |  | 0.149 | 0.206 | 0.304 | 0.377 | 0.485 | 0.700 | 0.748 | 0.785 |  | 0.156 | 0.224 | 0.359 | 0.487 | 0.675 | 0.923 | 0.966 | 0.994 |  | 0.038 | 0.055 | 0.141 | 0.214 | 0.258 | 0.287 | 0.288 | 0.290 |
| ig | – |  | 0.245 | 0.290 | 0.426 | 0.465 | 0.714 | 0.647 | 0.755 | 0.806 |  | 0.245 | 0.315 | 0.477 | 0.551 | 0.850 | 0.878 | 0.964 | 0.994 |  | 0.000 | 0.044 | 0.047 | 0.052 | 0.147 | 0.257 | 0.264 | 0.272 |
| mdl | 6 | 0.600 | 0.222 | 0.301 | 0.592 | 0.698 | 0.807 | 0.820 | 0.776 | 0.755 | 0.704 | 0.224 | 0.305 | 0.700 | 0.890 | 1.000 | 0.994 | 1.000 | 0.994 | 0.181 | 0.044 | 0.108 | 0.181 | 0.297 | 0.295 | 0.294 | 0.296 | 0.289 |
| all | 3068 | 0.815 | 0.119 | 0.119 | 0.272 | 0.324 | 0.449 | 0.626 | 0.754 | 0.775 | 1.000 | 0.119 | 0.119 | 0.297 | 0.399 | 0.521 | 0.789 | 0.994 | 0.994 | 0.296 | 0.000 | 0.000 | 0.065 | 0.169 | 0.174 | 0.264 | 0.272 | 0.282 |

Selections on the 14 train families (first 10, or up to the natural size):

- **ig** (– natural):
  - `?- adjacent(F0, F1, E0), curve(E0, line), perpendicular(F0, F2), perpendicular(F1, F2).`
  - `?- congruent(F0, F1), perpendicular(F0, F2), surface(F2, cylinder).`
  - `?- congruent(F0, F1), curve(E0, circle), face_edge(F2, E0), parallel(F0, F1), perpendicular(F0, F2).`
  - `?- congruent(F0, F1), perpendicular(F0, F2), same_area(F2, F3), surface(F0, plane), surface(F2, plane).`
  - `?- perpendicular(F0, F1), side(F0, concave).`
  - `?- congruent(F0, F1), perpendicular(F0, F2), perpendicular(F2, F3), side(F3, concave).`
  - `?- congruent(F0, F1), perpendicular(F0, F2), perpendicular(F2, F3), side(F3, concave), surface(F0, plane).`
  - `?- congruent(F0, F1), parallel(F0, F2), perpendicular(F0, F3), side(F2, concave).`
  - `?- congruent(F0, F1), parallel(F0, F1), parallel(F0, F2), perpendicular(F2, F3), side(F3, concave).`
  - `?- adjacent(F0, F1, E0), curve(E0, circle), curve(E1, line), face_edge(F0, E1), side(F1, concave).`
- **mdl** (6 natural):
  - `?- perpendicular(F0, F1), side(F0, concave).`
  - `?- coaxial(F0, F1), side(F0, concave), smaller_radius(F2, F1).`
  - `?- convexity(E0, concave), curve(E1, circle), face_edge(F0, E0), face_edge(F0, E1).`
  - `?- congruent(F0, F1), parallel(F0, F2), same_area(F2, F3), surface(F0, cylinder), surface(F2, plane).`
  - `?- side(F0, convex), smaller_radius(F0, F1).`
  - `?- coplanar(F0, F1).`
