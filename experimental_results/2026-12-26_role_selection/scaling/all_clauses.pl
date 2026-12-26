clause(q31, (face(F0), same_area(F0, F1)), ex_congruent(F0)).
clause(q42, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, convex) ; surface(F0, cylinder) ; surface(F0, plane))).
clause(q68, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (same_radius(F0, F1) ; surface(F1, plane))).
clause(q144, (face(F0)), ex_parallel__surface_cylinder(F0)).
clause(q153, (face(F0), surface(F0, plane)), ex_parallel__side_concave(F0)).
clause(q158, (face(F0), side(F0, concave)), ex_adjacent__surface_plane(F0)).
clause(q159, (face(F0), side(F0, concave)), ex_parallel__side_convex(F0)).
clause(q187, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, convex) ; side(F0, convex))).
clause(q192, (convexity(E0, convex), edge(E0)), ex_equal_length__convexity_convex(E0)).
clause(q203, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (side(F0, convex) ; surface(F1, plane))).
clause(q205, (face(F0), parallel(F0, F1), side(F0, convex)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane))).
clause(q212, (face(F0), face_edge(F0, E0), side(F0, concave)), ex_equal_length__convexity_convex(E0)).
clause(q216, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), ex_congruent__surface_plane(F1)).
clause(q264, (face(F0)), ex_perpendicular__side_concave(F0)).
clause(q266, (edge(E0)), ex_equal_length__convexity_convex(E0)).
clause(q268, (face(F0), side(F0, convex)), ex_adjacent__curve_line(F0)).
clause(q269, (face(F0), side(F0, convex)), ex_adjacent__side_concave(F0)).
clause(q318, (coaxial(F0, F1), face(F0), side(F0, convex)), ex_smaller_radius__side_convex(F1)).
clause(q582, (face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; side(F0, convex) ; surface(F0, plane))).
clause(q608, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (side(F0, concave) ; surface(F1, plane))).
clause(q624, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; side(F0, convex))).
clause(q627, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; surface(F1, cylinder))).
clause(q679, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (smaller_radius(F1, F2) ; surface(F0, cylinder))).
clause(q818, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (curve(E0, circle) ; surface(F1, plane))).
clause(q839, (face(F0), parallel(F0, F1), side(F0, concave)), ex_adjacent__side_concave(F1)).
clause(q879, (convexity(E0, smooth), edge(E0)), ex_adjacent_edge__surface_cylinder(E0)).
clause(q884, (face(F0), parallel(F0, F1), surface(F0, plane)), ex_adjacent__side_convex(F0)).
clause(q888, (face(F0), face_edge(F0, E0), surface(F0, cylinder)), (convexity(E0, concave) ; convexity(E0, smooth) ; curve(E0, circle))).
clause(q889, (face(F0), face_edge(F0, E0), surface(F0, cylinder)), (curve(E0, circle) ; side(F0, convex))).
clause(q966, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F0, F2) ; side(F2, concave))).
clause(q1098, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (convexity(E0, convex) ; side(F0, convex))).
clause(q1219, (face(F0), side(F0, convex), surface(F0, cylinder)), ex_adjacent__curve_line(F0)).
clause(q1220, (face(F0), side(F0, convex), surface(F0, cylinder)), ex_congruent__side_convex(F0)).
clause(q1222, (face(F0), face_edge(F0, E0), surface(F0, cylinder)), (convexity(E0, convex) ; convexity(E0, smooth) ; side(F0, concave))).
clause(q1227, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (coaxial(F0, F1) ; convexity(E0, concave) ; convexity(E0, convex))).
clause(q1250, (face(F0), parallel(F0, F1), side(F0, convex)), (coaxial(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane))).
clause(q1322, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (same_radius(F0, F1) ; convexity(E0, convex) ; curve(E0, circle))).
clause(q1610, (adjacent(F0, F1, E0), face(F0), smaller_radius(F0, F1)), ex_equal_length__convexity_convex(E0)).
clause(q1611, (adjacent(F0, F1, E0), face(F0), smaller_radius(F0, F1)), ex_equal_length__curve_line(E0)).
clause(q1613, (face(F0), same_area(F0, F1), same_area(F0, F2)), (concentric(F0, F2) ; same_radius(F0, F1))).
clause(q1618, (face(F0), same_area(F0, F1), same_area(F0, F2)), (concentric(F0, F2) ; surface(F1, cylinder))).
clause(q1632, (adjacent(F0, F1, E0), curve(E0, line), face(F0)), (smaller_radius(F1, F0) ; side(F0, concave))).
clause(q1644, (convexity(E0, concave), edge(E0), equal_length(E0, E1)), (convexity(E1, concave) ; convexity(E1, convex))).
clause(q1689, (coplanar(F0, F1), face(F0)), ex_adjacent__convexity_concave(F0)).
clause(q1711, (coplanar(F0, F1), face(F0), parallel(F0, F2)), (coplanar(F0, F2) ; parallel(F1, F2))).
clause(q1732, (coplanar(F0, F1), face(F0)), congruent(F0, F1)).
clause(q1735, (coplanar(F0, F1), face(F0), parallel(F0, F2)), (congruent(F0, F2) ; parallel(F1, F2))).
clause(q1737, (coplanar(F0, F1), coplanar(F0, F2), face(F0)), F1 = F2).
clause(q1739, (congruent(F0, F1), coplanar(F0, F2), face(F0)), coplanar(F0, F1)).
clause(q1750, (coplanar(F0, F1), face(F0)), ex_perpendicular__side_concave(F0)).
clause(q1757, (coplanar(F0, F1), face(F0), face_edge(F0, E0)), ex_equal_length__curve_line(E0)).
clause(q1763, (congruent(F0, F1), coplanar(F0, F2), face(F0)), ex_perpendicular__side_concave(F1)).
clause(q1791, (face(F0), side(F0, convex)), ex_same_area__side_convex(F0)).
clause(q1792, (face(F0), side(F0, concave)), ex_smaller_radius__surface_cone(F0)).
clause(q1794, (coaxial(F0, F1), face(F0)), ex_coaxial__surface_cone(F0)).
clause(q1797, (face(F0), same_radius(F0, F1)), (side(F1, convex) ; surface(F0, cylinder))).
clause(q1814, (adjacent(F0, F1, E0), face(F0)), (side(F0, convex) ; surface(F0, cylinder) ; surface(F1, cylinder))).
clause(q1820, (face(F0), parallel(F0, F1), surface(F0, plane)), (congruent(F0, F1) ; side(F1, convex) ; surface(F1, cylinder))).
clause(q1822, (face(F0), side(F0, convex), surface(F0, cylinder)), ex_smaller_radius_inv__side_convex(F0)).
clause(q1839, (face(F0), smaller_radius(F1, F0), surface(F0, cone)), (same_area(F0, F1) ; side(F1, concave))).
clause(q1863, (face(F0), side(F0, convex), smaller_radius(F0, F1)), ex_adjacent__convexity_concave(F0)).
clause(q1864, (face(F0), side(F0, convex), smaller_radius(F0, F1)), (same_area(F0, F1) ; surface(F1, cylinder))).
clause(q1873, (convexity(E0, concave), face(F0), face_edge(F0, E0)), ex_adjacent__surface_cone(F0)).
clause(q1982, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), ex_adjacent__side_convex(F2)).
clause(q1984, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0))).
clause(q1987, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (side(F1, convex) ; surface(F0, cone))).
clause(q1988, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; surface(F1, cylinder))).
clause(q2438, (adjacent(F0, F1, E0), face(F0), same_area(F0, F1)), ex_adjacent__convexity_concave(F0)).
clause(q2439, (adjacent(F0, F1, E0), face(F0), same_area(F0, F1)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0))).
clause(q2458, (face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; curve(E0, circle) ; surface(F0, plane))).
clause(q2466, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, convex) ; curve(E0, circle) ; surface(F0, plane))).
clause(q2469, (edge(E0), equal_length(E0, E1)), (convexity(E1, concave) ; curve(E0, circle))).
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
