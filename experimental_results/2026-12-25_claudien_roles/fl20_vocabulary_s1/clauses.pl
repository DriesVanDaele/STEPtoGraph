% false :- face(F0), surface(F0, sphere).
clause(c42, (face(F0), surface(F0, sphere)), false).
% ex_equal_length__convexity_convex(E0) :- edge(E0), curve(E0, circle).
clause(c95, (curve(E0, circle), edge(E0)), ex_equal_length__convexity_convex(E0)).
% convexity(E0, convex) :- edge(E0), curve(E0, line).
clause(c31, (curve(E0, line), edge(E0)), convexity(E0, convex)).
% same_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(c387, (face(F0), parallel(F0, F1), side(F0, concave)), (same_radius(F0, F1) ; surface(F1, plane))).
% ex_coaxial__side_concave(F0) :- face(F0), parallel(F0, F1), side(F1, concave), surface(F0, cylinder).
clause(c11, (face(F0), parallel(F0, F1), side(F1, concave), surface(F0, cylinder)), ex_coaxial__side_concave(F0)).
% false :- edge(E0), convexity(E0, concave), equal_length(E0, E1).
clause(c167, (convexity(E0, concave), edge(E0), equal_length(E0, E1)), false).
% surface(F0, cylinder) :- face(F0), side(F0, convex).
clause(c103, (face(F0), side(F0, convex)), surface(F0, cylinder)).
% false :- face(F0), perpendicular(F0, F1).
clause(c120, (face(F0), perpendicular(F0, F1)), false).
% congruent(F0, F2) ; same_radius(F0, F1) :- face(F2), congruent(F0, F1), parallel(F0, F2), surface(F2, plane).
clause(c278, (congruent(F0, F1), face(F2), parallel(F0, F2), surface(F2, plane)), (congruent(F0, F2) ; same_radius(F0, F1))).
% coplanar(F0, F2) ; same_radius(F0, F2) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(c491, (face(F0), parallel(F0, F1), same_area(F0, F2)), (coplanar(F0, F2) ; same_radius(F0, F2) ; surface(F1, plane))).
% ex_coaxial__side_concave(F0) :- face(F2), coaxial(F0, F1), parallel(F0, F2), side(F2, concave).
clause(c226, (coaxial(F0, F1), face(F2), parallel(F0, F2), side(F2, concave)), ex_coaxial__side_concave(F0)).
% ex_adjacent__side_concave(F1) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(c386, (face(F0), parallel(F0, F1), side(F0, concave)), ex_adjacent__side_concave(F1)).
% same_radius(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1).
clause(c12, (face(F0), parallel(F0, F1)), (same_radius(F0, F1) ; surface(F0, plane) ; surface(F1, plane))).
% surface(F0, cylinder) :- face(F0), equal_length(E0, E1), face_edge(F0, E0), face_edge(F0, E1).
clause(c158, (equal_length(E0, E1), face(F0), face_edge(F0, E0), face_edge(F0, E1)), surface(F0, cylinder)).
% ex_adjacent__convexity_concave(F2) :- face(F0), perpendicular(F0, F1), smaller_radius(F0, F2), smaller_radius(F1, F2).
clause(c462, (face(F0), perpendicular(F0, F1), smaller_radius(F0, F2), smaller_radius(F1, F2)), ex_adjacent__convexity_concave(F2)).
% convexity(E0, convex) ; surface(F0, cylinder) ; surface(F1, plane) :- face(F0), face_edge(F0, E0), parallel(F0, F1).
clause(c477, (face(F0), face_edge(F0, E0), parallel(F0, F1)), (convexity(E0, convex) ; surface(F0, cylinder) ; surface(F1, plane))).
% convexity(E0, convex) ; convexity(E0, smooth) ; side(F0, concave) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
clause(c512, (face(F0), face_edge(F0, E0), surface(F0, cylinder)), (convexity(E0, convex) ; convexity(E0, smooth) ; side(F0, concave))).
% false :- edge(E0), curve(E0, ellipse).
clause(c43, (curve(E0, ellipse), edge(E0)), false).
% convexity(E1, concave) ; curve(E1, circle) ; curve(E0, line) :- face(F0), face_edge(F0, E0), face_edge(F0, E1), surface(F0, plane).
clause(c689, (face(F0), face_edge(F0, E0), face_edge(F0, E1), surface(F0, plane)), (convexity(E1, concave) ; curve(E1, circle) ; curve(E0, line))).
% ex_adjacent__surface_plane(F0) :- face(F0).
clause(c168, (face(F0)), ex_adjacent__surface_plane(F0)).
def(ex_adjacent__convexity_concave, F0, (adjacent(F0, Fh1, Eh1), convexity(Eh1, concave))).
def(ex_adjacent__side_concave, F0, (adjacent(F0, Fh1, Eh1), side(Fh1, concave))).
def(ex_adjacent__surface_plane, F0, (adjacent(F0, Fh1, Eh1), surface(Fh1, plane))).
def(ex_coaxial__side_concave, F0, (coaxial(F0, Fh1), side(Fh1, concave))).
def(ex_equal_length__convexity_convex, E0, (equal_length(E0, Eh1), convexity(Eh1, convex))).
