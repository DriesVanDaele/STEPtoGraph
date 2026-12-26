# Role-aware selection

Candidates: 4758; over the inference limit on some part: 1529; distinct at role level: 1752. Base (plain description) objective 1.2035 (mAP 0.791, rho 0.412).

## Rediscovery: the face-context patterns (face_edge + convexity)

- `?- convexity(E0, concave), face_edge(F0, E0).`: not selected
- `?- convexity(E0, convex), face_edge(F0, E0).`: not selected
- `?- convexity(E0, smooth), face_edge(F0, E0).`: not selected

## Selection

| step | candidate | kind | objective | mAP | rho |
|---|---|---|---|---|---|
| 1 | `?- adjacent(F0, F1, E0), coaxial(F0, F2), smaller_radius(F2, F0).` | warmr | 1.2808 | 0.823 | 0.458 |
| 2 | `?- adjacent(F0, F1, E0), congruent(F0, F2), coplanar(F0, F2).` | warmr | 1.3402 | 0.869 | 0.472 |
| 3 | `?- parallel(F0, F1), same_area(F0, F2), smaller_radius(F0, F2).` | warmr | 1.3643 | 0.893 | 0.472 |
| 4 | `?- coaxial(F0, F1), face_edge(F2, E0), perpendicular(F0, F2).` | warmr | 1.3829 | 0.905 | 0.478 |
| 5 | `?- coplanar(F0, F1), parallel(F0, F2), same_area(F2, F3).` | warmr | 1.3899 | 0.906 | 0.484 |
| 6 | `ex_equal_length__curve_line(E0) :- face(F0), coplanar(F0, F1), face_edge(F0, E0).` | claudien | 1.3979 | 0.915 | 0.483 |
| 7 | `convexity(E0, concave) ; convexity(E0, smooth) ; curve(E0, circle) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).` | claudien | 1.4042 | 0.915 | 0.489 |
| 8 | `ex_equal_length__convexity_convex(E0) :- face(F0), face_edge(F0, E0), side(F0, concave).` | claudien | 1.4108 | 0.915 | 0.496 |
| 9 | `ex_parallel__side_concave(F0) :- face(F0), surface(F0, plane).` | claudien | 1.4155 | 0.920 | 0.496 |
| 10 | `?- adjacent(F0, F1, E0), face_edge(F0, E1), smaller_radius(F1, F0).` | warmr | 1.4198 | 0.924 | 0.496 |
| 11 | `?- same_area(F0, F1), smaller_radius(F0, F2), surface(F0, cone).` | warmr | 1.4232 | 0.925 | 0.498 |
| 12 | `ex_perpendicular__side_concave(F0) :- face(F0).` | claudien | 1.4269 | 0.929 | 0.498 |
| 13 | `?- perpendicular(F0, F1), same_radius(F0, F2), smaller_radius(F3, F1).` | warmr | 1.4301 | 0.929 | 0.502 |
| 14 | `?- congruent(F0, F1), same_area(F0, F2), surface(F0, torus).` | warmr | 1.4333 | 0.929 | 0.505 |
| 15 | `?- smaller_radius(F0, F1), surface(F0, cylinder), surface(F1, cone).` | warmr | 1.4352 | 0.929 | 0.507 |
| 16 | `?- convexity(E0, concave), curve(E0, circle), face_edge(F0, E0).` | warmr | 1.4377 | 0.929 | 0.509 |
| 17 | `ex_adjacent__convexity_concave(F0) :- face(F0), adjacent(F0, F1, E0), same_area(F0, F1).` | claudien | 1.4390 | 0.929 | 0.510 |
| 18 | `?- face_edge(F0, E0), perpendicular(F0, F1), smaller_radius(F0, F1).` | warmr | 1.4399 | 0.929 | 0.511 |
| 19 | `coplanar(F0, F2) ; parallel(F1, F2) :- face(F0), coplanar(F0, F1), parallel(F0, F2).` | claudien | 1.4406 | 0.929 | 0.511 |
| 20 | `?- adjacent(F0, F1, E0), coaxial(F0, F1), perpendicular(F0, F2).` | warmr | 1.4406 | 0.929 | 0.511 |
| 21 | `ex_equal_length__convexity_convex(E0) :- edge(E0), convexity(E0, convex).` | claudien | 1.4410 | 0.929 | 0.512 |
| 22 | `ex_parallel__side_convex(F0) :- face(F0), side(F0, concave).` | claudien | 1.4410 | 0.929 | 0.512 |
| 23 | `?- coaxial(F0, F1), face_edge(F0, E0), smaller_radius(F1, F0).` | warmr | 1.4410 | 0.929 | 0.512 |
| 24 | `?- adjacent(F0, F1, E0), convexity(E0, concave), coplanar(F0, F2).` | warmr | 1.4410 | 0.929 | 0.512 |
| 25 | `?- coplanar(F0, F1), curve(E0, line), face_edge(F0, E0).` | warmr | 1.4410 | 0.929 | 0.512 |
| 26 | `?- convexity(E0, convex), coplanar(F0, F1), face_edge(F0, E0).` | warmr | 1.4410 | 0.929 | 0.512 |
| 27 | `?- congruent(F0, F1), coplanar(F0, F1), face_edge(F0, E0).` | warmr | 1.4410 | 0.929 | 0.512 |
| 28 | `?- coplanar(F0, F1), face_edge(F0, E0).` | warmr | 1.4410 | 0.929 | 0.512 |
| 29 | `ex_adjacent__convexity_concave(F0) :- face(F0), coplanar(F0, F1).` | claudien | 1.4410 | 0.929 | 0.512 |
| 30 | `ex_perpendicular__side_concave(F0) :- face(F0), coplanar(F0, F1).` | claudien | 1.4410 | 0.929 | 0.512 |
| 31 | `?- coplanar(F0, F1).` | warmr | 1.4410 | 0.929 | 0.512 |
| 32 | `?- convexity(E0, concave), coplanar(F0, F1), face_edge(F0, E0).` | warmr | 1.4410 | 0.929 | 0.512 |
| 33 | `ex_adjacent__convexity_concave(F0) :- face(F0), side(F0, convex), smaller_radius(F0, F1).` | claudien | 1.4410 | 0.929 | 0.512 |
| 34 | `congruent(F0, F1) :- face(F0), coplanar(F0, F1).` | claudien | 1.4410 | 0.929 | 0.512 |
| 35 | `F1 = F2 :- face(F0), coplanar(F0, F1), coplanar(F0, F2).` | claudien | 1.4410 | 0.929 | 0.512 |
| 36 | `?- side(F0, convex), smaller_radius(F0, F1), surface(F1, cylinder).` | warmr | 1.4410 | 0.929 | 0.512 |
| 37 | `?- coplanar(F0, F1), coplanar(F2, F3), perpendicular(F0, F2).` | warmr | 1.4410 | 0.929 | 0.512 |
| 38 | `?- coaxial(F0, F1), smaller_radius(F0, F1), smaller_radius(F1, F2).` | warmr | 1.4410 | 0.929 | 0.512 |
| 39 | `?- side(F0, convex), smaller_radius(F0, F1).` | warmr | 1.4410 | 0.929 | 0.512 |
| 40 | `?- coaxial(F0, F1), perpendicular(F0, F2), perpendicular(F1, F3).` | warmr | 1.4410 | 0.929 | 0.512 |
| 41 | `?- coaxial(F0, F1), perpendicular(F0, F2), side(F0, concave).` | warmr | 1.4410 | 0.929 | 0.512 |
| 42 | `congruent(F0, F2) ; parallel(F1, F2) :- face(F0), coplanar(F0, F1), parallel(F0, F2).` | claudien | 1.4410 | 0.929 | 0.512 |
| 43 | `?- congruent(F0, F1), coplanar(F0, F2), same_area(F0, F3).` | warmr | 1.4410 | 0.929 | 0.512 |
| 44 | `?- coplanar(F0, F1), same_area(F0, F1).` | warmr | 1.4410 | 0.929 | 0.512 |
| 45 | `?- coaxial(F0, F1), smaller_radius(F0, F2), smaller_radius(F2, F1).` | warmr | 1.4410 | 0.929 | 0.512 |
| 46 | `?- coaxial(F0, F1), side(F0, convex), smaller_radius(F0, F2).` | warmr | 1.4410 | 0.929 | 0.512 |
| 47 | `?- congruent(F0, F1), coplanar(F0, F2), parallel(F0, F3).` | warmr | 1.4410 | 0.929 | 0.512 |
| 48 | `?- coplanar(F0, F1), parallel(F0, F2).` | warmr | 1.4410 | 0.929 | 0.512 |
| 49 | `?- coplanar(F0, F1), parallel(F0, F2), parallel(F1, F2).` | warmr | 1.4410 | 0.929 | 0.512 |
| 50 | `same_area(F0, F1) ; surface(F1, cylinder) :- face(F0), side(F0, convex), smaller_radius(F0, F1).` | claudien | 1.4410 | 0.929 | 0.512 |
| 51 | `?- congruent(F0, F1), congruent(F2, F3), coplanar(F0, F2).` | warmr | 1.4410 | 0.929 | 0.512 |
| 52 | `?- coplanar(F0, F1), parallel(F0, F2), surface(F2, plane).` | warmr | 1.4410 | 0.929 | 0.512 |
| 53 | `?- congruent(F0, F1), coplanar(F0, F2), parallel(F0, F1).` | warmr | 1.4410 | 0.929 | 0.512 |
| 54 | `?- side(F0, convex), smaller_radius(F0, F1), surface(F0, cylinder).` | warmr | 1.4410 | 0.929 | 0.512 |
| 55 | `?- coplanar(F0, F1), coplanar(F2, F3), parallel(F0, F2).` | warmr | 1.4410 | 0.929 | 0.512 |
| 56 | `ex_perpendicular__side_concave(F1) :- face(F0), congruent(F0, F1), coplanar(F0, F2).` | claudien | 1.4410 | 0.929 | 0.512 |
| 57 | `?- congruent(F0, F1), coplanar(F0, F1), parallel(F0, F2).` | warmr | 1.4410 | 0.929 | 0.512 |
| 58 | `coplanar(F0, F1) :- face(F0), congruent(F0, F1), coplanar(F0, F2).` | claudien | 1.4410 | 0.929 | 0.512 |
| 59 | `?- congruent(F0, F1), coplanar(F0, F1), same_area(F0, F2).` | warmr | 1.4410 | 0.929 | 0.512 |
| 60 | `?- congruent(F0, F1), congruent(F0, F2), coplanar(F1, F2).` | warmr | 1.4410 | 0.929 | 0.512 |
| 61 | `?- perpendicular(F0, F1), smaller_radius(F2, F0), surface(F1, cylinder).` | warmr | 1.4410 | 0.929 | 0.512 |
| 62 | `?- congruent(F0, F1), coplanar(F0, F2), coplanar(F1, F3).` | warmr | 1.4410 | 0.929 | 0.512 |
| 63 | `?- coaxial(F0, F1), smaller_radius(F0, F2), surface(F2, cone).` | warmr | 1.4410 | 0.929 | 0.512 |
| 64 | `?- adjacent(F0, F1, E0), coaxial(F0, F2), same_area(F0, F1).` | warmr | 1.4410 | 0.929 | 0.512 |
| 65 | `?- adjacent(F0, F1, E0), coaxial(F0, F2), smaller_radius(F0, F1).` | warmr | 1.4410 | 0.929 | 0.512 |
| 66 | `?- coaxial(F0, F1), same_area(F0, F2), smaller_radius(F0, F2).` | warmr | 1.4410 | 0.929 | 0.512 |
| 67 | `?- perpendicular(F0, F1), same_radius(F0, F2), side(F1, concave).` | warmr | 1.4410 | 0.929 | 0.512 |
| 68 | `?- perpendicular(F0, F1), same_radius(F0, F2), side(F1, convex).` | warmr | 1.4410 | 0.929 | 0.512 |
| 69 | `ex_same_area__side_convex(F0) :- face(F0), side(F0, convex).` | claudien | 1.4410 | 0.929 | 0.512 |
| 70 | `?- coaxial(F0, F1), smaller_radius(F0, F1), surface(F0, cone).` | warmr | 1.4410 | 0.929 | 0.512 |
| 71 | `?- same_radius(F0, F1), side(F2, convex), smaller_radius(F2, F0).` | warmr | 1.4410 | 0.929 | 0.512 |
| 72 | `smaller_radius(F0, F1) ; smaller_radius(F1, F0) :- face(F0), adjacent(F0, F1, E0), same_area(F0, F1).` | claudien | 1.4410 | 0.929 | 0.512 |
| 73 | `?- adjacent(F0, F1, E0), same_area(F0, F1).` | warmr | 1.4410 | 0.929 | 0.512 |
| 74 | `?- side(F0, convex), smaller_radius(F1, F0), surface(F1, cone).` | warmr | 1.4410 | 0.929 | 0.512 |
| 75 | `ex_parallel__surface_cylinder(F0) :- face(F0).` | claudien | 1.4410 | 0.929 | 0.512 |
| 76 | `?- perpendicular(F0, F1), same_radius(F0, F2), smaller_radius(F1, F3).` | warmr | 1.4410 | 0.929 | 0.512 |
| 77 | `?- congruent(F0, F1), side(F2, convex), smaller_radius(F2, F0).` | warmr | 1.4410 | 0.929 | 0.512 |
| 78 | `?- same_area(F0, F1), same_radius(F0, F2), smaller_radius(F1, F0).` | warmr | 1.4410 | 0.929 | 0.512 |
| 79 | `?- adjacent(F0, F1, E0), same_area(F0, F1), same_radius(F0, F2).` | warmr | 1.4410 | 0.929 | 0.512 |
| 80 | `?- adjacent(F0, F1, E0), congruent(F0, F1), convexity(E0, convex).` | warmr | 1.4410 | 0.929 | 0.512 |
| 81 | `ex_congruent__side_convex(F0) :- face(F0), side(F0, convex), surface(F0, cylinder).` | claudien | 1.4410 | 0.929 | 0.512 |
| 82 | `?- perpendicular(F0, F1), side(F0, concave), smaller_radius(F1, F2).` | warmr | 1.4410 | 0.929 | 0.512 |
| 83 | `same_area(F0, F1) ; side(F1, concave) :- face(F0), smaller_radius(F1, F0), surface(F0, cone).` | claudien | 1.4410 | 0.929 | 0.512 |
| 84 | `?- coaxial(F0, F1), smaller_radius(F0, F1), surface(F1, cone).` | warmr | 1.4410 | 0.929 | 0.512 |
| 85 | `?- smaller_radius(F0, F1), surface(F1, cone).` | warmr | 1.4410 | 0.929 | 0.512 |
| 86 | `ex_smaller_radius__surface_cone(F0) :- face(F0), side(F0, concave).` | claudien | 1.4410 | 0.929 | 0.512 |
| 87 | `convexity(E0, convex) ; convexity(E0, smooth) ; side(F0, concave) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).` | claudien | 1.4410 | 0.929 | 0.512 |
| 88 | `?- curve(E0, line), face_edge(F0, E0), surface(F0, cylinder).` | warmr | 1.4410 | 0.929 | 0.512 |
| 89 | `?- perpendicular(F0, F1), same_radius(F0, F2), surface(F1, cylinder).` | warmr | 1.4410 | 0.929 | 0.512 |
| 90 | `?- perpendicular(F0, F1), side(F0, concave), surface(F1, cylinder).` | warmr | 1.4410 | 0.929 | 0.512 |
| 91 | `?- perpendicular(F0, F1), surface(F0, cylinder), surface(F1, cylinder).` | warmr | 1.4410 | 0.929 | 0.512 |
| 92 | `?- coaxial(F0, F1), perpendicular(F0, F2), side(F2, concave).` | warmr | 1.4410 | 0.929 | 0.512 |
| 93 | `?- curve(E0, line), face_edge(F0, E0), side(F0, concave).` | warmr | 1.4410 | 0.929 | 0.512 |
| 94 | `ex_smaller_radius_inv__side_convex(F0) :- face(F0), side(F0, convex), surface(F0, cylinder).` | claudien | 1.4410 | 0.929 | 0.512 |
| 95 | `ex_equal_length__convexity_convex(E0) :- face(F0), adjacent(F0, F1, E0), smaller_radius(F0, F1).` | claudien | 1.4410 | 0.929 | 0.512 |
| 96 | `ex_equal_length__curve_line(E0) :- face(F0), adjacent(F0, F1, E0), smaller_radius(F0, F1).` | claudien | 1.4410 | 0.929 | 0.512 |
| 97 | `?- adjacent(F0, F1, E0), convexity(E0, convex), smaller_radius(F0, F1).` | warmr | 1.4410 | 0.929 | 0.512 |
| 98 | `?- adjacent(F0, F1, E0), smaller_radius(F0, F1).` | warmr | 1.4410 | 0.929 | 0.512 |
| 99 | `?- adjacent(F0, F1, E0), congruent(F0, F1).` | warmr | 1.4410 | 0.929 | 0.512 |
| 100 | `?- adjacent(F0, F1, E0), congruent(F0, F1), same_area(F0, F2).` | warmr | 1.4410 | 0.929 | 0.512 |
