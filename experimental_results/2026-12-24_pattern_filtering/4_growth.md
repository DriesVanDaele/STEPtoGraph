# Instance growth (instances <= 1.0 x (faces + edges) on every sampled part)

Input experimental_results/2026-12-24_pattern_filtering/1_tautologies.json.gz: 3068 classes; sample: largest (22 parts); limit 20,000,000 inferences per query and part.

Kept 714, removed 2354 (439 over the inference limit).

Ratio quantiles (classes within the limit): 50% 3.886, 75% 24.691, 90% 102.500, 99% 770.67, max 1541.3.

## Largest ratios among the removed

- `?- equal_length(E0, E1), face_edge(F0, E0), face_edge(F1, E1), surface(F0, plane), surface(F1, plane).` (over the limit, gear_01; 438 parts)
- `?- parallel(F0, F1), parallel(F0, F2), parallel(F1, F2), same_area(F0, F3).` (over the limit, knob_12; 406 parts)
- `?- adjacent(F0, F1, E0), congruent(F0, F2), parallel(F1, F2).` (over the limit, gear_01; 394 parts)
- `?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), surface(F1, plane).` (over the limit, gear_01; 375 parts)
- `?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), parallel(F0, F2), surface(F1, plane).` (over the limit, gear_01; 374 parts)
- `?- equal_length(E0, E1), equal_length(E0, E2), equal_length(E1, E2).` (over the limit, gear_01; 371 parts)
- `?- equal_length(E0, E1), face_edge(F0, E0), face_edge(F0, E1), parallel(F0, F1), same_area(F0, F1).` (over the limit, gear_01; 370 parts)
- `?- congruent(F0, F1), parallel(F0, F2), parallel(F1, F2), same_area(F0, F3), surface(F3, plane).` (over the limit, gear_01; 360 parts)
- `?- congruent(F0, F1), parallel(F0, F2), parallel(F1, F2), parallel(F2, F3), surface(F3, cylinder).` (over the limit, knob_12; 330 parts)
- `?- congruent(F0, F1), parallel(F0, F2), parallel(F1, F2), same_area(F2, F3).` (over the limit, knob_12; 324 parts)
- `?- congruent(F0, F1), parallel(F0, F1), parallel(F0, F2), parallel(F0, F3), same_area(F2, F3).` (over the limit, flange_12; 319 parts)
- `?- curve(E0, line), face_edge(F0, E0), parallel(F0, F1), same_area(F1, F2), surface(F1, plane).` (over the limit, gear_01; 318 parts)
- `?- congruent(F0, F1), parallel(F0, F2), parallel(F2, F3), side(F2, concave), surface(F3, cylinder).` (over the limit, knob_12; 318 parts)
- `?- congruent(F0, F1), parallel(F0, F2), parallel(F1, F2), parallel(F2, F3), side(F3, concave).` (over the limit, flange_12; 317 parts)
- `?- congruent(F0, F1), parallel(F0, F2), parallel(F2, F3), surface(F2, cylinder), surface(F3, cylinder).` (over the limit, knob_12; 317 parts)

## Kept, closest to the bound

- `?- coaxial(F0, F1), equal_length(E0, E1), face_edge(F0, E0), face_edge(F1, E1), side(F0, concave).` (ratio 1.00, 64 instances, flange_12)
- `?- adjacent(F0, F1, E0), coaxial(F0, F1), smaller_radius(F0, F2).` (ratio 1.00, 64 instances, flange_12)
- `?- congruent(F0, F1), parallel(F0, F2), side(F2, convex), smaller_radius(F2, F3), surface(F2, cylinder).` (ratio 1.00, 96 instances, tube_04)
- `?- congruent(F0, F1), parallel(F0, F2), smaller_radius(F2, F3), surface(F0, plane), surface(F2, cone).` (ratio 1.00, 64 instances, flange_12)
- `?- adjacent(F0, F1, E0), same_radius(F0, F1), smaller_radius(F0, F2).` (ratio 1.00, 96 instances, flange_12)
- `?- same_radius(F0, F1), side(F2, convex), smaller_radius(F0, F2), smaller_radius(F2, F3), surface(F2, cylinder).` (ratio 1.00, 30 instances, tube_04)
- `?- adjacent(F0, F1, E0), side(F0, concave), smaller_radius(F1, F2).` (ratio 1.00, 96 instances, flange_12)
- `?- convexity(E0, convex), face_edge(F0, E0), perpendicular(F0, F1), side(F2, concave), smaller_radius(F0, F2).` (ratio 0.97, 32 instances, hinge_06)
- `?- convexity(E0, concave), face_edge(F0, E0), perpendicular(F0, F1), side(F1, convex).` (ratio 0.96, 120 instances, housing_03)
- `?- adjacent(F0, F1, E0), convexity(E0, concave), perpendicular(F0, F1), perpendicular(F0, F2), side(F2, convex).` (ratio 0.96, 80 instances, housing_03)
