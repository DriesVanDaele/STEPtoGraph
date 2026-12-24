# Ranking Warmr's pattern classes

3069 classes (part sets) over 440 parts; 5-fold held-out evaluation.

## 1-NN accuracy on held-out parts with the top-k classes

| k | 1 | 2 | 5 | 10 | 20 | 50 | 100 | 200 | 500 | 1000 | 3069 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| IG | 0.091 | 0.136 | 0.364 | 0.464 | 0.573 | 0.695 | 0.830 | 0.900 | 0.961 | 0.961 | 0.961 |
| MDL | 0.091 | 0.155 | 0.245 | 0.436 | 0.530 | 0.732 | 0.836 | 0.955 | 0.964 | 0.961 | 0.961 |
| random | 0.090 | 0.140 | 0.320 | 0.521 | 0.706 | 0.819 | 0.887 | 0.935 | 0.961 | 0.962 | 0.961 |

**Greedy MDL pattern set** (chosen per fold on the training parts, stops when no pattern pays for itself): [7, 6, 7, 7, 6] patterns, held-out 1-NN accuracy 0.814 (random sets of the same size: 0.423).


Mean test IG of the top 50: IG ranking 0.920, MDL ranking 0.915. Spearman between train score and test IG: IG 0.974, MDL 0.967.

## Per family: best one-vs-rest class (MDL), held out

| family | test recall | test false positives | query (best on all parts; not: the family is where it fails) | where the query holds |
|---|---|---|---|---|
| bolt | 20/20 | 0 | `?- adjacent(F0, F1, E0), congruent(F0, F1), perpendicular(F0, F2), side(F2, convex).` | bolt 20 |
| cam | 20/20 | 35 | `not ?- adjacent(F0, F1, E0), congruent(F0, F2), surface(F1, plane).` | bolt 20, collar 20, flange 20, gear 20 |
| collar | 20/20 | 0 | `?- adjacent(F0, F1, E0), perpendicular(F0, F1), smaller_radius(F0, F1).` | collar 20 |
| flange | 20/20 | 82 | `not ?- curve(E0, line).` | bolt 20, collar 20, gear 20, hex_nut 20 |
| gear | 20/20 | 54 | `?- convexity(E0, concave), face_edge(F0, E0), same_area(F0, F1), same_area(F0, F2), same_area(F1, F2).` | gear 20, profile 20, ribbed_plate 20, housing 8 |
| hex_nut | 20/20 | 8 | `?- adjacent(F0, F1, E0), congruent(F0, F1), perpendicular(F0, F2), side(F2, concave).` | hex_nut 20, profile 8 |
| hinge | 20/20 | 1 | `?- coaxial(F0, F1), convexity(E0, concave), curve(E0, line), face_edge(F0, E0).` | hinge 20 |
| hole_plate | 20/20 | 110 | `not ?- convexity(E0, concave).` | bolt 20, gear 20, hinge 20, housing 20 |
| housing | 12/20 | 20 | `not ?- curve(E0, circle).` | bolt 20, cam 20, collar 20, flange 20 |
| knob | 20/20 | 1 | `?- adjacent(F0, F1, E0), curve(E0, line), equal_length(E0, E1), smaller_radius(F0, F1).` | knob 20 |
| l_bracket | 20/20 | 0 | `?- congruent(F0, F1), parallel(F0, F2), perpendicular(F0, F1), side(F2, concave).` | l_bracket 20 |
| lid | 20/20 | 8 | `?- coplanar(F0, F1), curve(E0, circle), equal_length(E0, E1), face_edge(F0, E0), face_edge(F0, E1).` | lid 20, housing 8 |
| pillow_block | 20/20 | 0 | `?- coplanar(F0, F1), perpendicular(F0, F2), side(F2, convex).` | pillow_block 20 |
| pocket_plate | 8/20 | 9 | `?- surface(F0, torus).` | knob 9, pocket_plate 8 |
| profile | 20/20 | 4 | `?- coplanar(F0, F1), coplanar(F2, F3), perpendicular(F0, F2).` | profile 20, lid 4 |
| pulley | 20/20 | 0 | `?- same_area(F0, F1), smaller_radius(F0, F1).` | pulley 20 |
| ribbed_plate | 20/20 | 12 | `not ?- curve(E0, circle).` | bolt 20, cam 20, collar 20, flange 20 |
| shaft | 15/20 | 32 | `?- coaxial(F0, F1), side(F0, convex), side(F1, convex), smaller_radius(F0, F2), smaller_radius(F1, F2).` | shaft 16 |
| tube | 20/20 | 82 | `not ?- curve(E0, line).` | bolt 20, collar 20, gear 20, hex_nut 20 |
| u_channel | 20/20 | 28 | `?- congruent(F0, F1), coplanar(F0, F1), parallel(F0, F2), side(F2, concave).` | pillow_block 20, u_channel 20, housing 8 |
| washer | 20/20 | 82 | `not ?- curve(E0, line).` | bolt 20, collar 20, gear 20, hex_nut 20 |
| z_bracket | 20/20 | 167 | `not ?- side(F0, convex).` | bolt 20, cam 20, collar 20, flange 20 |

