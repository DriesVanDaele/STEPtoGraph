# Pattern selection: held-out evaluation

Pool `experimental_results/2026-12-24_pattern_filtering/3_group_duplicates.json.gz` (1906 classes; steps applied: filter_tautologies, group_duplicates). Similarity: Jaccard over the chosen classes. Random: mean of 5 draws.

## Protocol: parts

| selector | natural size | acc@nat | acc@1 | acc@2 | acc@5 | acc@10 | acc@20 | acc@50 | acc@100 | acc@200 | map@nat | map@1 | map@2 | map@5 | map@10 | map@20 | map@50 | map@100 | map@200 | rho@nat | rho@1 | rho@2 | rho@5 | rho@10 | rho@20 | rho@50 | rho@100 | rho@200 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| random | – |  | 0.082 | 0.126 | 0.278 | 0.494 | 0.651 | 0.801 | 0.875 | 0.940 |  | 0.069 | 0.097 | 0.208 | 0.352 | 0.474 | 0.610 | 0.685 | 0.742 |  | 0.043 | 0.079 | 0.132 | 0.190 | 0.230 | 0.264 | 0.276 | 0.286 |
| mdl | 7, 8, 9 | 0.868 | 0.091 | 0.182 | 0.673 | 0.902 | 0.945 | 0.957 | 0.959 | 0.957 | 0.773 | 0.089 | 0.170 | 0.581 | 0.800 | 0.817 | 0.799 | 0.796 | 0.785 | 0.104 | 0.015 | 0.037 | 0.085 | 0.104 | 0.121 | 0.159 | 0.181 | 0.252 |
| fl | – |  | 0.091 | 0.155 | 0.307 | 0.427 | 0.627 | 0.832 | 0.916 | 0.964 |  | 0.076 | 0.112 | 0.225 | 0.327 | 0.492 | 0.650 | 0.725 | 0.767 |  | 0.107 | 0.131 | 0.133 | 0.138 | 0.182 | 0.264 | 0.285 | 0.294 |
| pairs | – |  | 0.091 | 0.182 | 0.686 | 0.934 | 0.961 | 0.964 | 0.961 | 0.964 |  | 0.087 | 0.153 | 0.515 | 0.760 | 0.796 | 0.818 | 0.829 | 0.820 |  | 0.021 | 0.082 | 0.177 | 0.240 | 0.253 | 0.266 | 0.269 | 0.283 |
| cover | – |  | 0.091 | 0.182 | 0.625 | 0.841 | 0.932 | 0.964 | 0.961 | 0.961 |  | 0.074 | 0.123 | 0.415 | 0.586 | 0.672 | 0.744 | 0.769 | 0.770 |  | 0.126 | 0.174 | 0.248 | 0.265 | 0.293 | 0.297 | 0.299 | 0.295 |
| lasso | 43, 46, 47, 50 | 0.964 | 0.091 | 0.136 | 0.250 | 0.482 | 0.834 | 0.964 | 0.964 | 0.961 | 0.781 | 0.080 | 0.109 | 0.189 | 0.361 | 0.666 | 0.781 | 0.785 | 0.780 | 0.252 | 0.015 | 0.036 | 0.085 | 0.155 | 0.212 | 0.258 | 0.264 | 0.266 |
| all | 1906 | 0.964 |  |  |  |  |  |  |  |  | 0.769 |  |  |  |  |  |  |  |  | 0.298 |  |  |  |  |  |  |  |  |

## Protocol: families

