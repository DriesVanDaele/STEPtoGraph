pattern(p0, (congruent(F0, F1), surface(F0, cone))).
pattern(p1, (perpendicular(F0, F1), smaller_radius(F0, F1))).
pattern(p2, (congruent(F0, F1), perpendicular(F0, F2), side(F0, convex))).
pattern(p3, (adjacent(F0, F1, E0), congruent(F1, F2), smaller_radius(F1, F0))).
pattern(p4, (adjacent(F0, F1, E0), coplanar(F0, F2), parallel(F0, F1))).
pattern(p5, (adjacent(F1, F2, E0), convexity(E0, convex), coplanar(F0, F1), coplanar(F2, F3))).
pattern(p6, (same_area(F0, F1), smaller_radius(F0, F1))).
pattern(p7, (congruent(F0, F2), coplanar(F0, F1), coplanar(F2, F1))).
pattern(p8, (side(F0, convex), smaller_radius(F0, F1), smaller_radius(F1, F2))).
pattern(p9, (adjacent(F0, F1, E0), adjacent(F0, F2, E1), convexity(E0, concave), side(F2, convex), surface(F1, plane))).