## Greedy MDL pattern set on all parts

Family labels without patterns: 2023.1 bits. Total code (labels + patterns) after each pattern:

```prolog
?- adjacent(F0, F1, E0), curve(E0, circle), curve(E1, line), face_edge(F0, E1), side(F1, concave).
    % total 1671.4 bits; 240 parts (collar 20, gear 20, hex_nut 20, hinge 20, hole_plate 20, l_bracket 20, ...)
?- coaxial(F0, F1), equal_length(E0, E1), face_edge(F0, E0), face_edge(F0, E1), smaller_radius(F1, F0).
    % total 1403.4 bits; 187 parts (collar 20, flange 20, hinge 20, knob 20, pillow_block 20, pulley 20, ...)
?- convexity(E0, concave), face_edge(F0, E0), same_area(F0, F1).
    % total 1197.8 bits; 210 parts (gear 20, housing 20, lid 20, pillow_block 20, profile 20, pulley 20, ...)
?- curve(E0, circle), equal_length(E0, E1), equal_length(E0, E2), equal_length(E1, E2).
    % total 1080.1 bits; 242 parts (flange 20, hinge 20, hole_plate 20, knob 20, lid 20, pillow_block 20, ...)
?- coplanar(F0, F1).
    % total 1004.0 bits; 108 parts (lid 20, pillow_block 20, profile 20, ribbed_plate 20, u_channel 20, housing 8)
?- congruent(F0, F1), parallel(F0, F2), side(F2, concave), surface(F0, plane).
    % total 959.6 bits; 269 parts (cam 20, collar 20, hex_nut 20, hinge 20, hole_plate 20, l_bracket 20, ...)
?- adjacent(F0, F1, E0), side(F0, concave), side(F1, convex).
    % total 947.9 bits; 48 parts (collar 20, knob 20, pocket_plate 8)
```

## Top 30 classes by MDL gain, one at a time (all parts)

