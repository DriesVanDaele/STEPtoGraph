clause(q21, (face(F0), parallel(F0, F1)), (coaxial(F0, F1) ; surface(F0, plane) ; surface(F1, plane))).
clause(q63, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (coaxial(F0, F1) ; surface(F1, plane))).
clause(q64, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (same_radius(F0, F1) ; surface(F1, plane))).
clause(q71, (face(F0), face_edge(F0, E0), side(F0, convex)), ex_adjacent_edge__side_convex(E0)).
clause(q72, (face(F0), face_edge(F0, E0), side(F0, convex)), (convexity(E0, convex) ; surface(F0, cylinder))).
clause(q73, (face(F0), parallel(F0, F1), side(F0, convex)), (coaxial(F0, F1) ; surface(F1, plane))).
clause(q82, (convexity(E0, concave), face(F0), face_edge(F0, E0)), ex_adjacent__curve_circle(F0)).
clause(q100, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), ex_adjacent__curve_circle(F0)).
clause(q101, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), ex_adjacent_edge__side_convex(E0)).
clause(q102, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), curve(E0, circle)).
clause(q104, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), (side(F1, convex) ; surface(F0, cone) ; surface(F0, cylinder))).
clause(q123, (face(F0), side(F0, concave)), false).
clause(q124, (coplanar(F0, F1), face(F0)), false).
clause(q125, (concentric(F0, F1), face(F0)), false).
clause(q157, (face(F0), side(F0, convex)), surface(F0, cylinder)).
clause(q158, (face(F0), side(F0, concave)), ex_adjacent__surface_plane(F0)).
clause(q159, (face(F0), side(F0, concave)), ex_parallel__side_convex(F0)).
clause(q160, (face(F0), side(F0, concave)), ex_smaller_radius__side_convex(F0)).
clause(q161, (face(F0), side(F0, concave)), surface(F0, cylinder)).
clause(q163, (face(F0), parallel(F0, F1)), (congruent(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
clause(q164, (face(F0), parallel(F0, F1)), (same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
clause(q169, (face(F0), smaller_radius(F0, F1)), ex_adjacent__surface_plane(F0)).
clause(q197, (face(F0), parallel(F0, F1), surface(F0, plane)), (congruent(F0, F1) ; side(F1, concave) ; side(F1, convex))).
clause(q199, (face(F0), parallel(F0, F1), surface(F0, plane)), (congruent(F0, F1) ; surface(F1, cylinder))).
clause(q206, (face(F0), parallel(F0, F1), side(F0, convex)), (smaller_radius(F1, F0) ; side(F1, convex) ; surface(F1, plane))).
clause(q209, (face(F0), face_edge(F0, E0), side(F0, concave)), ex_adjacent_edge__side_concave(E0)).
clause(q210, (face(F0), face_edge(F0, E0), side(F0, concave)), ex_adjacent_edge__surface_plane(E0)).
clause(q211, (face(F0), face_edge(F0, E0), side(F0, concave)), ex_equal_length(E0)).
clause(q212, (face(F0), face_edge(F0, E0), side(F0, concave)), ex_equal_length__convexity_convex(E0)).
clause(q213, (face(F0), face_edge(F0, E0), side(F0, concave)), ex_equal_length__curve_circle(E0)).
clause(q214, (face(F0), face_edge(F0, E0), side(F0, concave)), convexity(E0, convex)).
clause(q216, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), ex_congruent__surface_plane(F1)).
clause(q218, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), surface(F1, plane)).
clause(q250, (face(F0), surface(F0, cone)), false).
clause(q251, (coaxial(F0, F1), face(F0)), false).
clause(q257, (face(F0), side(F0, concave), smaller_radius(F1, F0)), false).
clause(q267, (face(F0), surface(F0, cylinder)), ex_coaxial__surface_cylinder(F0)).
clause(q273, (coaxial(F0, F1), face(F0)), ex_coaxial__surface_cylinder(F0)).
clause(q274, (coaxial(F0, F1), face(F0)), parallel(F0, F1)).
clause(q295, (adjacent(F0, F1, E0), face(F0)), (perpendicular(F0, F1) ; curve(E0, circle))).
clause(q306, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (smaller_radius(F1, F0) ; side(F0, concave) ; surface(F1, plane))).
clause(q307, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
clause(q308, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (side(F0, concave) ; side(F1, concave) ; surface(F1, plane))).
clause(q318, (coaxial(F0, F1), face(F0), side(F0, convex)), ex_smaller_radius__side_convex(F1)).
clause(q321, (face(F0), parallel(F0, F1), side(F0, convex)), (side(F1, concave) ; surface(F1, plane))).
clause(q325, (face(F0), parallel(F0, F1), side(F0, concave)), (congruent(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane))).
clause(q326, (face(F0), parallel(F0, F1), side(F0, concave)), (same_area(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane))).
clause(q327, (face(F0), parallel(F0, F1), side(F0, concave)), (same_radius(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane))).
clause(q328, (face(F0), parallel(F0, F1), side(F0, concave)), (smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
clause(q329, (face(F0), parallel(F0, F1), side(F0, concave)), (congruent(F0, F1) ; side(F1, convex) ; surface(F1, plane))).
clause(q331, (face(F0), parallel(F0, F1), side(F0, concave)), (same_radius(F0, F1) ; side(F1, convex) ; surface(F1, plane))).
clause(q332, (face(F0), perpendicular(F0, F1), side(F0, concave)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane))).
clause(q333, (face(F0), perpendicular(F0, F1), side(F0, concave)), (smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
clause(q336, (congruent(F0, F1), face(F0), side(F0, concave)), ex_smaller_radius__side_concave(F1)).
clause(q342, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), ex_adjacent__curve_line(F1)).
clause(q343, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (side(F1, convex) ; surface(F1, plane))).
clause(q371, (coaxial(F0, F1), face(F0), perpendicular(F0, F2)), (smaller_radius(F1, F2) ; smaller_radius(F2, F1) ; surface(F2, plane))).
clause(q385, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (perpendicular(F1, F2) ; side(F2, convex))).
clause(q517, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), ex_adjacent_edge__surface_cylinder(E0)).
clause(q519, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), (side(F1, concave) ; side(F1, convex) ; surface(F0, cylinder))).
clause(q555, (face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2)), coaxial(F1, F2)).
clause(q581, (face(F0), side(F0, concave)), (surface(F0, cone) ; surface(F0, cylinder))).
clause(q585, (coaxial(F0, F1), face(F0)), (surface(F0, cone) ; surface(F0, cylinder))).
clause(q586, (coaxial(F0, F1), face(F0)), (congruent(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
clause(q587, (coaxial(F0, F1), face(F0)), (same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
clause(q602, (coaxial(F0, F1), face(F0), surface(F0, cylinder)), ex_adjacent__surface_plane(F1)).
clause(q611, (coaxial(F0, F1), face(F0), side(F0, convex)), ex_adjacent__surface_plane(F1)).
clause(q612, (face(F0), parallel(F0, F1), side(F0, convex)), (coaxial(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane))).
clause(q613, (face(F0), parallel(F0, F1), side(F0, convex)), (coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
clause(q617, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (coaxial(F0, F1) ; surface(F1, plane))).
clause(q618, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (same_radius(F0, F1) ; surface(F1, plane))).
clause(q620, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (surface(F0, cone) ; surface(F1, cone) ; surface(F1, plane))).
clause(q621, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (surface(F0, cylinder) ; surface(F1, cylinder) ; surface(F1, plane))).
clause(q622, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; convexity(E0, convex))).
clause(q623, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (smaller_radius(F0, F1) ; convexity(E0, convex) ; side(F1, concave))).
clause(q677, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (side(F2, convex) ; surface(F0, cone) ; surface(F1, cone))).
clause(q796, (face(F0), same_area(F0, F1), same_area(F0, F2)), (surface(F2, cone) ; surface(F2, cylinder) ; surface(F1, plane))).
clause(q803, (face(F0), side(F0, concave)), ex_adjacent__curve_circle(F0)).
clause(q805, (face(F0), parallel(F0, F1)), ex_parallel__surface_plane(F0)).
clause(q807, (face(F0), parallel(F0, F1), surface(F0, cylinder)), ex_adjacent__curve_circle(F1)).
clause(q808, (face(F0), parallel(F0, F1), side(F0, concave)), ex_adjacent__curve_circle(F1)).
clause(q809, (face(F0), perpendicular(F0, F1), side(F0, concave)), ex_adjacent__curve_line(F1)).
clause(q810, (face(F0), perpendicular(F0, F1), side(F0, concave)), ex_congruent__surface_plane(F1)).
clause(q811, (face(F0), perpendicular(F0, F1), side(F0, concave)), ex_perpendicular__surface_cylinder(F1)).
clause(q821, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), (convexity(E0, convex) ; side(F1, convex) ; surface(F0, cylinder))).
clause(q836, (face(F0), parallel(F0, F1), surface(F0, plane)), (congruent(F0, F1) ; surface(F1, cone) ; surface(F1, cylinder))).
clause(q839, (face(F0), parallel(F0, F1), side(F0, concave)), ex_adjacent__side_concave(F1)).
clause(q840, (face(F0), parallel(F0, F1), side(F0, concave)), (same_radius(F0, F1) ; surface(F1, plane))).
clause(q845, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), ex_adjacent_edge__side_concave(E0)).
clause(q854, (face(F0), side(F0, concave)), ex_parallel__surface_cylinder(F0)).
clause(q859, (coaxial(F0, F1), face(F0)), (side(F0, convex) ; side(F1, convex))).
clause(q860, (face(F0), parallel(F0, F1)), ex_adjacent__curve_circle(F0)).
clause(q861, (face(F0), parallel(F0, F1)), ex_parallel__surface_cylinder(F0)).
clause(q865, (face(F0), smaller_radius(F0, F1)), ex_adjacent__curve_circle(F0)).
clause(q883, (face(F0), parallel(F0, F1), surface(F0, plane)), ex_adjacent__side_concave(F0)).
clause(q884, (face(F0), parallel(F0, F1), surface(F0, plane)), ex_adjacent__side_convex(F0)).
clause(q885, (face(F0), parallel(F0, F1), surface(F0, plane)), ex_parallel__side_concave(F0)).
clause(q890, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (coaxial(F0, F1) ; congruent(F0, F1) ; surface(F1, plane))).
clause(q891, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (coaxial(F0, F1) ; same_area(F0, F1) ; surface(F1, plane))).
clause(q892, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (coaxial(F0, F1) ; same_radius(F0, F1) ; surface(F1, plane))).
clause(q893, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (coaxial(F0, F1) ; side(F0, concave) ; surface(F1, plane))).
clause(q894, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
clause(q904, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_adjacent__convexity_concave(F1)).
clause(q905, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_adjacent__convexity_smooth(F1)).
clause(q906, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_adjacent__curve_line(F1)).
clause(q908, (coaxial(F0, F1), face(F0), side(F0, concave)), side(F1, convex)).
clause(q909, (face(F0), parallel(F0, F1), side(F0, concave)), (coaxial(F0, F1) ; congruent(F0, F1) ; surface(F1, plane))).
clause(q910, (face(F0), parallel(F0, F1), side(F0, concave)), (coaxial(F0, F1) ; same_area(F0, F1) ; surface(F1, plane))).
clause(q911, (face(F0), parallel(F0, F1), side(F0, concave)), (coaxial(F0, F1) ; same_radius(F0, F1) ; surface(F1, plane))).
clause(q912, (face(F0), parallel(F0, F1), side(F0, concave)), (coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
clause(q924, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (smaller_radius(F1, F0) ; curve(E0, circle))).
clause(q1061, (face(F0), side(F0, concave)), ex_congruent__side_concave(F0)).
clause(q1062, (face(F0), side(F0, concave)), ex_congruent__surface_cylinder(F0)).
clause(q1063, (face(F0), side(F0, concave)), ex_parallel__side_concave(F0)).
clause(q1099, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (curve(E0, circle) ; side(F0, convex))).
clause(q1134, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F2, concave) ; side(F0, convex) ; surface(F1, plane))).
clause(q1168, (face(F0), surface(F0, cylinder)), ex_adjacent__convexity_convex(F0)).
clause(q1172, (face(F0), side(F0, concave)), ex_adjacent__convexity_convex(F0)).
clause(q1176, (coaxial(F0, F1), face(F0)), ex_adjacent__convexity_convex(F0)).
clause(q1178, (coaxial(F0, F1), face(F0)), ex_coaxial__side_convex(F0)).
clause(q1180, (coaxial(F0, F1), face(F0)), (concentric(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
clause(q1189, (face(F0), same_radius(F0, F1)), ex_adjacent__surface_plane(F0)).
clause(q1190, (face(F0), smaller_radius(F0, F1)), ex_adjacent__convexity_convex(F0)).
clause(q1226, (coaxial(F0, F1), face(F0), surface(F0, cylinder)), (smaller_radius(F1, F0) ; side(F1, convex))).
clause(q1227, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (coaxial(F0, F1) ; convexity(E0, concave) ; convexity(E0, convex))).
clause(q1241, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, concave) ; convexity(E0, convex) ; surface(F1, torus))).
clause(q1248, (face(F0), face_edge(F0, E0), side(F0, convex)), (convexity(E0, convex) ; curve(E0, circle) ; surface(F0, torus))).
clause(q1249, (face(F0), face_edge(F0, E0), side(F0, convex)), (curve(E0, circle) ; curve(E0, line) ; surface(F0, torus))).
clause(q1250, (face(F0), parallel(F0, F1), side(F0, convex)), (coaxial(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane))).
clause(q1269, (face(F0), face_edge(F0, E0), side(F0, concave)), (convexity(E0, concave) ; convexity(E0, convex))).
clause(q1270, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_adjacent__convexity_concave(F0)).
clause(q1271, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_adjacent__side_concave(F1)).
clause(q1273, (coaxial(F0, F1), face(F0), side(F0, concave)), (smaller_radius(F0, F1) ; surface(F1, torus))).
clause(q1276, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (convexity(E0, concave) ; convexity(E0, convex))).
clause(q1277, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (curve(E0, circle) ; side(F1, convex))).
clause(q1279, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (convexity(E0, convex) ; curve(E0, circle) ; surface(F1, torus))).
clause(q1280, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (curve(E0, circle) ; curve(E0, line) ; surface(F1, torus))).
clause(q1282, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (convexity(E0, convex) ; surface(F1, plane) ; surface(F1, torus))).
clause(q1283, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (curve(E0, line) ; surface(F1, plane) ; surface(F1, torus))).
clause(q1306, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (coaxial(F0, F1) ; convexity(E0, concave) ; convexity(E0, convex))).
clause(q1315, (face(F0), face_edge(F0, E0), smaller_radius(F0, F1)), (convexity(E0, concave) ; convexity(E0, convex))).
clause(q1619, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F2, convex) ; surface(F1, cylinder))).
clause(q1626, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (side(F1, concave) ; surface(F0, cylinder))).
clause(q1629, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (side(F0, concave) ; surface(F0, plane) ; surface(F0, torus))).
clause(q1690, (coplanar(F0, F1), face(F0)), ex_coplanar__surface_plane(F0)).
clause(q1696, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, convex) ; surface(F0, plane))).
clause(q1699, (face(F0), perpendicular(F0, F1), side(F0, concave)), ex_adjacent__convexity_convex(F1)).
clause(q1729, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), (side(F1, concave) ; surface(F0, cylinder))).
clause(q1733, (convexity(E0, concave), face(F0), face_edge(F0, E0)), ex_adjacent__surface_cylinder(F0)).
clause(q1734, (convexity(E0, concave), face(F0), face_edge(F0, E0)), ex_congruent__surface_plane(F0)).
clause(q1749, (face(F0), parallel(F0, F1)), (surface(F0, plane) ; surface(F1, plane))).
clause(q1751, (face(F0), parallel(F0, F1), side(F0, concave)), ex_adjacent__curve_line(F1)).
clause(q1792, (face(F0), side(F0, concave)), ex_smaller_radius__surface_cone(F0)).
clause(q1795, (coaxial(F0, F1), face(F0)), (same_radius(F0, F1) ; smaller_radius(F0, F1) ; smaller_radius(F1, F0))).
clause(q1796, (coaxial(F0, F1), face(F0)), (smaller_radius(F0, F1) ; side(F0, convex))).
clause(q1820, (face(F0), parallel(F0, F1), surface(F0, plane)), (congruent(F0, F1) ; side(F1, convex) ; surface(F1, cylinder))).
clause(q1825, (coaxial(F0, F1), face(F0), surface(F0, cylinder)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; side(F0, concave))).
clause(q1826, (face(F0), smaller_radius(F0, F1), surface(F0, cylinder)), side(F0, concave)).
clause(q1829, (coaxial(F0, F1), face(F0), surface(F0, cone)), (same_area(F0, F1) ; surface(F1, cylinder))).
clause(q1830, (coaxial(F0, F1), face(F0), surface(F0, cone)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, cylinder))).
clause(q1831, (face(F0), parallel(F0, F1), surface(F0, cone)), (coaxial(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane))).
clause(q1844, (face(F0), same_area(F0, F1), surface(F0, cone)), ex_coaxial__surface_cylinder(F1)).
clause(q1845, (face(F0), same_area(F0, F1), surface(F0, cone)), surface(F1, cone)).
clause(q1856, (coaxial(F0, F1), face(F0), side(F0, convex)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F0, cone))).
clause(q1867, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_adjacent__side_convex(F1)).
clause(q1868, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_adjacent__surface_cone(F1)).
clause(q1869, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_same_area__side_convex(F1)).
clause(q1870, (coaxial(F0, F1), face(F0), side(F0, concave)), smaller_radius(F0, F1)).
clause(q1871, (face(F0), parallel(F0, F1), side(F0, concave)), (smaller_radius(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane))).
clause(q1995, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
clause(q2172, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; side(F1, concave) ; surface(F1, plane))).
clause(q2260, (adjacent(F0, F1, E0), face(F0), same_radius(F0, F1)), ex_coaxial__side_concave(F0)).
clause(q2314, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F1, F2) ; side(F2, convex))).
clause(q2320, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; surface(F1, cone))).
clause(q2339, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; surface(F0, cylinder))).
clause(q2373, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (parallel(F0, F2) ; side(F0, convex))).
clause(q2379, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (smaller_radius(F0, F2) ; surface(F1, cone))).
clause(q2432, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F2, convex) ; surface(F1, cylinder) ; surface(F1, plane))).
clause(q2460, (face(F0), parallel(F0, F1)), ex_parallel__side_convex(F0)).
clause(q2468, (convexity(E0, convex), edge(E0)), ex_adjacent_edge__side_convex(E0)).
clause(q2470, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (perpendicular(F0, F1) ; side(F1, convex))).
clause(q2479, (coaxial(F0, F1), face(F0), surface(F0, cylinder)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, cone))).
clause(q2482, (face(F0), face_edge(F0, E0), side(F0, convex)), (convexity(E0, convex) ; curve(E0, circle))).
clause(q2483, (face(F0), face_edge(F0, E0), side(F0, convex)), (curve(E0, circle) ; surface(F0, cylinder))).
clause(q2499, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (convexity(E0, convex) ; surface(F0, cylinder))).
clause(q2510, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), (convexity(E0, convex) ; surface(F0, cylinder) ; surface(F1, cylinder))).
clause(q2515, (adjacent(F0, F1, E0), convexity(E0, convex), face(F0)), (side(F1, convex) ; surface(F0, cone) ; surface(F0, cylinder))).
def(ex_adjacent, F0, (adjacent(F0, Fh1, Eh1))).
def(ex_adjacent__convexity_concave, F0, (adjacent(F0, Fh1, Eh1), convexity(Eh1, concave))).
def(ex_adjacent__convexity_convex, F0, (adjacent(F0, Fh1, Eh1), convexity(Eh1, convex))).
def(ex_adjacent__convexity_smooth, F0, (adjacent(F0, Fh1, Eh1), convexity(Eh1, smooth))).
def(ex_adjacent__curve_circle, F0, (adjacent(F0, Fh1, Eh1), curve(Eh1, circle))).
def(ex_adjacent__curve_line, F0, (adjacent(F0, Fh1, Eh1), curve(Eh1, line))).
def(ex_adjacent__side_concave, F0, (adjacent(F0, Fh1, Eh1), side(Fh1, concave))).
def(ex_adjacent__side_convex, F0, (adjacent(F0, Fh1, Eh1), side(Fh1, convex))).
def(ex_adjacent__surface_cone, F0, (adjacent(F0, Fh1, Eh1), surface(Fh1, cone))).
def(ex_adjacent__surface_cylinder, F0, (adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder))).
def(ex_adjacent__surface_plane, F0, (adjacent(F0, Fh1, Eh1), surface(Fh1, plane))).
def(ex_adjacent_edge, E0, (adjacent(Fh1, Fh2, E0))).
def(ex_adjacent_edge__side_concave, E0, (adjacent(Fh1, Fh2, E0), side(Fh1, concave))).
def(ex_adjacent_edge__side_convex, E0, (adjacent(Fh1, Fh2, E0), side(Fh1, convex))).
def(ex_adjacent_edge__surface_cone, E0, (adjacent(Fh1, Fh2, E0), surface(Fh1, cone))).
def(ex_adjacent_edge__surface_cylinder, E0, (adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder))).
def(ex_adjacent_edge__surface_plane, E0, (adjacent(Fh1, Fh2, E0), surface(Fh1, plane))).
def(ex_coaxial__side_concave, F0, (coaxial(F0, Fh1), side(Fh1, concave))).
def(ex_coaxial__side_convex, F0, (coaxial(F0, Fh1), side(Fh1, convex))).
def(ex_coaxial__surface_cone, F0, (coaxial(F0, Fh1), surface(Fh1, cone))).
def(ex_coaxial__surface_cylinder, F0, (coaxial(F0, Fh1), surface(Fh1, cylinder))).
def(ex_congruent, F0, (congruent(F0, Fh1))).
def(ex_congruent__side_concave, F0, (congruent(F0, Fh1), side(Fh1, concave))).
def(ex_congruent__side_convex, F0, (congruent(F0, Fh1), side(Fh1, convex))).
def(ex_congruent__surface_cylinder, F0, (congruent(F0, Fh1), surface(Fh1, cylinder))).
def(ex_congruent__surface_plane, F0, (congruent(F0, Fh1), surface(Fh1, plane))).
def(ex_coplanar__surface_plane, F0, (coplanar(F0, Fh1), surface(Fh1, plane))).
def(ex_equal_length, E0, (equal_length(E0, Eh1))).
def(ex_equal_length__convexity_concave, E0, (equal_length(E0, Eh1), convexity(Eh1, concave))).
def(ex_equal_length__convexity_convex, E0, (equal_length(E0, Eh1), convexity(Eh1, convex))).
def(ex_equal_length__convexity_smooth, E0, (equal_length(E0, Eh1), convexity(Eh1, smooth))).
def(ex_equal_length__curve_circle, E0, (equal_length(E0, Eh1), curve(Eh1, circle))).
def(ex_equal_length__curve_line, E0, (equal_length(E0, Eh1), curve(Eh1, line))).
def(ex_face_edge, F0, (face_edge(F0, Eh1))).
def(ex_face_edge__curve_circle, F0, (face_edge(F0, Eh1), curve(Eh1, circle))).
def(ex_face_edge_inv, E0, (face_edge(Fh1, E0))).
def(ex_parallel__side_concave, F0, (parallel(F0, Fh1), side(Fh1, concave))).
def(ex_parallel__side_convex, F0, (parallel(F0, Fh1), side(Fh1, convex))).
def(ex_parallel__surface_cone, F0, (parallel(F0, Fh1), surface(Fh1, cone))).
def(ex_parallel__surface_cylinder, F0, (parallel(F0, Fh1), surface(Fh1, cylinder))).
def(ex_parallel__surface_plane, F0, (parallel(F0, Fh1), surface(Fh1, plane))).
def(ex_perpendicular__side_concave, F0, (perpendicular(F0, Fh1), side(Fh1, concave))).
def(ex_perpendicular__side_convex, F0, (perpendicular(F0, Fh1), side(Fh1, convex))).
def(ex_perpendicular__surface_cylinder, F0, (perpendicular(F0, Fh1), surface(Fh1, cylinder))).
def(ex_perpendicular__surface_plane, F0, (perpendicular(F0, Fh1), surface(Fh1, plane))).
def(ex_same_area, F0, (same_area(F0, Fh1))).
def(ex_same_area__side_concave, F0, (same_area(F0, Fh1), side(Fh1, concave))).
def(ex_same_area__side_convex, F0, (same_area(F0, Fh1), side(Fh1, convex))).
def(ex_same_area__surface_cone, F0, (same_area(F0, Fh1), surface(Fh1, cone))).
def(ex_same_area__surface_cylinder, F0, (same_area(F0, Fh1), surface(Fh1, cylinder))).
def(ex_same_radius__side_concave, F0, (same_radius(F0, Fh1), side(Fh1, concave))).
def(ex_same_radius__surface_cylinder, F0, (same_radius(F0, Fh1), surface(Fh1, cylinder))).
def(ex_smaller_radius__side_concave, F0, (smaller_radius(F0, Fh1), side(Fh1, concave))).
def(ex_smaller_radius__side_convex, F0, (smaller_radius(F0, Fh1), side(Fh1, convex))).
def(ex_smaller_radius__surface_cone, F0, (smaller_radius(F0, Fh1), surface(Fh1, cone))).
def(ex_smaller_radius__surface_cylinder, F0, (smaller_radius(F0, Fh1), surface(Fh1, cylinder))).
def(ex_smaller_radius_inv__side_concave, F0, (smaller_radius(Fh1, F0), side(Fh1, concave))).
def(ex_smaller_radius_inv__side_convex, F0, (smaller_radius(Fh1, F0), side(Fh1, convex))).
def(ex_smaller_radius_inv__surface_cone, F0, (smaller_radius(Fh1, F0), surface(Fh1, cone))).
def(ex_smaller_radius_inv__surface_cylinder, F0, (smaller_radius(Fh1, F0), surface(Fh1, cylinder))).