| selector | natural size | map@nat | map@1 | map@2 | map@5 | map@10 | map@20 | map@50 | map@100 | map@200 | p1@nat | p1@1 | p1@2 | p1@5 | p1@10 | p1@20 | p1@50 | p1@100 | p1@200 | rho@nat | rho@1 | rho@2 | rho@5 | rho@10 | rho@20 | rho@50 | rho@100 | rho@200 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| random | – |  | 0.135 | 0.165 | 0.241 | 0.456 | 0.566 | 0.744 | 0.783 | 0.789 |  | 0.140 | 0.184 | 0.282 | 0.571 | 0.734 | 0.969 | 0.995 | 0.996 |  | 0.041 | 0.103 | 0.154 | 0.219 | 0.221 | 0.291 | 0.297 | 0.293 |
| mdl | 6 | 0.600 | 0.222 | 0.301 | 0.592 | 0.698 | 0.807 | 0.836 | 0.789 | 0.771 | 0.704 | 0.224 | 0.305 | 0.700 | 0.890 | 1.000 | 1.000 | 1.000 | 0.994 | 0.181 | 0.044 | 0.108 | 0.181 | 0.297 | 0.295 | 0.291 | 0.292 | 0.291 |
| fl | – |  | 0.187 | 0.295 | 0.434 | 0.492 | 0.682 | 0.783 | 0.763 | 0.751 |  | 0.188 | 0.307 | 0.540 | 0.633 | 0.911 | 0.988 | 1.000 | 1.000 |  | 0.093 | 0.111 | 0.194 | 0.300 | 0.277 | 0.287 | 0.297 | 0.296 |
| pairs | – |  | 0.245 | 0.254 | 0.476 | 0.767 | 0.810 | 0.816 | 0.812 | 0.825 |  | 0.245 | 0.312 | 0.650 | 1.000 | 1.000 | 1.000 | 1.000 | 1.000 |  | 0.000 | 0.176 | 0.230 | 0.228 | 0.284 | 0.287 | 0.284 | 0.289 |
| cover | – |  | 0.215 | 0.261 | 0.609 | 0.694 | 0.792 | 0.864 | 0.857 | 0.830 |  | 0.214 | 0.304 | 0.695 | 0.877 | 0.978 | 1.000 | 1.000 | 1.000 |  | 0.065 | 0.169 | 0.190 | 0.296 | 0.302 | 0.299 | 0.294 | 0.297 |
| lasso | 81 | 0.795 | 0.165 | 0.249 | 0.348 | 0.631 | 0.724 | 0.787 | 0.805 | 0.795 | 0.994 | 0.190 | 0.275 | 0.466 | 0.806 | 0.957 | 1.000 | 1.000 | 1.000 | 0.283 | 0.044 | 0.097 | 0.200 | 0.271 | 0.263 | 0.275 | 0.286 | 0.281 |
| all | 1906 | 0.821 |  |  |  |  |  |  |  |  | 1.000 |  |  |  |  |  |  |  |  | 0.296 |  |  |  |  |  |  |  |  |

Selections on the 14 train families (first 10, or up to the natural size):

- **mdl** (6 natural):
  - `?- perpendicular(F0, F1), side(F0, concave).`
  - `?- coaxial(F0, F1), side(F0, concave), smaller_radius(F2, F1).`
  - `?- convexity(E0, concave), curve(E1, circle), face_edge(F0, E0), face_edge(F0, E1).`
  - `?- congruent(F0, F1), parallel(F0, F2), same_area(F2, F3), surface(F0, cylinder), surface(F2, plane).`
  - `?- side(F0, convex), smaller_radius(F0, F1).`
  - `?- coplanar(F0, F1).`
- **fl** (– natural):
  - `?- parallel(F0, F1), same_radius(F0, F2), smaller_radius(F1, F3).`
  - `?- congruent(F0, F1), perpendicular(F0, F2), side(F2, convex).`
  - `?- convexity(E0, concave), face_edge(F0, E0), parallel(F0, F1), smaller_radius(F0, F2), smaller_radius(F1, F2).`
  - `?- congruent(F0, F1), perpendicular(F0, F2), perpendicular(F0, F3), side(F2, concave), smaller_radius(F3, F2).`
  - `?- perpendicular(F0, F1).`
  - `?- coaxial(F0, F1), same_radius(F0, F2), side(F0, convex).`
  - `?- adjacent(F0, F1, E0), curve(E0, line), perpendicular(F0, F2), perpendicular(F1, F2), side(F2, convex).`
  - `?- coaxial(F0, F1), congruent(F0, F1), curve(E0, line), face_edge(F2, E0), parallel(F0, F2).`
  - `?- congruent(F0, F1), parallel(F0, F2), side(F2, convex), surface(F2, cone).`
  - `?- adjacent(F0, F1, E0), convexity(E0, concave), perpendicular(F0, F2), perpendicular(F1, F2), side(F2, convex).`