```prolog
?- adjacent(F0, F1, E0), curve(E0, circle), curve(E1, line), face_edge(F0, E1), side(F1, concave).
    % 352 bits, IG 0.994, 240 parts (collar 20, gear 20, hex_nut 20, hinge 20, hole_plate 20, ...); 2 queries in the class
?- adjacent(F0, F1, E0), curve(E1, line), face_edge(F0, E1), side(F1, concave).
    % 351 bits, IG 0.976, 260 parts (collar 20, gear 20, hex_nut 20, hinge 20, hole_plate 20, ...); 7 queries in the class
?- perpendicular(F0, F1), side(F0, concave).
    % 351 bits, IG 0.944, 248 parts (collar 20, gear 20, hex_nut 20, hinge 20, hole_plate 20, ...); 551 queries in the class
?- perpendicular(F0, F1), perpendicular(F0, F2), perpendicular(F1, F2).
    % 346 bits, IG 0.953, 231 parts (hinge 20, hole_plate 20, housing 20, l_bracket 20, lid 20, ...); 46 queries in the class
?- congruent(F0, F1), perpendicular(F0, F2), same_area(F2, F3).
    % 339 bits, IG 0.934, 279 parts (collar 20, hex_nut 20, hinge 20, hole_plate 20, housing 20, ...); 86 queries in the class
?- adjacent(F0, F1, E0), curve(E0, line), perpendicular(F0, F2), perpendicular(F1, F2).
    % 337 bits, IG 0.946, 280 parts (bolt 20, gear 20, hex_nut 20, hinge 20, hole_plate 20, ...); 6 queries in the class
?- coaxial(F0, F1), smaller_radius(F0, F1).
    % 333 bits, IG 0.904, 195 parts (collar 20, flange 20, hinge 20, knob 20, pillow_block 20, ...); 1041 queries in the class
?- congruent(F0, F1), perpendicular(F0, F2), surface(F2, cylinder).
    % 332 bits, IG 0.921, 268 parts (bolt 20, collar 20, gear 20, hex_nut 20, hinge 20, ...); 214 queries in the class
?- congruent(F0, F1), perpendicular(F0, F2), same_area(F2, F3), surface(F0, plane), surface(F2, plane).
    % 330 bits, IG 0.957, 258 parts (collar 20, hex_nut 20, hole_plate 20, housing 20, l_bracket 20, ...); 10 queries in the class
?- congruent(F0, F1), perpendicular(F0, F2), perpendicular(F2, F3), side(F3, concave).
    % 330 bits, IG 0.932, 247 parts (collar 20, hex_nut 20, hinge 20, hole_plate 20, l_bracket 20, ...); 11 queries in the class
?- coaxial(F0, F1), equal_length(E0, E1), face_edge(F0, E0), face_edge(F0, E1), smaller_radius(F1, F0).
    % 330 bits, IG 0.941, 187 parts (collar 20, flange 20, hinge 20, knob 20, pillow_block 20, ...); 1 queries in the class
?- adjacent(F0, F1, E0), curve(E1, line), face_edge(F0, E1), side(F1, concave), surface(F1, cylinder).
    % 328 bits, IG 0.942, 249 parts (collar 20, gear 20, hinge 20, hole_plate 20, knob 20, ...); 1 queries in the class
?- adjacent(F0, F1, E0), convexity(E1, convex), curve(E1, circle), face_edge(F0, E1), perpendicular(F0, F1).
    % 328 bits, IG 0.941, 250 parts (collar 20, gear 20, hex_nut 20, hinge 20, hole_plate 20, ...); 1 queries in the class
?- parallel(F0, F1), perpendicular(F0, F2), same_area(F2, F3).
    % 325 bits, IG 0.902, 300 parts (bolt 20, collar 20, gear 20, hex_nut 20, hinge 20, ...); 164 queries in the class
?- convexity(E0, convex), curve(E0, line), face_edge(F0, E0), parallel(F0, F1), side(F1, concave).
    % 323 bits, IG 0.921, 268 parts (collar 20, gear 20, hex_nut 20, hinge 20, hole_plate 20, ...); 4 queries in the class
?- coaxial(F0, F1), smaller_radius(F2, F0).
    % 323 bits, IG 0.879, 197 parts (collar 20, flange 20, hinge 20, knob 20, pillow_block 20, ...); 100 queries in the class
?- congruent(F0, F1), parallel(F0, F2), perpendicular(F0, F3), side(F2, concave).
    % 322 bits, IG 0.914, 244 parts (collar 20, hex_nut 20, hinge 20, hole_plate 20, l_bracket 20, ...); 27 queries in the class
?- coaxial(F0, F1), parallel(F0, F2), smaller_radius(F2, F0).
    % 320 bits, IG 0.892, 196 parts (collar 20, flange 20, hinge 20, knob 20, pillow_block 20, ...); 92 queries in the class
?- congruent(F0, F1), parallel(F0, F1), perpendicular(F0, F2), side(F2, concave).
    % 320 bits, IG 0.907, 241 parts (collar 20, hex_nut 20, hinge 20, hole_plate 20, l_bracket 20, ...); 33 queries in the class
?- congruent(F0, F1), parallel(F0, F1), perpendicular(F0, F2), same_area(F2, F3), surface(F0, plane).
    % 320 bits, IG 0.928, 278 parts (collar 20, hex_nut 20, hinge 20, hole_plate 20, housing 20, ...); 8 queries in the class
?- adjacent(F0, F1, E0), perpendicular(F0, F2), perpendicular(F1, F2), side(F2, concave).
    % 319 bits, IG 0.907, 241 parts (collar 20, gear 20, hex_nut 20, hinge 20, l_bracket 20, ...); 5 queries in the class
?- coaxial(F0, F1), smaller_radius(F2, F0), surface(F1, cylinder).
    % 319 bits, IG 0.892, 196 parts (collar 20, flange 20, hinge 20, knob 20, pillow_block 20, ...); 87 queries in the class
?- adjacent(F0, F1, E0), convexity(E0, convex), curve(E1, circle), face_edge(F0, E1), perpendicular(F0, F1).
    % 318 bits, IG 0.917, 270 parts (bolt 20, collar 20, gear 20, hex_nut 20, hinge 20, ...); 1 queries in the class
?- perpendicular(F0, F1), perpendicular(F0, F2), perpendicular(F1, F2), side(F0, concave).
    % 318 bits, IG 0.904, 199 parts (hinge 20, hole_plate 20, l_bracket 20, lid 20, pillow_block 20, ...); 30 queries in the class
?- congruent(F0, F1), perpendicular(F0, F2), perpendicular(F2, F3), side(F3, concave), surface(F0, plane).
    % 318 bits, IG 0.924, 246 parts (collar 20, hex_nut 20, hinge 20, hole_plate 20, l_bracket 20, ...); 4 queries in the class
?- coaxial(F0, F1), side(F0, concave), smaller_radius(F0, F1).
    % 318 bits, IG 0.883, 175 parts (collar 20, flange 20, hinge 20, knob 20, pillow_block 20, ...); 304 queries in the class
?- parallel(F0, F1), parallel(F0, F2), parallel(F1, F2), perpendicular(F0, F3), side(F3, concave).
    % 317 bits, IG 0.921, 190 parts (collar 20, hinge 20, l_bracket 20, lid 20, pillow_block 20, ...); 2 queries in the class
?- coaxial(F0, F1), smaller_radius(F0, F2).
    % 317 bits, IG 0.866, 202 parts (collar 20, flange 20, hinge 20, knob 20, pillow_block 20, ...); 231 queries in the class
?- curve(E0, line), equal_length(E0, E1), face_edge(F0, E0), face_edge(F0, E1), same_area(F0, F1).
    % 315 bits, IG 0.902, 300 parts (bolt 20, collar 20, gear 20, hex_nut 20, hole_plate 20, ...); 2 queries in the class
?- adjacent(F0, F1, E0), curve(E0, line), perpendicular(F0, F2), perpendicular(F1, F2), side(F2, concave).
    % 315 bits, IG 0.913, 221 parts (gear 20, hex_nut 20, hinge 20, l_bracket 20, lid 20, ...); 1 queries in the class
```