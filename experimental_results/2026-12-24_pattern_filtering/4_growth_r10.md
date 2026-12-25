# Instance growth (instances <= 10.0 x (faces + edges) on every sampled part)

Input experimental_results/2026-12-24_pattern_filtering/1_tautologies.json.gz: 3068 classes; sample: largest (22 parts); limit 20,000,000 inferences per query and part.

Kept 1663, removed 1405 (439 over the inference limit).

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

- `?- convexity(E0, concave), face_edge(F0, E0), perpendicular(F0, F1).` (ratio 9.98, 960 instances, housing_03)
- `?- parallel(F0, F1), perpendicular(F0, F2), side(F0, convex), smaller_radius(F1, F3), surface(F0, cylinder).` (ratio 9.87, 1,056 instances, pocket_plate_00)
- `?- parallel(F0, F1), perpendicular(F0, F2), side(F0, convex), smaller_radius(F0, F3), smaller_radius(F1, F3).` (ratio 9.87, 1,056 instances, pocket_plate_00)
- `?- congruent(F0, F1), parallel(F0, F2), parallel(F1, F2), surface(F2, plane).` (ratio 9.79, 1,224 instances, ribbed_plate_04)
- `?- parallel(F0, F1), parallel(F0, F2), side(F1, concave), smaller_radius(F2, F1).` (ratio 9.75, 901 instances, flange_12)
- `?- coaxial(F0, F1), parallel(F2, F3), smaller_radius(F0, F2), smaller_radius(F0, F3), surface(F1, cylinder).` (ratio 9.71, 2,040 instances, knob_12)
- `?- coaxial(F0, F1), parallel(F2, F3), smaller_radius(F0, F1), smaller_radius(F0, F2), smaller_radius(F0, F3).` (ratio 9.71, 2,040 instances, knob_12)
- `?- coaxial(F0, F1), same_radius(F0, F2), same_radius(F1, F2).` (ratio 9.71, 2,040 instances, knob_12)
- `?- coaxial(F0, F1), coaxial(F0, F2), same_radius(F1, F2), smaller_radius(F0, F3).` (ratio 9.71, 2,040 instances, knob_12)
- `?- convexity(E0, concave), convexity(E1, concave), face_edge(F0, E0), face_edge(F1, E1), perpendicular(F0, F1).` (ratio 9.69, 804 instances, housing_03)