- **pairs** (– natural):
  - `?- adjacent(F0, F1, E0), curve(E0, line), perpendicular(F0, F2), perpendicular(F1, F2).`
  - `?- convexity(E0, concave), curve(E1, circle), face_edge(F0, E0), face_edge(F0, E1).`
  - `?- curve(E0, circle), curve(E1, line), face_edge(F0, E0), face_edge(F0, E1), same_area(F0, F1).`
  - `?- congruent(F0, F1), congruent(F0, F2), same_radius(F1, F2).`
  - `?- congruent(F0, F1), parallel(F0, F2), same_radius(F2, F3), surface(F0, plane).`
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), curve(E0, circle), side(F1, concave).`
  - `?- parallel(F0, F1), parallel(F0, F2), parallel(F1, F2), perpendicular(F0, F3), side(F3, concave).`
  - `?- convexity(E0, concave), face_edge(F0, E0), same_area(F0, F1).`
  - `?- adjacent(F0, F1, E0), convexity(E0, convex), convexity(E1, concave), face_edge(F0, E1), surface(F1, cylinder).`
  - `?- side(F0, concave), smaller_radius(F0, F1), smaller_radius(F1, F2).`
- **cover** (– natural):
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), curve(E0, circle), side(F1, convex).`
  - `?- parallel(F0, F1), parallel(F0, F2), same_radius(F1, F2), surface(F0, cylinder).`
  - `?- parallel(F0, F1), same_radius(F2, F3), side(F0, convex), smaller_radius(F2, F1).`
  - `?- curve(E0, line), face_edge(F0, E0), parallel(F0, F1), same_area(F0, F2), side(F1, concave).`
  - `?- adjacent(F0, F1, E0), convexity(E0, convex), convexity(E1, concave), face_edge(F0, E1), surface(F1, cylinder).`
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), side(F1, concave), surface(F0, plane), surface(F1, cylinder).`
  - `?- parallel(F0, F1), side(F0, convex), smaller_radius(F1, F2), smaller_radius(F3, F1), surface(F1, cylinder).`
  - `?- congruent(F0, F1), congruent(F0, F2), same_radius(F1, F2).`
  - `?- adjacent(F0, F1, E0), coaxial(F0, F1).`
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), parallel(F1, F2), surface(F1, plane).`
- **lasso** (81 natural):
  - `?- curve(E0, circle).`
  - `?- parallel(F0, F1), surface(F0, cylinder), surface(F1, cylinder).`
  - `?- adjacent(F0, F1, E0), parallel(F0, F2), parallel(F1, F2), surface(F2, cylinder).`
  - `?- parallel(F0, F1), parallel(F0, F2), parallel(F1, F2), same_area(F0, F3), surface(F0, plane).`
  - `?- congruent(F0, F1), surface(F0, plane).`
  - `?- side(F0, concave).`
  - `?- congruent(F0, F1), parallel(F0, F2), parallel(F1, F2), side(F2, concave).`
  - `?- equal_length(E0, E1), equal_length(E0, E2), equal_length(E1, E2).`
  - `?- curve(E0, line).`
  - `?- convexity(E0, concave).`
  - `?- curve(E0, line), face_edge(F0, E0), parallel(F0, F1), parallel(F1, F2), same_area(F0, F2).`
  - `?- curve(E0, line), face_edge(F0, E0), parallel(F0, F1), parallel(F0, F2), same_area(F1, F2).`
  - `?- adjacent(F0, F1, E0), congruent(F0, F2), surface(F1, cylinder).`
  - `?- congruent(F0, F1), congruent(F0, F2), congruent(F1, F2), parallel(F0, F3), parallel(F1, F3).`
  - `?- congruent(F0, F1), parallel(F0, F2), surface(F1, plane), surface(F2, cylinder).`
  - `?- congruent(F0, F1), parallel(F0, F2), parallel(F1, F2), same_area(F2, F3).`
  - `?- equal_length(E0, E1), face_edge(F0, E0), face_edge(F0, E1), same_radius(F0, F1).`
  - `?- congruent(F0, F1), parallel(F0, F2), parallel(F1, F2), same_area(F2, F3), surface(F2, plane).`
  - `?- convexity(E0, concave), convexity(E1, concave), face_edge(F0, E0), face_edge(F1, E1), parallel(F0, F1).`
  - `?- equal_length(E0, E1), face_edge(F0, E0), face_edge(F0, E1), side(F0, convex).`
