# Pattern selection: held-out evaluation

Pool `experimental_results/2026-12-24_pattern_filtering/5_group.json.gz` (579 classes; steps applied: filter_tautologies, filter_growth, group_duplicates). Similarity: Jaccard over the chosen classes. Random: mean of 5 draws.

## Protocol: parts

| selector | natural size | acc@nat | acc@1 | acc@2 | acc@5 | acc@10 | acc@20 | acc@50 | acc@100 | acc@200 | map@nat | map@1 | map@2 | map@5 | map@10 | map@20 | map@50 | map@100 | map@200 | rho@nat | rho@1 | rho@2 | rho@5 | rho@10 | rho@20 | rho@50 | rho@100 | rho@200 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| random | – |  | 0.083 | 0.132 | 0.269 | 0.446 | 0.578 | 0.698 | 0.775 | 0.870 |  | 0.071 | 0.106 | 0.197 | 0.322 | 0.418 | 0.521 | 0.588 | 0.670 |  | 0.037 | 0.075 | 0.139 | 0.192 | 0.234 | 0.262 | 0.274 | 0.282 |
| mdl | 7, 8 | 0.850 | 0.091 | 0.182 | 0.627 | 0.873 | 0.936 | 0.957 | 0.961 | 0.961 | 0.708 | 0.089 | 0.161 | 0.496 | 0.740 | 0.780 | 0.792 | 0.763 | 0.753 | 0.128 | 0.017 | 0.052 | 0.114 | 0.136 | 0.159 | 0.198 | 0.254 | 0.272 |
| fl | – |  | 0.091 | 0.182 | 0.311 | 0.448 | 0.595 | 0.707 | 0.855 | 0.959 |  | 0.076 | 0.151 | 0.248 | 0.335 | 0.439 | 0.533 | 0.661 | 0.758 |  | 0.070 | 0.080 | 0.113 | 0.191 | 0.202 | 0.274 | 0.276 | 0.288 |
| pairs | – |  | 0.091 | 0.182 | 0.623 | 0.941 | 0.952 | 0.961 | 0.961 | 0.961 |  | 0.083 | 0.135 | 0.447 | 0.748 | 0.775 | 0.778 | 0.778 | 0.769 |  | 0.051 | 0.138 | 0.178 | 0.204 | 0.236 | 0.278 | 0.283 | 0.284 |
| cover | – |  | 0.091 | 0.182 | 0.577 | 0.802 | 0.936 | 0.959 | 0.959 | 0.959 |  | 0.074 | 0.133 | 0.385 | 0.567 | 0.719 | 0.745 | 0.767 | 0.772 |  | 0.134 | 0.159 | 0.203 | 0.259 | 0.288 | 0.292 | 0.291 | 0.285 |
| all | 579 | 0.961 |  |  |  |  |  |  |  |  | 0.761 |  |  |  |  |  |  |  |  | 0.288 |  |  |  |  |  |  |  |  |

## Protocol: families

| selector | natural size | map@nat | map@1 | map@2 | map@5 | map@10 | map@20 | map@50 | map@100 | map@200 | p1@nat | p1@1 | p1@2 | p1@5 | p1@10 | p1@20 | p1@50 | p1@100 | p1@200 | rho@nat | rho@1 | rho@2 | rho@5 | rho@10 | rho@20 | rho@50 | rho@100 | rho@200 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| random | – |  | 0.153 | 0.196 | 0.256 | 0.364 | 0.503 | 0.624 | 0.722 | 0.784 |  | 0.170 | 0.233 | 0.342 | 0.486 | 0.680 | 0.810 | 0.920 | 0.995 |  | 0.075 | 0.109 | 0.198 | 0.243 | 0.276 | 0.301 | 0.304 | 0.308 |
| mdl | 6 | 0.446 | 0.181 | 0.274 | 0.446 | 0.705 | 0.741 | 0.768 | 0.788 | 0.768 | 0.567 | 0.183 | 0.315 | 0.567 | 0.905 | 0.934 | 0.988 | 0.994 | 0.994 | 0.230 | 0.154 | 0.220 | 0.230 | 0.246 | 0.245 | 0.305 | 0.304 | 0.308 |
| fl | – |  | 0.136 | 0.225 | 0.282 | 0.405 | 0.622 | 0.778 | 0.789 | 0.780 |  | 0.155 | 0.257 | 0.353 | 0.517 | 0.808 | 1.000 | 0.994 | 0.994 |  | 0.093 | 0.148 | 0.168 | 0.277 | 0.294 | 0.313 | 0.310 | 0.313 |
| pairs | – |  | 0.181 | 0.274 | 0.592 | 0.681 | 0.738 | 0.786 | 0.818 | 0.799 |  | 0.183 | 0.315 | 0.756 | 0.907 | 0.982 | 0.976 | 0.994 | 0.994 |  | 0.154 | 0.220 | 0.244 | 0.299 | 0.301 | 0.299 | 0.297 | 0.298 |
| cover | – |  | 0.215 | 0.348 | 0.445 | 0.648 | 0.775 | 0.813 | 0.821 | 0.807 |  | 0.214 | 0.370 | 0.547 | 0.903 | 0.988 | 0.981 | 0.981 | 0.994 |  | 0.065 | 0.135 | 0.232 | 0.287 | 0.295 | 0.298 | 0.298 | 0.299 |
| all | 579 | 0.788 |  |  |  |  |  |  |  |  | 0.994 |  |  |  |  |  |  |  |  | 0.307 |  |  |  |  |  |  |  |  |

Selections on the 14 train families (first 10, or up to the natural size):

- **mdl** (6 natural):
  - `?- coaxial(F0, F1), side(F0, concave).`
  - `?- convexity(E0, concave), curve(E1, circle), face_edge(F0, E0), face_edge(F0, E1).`
  - `?- curve(E0, circle), face_edge(F0, E0), same_area(F0, F1), surface(F1, plane).`
  - `?- curve(E0, line).`
  - `?- coplanar(F0, F1).`
  - `?- coplanar(F0, F1), curve(E0, circle), face_edge(F0, E0).`
- **fl** (– natural):
  - `?- coaxial(F0, F1), convexity(E0, concave), face_edge(F0, E0), smaller_radius(F1, F2).`
  - `?- coaxial(F0, F1), congruent(F2, F3), parallel(F2, F3), perpendicular(F0, F2), side(F0, convex).`
  - `?- side(F0, convex), surface(F0, cone).`
  - `?- coaxial(F0, F1), convexity(E0, concave), face_edge(F2, E0), perpendicular(F0, F2), side(F0, concave).`
  - `?- adjacent(F0, F1, E0), convexity(E0, concave), perpendicular(F0, F2), perpendicular(F1, F2), side(F2, convex).`
  - `?- convexity(E0, concave), face_edge(F0, E0), face_edge(F1, E0), parallel(F0, F1), surface(F0, cylinder).`
  - `?- face_edge(F0, E0), face_edge(F1, E0), perpendicular(F0, F2), same_radius(F1, F2), surface(F0, cylinder).`
  - `?- coaxial(F0, F1), convexity(E0, concave), equal_length(E0, E1), face_edge(F0, E0), surface(F1, cone).`
  - `?- coaxial(F0, F1), side(F0, concave), smaller_radius(F2, F1), smaller_radius(F3, F2).`
  - `?- adjacent(F0, F1, E0), coaxial(F0, F1), perpendicular(F0, F2), side(F0, concave).`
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
  - `?- adjacent(F0, F1, E0), side(F0, convex), surface(F1, cylinder).`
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
