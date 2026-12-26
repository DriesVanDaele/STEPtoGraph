% ex_adjacent(F0) :- face(F0).
clause(q0, (face(F0)), ex_adjacent(F0)).
% ex_adjacent__convexity_convex(F0) :- face(F0).
clause(q1, (face(F0)), ex_adjacent__convexity_convex(F0)).
% ex_face_edge(F0) :- face(F0).
clause(q2, (face(F0)), ex_face_edge(F0)).
% ex_parallel__surface_plane(F0) :- face(F0).
clause(q3, (face(F0)), ex_parallel__surface_plane(F0)).
% ex_perpendicular__surface_plane(F0) :- face(F0).
clause(q4, (face(F0)), ex_perpendicular__surface_plane(F0)).
% side(F0, convex) ; surface(F0, plane) :- face(F0).
clause(q5, (face(F0)), (side(F0, convex) ; surface(F0, plane))).
% surface(F0, cone) ; surface(F0, cylinder) ; surface(F0, plane) :- face(F0).
clause(q6, (face(F0)), (surface(F0, cone) ; surface(F0, cylinder) ; surface(F0, plane))).
% ex_adjacent_edge(E0) :- edge(E0).
clause(q7, (edge(E0)), ex_adjacent_edge(E0)).
% ex_face_edge_inv(E0) :- edge(E0).
clause(q8, (edge(E0)), ex_face_edge_inv(E0)).
% convexity(E0, concave) ; convexity(E0, convex) :- edge(E0).
clause(q9, (edge(E0)), (convexity(E0, concave) ; convexity(E0, convex))).
% curve(E0, circle) ; curve(E0, line) :- edge(E0).
clause(q10, (edge(E0)), (curve(E0, circle) ; curve(E0, line))).
% ex_adjacent__curve_circle(F0) :- face(F0), surface(F0, cylinder).
clause(q11, (face(F0), surface(F0, cylinder)), ex_adjacent__curve_circle(F0)).
% ex_adjacent__surface_plane(F0) :- face(F0), surface(F0, cylinder).
clause(q12, (face(F0), surface(F0, cylinder)), ex_adjacent__surface_plane(F0)).
% ex_face_edge__curve_circle(F0) :- face(F0), surface(F0, cylinder).
clause(q13, (face(F0), surface(F0, cylinder)), ex_face_edge__curve_circle(F0)).
% side(F0, convex) :- face(F0), surface(F0, cylinder).
clause(q14, (face(F0), surface(F0, cylinder)), side(F0, convex)).
% ex_adjacent__curve_circle(F0) :- face(F0), side(F0, convex).
clause(q15, (face(F0), side(F0, convex)), ex_adjacent__curve_circle(F0)).
% ex_adjacent__surface_plane(F0) :- face(F0), side(F0, convex).
clause(q16, (face(F0), side(F0, convex)), ex_adjacent__surface_plane(F0)).
% ex_face_edge__curve_circle(F0) :- face(F0), side(F0, convex).
clause(q17, (face(F0), side(F0, convex)), ex_face_edge__curve_circle(F0)).
% surface(F0, cone) ; surface(F0, cylinder) :- face(F0), side(F0, convex).
clause(q18, (face(F0), side(F0, convex)), (surface(F0, cone) ; surface(F0, cylinder))).
% curve(E0, circle) ; surface(F0, plane) :- face(F0), face_edge(F0, E0).
clause(q19, (face(F0), face_edge(F0, E0)), (curve(E0, circle) ; surface(F0, plane))).
% convexity(E0, convex) ; surface(F0, cylinder) ; surface(F0, plane) :- face(F0), face_edge(F0, E0).
clause(q20, (face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; surface(F0, cylinder) ; surface(F0, plane))).
% coaxial(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1).
clause(q21, (face(F0), parallel(F0, F1)), (coaxial(F0, F1) ; surface(F0, plane) ; surface(F1, plane))).
% same_radius(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1).
clause(q22, (face(F0), parallel(F0, F1)), (same_radius(F0, F1) ; surface(F0, plane) ; surface(F1, plane))).
% surface(F0, plane) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1).
clause(q23, (face(F0), perpendicular(F0, F1)), (surface(F0, plane) ; surface(F1, plane))).
% ex_adjacent__curve_line(F0) :- face(F0), congruent(F0, F1).
clause(q24, (congruent(F0, F1), face(F0)), ex_adjacent__curve_line(F0)).
% ex_adjacent__surface_plane(F0) :- face(F0), congruent(F0, F1).
clause(q25, (congruent(F0, F1), face(F0)), ex_adjacent__surface_plane(F0)).
% ex_congruent__surface_plane(F0) :- face(F0), congruent(F0, F1).
clause(q26, (congruent(F0, F1), face(F0)), ex_congruent__surface_plane(F0)).
% ex_same_area(F0) :- face(F0), congruent(F0, F1).
clause(q27, (congruent(F0, F1), face(F0)), ex_same_area(F0)).
% same_area(F0, F1) :- face(F0), congruent(F0, F1).
clause(q28, (congruent(F0, F1), face(F0)), same_area(F0, F1)).
% ex_adjacent__curve_line(F0) :- face(F0), same_area(F0, F1).
clause(q29, (face(F0), same_area(F0, F1)), ex_adjacent__curve_line(F0)).
% ex_adjacent__surface_plane(F0) :- face(F0), same_area(F0, F1).
clause(q30, (face(F0), same_area(F0, F1)), ex_adjacent__surface_plane(F0)).
% ex_congruent(F0) :- face(F0), same_area(F0, F1).
clause(q31, (face(F0), same_area(F0, F1)), ex_congruent(F0)).
% ex_congruent__surface_plane(F0) :- face(F0), same_area(F0, F1).
clause(q32, (face(F0), same_area(F0, F1)), ex_congruent__surface_plane(F0)).
% congruent(F0, F1) :- face(F0), same_area(F0, F1).
clause(q33, (face(F0), same_area(F0, F1)), congruent(F0, F1)).
% face_edge(F0, E0) :- face(F0), adjacent(F0, F1, E0).
clause(q34, (adjacent(F0, F1, E0), face(F0)), face_edge(F0, E0)).
% parallel(F0, F1) ; curve(E0, line) :- face(F0), adjacent(F0, F1, E0).
clause(q35, (adjacent(F0, F1, E0), face(F0)), (parallel(F0, F1) ; curve(E0, line))).
% convexity(E0, convex) ; side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0).
clause(q36, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, convex) ; side(F0, convex) ; side(F1, convex))).
% curve(E0, line) ; side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0).
clause(q37, (adjacent(F0, F1, E0), face(F0)), (curve(E0, line) ; side(F0, convex) ; side(F1, convex))).
% convexity(E0, convex) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q38, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, convex) ; side(F1, convex) ; surface(F0, cylinder))).
% convexity(E0, convex) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q39, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, convex) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% parallel(F0, F1) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q40, (adjacent(F0, F1, E0), face(F0)), (parallel(F0, F1) ; surface(F0, plane))).
% curve(E0, circle) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q41, (adjacent(F0, F1, E0), face(F0)), (curve(E0, circle) ; surface(F0, plane))).
% convexity(E0, convex) ; surface(F0, cylinder) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q42, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, convex) ; surface(F0, cylinder) ; surface(F0, plane))).
% coaxial(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q43, (adjacent(F0, F1, E0), face(F0)), (coaxial(F0, F1) ; surface(F0, plane) ; surface(F1, plane))).
% same_radius(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q44, (adjacent(F0, F1, E0), face(F0)), (same_radius(F0, F1) ; surface(F0, plane) ; surface(F1, plane))).
% convexity(E0, convex) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q45, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, convex) ; surface(F0, plane) ; surface(F1, plane))).
% ex_adjacent_edge__side_convex(E0) :- edge(E0), convexity(E0, concave).
clause(q46, (convexity(E0, concave), edge(E0)), ex_adjacent_edge__side_convex(E0)).
% ex_adjacent_edge__surface_cylinder(E0) :- edge(E0), convexity(E0, concave).
clause(q47, (convexity(E0, concave), edge(E0)), ex_adjacent_edge__surface_cylinder(E0)).
% ex_adjacent_edge__surface_plane(E0) :- edge(E0), convexity(E0, concave).
clause(q48, (convexity(E0, concave), edge(E0)), ex_adjacent_edge__surface_plane(E0)).
% ex_equal_length(E0) :- edge(E0), convexity(E0, concave).
clause(q49, (convexity(E0, concave), edge(E0)), ex_equal_length(E0)).
% ex_equal_length__convexity_convex(E0) :- edge(E0), convexity(E0, concave).
clause(q50, (convexity(E0, concave), edge(E0)), ex_equal_length__convexity_convex(E0)).
% ex_equal_length__convexity_convex(E0) :- edge(E0), curve(E0, line).
clause(q51, (curve(E0, line), edge(E0)), ex_equal_length__convexity_convex(E0)).
% convexity(E0, convex) :- edge(E0), curve(E0, line).
clause(q52, (curve(E0, line), edge(E0)), convexity(E0, convex)).
% ex_adjacent_edge__side_convex(E0) :- edge(E0), curve(E0, circle).
clause(q53, (curve(E0, circle), edge(E0)), ex_adjacent_edge__side_convex(E0)).
% convexity(E0, convex) ; convexity(E1, convex) :- edge(E0), equal_length(E0, E1).
clause(q54, (edge(E0), equal_length(E0, E1)), (convexity(E0, convex) ; convexity(E1, convex))).
% curve(E1, circle) ; curve(E0, line) :- edge(E0), equal_length(E0, E1).
clause(q55, (edge(E0), equal_length(E0, E1)), (curve(E1, circle) ; curve(E0, line))).
% ex_adjacent_edge__surface_plane(E0) :- face(F0), face_edge(F0, E0), surface(F0, plane).
clause(q56, (face(F0), face_edge(F0, E0), surface(F0, plane)), ex_adjacent_edge__surface_plane(E0)).
% convexity(E0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q57, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (convexity(E0, convex) ; side(F1, convex))).
% curve(E0, line) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q58, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (curve(E0, line) ; side(F1, convex))).
% convexity(E0, convex) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q59, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (convexity(E0, convex) ; surface(F1, cylinder))).
% curve(E0, line) ; surface(F1, cone) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q60, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (curve(E0, line) ; surface(F1, cone) ; surface(F1, cylinder))).
% ex_adjacent_edge__surface_cylinder(E0) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
clause(q61, (face(F0), face_edge(F0, E0), surface(F0, cylinder)), ex_adjacent_edge__surface_cylinder(E0)).
% ex_equal_length(E0) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
clause(q62, (face(F0), face_edge(F0, E0), surface(F0, cylinder)), ex_equal_length(E0)).
% coaxial(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
clause(q63, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (coaxial(F0, F1) ; surface(F1, plane))).
% same_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
clause(q64, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (same_radius(F0, F1) ; surface(F1, plane))).
% ex_adjacent__curve_circle(F1) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q65, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), ex_adjacent__curve_circle(F1)).
% ex_adjacent__side_convex(F1) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q66, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), ex_adjacent__side_convex(F1)).
% coaxial(F0, F1) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q67, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (coaxial(F0, F1) ; surface(F1, plane))).
% same_radius(F0, F1) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q68, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (same_radius(F0, F1) ; surface(F1, plane))).
% convexity(E0, convex) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q69, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, convex) ; surface(F1, plane))).
% surface(F1, cone) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q70, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (surface(F1, cone) ; surface(F1, plane))).
% ex_adjacent_edge__side_convex(E0) :- face(F0), face_edge(F0, E0), side(F0, convex).
clause(q71, (face(F0), face_edge(F0, E0), side(F0, convex)), ex_adjacent_edge__side_convex(E0)).
% convexity(E0, convex) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0), side(F0, convex).
clause(q72, (face(F0), face_edge(F0, E0), side(F0, convex)), (convexity(E0, convex) ; surface(F0, cylinder))).
% coaxial(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, convex).
clause(q73, (face(F0), parallel(F0, F1), side(F0, convex)), (coaxial(F0, F1) ; surface(F1, plane))).
% ex_adjacent__curve_circle(F1) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q74, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), ex_adjacent__curve_circle(F1)).
% convexity(E0, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q75, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (convexity(E0, convex) ; surface(F0, cylinder))).
% coaxial(F0, F1) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q76, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (coaxial(F0, F1) ; surface(F1, plane))).
% same_radius(F0, F1) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q77, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (same_radius(F0, F1) ; surface(F1, plane))).
% convexity(E0, convex) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q78, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (convexity(E0, convex) ; surface(F1, plane))).
% surface(F0, cone) ; surface(F1, cone) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q79, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (surface(F0, cone) ; surface(F1, cone) ; surface(F1, plane))).
% surface(F0, cylinder) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q80, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (surface(F0, cylinder) ; surface(F1, cylinder) ; surface(F1, plane))).
% ex_adjacent__convexity_concave(F0) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
clause(q81, (convexity(E0, concave), face(F0), face_edge(F0, E0)), ex_adjacent__convexity_concave(F0)).
% ex_adjacent__curve_circle(F0) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
clause(q82, (convexity(E0, concave), face(F0), face_edge(F0, E0)), ex_adjacent__curve_circle(F0)).
% surface(F0, cylinder) ; surface(F0, plane) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
clause(q83, (convexity(E0, concave), face(F0), face_edge(F0, E0)), (surface(F0, cylinder) ; surface(F0, plane))).
% ex_adjacent__curve_line(F0) :- face(F0), curve(E0, line), face_edge(F0, E0).
clause(q84, (curve(E0, line), face(F0), face_edge(F0, E0)), ex_adjacent__curve_line(F0)).
% ex_adjacent__surface_plane(F0) :- face(F0), curve(E0, line), face_edge(F0, E0).
clause(q85, (curve(E0, line), face(F0), face_edge(F0, E0)), ex_adjacent__surface_plane(F0)).
% ex_adjacent__curve_circle(F0) :- face(F0), curve(E0, circle), face_edge(F0, E0).
clause(q86, (curve(E0, circle), face(F0), face_edge(F0, E0)), ex_adjacent__curve_circle(F0)).
% adjacent(F0, F1, E0) ; side(F1, convex) ; surface(F0, plane) :- face(F0), face_edge(F0, E0), face_edge(F1, E0).
clause(q87, (face(F0), face_edge(F0, E0), face_edge(F1, E0)), (adjacent(F0, F1, E0) ; side(F1, convex) ; surface(F0, plane))).
% curve(E0, line) ; surface(F1, plane) :- face(F0), face_edge(F0, E0), perpendicular(F0, F1).
clause(q88, (face(F0), face_edge(F0, E0), perpendicular(F0, F1)), (curve(E0, line) ; surface(F1, plane))).
% ex_equal_length(E0) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q89, (congruent(F0, F1), face(F0), face_edge(F0, E0)), ex_equal_length(E0)).
% ex_equal_length__convexity_convex(E0) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q90, (congruent(F0, F1), face(F0), face_edge(F0, E0)), ex_equal_length__convexity_convex(E0)).
% convexity(E0, convex) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q91, (congruent(F0, F1), face(F0), face_edge(F0, E0)), convexity(E0, convex)).
% face_edge(F0, E1) ; convexity(E0, convex) ; surface(F0, plane) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q92, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (face_edge(F0, E1) ; convexity(E0, convex) ; surface(F0, plane))).
% curve(E1, circle) ; surface(F0, plane) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q93, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (curve(E1, circle) ; surface(F0, plane))).
% face_edge(F0, E1) ; surface(F0, cone) ; surface(F0, plane) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q94, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (face_edge(F0, E1) ; surface(F0, cone) ; surface(F0, plane))).
% parallel(F1, F2) ; side(F2, convex) ; surface(F1, plane) :- face(F0), parallel(F0, F1), parallel(F0, F2).
clause(q95, (face(F0), parallel(F0, F1), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, convex) ; surface(F1, plane))).
% perpendicular(F1, F2) :- face(F0), parallel(F0, F1), perpendicular(F0, F2).
clause(q96, (face(F0), parallel(F0, F1), perpendicular(F0, F2)), perpendicular(F1, F2)).
% congruent(F0, F1) ; surface(F2, plane) :- face(F0), parallel(F0, F1), perpendicular(F0, F2).
clause(q97, (face(F0), parallel(F0, F1), perpendicular(F0, F2)), (congruent(F0, F1) ; surface(F2, plane))).
% same_area(F0, F1) ; surface(F2, plane) :- face(F0), parallel(F0, F1), perpendicular(F0, F2).
clause(q98, (face(F0), parallel(F0, F1), perpendicular(F0, F2)), (same_area(F0, F1) ; surface(F2, plane))).
% surface(F1, plane) ; surface(F2, plane) :- face(F0), parallel(F0, F1), perpendicular(F0, F2).
clause(q99, (face(F0), parallel(F0, F1), perpendicular(F0, F2)), (surface(F1, plane) ; surface(F2, plane))).
% ex_adjacent__curve_circle(F0) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
clause(q100, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), ex_adjacent__curve_circle(F0)).
% ex_adjacent_edge__side_convex(E0) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
clause(q101, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), ex_adjacent_edge__side_convex(E0)).
% curve(E0, circle) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
clause(q102, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), curve(E0, circle)).
% side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
clause(q103, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), (side(F0, convex) ; side(F1, convex))).
% side(F1, convex) ; surface(F0, cone) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
clause(q104, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), (side(F1, convex) ; surface(F0, cone) ; surface(F0, cylinder))).
% ex_adjacent__curve_line(F0) :- face(F0), adjacent(F0, F1, E0), perpendicular(F0, F1).
clause(q105, (adjacent(F0, F1, E0), face(F0), perpendicular(F0, F1)), ex_adjacent__curve_line(F0)).
% ex_equal_length__curve_line(E0) :- face(F0), adjacent(F0, F1, E0), perpendicular(F0, F1).
clause(q106, (adjacent(F0, F1, E0), face(F0), perpendicular(F0, F1)), ex_equal_length__curve_line(E0)).
% side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q107, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (side(F0, convex) ; side(F1, convex))).
% side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q108, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (side(F1, convex) ; surface(F0, cylinder))).
% surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q109, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (surface(F0, cylinder) ; surface(F1, cylinder))).
% surface(F0, cylinder) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q110, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (surface(F0, cylinder) ; surface(F0, plane))).
% surface(F0, plane) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q111, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (surface(F0, plane) ; surface(F1, plane))).
% parallel(F0, F1) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle).
clause(q112, (adjacent(F0, F1, E0), curve(E0, circle), face(F0)), parallel(F0, F1)).
% side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle).
clause(q113, (adjacent(F0, F1, E0), curve(E0, circle), face(F0)), (side(F0, convex) ; side(F1, convex))).
% side(F1, convex) ; surface(F0, cone) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle).
clause(q114, (adjacent(F0, F1, E0), curve(E0, circle), face(F0)), (side(F1, convex) ; surface(F0, cone) ; surface(F0, cylinder))).
% curve(E1, line) :- edge(E0), curve(E0, line), equal_length(E0, E1).
clause(q115, (curve(E0, line), edge(E0), equal_length(E0, E1)), curve(E1, line)).
% ex_adjacent_edge__surface_cylinder(E1) :- edge(E0), curve(E0, circle), equal_length(E0, E1).
clause(q116, (curve(E0, circle), edge(E0), equal_length(E0, E1)), ex_adjacent_edge__surface_cylinder(E1)).
% curve(E1, circle) :- edge(E0), curve(E0, circle), equal_length(E0, E1).
clause(q117, (curve(E0, circle), edge(E0), equal_length(E0, E1)), curve(E1, circle)).
% convexity(E2, concave) ; convexity(E1, convex) :- edge(E0), equal_length(E0, E1), equal_length(E0, E2).
clause(q118, (edge(E0), equal_length(E0, E1), equal_length(E0, E2)), (convexity(E2, concave) ; convexity(E1, convex))).
% curve(E2, circle) ; curve(E1, line) :- edge(E0), equal_length(E0, E1), equal_length(E0, E2).
clause(q119, (edge(E0), equal_length(E0, E1), equal_length(E0, E2)), (curve(E2, circle) ; curve(E1, line))).
% false :- face(F0), surface(F0, sphere).
clause(q120, (face(F0), surface(F0, sphere)), false).
% false :- face(F0), surface(F0, torus).
clause(q121, (face(F0), surface(F0, torus)), false).
% false :- face(F0), surface(F0, bspline).
clause(q122, (face(F0), surface(F0, bspline)), false).
% false :- face(F0), side(F0, concave).
clause(q123, (face(F0), side(F0, concave)), false).
% false :- face(F0), coplanar(F0, F1).
clause(q124, (coplanar(F0, F1), face(F0)), false).
% false :- face(F0), concentric(F0, F1).
clause(q125, (concentric(F0, F1), face(F0)), false).
% false :- face(F0), smaller_radius(F0, F1).
clause(q126, (face(F0), smaller_radius(F0, F1)), false).
% false :- edge(E0), convexity(E0, smooth).
clause(q127, (convexity(E0, smooth), edge(E0)), false).
% false :- edge(E0), curve(E0, ellipse).
clause(q128, (curve(E0, ellipse), edge(E0)), false).
% false :- face(F0), side(F0, convex), surface(F0, plane).
clause(q129, (face(F0), side(F0, convex), surface(F0, plane)), false).
% false :- face(F0), coaxial(F0, F1), surface(F0, plane).
clause(q130, (coaxial(F0, F1), face(F0), surface(F0, plane)), false).
% false :- face(F0), same_radius(F0, F1), surface(F0, plane).
clause(q131, (face(F0), same_radius(F0, F1), surface(F0, plane)), false).
% false :- face(F0), congruent(F0, F1), side(F0, convex).
clause(q132, (congruent(F0, F1), face(F0), side(F0, convex)), false).
% false :- face(F0), same_area(F0, F1), side(F0, convex).
clause(q133, (face(F0), same_area(F0, F1), side(F0, convex)), false).
% false :- face(F0), coaxial(F0, F1), perpendicular(F0, F1).
clause(q134, (coaxial(F0, F1), face(F0), perpendicular(F0, F1)), false).
% false :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q135, (coaxial(F0, F1), congruent(F0, F2), face(F0)), false).
% false :- face(F0), parallel(F0, F1), perpendicular(F0, F1).
clause(q136, (face(F0), parallel(F0, F1), perpendicular(F0, F1)), false).
% false :- face(F0), congruent(F0, F1), perpendicular(F0, F1).
clause(q137, (congruent(F0, F1), face(F0), perpendicular(F0, F1)), false).
% false :- face(F0), perpendicular(F0, F1), same_radius(F0, F1).
clause(q138, (face(F0), perpendicular(F0, F1), same_radius(F0, F1)), false).
% false :- face(F0), perpendicular(F0, F1), same_area(F0, F1).
clause(q139, (face(F0), perpendicular(F0, F1), same_area(F0, F1)), false).
% false :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q140, (congruent(F0, F1), face(F0), same_radius(F0, F2)), false).
% false :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q141, (face(F0), same_area(F0, F1), same_radius(F0, F2)), false).
% false :- edge(E0), convexity(E0, concave), curve(E0, line).
clause(q142, (convexity(E0, concave), curve(E0, line), edge(E0)), false).
% ex_adjacent__curve_circle(F0) :- face(F0).
clause(q143, (face(F0)), ex_adjacent__curve_circle(F0)).
% ex_parallel__surface_cylinder(F0) :- face(F0).
clause(q144, (face(F0)), ex_parallel__surface_cylinder(F0)).
% side(F0, concave) ; side(F0, convex) ; surface(F0, plane) :- face(F0).
clause(q145, (face(F0)), (side(F0, concave) ; side(F0, convex) ; surface(F0, plane))).
% surface(F0, cylinder) ; surface(F0, plane) :- face(F0).
clause(q146, (face(F0)), (surface(F0, cylinder) ; surface(F0, plane))).
% ex_adjacent_edge__surface_cylinder(E0) :- edge(E0).
clause(q147, (edge(E0)), ex_adjacent_edge__surface_cylinder(E0)).
% convexity(E0, convex) ; curve(E0, line) :- edge(E0).
clause(q148, (edge(E0)), (convexity(E0, convex) ; curve(E0, line))).
% ex_adjacent__side_concave(F0) :- face(F0), surface(F0, plane).
clause(q149, (face(F0), surface(F0, plane)), ex_adjacent__side_concave(F0)).
% ex_adjacent__side_convex(F0) :- face(F0), surface(F0, plane).
clause(q150, (face(F0), surface(F0, plane)), ex_adjacent__side_convex(F0)).
% ex_adjacent__surface_cylinder(F0) :- face(F0), surface(F0, plane).
clause(q151, (face(F0), surface(F0, plane)), ex_adjacent__surface_cylinder(F0)).
% ex_congruent__surface_plane(F0) :- face(F0), surface(F0, plane).
clause(q152, (face(F0), surface(F0, plane)), ex_congruent__surface_plane(F0)).
% ex_parallel__side_concave(F0) :- face(F0), surface(F0, plane).
clause(q153, (face(F0), surface(F0, plane)), ex_parallel__side_concave(F0)).
% ex_parallel__side_convex(F0) :- face(F0), surface(F0, plane).
clause(q154, (face(F0), surface(F0, plane)), ex_parallel__side_convex(F0)).
% side(F0, concave) ; side(F0, convex) :- face(F0), surface(F0, cylinder).
clause(q155, (face(F0), surface(F0, cylinder)), (side(F0, concave) ; side(F0, convex))).
% ex_smaller_radius_inv__side_concave(F0) :- face(F0), side(F0, convex).
clause(q156, (face(F0), side(F0, convex)), ex_smaller_radius_inv__side_concave(F0)).
% surface(F0, cylinder) :- face(F0), side(F0, convex).
clause(q157, (face(F0), side(F0, convex)), surface(F0, cylinder)).
% ex_adjacent__surface_plane(F0) :- face(F0), side(F0, concave).
clause(q158, (face(F0), side(F0, concave)), ex_adjacent__surface_plane(F0)).
% ex_parallel__side_convex(F0) :- face(F0), side(F0, concave).
clause(q159, (face(F0), side(F0, concave)), ex_parallel__side_convex(F0)).
% ex_smaller_radius__side_convex(F0) :- face(F0), side(F0, concave).
clause(q160, (face(F0), side(F0, concave)), ex_smaller_radius__side_convex(F0)).
% surface(F0, cylinder) :- face(F0), side(F0, concave).
clause(q161, (face(F0), side(F0, concave)), surface(F0, cylinder)).
% convexity(E0, convex) ; side(F0, convex) :- face(F0), face_edge(F0, E0).
clause(q162, (face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; side(F0, convex))).
% congruent(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1).
clause(q163, (face(F0), parallel(F0, F1)), (congruent(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1).
clause(q164, (face(F0), parallel(F0, F1)), (same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% ex_adjacent__surface_cylinder(F0) :- face(F0), congruent(F0, F1).
clause(q165, (congruent(F0, F1), face(F0)), ex_adjacent__surface_cylinder(F0)).
% ex_parallel__side_concave(F0) :- face(F0), congruent(F0, F1).
clause(q166, (congruent(F0, F1), face(F0)), ex_parallel__side_concave(F0)).
% ex_parallel__side_convex(F0) :- face(F0), congruent(F0, F1).
clause(q167, (congruent(F0, F1), face(F0)), ex_parallel__side_convex(F0)).
% parallel(F0, F1) :- face(F0), congruent(F0, F1).
clause(q168, (congruent(F0, F1), face(F0)), parallel(F0, F1)).
% ex_adjacent__surface_plane(F0) :- face(F0), smaller_radius(F0, F1).
clause(q169, (face(F0), smaller_radius(F0, F1)), ex_adjacent__surface_plane(F0)).
% ex_adjacent__surface_plane(F1) :- face(F0), smaller_radius(F0, F1).
clause(q170, (face(F0), smaller_radius(F0, F1)), ex_adjacent__surface_plane(F1)).
% ex_parallel__side_concave(F1) :- face(F0), smaller_radius(F0, F1).
clause(q171, (face(F0), smaller_radius(F0, F1)), ex_parallel__side_concave(F1)).
% ex_parallel__side_convex(F0) :- face(F0), smaller_radius(F0, F1).
clause(q172, (face(F0), smaller_radius(F0, F1)), ex_parallel__side_convex(F0)).
% ex_smaller_radius__side_convex(F0) :- face(F0), smaller_radius(F0, F1).
clause(q173, (face(F0), smaller_radius(F0, F1)), ex_smaller_radius__side_convex(F0)).
% ex_smaller_radius__surface_cylinder(F0) :- face(F0), smaller_radius(F0, F1).
clause(q174, (face(F0), smaller_radius(F0, F1)), ex_smaller_radius__surface_cylinder(F0)).
% ex_smaller_radius_inv__side_concave(F1) :- face(F0), smaller_radius(F0, F1).
clause(q175, (face(F0), smaller_radius(F0, F1)), ex_smaller_radius_inv__side_concave(F1)).
% ex_smaller_radius_inv__surface_cylinder(F1) :- face(F0), smaller_radius(F0, F1).
clause(q176, (face(F0), smaller_radius(F0, F1)), ex_smaller_radius_inv__surface_cylinder(F1)).
% parallel(F0, F1) :- face(F0), smaller_radius(F0, F1).
clause(q177, (face(F0), smaller_radius(F0, F1)), parallel(F0, F1)).
% surface(F0, cylinder) :- face(F0), smaller_radius(F0, F1).
clause(q178, (face(F0), smaller_radius(F0, F1)), surface(F0, cylinder)).
% surface(F1, cylinder) :- face(F0), smaller_radius(F0, F1).
clause(q179, (face(F0), smaller_radius(F0, F1)), surface(F1, cylinder)).
% side(F0, concave) ; side(F0, convex) :- face(F0), smaller_radius(F0, F1).
clause(q180, (face(F0), smaller_radius(F0, F1)), (side(F0, concave) ; side(F0, convex))).
% ex_adjacent__surface_cylinder(F0) :- face(F0), same_area(F0, F1).
clause(q181, (face(F0), same_area(F0, F1)), ex_adjacent__surface_cylinder(F0)).
% ex_parallel__side_concave(F0) :- face(F0), same_area(F0, F1).
clause(q182, (face(F0), same_area(F0, F1)), ex_parallel__side_concave(F0)).
% ex_parallel__side_convex(F0) :- face(F0), same_area(F0, F1).
clause(q183, (face(F0), same_area(F0, F1)), ex_parallel__side_convex(F0)).
% parallel(F0, F1) :- face(F0), same_area(F0, F1).
clause(q184, (face(F0), same_area(F0, F1)), parallel(F0, F1)).
% parallel(F0, F1) :- face(F0), adjacent(F0, F1, E0).
clause(q185, (adjacent(F0, F1, E0), face(F0)), parallel(F0, F1)).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0).
clause(q186, (adjacent(F0, F1, E0), face(F0)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; convexity(E0, convex))).
% convexity(E0, convex) ; side(F0, convex) :- face(F0), adjacent(F0, F1, E0).
clause(q187, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, convex) ; side(F0, convex))).
% side(F1, concave) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q188, (adjacent(F0, F1, E0), face(F0)), (side(F1, concave) ; side(F1, convex) ; surface(F0, cylinder))).
% surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q189, (adjacent(F0, F1, E0), face(F0)), (surface(F0, cylinder) ; surface(F1, cylinder))).
% side(F0, convex) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q190, (adjacent(F0, F1, E0), face(F0)), (side(F0, convex) ; surface(F0, plane) ; surface(F1, plane))).
% ex_equal_length(E0) :- edge(E0), convexity(E0, convex).
clause(q191, (convexity(E0, convex), edge(E0)), ex_equal_length(E0)).
% ex_equal_length__convexity_convex(E0) :- edge(E0), convexity(E0, convex).
clause(q192, (convexity(E0, convex), edge(E0)), ex_equal_length__convexity_convex(E0)).
% ex_equal_length__convexity_convex(E0) :- edge(E0), curve(E0, circle).
clause(q193, (curve(E0, circle), edge(E0)), ex_equal_length__convexity_convex(E0)).
% convexity(E0, convex) :- edge(E0), curve(E0, circle).
clause(q194, (curve(E0, circle), edge(E0)), convexity(E0, convex)).
% ex_equal_length__convexity_convex(E0) :- edge(E0), equal_length(E0, E1).
clause(q195, (edge(E0), equal_length(E0, E1)), ex_equal_length__convexity_convex(E0)).
% convexity(E0, convex) :- edge(E0), equal_length(E0, E1).
clause(q196, (edge(E0), equal_length(E0, E1)), convexity(E0, convex)).
% congruent(F0, F1) ; side(F1, concave) ; side(F1, convex) :- face(F0), parallel(F0, F1), surface(F0, plane).
clause(q197, (face(F0), parallel(F0, F1), surface(F0, plane)), (congruent(F0, F1) ; side(F1, concave) ; side(F1, convex))).
% same_area(F0, F1) ; side(F1, concave) ; side(F1, convex) :- face(F0), parallel(F0, F1), surface(F0, plane).
clause(q198, (face(F0), parallel(F0, F1), surface(F0, plane)), (same_area(F0, F1) ; side(F1, concave) ; side(F1, convex))).
% congruent(F0, F1) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), surface(F0, plane).
clause(q199, (face(F0), parallel(F0, F1), surface(F0, plane)), (congruent(F0, F1) ; surface(F1, cylinder))).
% same_area(F0, F1) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), surface(F0, plane).
clause(q200, (face(F0), parallel(F0, F1), surface(F0, plane)), (same_area(F0, F1) ; surface(F1, cylinder))).
% surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q201, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), surface(F1, cylinder)).
% side(F1, concave) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q202, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (side(F1, concave) ; side(F1, convex))).
% side(F0, convex) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q203, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (side(F0, convex) ; surface(F1, plane))).
% side(F1, convex) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q204, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (side(F1, convex) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, convex).
clause(q205, (face(F0), parallel(F0, F1), side(F0, convex)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% smaller_radius(F1, F0) ; side(F1, convex) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, convex).
clause(q206, (face(F0), parallel(F0, F1), side(F0, convex)), (smaller_radius(F1, F0) ; side(F1, convex) ; surface(F1, plane))).
% ex_parallel__side_concave(F1) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q207, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), ex_parallel__side_concave(F1)).
% side(F1, convex) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q208, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (side(F1, convex) ; surface(F1, plane))).
% ex_adjacent_edge__side_concave(E0) :- face(F0), face_edge(F0, E0), side(F0, concave).
clause(q209, (face(F0), face_edge(F0, E0), side(F0, concave)), ex_adjacent_edge__side_concave(E0)).
% ex_adjacent_edge__surface_plane(E0) :- face(F0), face_edge(F0, E0), side(F0, concave).
clause(q210, (face(F0), face_edge(F0, E0), side(F0, concave)), ex_adjacent_edge__surface_plane(E0)).
% ex_equal_length(E0) :- face(F0), face_edge(F0, E0), side(F0, concave).
clause(q211, (face(F0), face_edge(F0, E0), side(F0, concave)), ex_equal_length(E0)).
% ex_equal_length__convexity_convex(E0) :- face(F0), face_edge(F0, E0), side(F0, concave).
clause(q212, (face(F0), face_edge(F0, E0), side(F0, concave)), ex_equal_length__convexity_convex(E0)).
% ex_equal_length__curve_circle(E0) :- face(F0), face_edge(F0, E0), side(F0, concave).
clause(q213, (face(F0), face_edge(F0, E0), side(F0, concave)), ex_equal_length__curve_circle(E0)).
% convexity(E0, convex) :- face(F0), face_edge(F0, E0), side(F0, concave).
clause(q214, (face(F0), face_edge(F0, E0), side(F0, concave)), convexity(E0, convex)).
% ex_adjacent__side_convex(F1) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q215, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), ex_adjacent__side_convex(F1)).
% ex_congruent__surface_plane(F1) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q216, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), ex_congruent__surface_plane(F1)).
% ex_parallel__side_convex(F1) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q217, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), ex_parallel__side_convex(F1)).
% surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q218, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), surface(F1, plane)).
% adjacent(F0, F1, E0) ; surface(F1, cylinder) ; surface(F0, plane) :- face(F0), face_edge(F0, E0), face_edge(F1, E0).
clause(q219, (face(F0), face_edge(F0, E0), face_edge(F1, E0)), (adjacent(F0, F1, E0) ; surface(F1, cylinder) ; surface(F0, plane))).
% parallel(F0, F1) ; surface(F1, cylinder) ; surface(F0, plane) :- face(F0), face_edge(F0, E0), face_edge(F1, E0).
clause(q220, (face(F0), face_edge(F0, E0), face_edge(F1, E0)), (parallel(F0, F1) ; surface(F1, cylinder) ; surface(F0, plane))).
% adjacent(F0, F1, E0) ; convexity(E0, convex) ; side(F1, concave) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q221, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (adjacent(F0, F1, E0) ; convexity(E0, convex) ; side(F1, concave))).
% face_edge(F1, E0) ; convexity(E0, convex) ; side(F1, concave) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q222, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (face_edge(F1, E0) ; convexity(E0, convex) ; side(F1, concave))).
% face_edge(F0, E1) ; surface(F0, plane) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q223, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (face_edge(F0, E1) ; surface(F0, plane))).
% parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), parallel(F0, F2).
clause(q224, (face(F0), parallel(F0, F1), parallel(F0, F2)), (parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, plane))).
% congruent(F0, F2) ; parallel(F1, F2) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q225, (congruent(F0, F1), face(F0), parallel(F0, F2)), (congruent(F0, F2) ; parallel(F1, F2))).
% parallel(F1, F2) ; same_area(F0, F2) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q226, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_area(F0, F2))).
% parallel(F1, F2) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q227, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F2, plane))).
% parallel(F1, F2) ; smaller_radius(F0, F1) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q228, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; smaller_radius(F0, F1))).
% parallel(F1, F2) ; side(F1, convex) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q229, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; side(F1, convex))).
% parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q230, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; surface(F1, cylinder))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F2) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q231, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; smaller_radius(F1, F2) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q232, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F1, F2) ; side(F1, convex) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q233, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F1, F2) ; side(F1, convex) ; surface(F1, plane))).
% ex_parallel__side_convex(F1) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q234, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), ex_parallel__side_convex(F1)).
% parallel(F1, F2) ; smaller_radius(F1, F0) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q235, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; smaller_radius(F1, F0))).
% parallel(F1, F2) ; side(F1, concave) ; side(F1, convex) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q236, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, concave) ; side(F1, convex))).
% parallel(F1, F2) ; side(F2, concave) ; side(F1, convex) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q237, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F2, concave) ; side(F1, convex))).
% parallel(F1, F2) ; side(F1, concave) ; side(F2, convex) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q238, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, concave) ; side(F2, convex))).
% parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q239, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; surface(F1, cylinder))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q240, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% smaller_radius(F1, F0) ; smaller_radius(F2, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q241, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (smaller_radius(F1, F0) ; smaller_radius(F2, F1) ; surface(F1, plane))).
% smaller_radius(F1, F0) ; side(F2, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q242, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (smaller_radius(F1, F0) ; side(F2, concave) ; surface(F1, plane))).
% smaller_radius(F1, F0) ; side(F1, convex) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q243, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (smaller_radius(F1, F0) ; side(F1, convex) ; surface(F1, plane))).
% congruent(F0, F1) ; parallel(F1, F2) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q244, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2))).
% parallel(F1, F2) ; same_area(F0, F1) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q245, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; same_area(F0, F1))).
% parallel(F1, F2) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q246, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; surface(F1, plane))).
% parallel(F0, F2) ; side(F2, concave) ; side(F0, convex) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q247, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (parallel(F0, F2) ; side(F2, concave) ; side(F0, convex))).
% smaller_radius(F0, F2) ; side(F2, concave) ; side(F0, convex) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q248, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (smaller_radius(F0, F2) ; side(F2, concave) ; side(F0, convex))).
% E1 = E2 :- edge(E0), equal_length(E0, E1), equal_length(E0, E2).
clause(q249, (edge(E0), equal_length(E0, E1), equal_length(E0, E2)), E1 = E2).
% false :- face(F0), surface(F0, cone).
clause(q250, (face(F0), surface(F0, cone)), false).
% false :- face(F0), coaxial(F0, F1).
clause(q251, (coaxial(F0, F1), face(F0)), false).
% false :- face(F0), perpendicular(F0, F1).
clause(q252, (face(F0), perpendicular(F0, F1)), false).
% false :- face(F0), same_radius(F0, F1).
clause(q253, (face(F0), same_radius(F0, F1)), false).
% false :- face(F0), side(F0, concave), surface(F0, plane).
clause(q254, (face(F0), side(F0, concave), surface(F0, plane)), false).
% false :- face(F0), smaller_radius(F0, F1), surface(F0, plane).
clause(q255, (face(F0), smaller_radius(F0, F1), surface(F0, plane)), false).
% false :- face(F0), smaller_radius(F1, F0), surface(F0, plane).
clause(q256, (face(F0), smaller_radius(F1, F0), surface(F0, plane)), false).
% false :- face(F0), side(F0, concave), smaller_radius(F1, F0).
clause(q257, (face(F0), side(F0, concave), smaller_radius(F1, F0)), false).
% false :- face(F0), congruent(F0, F1), smaller_radius(F2, F0).
clause(q258, (congruent(F0, F1), face(F0), smaller_radius(F2, F0)), false).
% false :- face(F0), adjacent(F0, F1, E0), congruent(F0, F1).
clause(q259, (adjacent(F0, F1, E0), congruent(F0, F1), face(F0)), false).
% false :- face(F0), adjacent(F0, F1, E0), same_area(F0, F1).
clause(q260, (adjacent(F0, F1, E0), face(F0), same_area(F0, F1)), false).
% false :- edge(E0), convexity(E0, concave), curve(E0, circle).
clause(q261, (convexity(E0, concave), curve(E0, circle), edge(E0)), false).
% false :- edge(E0), convexity(E0, concave), equal_length(E0, E1).
clause(q262, (convexity(E0, concave), edge(E0), equal_length(E0, E1)), false).
% ex_adjacent__surface_plane(F0) :- face(F0).
clause(q263, (face(F0)), ex_adjacent__surface_plane(F0)).
% ex_perpendicular__side_concave(F0) :- face(F0).
clause(q264, (face(F0)), ex_perpendicular__side_concave(F0)).
% ex_equal_length(E0) :- edge(E0).
clause(q265, (edge(E0)), ex_equal_length(E0)).
% ex_equal_length__convexity_convex(E0) :- edge(E0).
clause(q266, (edge(E0)), ex_equal_length__convexity_convex(E0)).
% ex_coaxial__surface_cylinder(F0) :- face(F0), surface(F0, cylinder).
clause(q267, (face(F0), surface(F0, cylinder)), ex_coaxial__surface_cylinder(F0)).
% ex_adjacent__curve_line(F0) :- face(F0), side(F0, convex).
clause(q268, (face(F0), side(F0, convex)), ex_adjacent__curve_line(F0)).
% ex_adjacent__side_concave(F0) :- face(F0), side(F0, convex).
clause(q269, (face(F0), side(F0, convex)), ex_adjacent__side_concave(F0)).
% ex_adjacent__surface_cylinder(F0) :- face(F0), side(F0, convex).
clause(q270, (face(F0), side(F0, convex)), ex_adjacent__surface_cylinder(F0)).
% ex_coaxial__side_concave(F0) :- face(F0), side(F0, convex).
clause(q271, (face(F0), side(F0, convex)), ex_coaxial__side_concave(F0)).
% ex_coaxial__surface_cylinder(F0) :- face(F0), side(F0, convex).
clause(q272, (face(F0), side(F0, convex)), ex_coaxial__surface_cylinder(F0)).
% ex_coaxial__surface_cylinder(F0) :- face(F0), coaxial(F0, F1).
clause(q273, (coaxial(F0, F1), face(F0)), ex_coaxial__surface_cylinder(F0)).
% parallel(F0, F1) :- face(F0), coaxial(F0, F1).
clause(q274, (coaxial(F0, F1), face(F0)), parallel(F0, F1)).
% surface(F0, cylinder) :- face(F0), coaxial(F0, F1).
clause(q275, (coaxial(F0, F1), face(F0)), surface(F0, cylinder)).
% side(F0, concave) ; side(F1, concave) :- face(F0), coaxial(F0, F1).
clause(q276, (coaxial(F0, F1), face(F0)), (side(F0, concave) ; side(F1, concave))).
% side(F1, concave) ; surface(F0, plane) :- face(F0), congruent(F0, F1).
clause(q277, (congruent(F0, F1), face(F0)), (side(F1, concave) ; surface(F0, plane))).
% surface(F1, cylinder) ; surface(F0, plane) :- face(F0), congruent(F0, F1).
clause(q278, (congruent(F0, F1), face(F0)), (surface(F1, cylinder) ; surface(F0, plane))).
% ex_adjacent__surface_cylinder(F0) :- face(F0), same_radius(F0, F1).
clause(q279, (face(F0), same_radius(F0, F1)), ex_adjacent__surface_cylinder(F0)).
% ex_congruent__side_concave(F0) :- face(F0), same_radius(F0, F1).
clause(q280, (face(F0), same_radius(F0, F1)), ex_congruent__side_concave(F0)).
% ex_congruent__surface_cylinder(F0) :- face(F0), same_radius(F0, F1).
clause(q281, (face(F0), same_radius(F0, F1)), ex_congruent__surface_cylinder(F0)).
% ex_parallel__side_concave(F0) :- face(F0), same_radius(F0, F1).
clause(q282, (face(F0), same_radius(F0, F1)), ex_parallel__side_concave(F0)).
% ex_perpendicular__side_convex(F0) :- face(F0), same_radius(F0, F1).
clause(q283, (face(F0), same_radius(F0, F1)), ex_perpendicular__side_convex(F0)).
% ex_same_area(F0) :- face(F0), same_radius(F0, F1).
clause(q284, (face(F0), same_radius(F0, F1)), ex_same_area(F0)).
% ex_same_radius__surface_cylinder(F0) :- face(F0), same_radius(F0, F1).
clause(q285, (face(F0), same_radius(F0, F1)), ex_same_radius__surface_cylinder(F0)).
% ex_smaller_radius__side_concave(F0) :- face(F0), same_radius(F0, F1).
clause(q286, (face(F0), same_radius(F0, F1)), ex_smaller_radius__side_concave(F0)).
% congruent(F0, F1) :- face(F0), same_radius(F0, F1).
clause(q287, (face(F0), same_radius(F0, F1)), congruent(F0, F1)).
% parallel(F0, F1) :- face(F0), same_radius(F0, F1).
clause(q288, (face(F0), same_radius(F0, F1)), parallel(F0, F1)).
% ex_coaxial__surface_cylinder(F1) :- face(F0), smaller_radius(F0, F1).
clause(q289, (face(F0), smaller_radius(F0, F1)), ex_coaxial__surface_cylinder(F1)).
% side(F0, concave) :- face(F0), smaller_radius(F0, F1).
clause(q290, (face(F0), smaller_radius(F0, F1)), side(F0, concave)).
% side(F1, concave) ; side(F1, convex) :- face(F0), smaller_radius(F0, F1).
clause(q291, (face(F0), smaller_radius(F0, F1)), (side(F1, concave) ; side(F1, convex))).
% side(F1, concave) ; surface(F0, plane) :- face(F0), same_area(F0, F1).
clause(q292, (face(F0), same_area(F0, F1)), (side(F1, concave) ; surface(F0, plane))).
% surface(F1, cylinder) ; surface(F0, plane) :- face(F0), same_area(F0, F1).
clause(q293, (face(F0), same_area(F0, F1)), (surface(F1, cylinder) ; surface(F0, plane))).
% parallel(F0, F1) ; perpendicular(F0, F1) :- face(F0), adjacent(F0, F1, E0).
clause(q294, (adjacent(F0, F1, E0), face(F0)), (parallel(F0, F1) ; perpendicular(F0, F1))).
% perpendicular(F0, F1) ; curve(E0, circle) :- face(F0), adjacent(F0, F1, E0).
clause(q295, (adjacent(F0, F1, E0), face(F0)), (perpendicular(F0, F1) ; curve(E0, circle))).
% perpendicular(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q296, (adjacent(F0, F1, E0), face(F0)), (perpendicular(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% curve(E0, line) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q297, (adjacent(F0, F1, E0), face(F0)), (curve(E0, line) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% ex_adjacent_edge__surface_cylinder(E0) :- edge(E0), curve(E0, circle).
clause(q298, (curve(E0, circle), edge(E0)), ex_adjacent_edge__surface_cylinder(E0)).
% ex_adjacent__side_concave(F1) :- face(F0), congruent(F0, F1), surface(F0, plane).
clause(q299, (congruent(F0, F1), face(F0), surface(F0, plane)), ex_adjacent__side_concave(F1)).
% surface(F1, plane) :- face(F0), congruent(F0, F1), surface(F0, plane).
clause(q300, (congruent(F0, F1), face(F0), surface(F0, plane)), surface(F1, plane)).
% ex_congruent__surface_plane(F1) :- face(F0), same_area(F0, F1), surface(F0, plane).
clause(q301, (face(F0), same_area(F0, F1), surface(F0, plane)), ex_congruent__surface_plane(F1)).
% perpendicular(F0, F1) ; side(F1, concave) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q302, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (perpendicular(F0, F1) ; side(F1, concave) ; side(F1, convex))).
% curve(E0, line) ; side(F1, concave) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q303, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (curve(E0, line) ; side(F1, concave) ; side(F1, convex))).
% perpendicular(F0, F1) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q304, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (perpendicular(F0, F1) ; surface(F1, cylinder))).
% curve(E0, line) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q305, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (curve(E0, line) ; surface(F1, cylinder))).
% smaller_radius(F1, F0) ; side(F0, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
clause(q306, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (smaller_radius(F1, F0) ; side(F0, concave) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
clause(q307, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% side(F0, concave) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
clause(q308, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (side(F0, concave) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), surface(F0, cylinder).
clause(q309, (face(F0), perpendicular(F0, F1), surface(F0, cylinder)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% smaller_radius(F1, F0) ; side(F0, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), surface(F0, cylinder).
clause(q310, (face(F0), perpendicular(F0, F1), surface(F0, cylinder)), (smaller_radius(F1, F0) ; side(F0, concave) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), surface(F0, cylinder).
clause(q311, (face(F0), perpendicular(F0, F1), surface(F0, cylinder)), (smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% side(F0, concave) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), surface(F0, cylinder).
clause(q312, (face(F0), perpendicular(F0, F1), surface(F0, cylinder)), (side(F0, concave) ; side(F1, concave) ; surface(F1, plane))).
% ex_same_radius__surface_cylinder(F1) :- face(F0), congruent(F0, F1), surface(F0, cylinder).
clause(q313, (congruent(F0, F1), face(F0), surface(F0, cylinder)), ex_same_radius__surface_cylinder(F1)).
% surface(F1, cylinder) :- face(F0), congruent(F0, F1), surface(F0, cylinder).
clause(q314, (congruent(F0, F1), face(F0), surface(F0, cylinder)), surface(F1, cylinder)).
% ex_congruent__surface_cylinder(F1) :- face(F0), same_area(F0, F1), surface(F0, cylinder).
clause(q315, (face(F0), same_area(F0, F1), surface(F0, cylinder)), ex_congruent__surface_cylinder(F1)).
% smaller_radius(F1, F0) ; side(F1, convex) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q316, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (smaller_radius(F1, F0) ; side(F1, convex) ; surface(F1, plane))).
% side(F0, convex) ; side(F1, convex) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q317, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (side(F0, convex) ; side(F1, convex) ; surface(F1, plane))).
% ex_smaller_radius__side_convex(F1) :- face(F0), coaxial(F0, F1), side(F0, convex).
clause(q318, (coaxial(F0, F1), face(F0), side(F0, convex)), ex_smaller_radius__side_convex(F1)).
% ex_smaller_radius_inv__side_concave(F1) :- face(F0), coaxial(F0, F1), side(F0, convex).
clause(q319, (coaxial(F0, F1), face(F0), side(F0, convex)), ex_smaller_radius_inv__side_concave(F1)).
% smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, convex).
clause(q320, (face(F0), parallel(F0, F1), side(F0, convex)), (smaller_radius(F1, F0) ; surface(F1, plane))).
% side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, convex).
clause(q321, (face(F0), parallel(F0, F1), side(F0, convex)), (side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), side(F0, convex).
clause(q322, (face(F0), perpendicular(F0, F1), side(F0, convex)), (smaller_radius(F1, F0) ; surface(F1, plane))).
% side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), side(F0, convex).
clause(q323, (face(F0), perpendicular(F0, F1), side(F0, convex)), (side(F1, concave) ; surface(F1, plane))).
% ex_same_area(F1) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q324, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), ex_same_area(F1)).
% congruent(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(q325, (face(F0), parallel(F0, F1), side(F0, concave)), (congruent(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane))).
% same_area(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(q326, (face(F0), parallel(F0, F1), side(F0, concave)), (same_area(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane))).
% same_radius(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(q327, (face(F0), parallel(F0, F1), side(F0, concave)), (same_radius(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(q328, (face(F0), parallel(F0, F1), side(F0, concave)), (smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% congruent(F0, F1) ; side(F1, convex) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(q329, (face(F0), parallel(F0, F1), side(F0, concave)), (congruent(F0, F1) ; side(F1, convex) ; surface(F1, plane))).
% same_area(F0, F1) ; side(F1, convex) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(q330, (face(F0), parallel(F0, F1), side(F0, concave)), (same_area(F0, F1) ; side(F1, convex) ; surface(F1, plane))).
% same_radius(F0, F1) ; side(F1, convex) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(q331, (face(F0), parallel(F0, F1), side(F0, concave)), (same_radius(F0, F1) ; side(F1, convex) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), side(F0, concave).
clause(q332, (face(F0), perpendicular(F0, F1), side(F0, concave)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), side(F0, concave).
clause(q333, (face(F0), perpendicular(F0, F1), side(F0, concave)), (smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% ex_same_radius__side_concave(F1) :- face(F0), congruent(F0, F1), side(F0, concave).
clause(q334, (congruent(F0, F1), face(F0), side(F0, concave)), ex_same_radius__side_concave(F1)).
% ex_same_radius__surface_cylinder(F1) :- face(F0), congruent(F0, F1), side(F0, concave).
clause(q335, (congruent(F0, F1), face(F0), side(F0, concave)), ex_same_radius__surface_cylinder(F1)).
% ex_smaller_radius__side_concave(F1) :- face(F0), congruent(F0, F1), side(F0, concave).
clause(q336, (congruent(F0, F1), face(F0), side(F0, concave)), ex_smaller_radius__side_concave(F1)).
% side(F1, concave) :- face(F0), congruent(F0, F1), side(F0, concave).
clause(q337, (congruent(F0, F1), face(F0), side(F0, concave)), side(F1, concave)).
% ex_coaxial__side_convex(F0) :- face(F0), side(F0, concave), smaller_radius(F1, F0).
clause(q338, (face(F0), side(F0, concave), smaller_radius(F1, F0)), ex_coaxial__side_convex(F0)).
% ex_congruent__side_concave(F1) :- face(F0), side(F0, concave), smaller_radius(F1, F0).
clause(q339, (face(F0), side(F0, concave), smaller_radius(F1, F0)), ex_congruent__side_concave(F1)).
% ex_same_radius__side_concave(F1) :- face(F0), same_area(F0, F1), side(F0, concave).
clause(q340, (face(F0), same_area(F0, F1), side(F0, concave)), ex_same_radius__side_concave(F1)).
% ex_same_radius__surface_cylinder(F1) :- face(F0), same_area(F0, F1), side(F0, concave).
clause(q341, (face(F0), same_area(F0, F1), side(F0, concave)), ex_same_radius__surface_cylinder(F1)).
% ex_adjacent__curve_line(F1) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q342, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), ex_adjacent__curve_line(F1)).
% side(F1, convex) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q343, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (side(F1, convex) ; surface(F1, plane))).
% F1 = F2 :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q344, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), F1 = F2).
% same_radius(F0, F2) ; smaller_radius(F0, F1) ; smaller_radius(F1, F0) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q345, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (same_radius(F0, F2) ; smaller_radius(F0, F1) ; smaller_radius(F1, F0))).
% smaller_radius(F0, F2) ; side(F1, concave) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q346, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (smaller_radius(F0, F2) ; side(F1, concave))).
% same_radius(F0, F2) ; smaller_radius(F0, F1) ; side(F0, convex) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q347, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (same_radius(F0, F2) ; smaller_radius(F0, F1) ; side(F0, convex))).
% same_radius(F0, F2) ; smaller_radius(F1, F0) ; side(F1, convex) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q348, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (same_radius(F0, F2) ; smaller_radius(F1, F0) ; side(F1, convex))).
% side(F2, concave) ; side(F1, convex) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q349, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (side(F2, concave) ; side(F1, convex))).
% same_radius(F0, F2) ; side(F0, convex) ; side(F1, convex) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q350, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (same_radius(F0, F2) ; side(F0, convex) ; side(F1, convex))).
% coaxial(F0, F2) ; parallel(F1, F2) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q351, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2))).
% parallel(F1, F2) ; smaller_radius(F2, F0) ; side(F0, concave) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q352, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; smaller_radius(F2, F0) ; side(F0, concave))).
% parallel(F1, F2) ; smaller_radius(F0, F2) ; side(F1, concave) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q353, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; smaller_radius(F0, F2) ; side(F1, concave))).
% parallel(F1, F2) ; smaller_radius(F0, F1) ; side(F2, concave) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q354, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; smaller_radius(F0, F1) ; side(F2, concave))).
% parallel(F1, F2) ; smaller_radius(F0, F2) ; side(F2, concave) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q355, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; smaller_radius(F0, F2) ; side(F2, concave))).
% parallel(F1, F2) ; side(F0, concave) ; side(F2, concave) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q356, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F0, concave) ; side(F2, concave))).
% parallel(F1, F2) ; side(F2, concave) ; side(F1, convex) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q357, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; side(F1, convex))).
% parallel(F1, F2) ; side(F1, concave) ; side(F2, convex) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q358, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F1, concave) ; side(F2, convex))).
% parallel(F1, F2) ; side(F2, concave) ; side(F2, convex) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q359, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; side(F2, convex))).
% parallel(F1, F2) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q360, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F2, cylinder))).
% coaxial(F0, F2) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q361, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F2) ; surface(F2, plane))).
% smaller_radius(F2, F0) ; side(F0, concave) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q362, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (smaller_radius(F2, F0) ; side(F0, concave) ; surface(F2, plane))).
% smaller_radius(F0, F2) ; side(F1, concave) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q363, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (smaller_radius(F0, F2) ; side(F1, concave) ; surface(F2, plane))).
% smaller_radius(F0, F1) ; side(F2, concave) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q364, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (smaller_radius(F0, F1) ; side(F2, concave) ; surface(F2, plane))).
% smaller_radius(F0, F2) ; side(F2, concave) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q365, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (smaller_radius(F0, F2) ; side(F2, concave) ; surface(F2, plane))).
% side(F0, concave) ; side(F2, concave) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q366, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (side(F0, concave) ; side(F2, concave) ; surface(F2, plane))).
% side(F2, concave) ; side(F1, convex) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q367, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (side(F2, concave) ; side(F1, convex) ; surface(F2, plane))).
% side(F1, concave) ; side(F2, convex) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q368, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (side(F1, concave) ; side(F2, convex) ; surface(F2, plane))).
% perpendicular(F1, F2) :- face(F0), coaxial(F0, F1), perpendicular(F0, F2).
clause(q369, (coaxial(F0, F1), face(F0), perpendicular(F0, F2)), perpendicular(F1, F2)).
% smaller_radius(F0, F2) ; smaller_radius(F2, F0) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), perpendicular(F0, F2).
clause(q370, (coaxial(F0, F1), face(F0), perpendicular(F0, F2)), (smaller_radius(F0, F2) ; smaller_radius(F2, F0) ; surface(F2, plane))).
% smaller_radius(F1, F2) ; smaller_radius(F2, F1) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), perpendicular(F0, F2).
clause(q371, (coaxial(F0, F1), face(F0), perpendicular(F0, F2)), (smaller_radius(F1, F2) ; smaller_radius(F2, F1) ; surface(F2, plane))).
% smaller_radius(F2, F0) ; side(F0, concave) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), perpendicular(F0, F2).
clause(q372, (coaxial(F0, F1), face(F0), perpendicular(F0, F2)), (smaller_radius(F2, F0) ; side(F0, concave) ; surface(F2, plane))).
% smaller_radius(F2, F1) ; side(F1, concave) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), perpendicular(F0, F2).
clause(q373, (coaxial(F0, F1), face(F0), perpendicular(F0, F2)), (smaller_radius(F2, F1) ; side(F1, concave) ; surface(F2, plane))).
% ex_coaxial__side_concave(F0) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q374, (coaxial(F0, F1), congruent(F0, F2), face(F0)), ex_coaxial__side_concave(F0)).
% ex_congruent__surface_cylinder(F0) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q375, (coaxial(F0, F1), congruent(F0, F2), face(F0)), ex_congruent__surface_cylinder(F0)).
% coaxial(F0, F2) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q376, (coaxial(F0, F1), congruent(F0, F2), face(F0)), coaxial(F0, F2)).
% ex_parallel__side_concave(F1) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q377, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), ex_parallel__side_concave(F1)).
% coaxial(F0, F2) ; perpendicular(F1, F2) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q378, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F0, F2) ; perpendicular(F1, F2))).
% parallel(F0, F2) ; perpendicular(F1, F2) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q379, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (parallel(F0, F2) ; perpendicular(F1, F2))).
% coaxial(F0, F2) ; same_radius(F0, F1) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q380, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F0, F2) ; same_radius(F0, F1))).
% coaxial(F0, F2) ; smaller_radius(F1, F2) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q381, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F0, F2) ; smaller_radius(F1, F2))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F2) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q382, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; smaller_radius(F1, F2))).
% coaxial(F0, F2) ; side(F1, concave) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q383, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F0, F2) ; side(F1, concave))).
% smaller_radius(F1, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q384, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (smaller_radius(F1, F2) ; side(F1, convex))).
% perpendicular(F1, F2) ; side(F2, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q385, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (perpendicular(F1, F2) ; side(F2, convex))).
% same_radius(F0, F1) ; side(F2, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q386, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (same_radius(F0, F1) ; side(F2, convex))).
% smaller_radius(F1, F2) ; side(F2, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q387, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (smaller_radius(F1, F2) ; side(F2, convex))).
% side(F1, concave) ; side(F2, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q388, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (side(F1, concave) ; side(F2, convex))).
% ex_smaller_radius_inv__side_concave(F1) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q389, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), ex_smaller_radius_inv__side_concave(F1)).
% coaxial(F0, F2) ; perpendicular(F1, F2) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q390, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F0, F2) ; perpendicular(F1, F2))).
% parallel(F0, F2) ; perpendicular(F1, F2) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q391, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (parallel(F0, F2) ; perpendicular(F1, F2))).
% perpendicular(F0, F2) ; smaller_radius(F1, F0) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q392, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (perpendicular(F0, F2) ; smaller_radius(F1, F0))).
% perpendicular(F1, F2) ; smaller_radius(F1, F0) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q393, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (perpendicular(F1, F2) ; smaller_radius(F1, F0))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q394, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0))).
% coaxial(F0, F2) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q395, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F0, F2) ; smaller_radius(F2, F1))).
% smaller_radius(F1, F0) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q396, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F1, F0) ; smaller_radius(F2, F1))).
% perpendicular(F0, F2) ; side(F1, concave) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q397, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (perpendicular(F0, F2) ; side(F1, concave))).
% perpendicular(F1, F2) ; side(F1, concave) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q398, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (perpendicular(F1, F2) ; side(F1, concave))).
% smaller_radius(F2, F1) ; side(F1, concave) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q399, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F2, F1) ; side(F1, concave))).
% perpendicular(F1, F2) ; side(F0, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q400, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (perpendicular(F1, F2) ; side(F0, convex))).
% smaller_radius(F0, F1) ; side(F0, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q401, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F0, F1) ; side(F0, convex))).
% smaller_radius(F2, F1) ; side(F0, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q402, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F2, F1) ; side(F0, convex))).
% smaller_radius(F1, F0) ; side(F1, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q403, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F1, F0) ; side(F1, convex))).
% side(F0, convex) ; side(F1, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q404, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (side(F0, convex) ; side(F1, convex))).
% congruent(F0, F2) ; same_radius(F0, F1) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q405, (congruent(F0, F1), face(F0), parallel(F0, F2)), (congruent(F0, F2) ; same_radius(F0, F1) ; surface(F2, cylinder))).
% same_area(F0, F2) ; same_radius(F0, F1) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q406, (congruent(F0, F1), face(F0), parallel(F0, F2)), (same_area(F0, F2) ; same_radius(F0, F1) ; surface(F2, cylinder))).
% congruent(F0, F2) ; side(F0, concave) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q407, (congruent(F0, F1), face(F0), parallel(F0, F2)), (congruent(F0, F2) ; side(F0, concave) ; surface(F2, cylinder))).
% same_area(F0, F2) ; side(F0, concave) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q408, (congruent(F0, F1), face(F0), parallel(F0, F2)), (same_area(F0, F2) ; side(F0, concave) ; surface(F2, cylinder))).
% congruent(F0, F2) ; side(F1, concave) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q409, (congruent(F0, F1), face(F0), parallel(F0, F2)), (congruent(F0, F2) ; side(F1, concave) ; surface(F2, cylinder))).
% same_area(F0, F2) ; side(F1, concave) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q410, (congruent(F0, F1), face(F0), parallel(F0, F2)), (same_area(F0, F2) ; side(F1, concave) ; surface(F2, cylinder))).
% congruent(F0, F2) ; surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q411, (congruent(F0, F1), face(F0), parallel(F0, F2)), (congruent(F0, F2) ; surface(F1, cylinder) ; surface(F2, cylinder))).
% same_area(F0, F2) ; surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q412, (congruent(F0, F1), face(F0), parallel(F0, F2)), (same_area(F0, F2) ; surface(F1, cylinder) ; surface(F2, cylinder))).
% parallel(F1, F2) ; same_radius(F0, F2) ; surface(F0, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q413, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; surface(F0, plane))).
% parallel(F1, F2) ; side(F2, concave) ; surface(F0, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q414, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; surface(F0, plane))).
% parallel(F1, F2) ; surface(F2, cylinder) ; surface(F0, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q415, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F2, cylinder) ; surface(F0, plane))).
% parallel(F1, F2) ; same_radius(F0, F2) ; surface(F1, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q416, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; surface(F1, plane))).
% parallel(F1, F2) ; side(F2, concave) ; surface(F1, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q417, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; surface(F1, plane))).
% parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q418, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, plane))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q419, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F2, plane))).
% parallel(F1, F2) ; same_radius(F0, F2) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q420, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; surface(F2, plane))).
% parallel(F1, F2) ; side(F0, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q421, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F0, concave) ; surface(F2, plane))).
% parallel(F1, F2) ; side(F1, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q422, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F1, concave) ; surface(F2, plane))).
% parallel(F1, F2) ; side(F2, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q423, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; surface(F2, plane))).
% parallel(F1, F2) ; surface(F0, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q424, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F0, cylinder) ; surface(F2, plane))).
% parallel(F1, F2) ; surface(F1, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q425, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F1, cylinder) ; surface(F2, plane))).
% congruent(F0, F2) ; surface(F0, plane) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q426, (congruent(F0, F1), face(F0), parallel(F0, F2)), (congruent(F0, F2) ; surface(F0, plane) ; surface(F2, plane))).
% same_area(F0, F2) ; surface(F0, plane) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q427, (congruent(F0, F1), face(F0), parallel(F0, F2)), (same_area(F0, F2) ; surface(F0, plane) ; surface(F2, plane))).
% same_radius(F0, F2) ; surface(F0, plane) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q428, (congruent(F0, F1), face(F0), parallel(F0, F2)), (same_radius(F0, F2) ; surface(F0, plane) ; surface(F2, plane))).
% side(F2, concave) ; surface(F0, plane) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q429, (congruent(F0, F1), face(F0), parallel(F0, F2)), (side(F2, concave) ; surface(F0, plane) ; surface(F2, plane))).
% congruent(F0, F2) ; surface(F1, plane) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q430, (congruent(F0, F1), face(F0), parallel(F0, F2)), (congruent(F0, F2) ; surface(F1, plane) ; surface(F2, plane))).
% same_area(F0, F2) ; surface(F1, plane) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q431, (congruent(F0, F1), face(F0), parallel(F0, F2)), (same_area(F0, F2) ; surface(F1, plane) ; surface(F2, plane))).
% same_radius(F0, F2) ; surface(F1, plane) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q432, (congruent(F0, F1), face(F0), parallel(F0, F2)), (same_radius(F0, F2) ; surface(F1, plane) ; surface(F2, plane))).
% side(F2, concave) ; surface(F1, plane) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q433, (congruent(F0, F1), face(F0), parallel(F0, F2)), (side(F2, concave) ; surface(F1, plane) ; surface(F2, plane))).
% congruent(F0, F1) ; parallel(F1, F2) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q434, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2))).
% parallel(F1, F2) ; same_area(F0, F1) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q435, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; same_area(F0, F1))).
% parallel(F1, F2) ; same_radius(F0, F1) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q436, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1))).
% parallel(F1, F2) ; side(F1, concave) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q437, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; side(F1, concave))).
% parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q438, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F1, cylinder))).
% congruent(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q439, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (congruent(F0, F1) ; surface(F1, plane))).
% same_area(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q440, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (same_area(F0, F1) ; surface(F1, plane))).
% same_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q441, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (same_radius(F0, F1) ; surface(F1, plane))).
% side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q442, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (side(F1, concave) ; surface(F1, plane))).
% ex_coaxial__side_convex(F0) :- face(F0), parallel(F0, F1), smaller_radius(F0, F1).
clause(q443, (face(F0), parallel(F0, F1), smaller_radius(F0, F1)), ex_coaxial__side_convex(F0)).
% ex_parallel__side_concave(F1) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q444, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), ex_parallel__side_concave(F1)).
% coaxial(F0, F1) ; parallel(F1, F2) ; perpendicular(F0, F2) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q445, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; perpendicular(F0, F2))).
% coaxial(F0, F2) ; perpendicular(F1, F2) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q446, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F2) ; perpendicular(F1, F2))).
% parallel(F0, F2) ; perpendicular(F1, F2) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q447, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F0, F2) ; perpendicular(F1, F2))).
% coaxial(F0, F1) ; parallel(F1, F2) ; perpendicular(F1, F2) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q448, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; perpendicular(F1, F2))).
% parallel(F1, F2) ; perpendicular(F0, F2) ; smaller_radius(F0, F1) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q449, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; perpendicular(F0, F2) ; smaller_radius(F0, F1))).
% parallel(F1, F2) ; perpendicular(F1, F2) ; smaller_radius(F0, F1) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q450, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; perpendicular(F1, F2) ; smaller_radius(F0, F1))).
% parallel(F1, F2) ; perpendicular(F0, F2) ; side(F1, convex) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q451, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; perpendicular(F0, F2) ; side(F1, convex))).
% parallel(F1, F2) ; perpendicular(F1, F2) ; side(F1, convex) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q452, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; perpendicular(F1, F2) ; side(F1, convex))).
% perpendicular(F1, F2) ; side(F2, convex) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q453, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (perpendicular(F1, F2) ; side(F2, convex))).
% parallel(F1, F2) ; perpendicular(F0, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q454, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; perpendicular(F0, F2) ; surface(F1, cylinder))).
% parallel(F1, F2) ; perpendicular(F1, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q455, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; perpendicular(F1, F2) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q456, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; surface(F1, plane))).
% congruent(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q457, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (congruent(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane))).
% perpendicular(F0, F2) ; smaller_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q458, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (perpendicular(F0, F2) ; smaller_radius(F0, F1) ; surface(F1, plane))).
% perpendicular(F1, F2) ; smaller_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q459, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (perpendicular(F1, F2) ; smaller_radius(F0, F1) ; surface(F1, plane))).
% same_area(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q460, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (same_area(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane))).
% same_radius(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q461, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane))).
% congruent(F0, F1) ; side(F1, convex) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q462, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (congruent(F0, F1) ; side(F1, convex) ; surface(F1, plane))).
% perpendicular(F0, F2) ; side(F1, convex) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q463, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (perpendicular(F0, F2) ; side(F1, convex) ; surface(F1, plane))).
% perpendicular(F1, F2) ; side(F1, convex) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q464, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (perpendicular(F1, F2) ; side(F1, convex) ; surface(F1, plane))).
% same_area(F0, F1) ; side(F1, convex) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q465, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (same_area(F0, F1) ; side(F1, convex) ; surface(F1, plane))).
% same_radius(F0, F1) ; side(F1, convex) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q466, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (same_radius(F0, F1) ; side(F1, convex) ; surface(F1, plane))).
% coaxial(F0, F1) ; parallel(F1, F2) ; perpendicular(F0, F2) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q467, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; parallel(F1, F2) ; perpendicular(F0, F2))).
% coaxial(F0, F2) ; perpendicular(F1, F2) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q468, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F2) ; perpendicular(F1, F2))).
% parallel(F0, F2) ; perpendicular(F1, F2) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q469, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F0, F2) ; perpendicular(F1, F2))).
% coaxial(F0, F1) ; parallel(F1, F2) ; perpendicular(F1, F2) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q470, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; parallel(F1, F2) ; perpendicular(F1, F2))).
% parallel(F1, F2) ; perpendicular(F0, F2) ; smaller_radius(F1, F0) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q471, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; perpendicular(F0, F2) ; smaller_radius(F1, F0))).
% parallel(F1, F2) ; perpendicular(F1, F2) ; smaller_radius(F1, F0) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q472, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; perpendicular(F1, F2) ; smaller_radius(F1, F0))).
% parallel(F1, F2) ; perpendicular(F0, F2) ; side(F1, concave) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q473, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; perpendicular(F0, F2) ; side(F1, concave))).
% parallel(F1, F2) ; perpendicular(F1, F2) ; side(F1, concave) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q474, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; perpendicular(F1, F2) ; side(F1, concave))).
% perpendicular(F1, F2) ; side(F0, convex) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q475, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (perpendicular(F1, F2) ; side(F0, convex))).
% parallel(F1, F2) ; perpendicular(F0, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q476, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; perpendicular(F0, F2) ; surface(F1, cylinder))).
% parallel(F1, F2) ; perpendicular(F1, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q477, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; perpendicular(F1, F2) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q478, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; surface(F1, plane))).
% perpendicular(F0, F2) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q479, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (perpendicular(F0, F2) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% perpendicular(F1, F2) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q480, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (perpendicular(F1, F2) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% smaller_radius(F1, F0) ; side(F0, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q481, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (smaller_radius(F1, F0) ; side(F0, concave) ; surface(F1, plane))).
% perpendicular(F0, F2) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q482, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (perpendicular(F0, F2) ; side(F1, concave) ; surface(F1, plane))).
% perpendicular(F1, F2) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q483, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (perpendicular(F1, F2) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q484, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F2, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q485, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (smaller_radius(F2, F1) ; side(F1, concave) ; surface(F1, plane))).
% side(F0, concave) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q486, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (side(F0, concave) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F2, F1) ; side(F0, convex) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q487, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (smaller_radius(F2, F1) ; side(F0, convex) ; surface(F1, plane))).
% congruent(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q488, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder))).
% same_area(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q489, (face(F0), parallel(F0, F1), same_area(F0, F2)), (same_area(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder))).
% congruent(F0, F1) ; side(F0, concave) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q490, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; side(F0, concave) ; surface(F1, cylinder))).
% same_area(F0, F1) ; side(F0, concave) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q491, (face(F0), parallel(F0, F1), same_area(F0, F2)), (same_area(F0, F1) ; side(F0, concave) ; surface(F1, cylinder))).
% congruent(F0, F1) ; side(F2, concave) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q492, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; side(F2, concave) ; surface(F1, cylinder))).
% same_area(F0, F1) ; side(F2, concave) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q493, (face(F0), parallel(F0, F1), same_area(F0, F2)), (same_area(F0, F1) ; side(F2, concave) ; surface(F1, cylinder))).
% congruent(F0, F1) ; surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q494, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; surface(F1, cylinder) ; surface(F2, cylinder))).
% same_area(F0, F1) ; surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q495, (face(F0), parallel(F0, F1), same_area(F0, F2)), (same_area(F0, F1) ; surface(F1, cylinder) ; surface(F2, cylinder))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F0, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q496, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F0, plane))).
% parallel(F1, F2) ; side(F1, concave) ; surface(F0, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q497, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; side(F1, concave) ; surface(F0, plane))).
% parallel(F1, F2) ; surface(F1, cylinder) ; surface(F0, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q498, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; surface(F1, cylinder) ; surface(F0, plane))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q499, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F1, plane))).
% parallel(F1, F2) ; same_radius(F0, F2) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q500, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; surface(F1, plane))).
% parallel(F1, F2) ; side(F0, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q501, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; side(F0, concave) ; surface(F1, plane))).
% parallel(F1, F2) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q502, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; side(F1, concave) ; surface(F1, plane))).
% parallel(F1, F2) ; side(F2, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q503, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; surface(F1, plane))).
% parallel(F1, F2) ; surface(F0, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q504, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; surface(F0, cylinder) ; surface(F1, plane))).
% parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q505, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, plane))).
% congruent(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q506, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; surface(F0, plane) ; surface(F1, plane))).
% same_area(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q507, (face(F0), parallel(F0, F1), same_area(F0, F2)), (same_area(F0, F1) ; surface(F0, plane) ; surface(F1, plane))).
% same_radius(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q508, (face(F0), parallel(F0, F1), same_area(F0, F2)), (same_radius(F0, F1) ; surface(F0, plane) ; surface(F1, plane))).
% side(F1, concave) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q509, (face(F0), parallel(F0, F1), same_area(F0, F2)), (side(F1, concave) ; surface(F0, plane) ; surface(F1, plane))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F2, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q510, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F2, plane))).
% parallel(F1, F2) ; side(F1, concave) ; surface(F2, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q511, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; side(F1, concave) ; surface(F2, plane))).
% parallel(F1, F2) ; surface(F1, cylinder) ; surface(F2, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q512, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; surface(F1, cylinder) ; surface(F2, plane))).
% congruent(F0, F1) ; surface(F1, plane) ; surface(F2, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q513, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; surface(F1, plane) ; surface(F2, plane))).
% same_area(F0, F1) ; surface(F1, plane) ; surface(F2, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q514, (face(F0), parallel(F0, F1), same_area(F0, F2)), (same_area(F0, F1) ; surface(F1, plane) ; surface(F2, plane))).
% same_radius(F0, F1) ; surface(F1, plane) ; surface(F2, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q515, (face(F0), parallel(F0, F1), same_area(F0, F2)), (same_radius(F0, F1) ; surface(F1, plane) ; surface(F2, plane))).
% side(F1, concave) ; surface(F1, plane) ; surface(F2, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q516, (face(F0), parallel(F0, F1), same_area(F0, F2)), (side(F1, concave) ; surface(F1, plane) ; surface(F2, plane))).
% ex_adjacent_edge__surface_cylinder(E0) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
clause(q517, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), ex_adjacent_edge__surface_cylinder(E0)).
% ex_equal_length__curve_circle(E0) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
clause(q518, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), ex_equal_length__curve_circle(E0)).
% side(F1, concave) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
clause(q519, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), (side(F1, concave) ; side(F1, convex) ; surface(F0, cylinder))).
% surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
clause(q520, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), (surface(F0, cylinder) ; surface(F1, cylinder))).
% perpendicular(F0, F2) ; perpendicular(F1, F2) :- face(F0), perpendicular(F0, F1), smaller_radius(F0, F2).
clause(q521, (face(F0), perpendicular(F0, F1), smaller_radius(F0, F2)), (perpendicular(F0, F2) ; perpendicular(F1, F2))).
% parallel(F1, F2) ; perpendicular(F1, F2) ; smaller_radius(F0, F1) :- face(F0), perpendicular(F0, F1), smaller_radius(F0, F2).
clause(q522, (face(F0), perpendicular(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; perpendicular(F1, F2) ; smaller_radius(F0, F1))).
% parallel(F1, F2) ; perpendicular(F1, F2) ; surface(F1, cylinder) :- face(F0), perpendicular(F0, F1), smaller_radius(F0, F2).
clause(q523, (face(F0), perpendicular(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; perpendicular(F1, F2) ; surface(F1, cylinder))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F0, F2).
clause(q524, (face(F0), perpendicular(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% perpendicular(F0, F2) ; smaller_radius(F1, F2) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F0, F2).
clause(q525, (face(F0), perpendicular(F0, F1), smaller_radius(F0, F2)), (perpendicular(F0, F2) ; smaller_radius(F1, F2) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F2) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F0, F2).
clause(q526, (face(F0), perpendicular(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; smaller_radius(F1, F2) ; surface(F1, plane))).
% perpendicular(F0, F2) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F0, F2).
clause(q527, (face(F0), perpendicular(F0, F1), smaller_radius(F0, F2)), (perpendicular(F0, F2) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F0, F2).
clause(q528, (face(F0), perpendicular(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; side(F2, convex) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F0, F2).
clause(q529, (face(F0), perpendicular(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; side(F2, convex) ; surface(F1, plane))).
% perpendicular(F0, F2) ; perpendicular(F1, F2) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q530, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (perpendicular(F0, F2) ; perpendicular(F1, F2))).
% parallel(F1, F2) ; perpendicular(F1, F2) ; smaller_radius(F1, F0) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q531, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; perpendicular(F1, F2) ; smaller_radius(F1, F0))).
% parallel(F1, F2) ; perpendicular(F1, F2) ; side(F1, concave) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q532, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; perpendicular(F1, F2) ; side(F1, concave))).
% parallel(F1, F2) ; perpendicular(F1, F2) ; surface(F1, cylinder) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q533, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; perpendicular(F1, F2) ; surface(F1, cylinder))).
% same_radius(F0, F2) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q534, (congruent(F0, F1), congruent(F0, F2), face(F0)), (same_radius(F0, F2) ; surface(F1, plane))).
% side(F2, concave) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q535, (congruent(F0, F1), congruent(F0, F2), face(F0)), (side(F2, concave) ; surface(F1, plane))).
% surface(F2, cylinder) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q536, (congruent(F0, F1), congruent(F0, F2), face(F0)), (surface(F2, cylinder) ; surface(F1, plane))).
% ex_same_radius__surface_cylinder(F1) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q537, (congruent(F0, F1), face(F0), same_radius(F0, F2)), ex_same_radius__surface_cylinder(F1)).
% same_radius(F0, F1) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q538, (congruent(F0, F1), face(F0), same_radius(F0, F2)), same_radius(F0, F1)).
% ex_same_area__side_concave(F0) :- face(F0), congruent(F0, F1), smaller_radius(F0, F2).
clause(q539, (congruent(F0, F1), face(F0), smaller_radius(F0, F2)), ex_same_area__side_concave(F0)).
% ex_same_area__side_concave(F1) :- face(F0), congruent(F0, F1), smaller_radius(F0, F2).
clause(q540, (congruent(F0, F1), face(F0), smaller_radius(F0, F2)), ex_same_area__side_concave(F1)).
% ex_smaller_radius__surface_cylinder(F1) :- face(F0), congruent(F0, F1), smaller_radius(F0, F2).
clause(q541, (congruent(F0, F1), face(F0), smaller_radius(F0, F2)), ex_smaller_radius__surface_cylinder(F1)).
% perpendicular(F0, F2) :- face(F0), congruent(F0, F1), smaller_radius(F0, F2).
clause(q542, (congruent(F0, F1), face(F0), smaller_radius(F0, F2)), perpendicular(F0, F2)).
% smaller_radius(F1, F2) :- face(F0), congruent(F0, F1), smaller_radius(F0, F2).
clause(q543, (congruent(F0, F1), face(F0), smaller_radius(F0, F2)), smaller_radius(F1, F2)).
% same_radius(F0, F2) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q544, (congruent(F0, F1), face(F0), same_area(F0, F2)), (same_radius(F0, F2) ; surface(F1, plane))).
% side(F2, concave) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q545, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F2, concave) ; surface(F1, plane))).
% surface(F2, cylinder) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q546, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F2, cylinder) ; surface(F1, plane))).
% same_radius(F0, F1) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q547, (congruent(F0, F1), face(F0), same_area(F0, F2)), (same_radius(F0, F1) ; surface(F2, plane))).
% side(F1, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q548, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F1, concave) ; surface(F2, plane))).
% surface(F1, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q549, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F1, cylinder) ; surface(F2, plane))).
% smaller_radius(F1, F2) :- face(F0), same_radius(F0, F1), smaller_radius(F0, F2).
clause(q550, (face(F0), same_radius(F0, F1), smaller_radius(F0, F2)), smaller_radius(F1, F2)).
% coaxial(F1, F2) ; side(F2, concave) ; side(F1, convex) :- face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2).
clause(q551, (face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; side(F2, concave) ; side(F1, convex))).
% parallel(F1, F2) ; side(F2, concave) ; side(F1, convex) :- face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2).
clause(q552, (face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; side(F1, convex))).
% smaller_radius(F1, F2) ; side(F2, concave) ; side(F1, convex) :- face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2).
clause(q553, (face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F1, F2) ; side(F2, concave) ; side(F1, convex))).
% ex_coaxial__side_convex(F1) :- face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2).
clause(q554, (face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2)), ex_coaxial__side_convex(F1)).
% coaxial(F1, F2) :- face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2).
clause(q555, (face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2)), coaxial(F1, F2)).
% smaller_radius(F0, F2) :- face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2).
clause(q556, (face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2)), smaller_radius(F0, F2)).
% side(F2, convex) :- face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2).
clause(q557, (face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2)), side(F2, convex)).
% coaxial(F1, F2) ; perpendicular(F0, F1) ; perpendicular(F0, F2) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q558, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (coaxial(F1, F2) ; perpendicular(F0, F1) ; perpendicular(F0, F2))).
% parallel(F1, F2) ; perpendicular(F0, F1) ; perpendicular(F0, F2) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q559, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (parallel(F1, F2) ; perpendicular(F0, F1) ; perpendicular(F0, F2))).
% ex_same_radius__surface_cylinder(F1) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q560, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), ex_same_radius__surface_cylinder(F1)).
% ex_adjacent__side_convex(F0) :- face(F0), adjacent(F0, F1, E0), smaller_radius(F0, F1).
clause(q561, (adjacent(F0, F1, E0), face(F0), smaller_radius(F0, F1)), ex_adjacent__side_convex(F0)).
% ex_adjacent__surface_cylinder(F0) :- face(F0), adjacent(F0, F1, E0), smaller_radius(F0, F1).
clause(q562, (adjacent(F0, F1, E0), face(F0), smaller_radius(F0, F1)), ex_adjacent__surface_cylinder(F0)).
% ex_adjacent_edge__side_convex(E0) :- face(F0), adjacent(F0, F1, E0), smaller_radius(F0, F1).
clause(q563, (adjacent(F0, F1, E0), face(F0), smaller_radius(F0, F1)), ex_adjacent_edge__side_convex(E0)).
% ex_parallel__side_concave(F0) :- face(F0), adjacent(F0, F1, E0), smaller_radius(F0, F1).
clause(q564, (adjacent(F0, F1, E0), face(F0), smaller_radius(F0, F1)), ex_parallel__side_concave(F0)).
% side(F1, convex) :- face(F0), adjacent(F0, F1, E0), smaller_radius(F0, F1).
clause(q565, (adjacent(F0, F1, E0), face(F0), smaller_radius(F0, F1)), side(F1, convex)).
% same_radius(F0, F2) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q566, (face(F0), same_area(F0, F1), same_area(F0, F2)), (same_radius(F0, F2) ; surface(F1, plane))).
% side(F2, concave) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q567, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F2, concave) ; surface(F1, plane))).
% surface(F2, cylinder) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q568, (face(F0), same_area(F0, F1), same_area(F0, F2)), (surface(F2, cylinder) ; surface(F1, plane))).
% perpendicular(F0, F1) :- face(F0), adjacent(F0, F1, E0), curve(E0, line).
clause(q569, (adjacent(F0, F1, E0), curve(E0, line), face(F0)), perpendicular(F0, F1)).
% side(F1, concave) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle).
clause(q570, (adjacent(F0, F1, E0), curve(E0, circle), face(F0)), (side(F1, concave) ; side(F1, convex) ; surface(F0, cylinder))).
% surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle).
clause(q571, (adjacent(F0, F1, E0), curve(E0, circle), face(F0)), (surface(F0, cylinder) ; surface(F1, cylinder))).
% false :- edge(E0), convexity(E0, concave).
clause(q572, (convexity(E0, concave), edge(E0)), false).
% false :- face(F0), same_radius(F0, F1), side(F0, convex).
clause(q573, (face(F0), same_radius(F0, F1), side(F0, convex)), false).
% false :- face(F0), side(F0, convex), smaller_radius(F0, F1).
clause(q574, (face(F0), side(F0, convex), smaller_radius(F0, F1)), false).
% false :- face(F0), adjacent(F0, F1, E0), coaxial(F0, F1).
clause(q575, (adjacent(F0, F1, E0), coaxial(F0, F1), face(F0)), false).
% false :- face(F0), adjacent(F0, F1, E0), same_radius(F0, F1).
clause(q576, (adjacent(F0, F1, E0), face(F0), same_radius(F0, F1)), false).
% ex_parallel__side_concave(F0) :- face(F0).
clause(q577, (face(F0)), ex_parallel__side_concave(F0)).
% side(F0, concave) ; surface(F0, cylinder) ; surface(F0, plane) :- face(F0).
clause(q578, (face(F0)), (side(F0, concave) ; surface(F0, cylinder) ; surface(F0, plane))).
% ex_equal_length__curve_circle(E0) :- edge(E0).
clause(q579, (edge(E0)), ex_equal_length__curve_circle(E0)).
% curve(E0, circle) :- edge(E0).
clause(q580, (edge(E0)), curve(E0, circle)).
% surface(F0, cone) ; surface(F0, cylinder) :- face(F0), side(F0, concave).
clause(q581, (face(F0), side(F0, concave)), (surface(F0, cone) ; surface(F0, cylinder))).
% convexity(E0, convex) ; side(F0, convex) ; surface(F0, plane) :- face(F0), face_edge(F0, E0).
clause(q582, (face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; side(F0, convex) ; surface(F0, plane))).
% side(F0, concave) ; side(F0, convex) :- face(F0), coaxial(F0, F1).
clause(q583, (coaxial(F0, F1), face(F0)), (side(F0, concave) ; side(F0, convex))).
% side(F1, concave) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1).
clause(q584, (coaxial(F0, F1), face(F0)), (side(F1, concave) ; surface(F0, cylinder))).
% surface(F0, cone) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1).
clause(q585, (coaxial(F0, F1), face(F0)), (surface(F0, cone) ; surface(F0, cylinder))).
% congruent(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1).
clause(q586, (coaxial(F0, F1), face(F0)), (congruent(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1).
clause(q587, (coaxial(F0, F1), face(F0)), (same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% congruent(F0, F1) ; surface(F0, cone) ; surface(F1, cone) :- face(F0), same_radius(F0, F1).
clause(q588, (face(F0), same_radius(F0, F1)), (congruent(F0, F1) ; surface(F0, cone) ; surface(F1, cone))).
% same_area(F0, F1) ; surface(F0, cone) ; surface(F1, cone) :- face(F0), same_radius(F0, F1).
clause(q589, (face(F0), same_radius(F0, F1)), (same_area(F0, F1) ; surface(F0, cone) ; surface(F1, cone))).
% surface(F0, cone) ; surface(F0, cylinder) :- face(F0), same_radius(F0, F1).
clause(q590, (face(F0), same_radius(F0, F1)), (surface(F0, cone) ; surface(F0, cylinder))).
% congruent(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), same_radius(F0, F1).
clause(q591, (face(F0), same_radius(F0, F1)), (congruent(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), same_radius(F0, F1).
clause(q592, (face(F0), same_radius(F0, F1)), (same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; side(F0, concave) :- face(F0), smaller_radius(F0, F1).
clause(q593, (face(F0), smaller_radius(F0, F1)), (coaxial(F0, F1) ; side(F0, concave))).
% side(F0, concave) ; side(F1, convex) :- face(F0), smaller_radius(F0, F1).
clause(q594, (face(F0), smaller_radius(F0, F1)), (side(F0, concave) ; side(F1, convex))).
% side(F0, concave) ; surface(F0, cylinder) :- face(F0), smaller_radius(F0, F1).
clause(q595, (face(F0), smaller_radius(F0, F1)), (side(F0, concave) ; surface(F0, cylinder))).
% surface(F0, cone) ; surface(F0, cylinder) :- face(F0), smaller_radius(F0, F1).
clause(q596, (face(F0), smaller_radius(F0, F1)), (surface(F0, cone) ; surface(F0, cylinder))).
% convexity(E0, convex) ; side(F0, convex) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q597, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, convex) ; side(F0, convex) ; surface(F0, plane))).
% side(F0, concave) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q598, (adjacent(F0, F1, E0), face(F0)), (side(F0, concave) ; surface(F0, plane) ; surface(F1, plane))).
% side(F1, concave) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q599, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (side(F1, concave) ; surface(F1, cylinder))).
% surface(F1, cone) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q600, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (surface(F1, cone) ; surface(F1, cylinder))).
% convexity(E0, convex) ; side(F0, convex) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
clause(q601, (face(F0), face_edge(F0, E0), surface(F0, cylinder)), (convexity(E0, convex) ; side(F0, convex))).
% ex_adjacent__surface_plane(F1) :- face(F0), coaxial(F0, F1), surface(F0, cylinder).
clause(q602, (coaxial(F0, F1), face(F0), surface(F0, cylinder)), ex_adjacent__surface_plane(F1)).
% ex_congruent__surface_cylinder(F0) :- face(F0), same_radius(F0, F1), surface(F0, cylinder).
clause(q603, (face(F0), same_radius(F0, F1), surface(F0, cylinder)), ex_congruent__surface_cylinder(F0)).
% congruent(F0, F1) ; surface(F1, cone) :- face(F0), same_radius(F0, F1), surface(F0, cylinder).
clause(q604, (face(F0), same_radius(F0, F1), surface(F0, cylinder)), (congruent(F0, F1) ; surface(F1, cone))).
% same_area(F0, F1) ; surface(F1, cone) :- face(F0), same_radius(F0, F1), surface(F0, cylinder).
clause(q605, (face(F0), same_radius(F0, F1), surface(F0, cylinder)), (same_area(F0, F1) ; surface(F1, cone))).
% ex_adjacent__side_concave(F1) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q606, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), ex_adjacent__side_concave(F1)).
% convexity(E0, convex) ; side(F0, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q607, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, convex) ; side(F0, convex))).
% side(F0, concave) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q608, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (side(F0, concave) ; surface(F1, plane))).
% side(F1, concave) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q609, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (side(F1, concave) ; surface(F1, plane))).
% ex_adjacent_edge__surface_plane(E0) :- face(F0), face_edge(F0, E0), side(F0, convex).
clause(q610, (face(F0), face_edge(F0, E0), side(F0, convex)), ex_adjacent_edge__surface_plane(E0)).
% ex_adjacent__surface_plane(F1) :- face(F0), coaxial(F0, F1), side(F0, convex).
clause(q611, (coaxial(F0, F1), face(F0), side(F0, convex)), ex_adjacent__surface_plane(F1)).
% coaxial(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, convex).
clause(q612, (face(F0), parallel(F0, F1), side(F0, convex)), (coaxial(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, convex).
clause(q613, (face(F0), parallel(F0, F1), side(F0, convex)), (coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F1, F0) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, convex).
clause(q614, (face(F0), parallel(F0, F1), side(F0, convex)), (smaller_radius(F1, F0) ; surface(F1, cylinder) ; surface(F1, plane))).
% ex_adjacent__side_concave(F1) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q615, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), ex_adjacent__side_concave(F1)).
% surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q616, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), surface(F1, plane)).
% coaxial(F0, F1) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q617, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (coaxial(F0, F1) ; surface(F1, plane))).
% same_radius(F0, F1) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q618, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (same_radius(F0, F1) ; surface(F1, plane))).
% side(F1, concave) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q619, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (side(F1, concave) ; surface(F1, plane))).
% surface(F0, cone) ; surface(F1, cone) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q620, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (surface(F0, cone) ; surface(F1, cone) ; surface(F1, plane))).
% surface(F0, cylinder) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q621, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (surface(F0, cylinder) ; surface(F1, cylinder) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; convexity(E0, convex) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q622, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; convexity(E0, convex))).
% smaller_radius(F0, F1) ; convexity(E0, convex) ; side(F1, concave) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q623, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (smaller_radius(F0, F1) ; convexity(E0, convex) ; side(F1, concave))).
% convexity(E0, convex) ; side(F0, convex) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q624, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; side(F0, convex))).
% smaller_radius(F1, F0) ; convexity(E0, convex) ; side(F1, convex) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q625, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (smaller_radius(F1, F0) ; convexity(E0, convex) ; side(F1, convex))).
% convexity(E0, convex) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q626, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; surface(F0, cylinder))).
% convexity(E0, convex) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q627, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; convexity(E0, convex) :- face(F0), face_edge(F0, E0), smaller_radius(F0, F1).
clause(q628, (face(F0), face_edge(F0, E0), smaller_radius(F0, F1)), (coaxial(F0, F1) ; convexity(E0, convex))).
% convexity(E0, convex) ; side(F0, convex) :- face(F0), face_edge(F0, E0), smaller_radius(F0, F1).
clause(q629, (face(F0), face_edge(F0, E0), smaller_radius(F0, F1)), (convexity(E0, convex) ; side(F0, convex))).
% convexity(E0, convex) ; side(F1, convex) :- face(F0), face_edge(F0, E0), smaller_radius(F0, F1).
clause(q630, (face(F0), face_edge(F0, E0), smaller_radius(F0, F1)), (convexity(E0, convex) ; side(F1, convex))).
% convexity(E0, convex) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0), smaller_radius(F0, F1).
clause(q631, (face(F0), face_edge(F0, E0), smaller_radius(F0, F1)), (convexity(E0, convex) ; surface(F0, cylinder))).
% ex_adjacent_edge__surface_plane(E0) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q632, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), ex_adjacent_edge__surface_plane(E0)).
% convexity(E0, convex) ; side(F1, concave) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q633, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (convexity(E0, convex) ; side(F1, concave))).
% convexity(E0, convex) ; side(F0, convex) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q634, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (convexity(E0, convex) ; side(F0, convex))).
% face_edge(F0, E1) ; convexity(E1, convex) ; surface(F0, plane) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q635, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (face_edge(F0, E1) ; convexity(E1, convex) ; surface(F0, plane))).
% face_edge(F0, E1) ; side(F0, concave) ; surface(F0, plane) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q636, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (face_edge(F0, E1) ; side(F0, concave) ; surface(F0, plane))).
% convexity(E1, convex) ; side(F0, convex) ; surface(F0, plane) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q637, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (convexity(E1, convex) ; side(F0, convex) ; surface(F0, plane))).
% convexity(E1, convex) ; surface(F0, cylinder) ; surface(F0, plane) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q638, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (convexity(E1, convex) ; surface(F0, cylinder) ; surface(F0, plane))).
% smaller_radius(F0, F1) ; smaller_radius(F2, F0) ; side(F1, concave) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q639, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (smaller_radius(F0, F1) ; smaller_radius(F2, F0) ; side(F1, concave))).
% smaller_radius(F0, F2) ; smaller_radius(F2, F0) ; side(F1, concave) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q640, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (smaller_radius(F0, F2) ; smaller_radius(F2, F0) ; side(F1, concave))).
% smaller_radius(F0, F2) ; side(F1, concave) ; side(F0, convex) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q641, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (smaller_radius(F0, F2) ; side(F1, concave) ; side(F0, convex))).
% coaxial(F1, F2) ; side(F2, concave) ; side(F1, convex) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q642, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (coaxial(F1, F2) ; side(F2, concave) ; side(F1, convex))).
% parallel(F1, F2) ; side(F2, concave) ; side(F1, convex) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q643, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (parallel(F1, F2) ; side(F2, concave) ; side(F1, convex))).
% smaller_radius(F1, F0) ; side(F2, concave) ; side(F1, convex) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q644, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (smaller_radius(F1, F0) ; side(F2, concave) ; side(F1, convex))).
% smaller_radius(F1, F2) ; side(F2, concave) ; side(F1, convex) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q645, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (smaller_radius(F1, F2) ; side(F2, concave) ; side(F1, convex))).
% side(F2, concave) ; side(F0, convex) ; side(F1, convex) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q646, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (side(F2, concave) ; side(F0, convex) ; side(F1, convex))).
% same_radius(F0, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q647, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (same_radius(F0, F2) ; surface(F1, cylinder))).
% side(F2, concave) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q648, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (side(F2, concave) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q649, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (coaxial(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% congruent(F0, F1) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q650, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (congruent(F0, F1) ; surface(F2, cone) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q651, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% same_area(F0, F1) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q652, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (same_area(F0, F1) ; surface(F2, cone) ; surface(F1, cylinder))).
% same_radius(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q653, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (same_radius(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% surface(F0, cone) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q654, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (surface(F0, cone) ; surface(F2, cone) ; surface(F1, cylinder))).
% parallel(F1, F2) ; same_radius(F0, F2) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q655, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; surface(F0, cylinder))).
% parallel(F1, F2) ; side(F2, concave) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q656, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; surface(F0, cylinder))).
% parallel(F1, F2) ; same_radius(F0, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q657, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F2, concave) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q658, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q659, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q660, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F2, cylinder))).
% parallel(F1, F2) ; same_radius(F0, F2) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q661, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; surface(F2, cylinder))).
% parallel(F1, F2) ; side(F0, concave) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q662, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F0, concave) ; surface(F2, cylinder))).
% parallel(F1, F2) ; side(F1, concave) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q663, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F1, concave) ; surface(F2, cylinder))).
% parallel(F1, F2) ; side(F2, concave) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q664, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; surface(F2, cylinder))).
% parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q665, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
% parallel(F1, F2) ; surface(F2, cone) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q666, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F2, cone) ; surface(F2, cylinder))).
% coaxial(F0, F2) ; parallel(F1, F2) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q667, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2))).
% parallel(F1, F2) ; smaller_radius(F0, F1) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q668, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (parallel(F1, F2) ; smaller_radius(F0, F1))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; smaller_radius(F0, F1) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q669, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F1, F2) ; same_radius(F0, F1) ; smaller_radius(F0, F1))).
% coaxial(F1, F2) ; smaller_radius(F0, F1) ; side(F0, concave) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q670, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F1, F2) ; smaller_radius(F0, F1) ; side(F0, concave))).
% smaller_radius(F0, F1) ; side(F1, concave) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q671, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; side(F1, concave))).
% parallel(F1, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q672, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (parallel(F1, F2) ; side(F1, convex))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; side(F1, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q673, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F1, F2) ; same_radius(F0, F1) ; side(F1, convex))).
% coaxial(F1, F2) ; side(F0, concave) ; side(F1, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q674, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F1, F2) ; side(F0, concave) ; side(F1, convex))).
% parallel(F1, F2) ; side(F2, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q675, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (parallel(F1, F2) ; side(F2, convex))).
% coaxial(F0, F2) ; surface(F0, cone) ; surface(F1, cone) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q676, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F0, F2) ; surface(F0, cone) ; surface(F1, cone))).
% side(F2, convex) ; surface(F0, cone) ; surface(F1, cone) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q677, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (side(F2, convex) ; surface(F0, cone) ; surface(F1, cone))).
% parallel(F1, F2) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q678, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (parallel(F1, F2) ; surface(F0, cylinder))).
% smaller_radius(F1, F2) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q679, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (smaller_radius(F1, F2) ; surface(F0, cylinder))).
% parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q680, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (parallel(F1, F2) ; surface(F1, cylinder))).
% smaller_radius(F1, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q681, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (smaller_radius(F1, F2) ; surface(F1, cylinder))).
% ex_coaxial__surface_cylinder(F1) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q682, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), ex_coaxial__surface_cylinder(F1)).
% coaxial(F0, F2) ; parallel(F1, F2) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q683, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F0, F2) ; parallel(F1, F2))).
% parallel(F1, F2) ; smaller_radius(F1, F0) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q684, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (parallel(F1, F2) ; smaller_radius(F1, F0))).
% smaller_radius(F1, F0) ; side(F2, concave) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q685, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F1, F0) ; side(F2, concave))).
% parallel(F1, F2) ; side(F0, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q686, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F0, convex))).
% coaxial(F1, F2) ; side(F2, concave) ; side(F1, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q687, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F1, F2) ; side(F2, concave) ; side(F1, convex))).
% parallel(F1, F2) ; side(F2, concave) ; side(F1, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q688, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F2, concave) ; side(F1, convex))).
% smaller_radius(F1, F2) ; side(F2, concave) ; side(F1, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q689, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F1, F2) ; side(F2, concave) ; side(F1, convex))).
% parallel(F1, F2) ; side(F1, concave) ; side(F2, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q690, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, concave) ; side(F2, convex))).
% smaller_radius(F2, F1) ; side(F1, concave) ; side(F2, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q691, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F2, F1) ; side(F1, concave) ; side(F2, convex))).
% parallel(F1, F2) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q692, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (parallel(F1, F2) ; surface(F2, cylinder))).
% smaller_radius(F2, F1) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q693, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F2, F1) ; surface(F2, cylinder))).
% parallel(F1, F2) ; surface(F1, cone) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q694, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F1, cone) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q695, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q696, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
% same_radius(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q697, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, plane))).
% same_radius(F0, F1) ; smaller_radius(F2, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q698, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F2, F1) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q699, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F2, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q700, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (smaller_radius(F2, F1) ; side(F1, concave) ; surface(F1, plane))).
% same_radius(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q701, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (same_radius(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane))).
% coaxial(F0, F1) ; parallel(F1, F2) ; side(F0, concave) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q702, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; side(F0, concave))).
% parallel(F1, F2) ; side(F0, concave) ; side(F1, convex) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q703, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; side(F0, concave) ; side(F1, convex))).
% parallel(F1, F2) ; side(F1, concave) ; side(F1, convex) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q704, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; side(F1, concave) ; side(F1, convex))).
% parallel(F1, F2) ; side(F2, concave) ; side(F1, convex) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q705, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; side(F1, convex))).
% parallel(F1, F2) ; side(F1, concave) ; side(F2, convex) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q706, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; side(F1, concave) ; side(F2, convex))).
% smaller_radius(F1, F2) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q707, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F1, F2) ; surface(F1, cylinder) ; surface(F1, plane))).
% coaxial(F0, F1) ; parallel(F1, F2) ; side(F1, concave) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q708, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; parallel(F1, F2) ; side(F1, concave))).
% coaxial(F0, F2) ; parallel(F1, F2) ; side(F1, concave) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q709, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F2) ; parallel(F1, F2) ; side(F1, concave))).
% coaxial(F0, F1) ; parallel(F1, F2) ; side(F2, concave) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q710, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; parallel(F1, F2) ; side(F2, concave))).
% parallel(F1, F2) ; side(F1, concave) ; side(F0, convex) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q711, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, concave) ; side(F0, convex))).
% parallel(F1, F2) ; side(F1, concave) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q712, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, concave) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F2, concave) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q713, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F2, concave) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F1, cone) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q714, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; surface(F1, cone) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q715, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F1, concave) ; surface(F2, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q716, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, concave) ; surface(F2, cylinder))).
% parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q717, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
% coaxial(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q718, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q719, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F1, F0) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q720, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (smaller_radius(F1, F0) ; surface(F1, cylinder) ; surface(F1, plane))).
% surface(F2, cone) ; surface(F1, cylinder) ; surface(F0, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q721, (congruent(F0, F1), congruent(F0, F2), face(F0)), (surface(F2, cone) ; surface(F1, cylinder) ; surface(F0, plane))).
% surface(F2, cone) ; surface(F0, cylinder) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q722, (congruent(F0, F1), congruent(F0, F2), face(F0)), (surface(F2, cone) ; surface(F0, cylinder) ; surface(F1, plane))).
% surface(F2, cone) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q723, (congruent(F0, F1), congruent(F0, F2), face(F0)), (surface(F2, cone) ; surface(F1, cylinder) ; surface(F1, plane))).
% surface(F0, cone) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q724, (congruent(F0, F1), congruent(F0, F2), face(F0)), (surface(F0, cone) ; surface(F2, cylinder) ; surface(F1, plane))).
% surface(F1, cone) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q725, (congruent(F0, F1), congruent(F0, F2), face(F0)), (surface(F1, cone) ; surface(F2, cylinder) ; surface(F1, plane))).
% surface(F2, cone) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q726, (congruent(F0, F1), congruent(F0, F2), face(F0)), (surface(F2, cone) ; surface(F2, cylinder) ; surface(F1, plane))).
% congruent(F0, F2) ; parallel(F1, F2) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q727, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (congruent(F0, F2) ; parallel(F1, F2))).
% parallel(F1, F2) ; same_area(F0, F2) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q728, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (parallel(F1, F2) ; same_area(F0, F2))).
% congruent(F0, F2) ; same_radius(F1, F2) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q729, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (congruent(F0, F2) ; same_radius(F1, F2))).
% same_area(F0, F2) ; same_radius(F1, F2) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q730, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (same_area(F0, F2) ; same_radius(F1, F2))).
% congruent(F0, F2) ; surface(F1, cone) ; surface(F2, cone) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q731, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (congruent(F0, F2) ; surface(F1, cone) ; surface(F2, cone))).
% same_area(F0, F2) ; surface(F1, cone) ; surface(F2, cone) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q732, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (same_area(F0, F2) ; surface(F1, cone) ; surface(F2, cone))).
% surface(F1, cone) ; surface(F0, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q733, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (surface(F1, cone) ; surface(F0, cylinder))).
% parallel(F1, F2) ; surface(F2, cone) ; surface(F0, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q734, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F2, cone) ; surface(F0, cylinder))).
% same_radius(F1, F2) ; surface(F2, cone) ; surface(F0, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q735, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F1, F2) ; surface(F2, cone) ; surface(F0, cylinder))).
% surface(F0, cone) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q736, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (surface(F0, cone) ; surface(F1, cylinder))).
% surface(F1, cone) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q737, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (surface(F1, cone) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q738, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% same_radius(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q739, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F0, cone) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q740, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F0, cone) ; surface(F2, cylinder))).
% same_radius(F1, F2) ; surface(F0, cone) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q741, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F1, F2) ; surface(F0, cone) ; surface(F2, cylinder))).
% parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q742, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
% same_radius(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q743, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
% congruent(F0, F2) ; surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q744, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (congruent(F0, F2) ; surface(F1, cylinder) ; surface(F2, cylinder))).
% same_area(F0, F2) ; surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q745, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (same_area(F0, F2) ; surface(F1, cylinder) ; surface(F2, cylinder))).
% surface(F1, cone) ; surface(F0, cylinder) :- face(F0), congruent(F0, F1), smaller_radius(F0, F2).
clause(q746, (congruent(F0, F1), face(F0), smaller_radius(F0, F2)), (surface(F1, cone) ; surface(F0, cylinder))).
% surface(F0, cone) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), smaller_radius(F0, F2).
clause(q747, (congruent(F0, F1), face(F0), smaller_radius(F0, F2)), (surface(F0, cone) ; surface(F1, cylinder))).
% surface(F1, cone) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), smaller_radius(F0, F2).
clause(q748, (congruent(F0, F1), face(F0), smaller_radius(F0, F2)), (surface(F1, cone) ; surface(F1, cylinder))).
% surface(F2, cone) ; surface(F1, cylinder) ; surface(F0, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q749, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F2, cone) ; surface(F1, cylinder) ; surface(F0, plane))).
% surface(F1, cone) ; surface(F2, cylinder) ; surface(F0, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q750, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F1, cone) ; surface(F2, cylinder) ; surface(F0, plane))).
% surface(F2, cone) ; surface(F0, cylinder) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q751, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F2, cone) ; surface(F0, cylinder) ; surface(F1, plane))).
% surface(F2, cone) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q752, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F2, cone) ; surface(F1, cylinder) ; surface(F1, plane))).
% surface(F0, cone) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q753, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F0, cone) ; surface(F2, cylinder) ; surface(F1, plane))).
% surface(F1, cone) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q754, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F1, cone) ; surface(F2, cylinder) ; surface(F1, plane))).
% surface(F2, cone) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q755, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F2, cone) ; surface(F2, cylinder) ; surface(F1, plane))).
% surface(F1, cone) ; surface(F0, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q756, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F1, cone) ; surface(F0, cylinder) ; surface(F2, plane))).
% surface(F0, cone) ; surface(F1, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q757, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F0, cone) ; surface(F1, cylinder) ; surface(F2, plane))).
% surface(F1, cone) ; surface(F1, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q758, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F1, cone) ; surface(F1, cylinder) ; surface(F2, plane))).
% surface(F2, cone) ; surface(F1, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q759, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F2, cone) ; surface(F1, cylinder) ; surface(F2, plane))).
% surface(F1, cone) ; surface(F2, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q760, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F1, cone) ; surface(F2, cylinder) ; surface(F2, plane))).
% parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), same_radius(F0, F1), same_radius(F0, F2).
clause(q761, (face(F0), same_radius(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% same_radius(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), same_radius(F0, F1), same_radius(F0, F2).
clause(q762, (face(F0), same_radius(F0, F1), same_radius(F0, F2)), (same_radius(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% congruent(F0, F2) ; parallel(F1, F2) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q763, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (congruent(F0, F2) ; parallel(F1, F2))).
% parallel(F1, F2) ; same_area(F0, F2) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q764, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; same_area(F0, F2))).
% congruent(F0, F2) ; same_radius(F1, F2) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q765, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (congruent(F0, F2) ; same_radius(F1, F2))).
% same_area(F0, F2) ; same_radius(F1, F2) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q766, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_area(F0, F2) ; same_radius(F1, F2))).
% congruent(F0, F2) ; surface(F1, cone) ; surface(F2, cone) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q767, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (congruent(F0, F2) ; surface(F1, cone) ; surface(F2, cone))).
% same_area(F0, F2) ; surface(F1, cone) ; surface(F2, cone) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q768, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_area(F0, F2) ; surface(F1, cone) ; surface(F2, cone))).
% surface(F1, cone) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q769, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (surface(F1, cone) ; surface(F0, cylinder))).
% parallel(F1, F2) ; surface(F2, cone) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q770, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F2, cone) ; surface(F0, cylinder))).
% same_radius(F1, F2) ; surface(F2, cone) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q771, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_radius(F1, F2) ; surface(F2, cone) ; surface(F0, cylinder))).
% surface(F0, cone) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q772, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (surface(F0, cone) ; surface(F1, cylinder))).
% surface(F1, cone) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q773, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (surface(F1, cone) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q774, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% same_radius(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q775, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_radius(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F0, cone) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q776, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F0, cone) ; surface(F2, cylinder))).
% same_radius(F1, F2) ; surface(F0, cone) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q777, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_radius(F1, F2) ; surface(F0, cone) ; surface(F2, cylinder))).
% parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q778, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
% same_radius(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q779, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_radius(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
% congruent(F0, F2) ; surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q780, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (congruent(F0, F2) ; surface(F1, cylinder) ; surface(F2, cylinder))).
% same_area(F0, F2) ; surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q781, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_area(F0, F2) ; surface(F1, cylinder) ; surface(F2, cylinder))).
% side(F0, concave) :- face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2).
clause(q782, (face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2)), side(F0, concave)).
% coaxial(F1, F2) ; parallel(F0, F2) ; side(F0, concave) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q783, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (coaxial(F1, F2) ; parallel(F0, F2) ; side(F0, concave))).
% coaxial(F1, F2) ; smaller_radius(F2, F0) ; side(F0, concave) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q784, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (coaxial(F1, F2) ; smaller_radius(F2, F0) ; side(F0, concave))).
% parallel(F0, F2) ; side(F2, concave) ; surface(F0, cylinder) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q785, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (parallel(F0, F2) ; side(F2, concave) ; surface(F0, cylinder))).
% smaller_radius(F0, F2) ; side(F2, concave) ; surface(F0, cylinder) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q786, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (smaller_radius(F0, F2) ; side(F2, concave) ; surface(F0, cylinder))).
% parallel(F0, F2) ; surface(F2, cone) ; surface(F0, cylinder) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q787, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (parallel(F0, F2) ; surface(F2, cone) ; surface(F0, cylinder))).
% surface(F1, cone) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q788, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (surface(F1, cone) ; surface(F0, cylinder))).
% surface(F0, cone) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q789, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (surface(F0, cone) ; surface(F1, cylinder))).
% surface(F1, cone) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q790, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (surface(F1, cone) ; surface(F1, cylinder))).
% surface(F2, cone) ; surface(F1, cylinder) ; surface(F0, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q791, (face(F0), same_area(F0, F1), same_area(F0, F2)), (surface(F2, cone) ; surface(F1, cylinder) ; surface(F0, plane))).
% surface(F2, cone) ; surface(F0, cylinder) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q792, (face(F0), same_area(F0, F1), same_area(F0, F2)), (surface(F2, cone) ; surface(F0, cylinder) ; surface(F1, plane))).
% surface(F2, cone) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q793, (face(F0), same_area(F0, F1), same_area(F0, F2)), (surface(F2, cone) ; surface(F1, cylinder) ; surface(F1, plane))).
% surface(F0, cone) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q794, (face(F0), same_area(F0, F1), same_area(F0, F2)), (surface(F0, cone) ; surface(F2, cylinder) ; surface(F1, plane))).
% surface(F1, cone) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q795, (face(F0), same_area(F0, F1), same_area(F0, F2)), (surface(F1, cone) ; surface(F2, cylinder) ; surface(F1, plane))).
% surface(F2, cone) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q796, (face(F0), same_area(F0, F1), same_area(F0, F2)), (surface(F2, cone) ; surface(F2, cylinder) ; surface(F1, plane))).
% false :- edge(E0), curve(E0, line).
clause(q797, (curve(E0, line), edge(E0)), false).
% false :- face(F0), side(F0, convex), surface(F0, cone).
clause(q798, (face(F0), side(F0, convex), surface(F0, cone)), false).
% false :- face(F0), smaller_radius(F1, F0), surface(F0, cone).
clause(q799, (face(F0), smaller_radius(F1, F0), surface(F0, cone)), false).
% false :- face(F0), adjacent(F0, F1, E0), smaller_radius(F0, F1).
clause(q800, (adjacent(F0, F1, E0), face(F0), smaller_radius(F0, F1)), false).
% ex_adjacent_edge__surface_plane(E0) :- edge(E0).
clause(q801, (edge(E0)), ex_adjacent_edge__surface_plane(E0)).
% ex_parallel__surface_plane(F0) :- face(F0), surface(F0, cylinder).
clause(q802, (face(F0), surface(F0, cylinder)), ex_parallel__surface_plane(F0)).
% ex_adjacent__curve_circle(F0) :- face(F0), side(F0, concave).
clause(q803, (face(F0), side(F0, concave)), ex_adjacent__curve_circle(F0)).
% ex_face_edge__curve_circle(F0) :- face(F0), side(F0, concave).
clause(q804, (face(F0), side(F0, concave)), ex_face_edge__curve_circle(F0)).
% ex_parallel__surface_plane(F0) :- face(F0), parallel(F0, F1).
clause(q805, (face(F0), parallel(F0, F1)), ex_parallel__surface_plane(F0)).
% surface(F0, plane) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q806, (adjacent(F0, F1, E0), face(F0)), (surface(F0, plane) ; surface(F1, plane))).
% ex_adjacent__curve_circle(F1) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
clause(q807, (face(F0), parallel(F0, F1), surface(F0, cylinder)), ex_adjacent__curve_circle(F1)).
% ex_adjacent__curve_circle(F1) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(q808, (face(F0), parallel(F0, F1), side(F0, concave)), ex_adjacent__curve_circle(F1)).
% ex_adjacent__curve_line(F1) :- face(F0), perpendicular(F0, F1), side(F0, concave).
clause(q809, (face(F0), perpendicular(F0, F1), side(F0, concave)), ex_adjacent__curve_line(F1)).
% ex_congruent__surface_plane(F1) :- face(F0), perpendicular(F0, F1), side(F0, concave).
clause(q810, (face(F0), perpendicular(F0, F1), side(F0, concave)), ex_congruent__surface_plane(F1)).
% ex_perpendicular__surface_cylinder(F1) :- face(F0), perpendicular(F0, F1), side(F0, concave).
clause(q811, (face(F0), perpendicular(F0, F1), side(F0, concave)), ex_perpendicular__surface_cylinder(F1)).
% side(F0, convex) ; surface(F0, plane) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
clause(q812, (convexity(E0, concave), face(F0), face_edge(F0, E0)), (side(F0, convex) ; surface(F0, plane))).
% parallel(F0, F1) ; curve(E0, line) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q813, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (parallel(F0, F1) ; curve(E0, line))).
% convexity(E0, convex) ; surface(F1, plane) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q814, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; surface(F1, plane))).
% curve(E0, circle) ; surface(F1, plane) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q815, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (curve(E0, circle) ; surface(F1, plane))).
% parallel(F0, F1) ; curve(E0, line) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q816, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (parallel(F0, F1) ; curve(E0, line))).
% convexity(E0, convex) ; surface(F1, plane) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q817, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, convex) ; surface(F1, plane))).
% curve(E0, circle) ; surface(F1, plane) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q818, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (curve(E0, circle) ; surface(F1, plane))).
% parallel(F0, F1) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q819, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F0, F1) ; surface(F2, plane))).
% parallel(F0, F2) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q820, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F0, F2) ; surface(F1, plane))).
% convexity(E0, convex) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
clause(q821, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), (convexity(E0, convex) ; side(F1, convex) ; surface(F0, cylinder))).
% perpendicular(F1, F2) ; surface(F2, plane) :- face(F0), congruent(F0, F1), perpendicular(F0, F2).
clause(q822, (congruent(F0, F1), face(F0), perpendicular(F0, F2)), (perpendicular(F1, F2) ; surface(F2, plane))).
% surface(F1, plane) ; surface(F2, plane) :- face(F0), congruent(F0, F1), perpendicular(F0, F2).
clause(q823, (congruent(F0, F1), face(F0), perpendicular(F0, F2)), (surface(F1, plane) ; surface(F2, plane))).
% perpendicular(F1, F2) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), same_area(F0, F2).
clause(q824, (face(F0), perpendicular(F0, F1), same_area(F0, F2)), (perpendicular(F1, F2) ; surface(F1, plane))).
% surface(F1, plane) ; surface(F2, plane) :- face(F0), perpendicular(F0, F1), same_area(F0, F2).
clause(q825, (face(F0), perpendicular(F0, F1), same_area(F0, F2)), (surface(F1, plane) ; surface(F2, plane))).
% curve(E0, line) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q826, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (curve(E0, line) ; side(F1, convex) ; surface(F0, cylinder))).
% side(F0, convex) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q827, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (side(F0, convex) ; surface(F0, plane))).
% convexity(E0, convex) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle).
clause(q828, (adjacent(F0, F1, E0), curve(E0, circle), face(F0)), (convexity(E0, convex) ; side(F1, convex) ; surface(F0, cylinder))).
% equal_length(E1, E2) ; convexity(E2, concave) ; convexity(E1, convex) :- edge(E0), equal_length(E0, E1), equal_length(E0, E2).
clause(q829, (edge(E0), equal_length(E0, E1), equal_length(E0, E2)), (equal_length(E1, E2) ; convexity(E2, concave) ; convexity(E1, convex))).
% false :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q830, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), false).
% false :- face(F0), congruent(F0, F1), smaller_radius(F0, F1).
clause(q831, (congruent(F0, F1), face(F0), smaller_radius(F0, F1)), false).
% side(F0, concave) ; surface(F0, plane) :- face(F0).
clause(q832, (face(F0)), (side(F0, concave) ; surface(F0, plane))).
% side(F0, concave) :- face(F0), surface(F0, cylinder).
clause(q833, (face(F0), surface(F0, cylinder)), side(F0, concave)).
% curve(E0, line) ; side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0).
clause(q834, (adjacent(F0, F1, E0), face(F0)), (curve(E0, line) ; side(F0, concave) ; side(F1, concave))).
% ex_adjacent_edge__side_concave(E0) :- edge(E0), curve(E0, circle).
clause(q835, (curve(E0, circle), edge(E0)), ex_adjacent_edge__side_concave(E0)).
% congruent(F0, F1) ; surface(F1, cone) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), surface(F0, plane).
clause(q836, (face(F0), parallel(F0, F1), surface(F0, plane)), (congruent(F0, F1) ; surface(F1, cone) ; surface(F1, cylinder))).
% same_area(F0, F1) ; surface(F1, cone) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), surface(F0, plane).
clause(q837, (face(F0), parallel(F0, F1), surface(F0, plane)), (same_area(F0, F1) ; surface(F1, cone) ; surface(F1, cylinder))).
% curve(E0, line) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q838, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (curve(E0, line) ; side(F1, concave))).
% ex_adjacent__side_concave(F1) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(q839, (face(F0), parallel(F0, F1), side(F0, concave)), ex_adjacent__side_concave(F1)).
% same_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(q840, (face(F0), parallel(F0, F1), side(F0, concave)), (same_radius(F0, F1) ; surface(F1, plane))).
% ex_congruent__surface_plane(F0) :- face(F0), curve(E0, line), face_edge(F0, E0).
clause(q841, (curve(E0, line), face(F0), face_edge(F0, E0)), ex_congruent__surface_plane(F0)).
% adjacent(F0, F1, E0) ; side(F1, concave) ; surface(F0, plane) :- face(F0), face_edge(F0, E0), face_edge(F1, E0).
clause(q842, (face(F0), face_edge(F0, E0), face_edge(F1, E0)), (adjacent(F0, F1, E0) ; side(F1, concave) ; surface(F0, plane))).
% parallel(F0, F1) ; side(F1, concave) ; surface(F0, plane) :- face(F0), face_edge(F0, E0), face_edge(F1, E0).
clause(q843, (face(F0), face_edge(F0, E0), face_edge(F1, E0)), (parallel(F0, F1) ; side(F1, concave) ; surface(F0, plane))).
% parallel(F1, F2) ; side(F2, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), parallel(F0, F2).
clause(q844, (face(F0), parallel(F0, F1), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; surface(F1, plane))).
% ex_adjacent_edge__side_concave(E0) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
clause(q845, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), ex_adjacent_edge__side_concave(E0)).
% side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
clause(q846, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), (side(F0, concave) ; side(F1, concave))).
% side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle).
clause(q847, (adjacent(F0, F1, E0), curve(E0, circle), face(F0)), (side(F0, concave) ; side(F1, concave))).
% false :- face(F0), side(F0, convex).
clause(q848, (face(F0), side(F0, convex)), false).
% convexity(E0, concave) ; convexity(E0, convex) ; convexity(E0, smooth) :- edge(E0).
clause(q849, (edge(E0)), (convexity(E0, concave) ; convexity(E0, convex) ; convexity(E0, smooth))).
% ex_parallel__surface_cylinder(F0) :- face(F0), surface(F0, cylinder).
clause(q850, (face(F0), surface(F0, cylinder)), ex_parallel__surface_cylinder(F0)).
% ex_adjacent__convexity_concave(F0) :- face(F0), side(F0, convex).
clause(q851, (face(F0), side(F0, convex)), ex_adjacent__convexity_concave(F0)).
% ex_adjacent__convexity_smooth(F0) :- face(F0), side(F0, convex).
clause(q852, (face(F0), side(F0, convex)), ex_adjacent__convexity_smooth(F0)).
% ex_parallel__surface_plane(F0) :- face(F0), side(F0, convex).
clause(q853, (face(F0), side(F0, convex)), ex_parallel__surface_plane(F0)).
% ex_parallel__surface_cylinder(F0) :- face(F0), side(F0, concave).
clause(q854, (face(F0), side(F0, concave)), ex_parallel__surface_cylinder(F0)).
% curve(E0, circle) ; side(F0, convex) ; surface(F0, plane) :- face(F0), face_edge(F0, E0).
clause(q855, (face(F0), face_edge(F0, E0)), (curve(E0, circle) ; side(F0, convex) ; surface(F0, plane))).
% ex_adjacent__curve_circle(F0) :- face(F0), coaxial(F0, F1).
clause(q856, (coaxial(F0, F1), face(F0)), ex_adjacent__curve_circle(F0)).
% ex_face_edge__curve_circle(F0) :- face(F0), coaxial(F0, F1).
clause(q857, (coaxial(F0, F1), face(F0)), ex_face_edge__curve_circle(F0)).
% ex_parallel__surface_plane(F0) :- face(F0), coaxial(F0, F1).
clause(q858, (coaxial(F0, F1), face(F0)), ex_parallel__surface_plane(F0)).
% side(F0, convex) ; side(F1, convex) :- face(F0), coaxial(F0, F1).
clause(q859, (coaxial(F0, F1), face(F0)), (side(F0, convex) ; side(F1, convex))).
% ex_adjacent__curve_circle(F0) :- face(F0), parallel(F0, F1).
clause(q860, (face(F0), parallel(F0, F1)), ex_adjacent__curve_circle(F0)).
% ex_parallel__surface_cylinder(F0) :- face(F0), parallel(F0, F1).
clause(q861, (face(F0), parallel(F0, F1)), ex_parallel__surface_cylinder(F0)).
% ex_adjacent__curve_circle(F0) :- face(F0), congruent(F0, F1).
clause(q862, (congruent(F0, F1), face(F0)), ex_adjacent__curve_circle(F0)).
% ex_adjacent__curve_circle(F0) :- face(F0), same_radius(F0, F1).
clause(q863, (face(F0), same_radius(F0, F1)), ex_adjacent__curve_circle(F0)).
% ex_face_edge__curve_circle(F0) :- face(F0), same_radius(F0, F1).
clause(q864, (face(F0), same_radius(F0, F1)), ex_face_edge__curve_circle(F0)).
% ex_adjacent__curve_circle(F0) :- face(F0), smaller_radius(F0, F1).
clause(q865, (face(F0), smaller_radius(F0, F1)), ex_adjacent__curve_circle(F0)).
% ex_adjacent__curve_circle(F1) :- face(F0), smaller_radius(F0, F1).
clause(q866, (face(F0), smaller_radius(F0, F1)), ex_adjacent__curve_circle(F1)).
% ex_face_edge__curve_circle(F0) :- face(F0), smaller_radius(F0, F1).
clause(q867, (face(F0), smaller_radius(F0, F1)), ex_face_edge__curve_circle(F0)).
% ex_face_edge__curve_circle(F1) :- face(F0), smaller_radius(F0, F1).
clause(q868, (face(F0), smaller_radius(F0, F1)), ex_face_edge__curve_circle(F1)).
% coaxial(F0, F1) ; perpendicular(F0, F1) :- face(F0), smaller_radius(F0, F1).
clause(q869, (face(F0), smaller_radius(F0, F1)), (coaxial(F0, F1) ; perpendicular(F0, F1))).
% parallel(F0, F1) ; perpendicular(F0, F1) :- face(F0), smaller_radius(F0, F1).
clause(q870, (face(F0), smaller_radius(F0, F1)), (parallel(F0, F1) ; perpendicular(F0, F1))).
% perpendicular(F0, F1) ; side(F1, convex) :- face(F0), smaller_radius(F0, F1).
clause(q871, (face(F0), smaller_radius(F0, F1)), (perpendicular(F0, F1) ; side(F1, convex))).
% ex_adjacent__curve_circle(F0) :- face(F0), same_area(F0, F1).
clause(q872, (face(F0), same_area(F0, F1)), ex_adjacent__curve_circle(F0)).
% perpendicular(F0, F1) ; convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0).
clause(q873, (adjacent(F0, F1, E0), face(F0)), (perpendicular(F0, F1) ; convexity(E0, convex))).
% parallel(F0, F1) ; side(F0, convex) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q874, (adjacent(F0, F1, E0), face(F0)), (parallel(F0, F1) ; side(F0, convex) ; surface(F0, plane))).
% curve(E0, circle) ; side(F0, convex) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q875, (adjacent(F0, F1, E0), face(F0)), (curve(E0, circle) ; side(F0, convex) ; surface(F0, plane))).
% ex_equal_length__convexity_smooth(E0) :- edge(E0), convexity(E0, concave).
clause(q876, (convexity(E0, concave), edge(E0)), ex_equal_length__convexity_smooth(E0)).
% ex_equal_length__curve_line(E0) :- edge(E0), convexity(E0, concave).
clause(q877, (convexity(E0, concave), edge(E0)), ex_equal_length__curve_line(E0)).
% ex_adjacent_edge__side_convex(E0) :- edge(E0), convexity(E0, smooth).
clause(q878, (convexity(E0, smooth), edge(E0)), ex_adjacent_edge__side_convex(E0)).
% ex_adjacent_edge__surface_cylinder(E0) :- edge(E0), convexity(E0, smooth).
clause(q879, (convexity(E0, smooth), edge(E0)), ex_adjacent_edge__surface_cylinder(E0)).
% ex_equal_length__convexity_concave(E0) :- edge(E0), convexity(E0, smooth).
clause(q880, (convexity(E0, smooth), edge(E0)), ex_equal_length__convexity_concave(E0)).
% ex_equal_length__curve_line(E0) :- edge(E0), convexity(E0, smooth).
clause(q881, (convexity(E0, smooth), edge(E0)), ex_equal_length__curve_line(E0)).
% convexity(E1, convex) ; curve(E0, line) :- edge(E0), equal_length(E0, E1).
clause(q882, (edge(E0), equal_length(E0, E1)), (convexity(E1, convex) ; curve(E0, line))).
% ex_adjacent__side_concave(F0) :- face(F0), parallel(F0, F1), surface(F0, plane).
clause(q883, (face(F0), parallel(F0, F1), surface(F0, plane)), ex_adjacent__side_concave(F0)).
% ex_adjacent__side_convex(F0) :- face(F0), parallel(F0, F1), surface(F0, plane).
clause(q884, (face(F0), parallel(F0, F1), surface(F0, plane)), ex_adjacent__side_convex(F0)).
% ex_parallel__side_concave(F0) :- face(F0), parallel(F0, F1), surface(F0, plane).
clause(q885, (face(F0), parallel(F0, F1), surface(F0, plane)), ex_parallel__side_concave(F0)).
% ex_adjacent__side_convex(F1) :- face(F0), congruent(F0, F1), surface(F0, plane).
clause(q886, (congruent(F0, F1), face(F0), surface(F0, plane)), ex_adjacent__side_convex(F1)).
% ex_parallel__side_convex(F1) :- face(F0), congruent(F0, F1), surface(F0, plane).
clause(q887, (congruent(F0, F1), face(F0), surface(F0, plane)), ex_parallel__side_convex(F1)).
% convexity(E0, concave) ; convexity(E0, smooth) ; curve(E0, circle) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
clause(q888, (face(F0), face_edge(F0, E0), surface(F0, cylinder)), (convexity(E0, concave) ; convexity(E0, smooth) ; curve(E0, circle))).
% curve(E0, circle) ; side(F0, convex) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
clause(q889, (face(F0), face_edge(F0, E0), surface(F0, cylinder)), (curve(E0, circle) ; side(F0, convex))).
% coaxial(F0, F1) ; congruent(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
clause(q890, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (coaxial(F0, F1) ; congruent(F0, F1) ; surface(F1, plane))).
% coaxial(F0, F1) ; same_area(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
clause(q891, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (coaxial(F0, F1) ; same_area(F0, F1) ; surface(F1, plane))).
% coaxial(F0, F1) ; same_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
clause(q892, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (coaxial(F0, F1) ; same_radius(F0, F1) ; surface(F1, plane))).
% coaxial(F0, F1) ; side(F0, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
clause(q893, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (coaxial(F0, F1) ; side(F0, concave) ; surface(F1, plane))).
% coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
clause(q894, (face(F0), parallel(F0, F1), surface(F0, cylinder)), (coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% ex_adjacent__curve_line(F1) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q895, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), ex_adjacent__curve_line(F1)).
% parallel(F0, F1) ; convexity(E0, concave) ; convexity(E0, smooth) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q896, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (parallel(F0, F1) ; convexity(E0, concave) ; convexity(E0, smooth))).
% convexity(E0, concave) ; convexity(E0, smooth) ; curve(E0, circle) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q897, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, concave) ; convexity(E0, smooth) ; curve(E0, circle))).
% parallel(F0, F1) ; side(F0, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q898, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (parallel(F0, F1) ; side(F0, convex))).
% curve(E0, circle) ; side(F0, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q899, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (curve(E0, circle) ; side(F0, convex))).
% convexity(E0, concave) ; convexity(E0, smooth) ; curve(E0, circle) :- face(F0), face_edge(F0, E0), side(F0, convex).
clause(q900, (face(F0), face_edge(F0, E0), side(F0, convex)), (convexity(E0, concave) ; convexity(E0, smooth) ; curve(E0, circle))).
% ex_adjacent__curve_line(F1) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q901, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), ex_adjacent__curve_line(F1)).
% parallel(F0, F1) ; convexity(E0, concave) ; convexity(E0, smooth) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q902, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (parallel(F0, F1) ; convexity(E0, concave) ; convexity(E0, smooth))).
% convexity(E0, concave) ; convexity(E0, smooth) ; curve(E0, circle) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q903, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (convexity(E0, concave) ; convexity(E0, smooth) ; curve(E0, circle))).
% ex_adjacent__convexity_concave(F1) :- face(F0), coaxial(F0, F1), side(F0, concave).
clause(q904, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_adjacent__convexity_concave(F1)).
% ex_adjacent__convexity_smooth(F1) :- face(F0), coaxial(F0, F1), side(F0, concave).
clause(q905, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_adjacent__convexity_smooth(F1)).
% ex_adjacent__curve_line(F1) :- face(F0), coaxial(F0, F1), side(F0, concave).
clause(q906, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_adjacent__curve_line(F1)).
% ex_smaller_radius_inv__side_concave(F1) :- face(F0), coaxial(F0, F1), side(F0, concave).
clause(q907, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_smaller_radius_inv__side_concave(F1)).
% side(F1, convex) :- face(F0), coaxial(F0, F1), side(F0, concave).
clause(q908, (coaxial(F0, F1), face(F0), side(F0, concave)), side(F1, convex)).
% coaxial(F0, F1) ; congruent(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(q909, (face(F0), parallel(F0, F1), side(F0, concave)), (coaxial(F0, F1) ; congruent(F0, F1) ; surface(F1, plane))).
% coaxial(F0, F1) ; same_area(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(q910, (face(F0), parallel(F0, F1), side(F0, concave)), (coaxial(F0, F1) ; same_area(F0, F1) ; surface(F1, plane))).
% coaxial(F0, F1) ; same_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(q911, (face(F0), parallel(F0, F1), side(F0, concave)), (coaxial(F0, F1) ; same_radius(F0, F1) ; surface(F1, plane))).
% coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(q912, (face(F0), parallel(F0, F1), side(F0, concave)), (coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% perpendicular(F0, F1) :- face(F0), side(F0, concave), smaller_radius(F1, F0).
clause(q913, (face(F0), side(F0, concave), smaller_radius(F1, F0)), perpendicular(F0, F1)).
% curve(E0, circle) ; surface(F0, plane) :- face(F0), convexity(E0, convex), face_edge(F0, E0).
clause(q914, (convexity(E0, convex), face(F0), face_edge(F0, E0)), (curve(E0, circle) ; surface(F0, plane))).
% ex_parallel__side_concave(F0) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
clause(q915, (convexity(E0, concave), face(F0), face_edge(F0, E0)), ex_parallel__side_concave(F0)).
% ex_adjacent__convexity_smooth(F0) :- face(F0), convexity(E0, smooth), face_edge(F0, E0).
clause(q916, (convexity(E0, smooth), face(F0), face_edge(F0, E0)), ex_adjacent__convexity_smooth(F0)).
% ex_adjacent__curve_circle(F0) :- face(F0), convexity(E0, smooth), face_edge(F0, E0).
clause(q917, (convexity(E0, smooth), face(F0), face_edge(F0, E0)), ex_adjacent__curve_circle(F0)).
% ex_parallel__side_concave(F0) :- face(F0), convexity(E0, smooth), face_edge(F0, E0).
clause(q918, (convexity(E0, smooth), face(F0), face_edge(F0, E0)), ex_parallel__side_concave(F0)).
% side(F0, convex) ; surface(F0, plane) :- face(F0), convexity(E0, smooth), face_edge(F0, E0).
clause(q919, (convexity(E0, smooth), face(F0), face_edge(F0, E0)), (side(F0, convex) ; surface(F0, plane))).
% convexity(E0, concave) ; convexity(E0, smooth) ; surface(F0, plane) :- face(F0), curve(E0, line), face_edge(F0, E0).
clause(q920, (curve(E0, line), face(F0), face_edge(F0, E0)), (convexity(E0, concave) ; convexity(E0, smooth) ; surface(F0, plane))).
% side(F0, convex) ; surface(F0, plane) :- face(F0), curve(E0, line), face_edge(F0, E0).
clause(q921, (curve(E0, line), face(F0), face_edge(F0, E0)), (side(F0, convex) ; surface(F0, plane))).
% ex_parallel__surface_cylinder(F0) :- face(F0), curve(E0, circle), face_edge(F0, E0).
clause(q922, (curve(E0, circle), face(F0), face_edge(F0, E0)), ex_parallel__surface_cylinder(F0)).
% smaller_radius(F1, F0) ; convexity(E0, convex) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q923, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (smaller_radius(F1, F0) ; convexity(E0, convex))).
% smaller_radius(F1, F0) ; curve(E0, circle) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q924, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (smaller_radius(F1, F0) ; curve(E0, circle))).
% convexity(E0, concave) ; convexity(E0, smooth) ; curve(E0, circle) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q925, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, concave) ; convexity(E0, smooth) ; curve(E0, circle))).
% convexity(E0, convex) ; side(F1, concave) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q926, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; side(F1, concave))).
% curve(E0, circle) ; side(F1, concave) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q927, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (curve(E0, circle) ; side(F1, concave))).
% curve(E0, circle) ; side(F0, convex) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q928, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (curve(E0, circle) ; side(F0, convex))).
% convexity(E0, convex) ; side(F1, concave) ; surface(F1, plane) :- face(F0), face_edge(F0, E0), parallel(F0, F1).
clause(q929, (face(F0), face_edge(F0, E0), parallel(F0, F1)), (convexity(E0, convex) ; side(F1, concave) ; surface(F1, plane))).
% curve(E0, circle) ; surface(F0, plane) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q930, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (curve(E0, circle) ; surface(F0, plane))).
% convexity(E0, concave) ; convexity(E0, smooth) ; curve(E0, circle) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q931, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (convexity(E0, concave) ; convexity(E0, smooth) ; curve(E0, circle))).
% curve(E0, circle) ; side(F0, convex) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q932, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (curve(E0, circle) ; side(F0, convex))).
% curve(E0, circle) ; surface(F0, plane) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q933, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (curve(E0, circle) ; surface(F0, plane))).
% curve(E1, circle) ; side(F0, convex) ; surface(F0, plane) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q934, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (curve(E1, circle) ; side(F0, convex) ; surface(F0, plane))).
% smaller_radius(F0, F2) ; smaller_radius(F1, F0) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q935, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (smaller_radius(F0, F2) ; smaller_radius(F1, F0))).
% smaller_radius(F2, F0) ; side(F1, convex) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q936, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (smaller_radius(F2, F0) ; side(F1, convex))).
% parallel(F1, F2) ; smaller_radius(F0, F2) ; smaller_radius(F1, F0) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q937, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; smaller_radius(F0, F2) ; smaller_radius(F1, F0))).
% parallel(F1, F2) ; smaller_radius(F0, F1) ; smaller_radius(F2, F0) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q938, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; smaller_radius(F0, F1) ; smaller_radius(F2, F0))).
% parallel(F1, F2) ; smaller_radius(F0, F2) ; smaller_radius(F2, F0) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q939, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; smaller_radius(F0, F2) ; smaller_radius(F2, F0))).
% parallel(F1, F2) ; smaller_radius(F0, F2) ; side(F0, convex) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q940, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; smaller_radius(F0, F2) ; side(F0, convex))).
% parallel(F1, F2) ; smaller_radius(F2, F0) ; side(F1, convex) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q941, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; smaller_radius(F2, F0) ; side(F1, convex))).
% parallel(F1, F2) ; smaller_radius(F1, F0) ; side(F2, convex) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q942, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; smaller_radius(F1, F0) ; side(F2, convex))).
% parallel(F1, F2) ; smaller_radius(F2, F0) ; side(F2, convex) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q943, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; smaller_radius(F2, F0) ; side(F2, convex))).
% parallel(F1, F2) ; side(F0, convex) ; side(F2, convex) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q944, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F0, convex) ; side(F2, convex))).
% smaller_radius(F0, F2) ; smaller_radius(F1, F0) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q945, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (smaller_radius(F0, F2) ; smaller_radius(F1, F0) ; surface(F2, plane))).
% smaller_radius(F0, F1) ; smaller_radius(F2, F0) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q946, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (smaller_radius(F0, F1) ; smaller_radius(F2, F0) ; surface(F2, plane))).
% smaller_radius(F0, F2) ; smaller_radius(F2, F0) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q947, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (smaller_radius(F0, F2) ; smaller_radius(F2, F0) ; surface(F2, plane))).
% smaller_radius(F0, F2) ; side(F0, convex) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q948, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (smaller_radius(F0, F2) ; side(F0, convex) ; surface(F2, plane))).
% smaller_radius(F2, F0) ; side(F1, convex) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q949, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (smaller_radius(F2, F0) ; side(F1, convex) ; surface(F2, plane))).
% smaller_radius(F1, F0) ; side(F2, convex) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q950, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (smaller_radius(F1, F0) ; side(F2, convex) ; surface(F2, plane))).
% smaller_radius(F2, F0) ; side(F2, convex) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q951, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (smaller_radius(F2, F0) ; side(F2, convex) ; surface(F2, plane))).
% side(F0, convex) ; side(F2, convex) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q952, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (side(F0, convex) ; side(F2, convex) ; surface(F2, plane))).
% ex_perpendicular__side_convex(F2) :- face(F0), coaxial(F0, F1), perpendicular(F0, F2).
clause(q953, (coaxial(F0, F1), face(F0), perpendicular(F0, F2)), ex_perpendicular__side_convex(F2)).
% smaller_radius(F0, F1) ; smaller_radius(F2, F0) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), perpendicular(F0, F2).
clause(q954, (coaxial(F0, F1), face(F0), perpendicular(F0, F2)), (smaller_radius(F0, F1) ; smaller_radius(F2, F0) ; surface(F2, plane))).
% smaller_radius(F1, F0) ; smaller_radius(F2, F1) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), perpendicular(F0, F2).
clause(q955, (coaxial(F0, F1), face(F0), perpendicular(F0, F2)), (smaller_radius(F1, F0) ; smaller_radius(F2, F1) ; surface(F2, plane))).
% smaller_radius(F2, F0) ; smaller_radius(F2, F1) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), perpendicular(F0, F2).
clause(q956, (coaxial(F0, F1), face(F0), perpendicular(F0, F2)), (smaller_radius(F2, F0) ; smaller_radius(F2, F1) ; surface(F2, plane))).
% side(F2, concave) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), perpendicular(F0, F2).
clause(q957, (coaxial(F0, F1), face(F0), perpendicular(F0, F2)), (side(F2, concave) ; surface(F2, plane))).
% smaller_radius(F2, F1) ; side(F0, convex) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), perpendicular(F0, F2).
clause(q958, (coaxial(F0, F1), face(F0), perpendicular(F0, F2)), (smaller_radius(F2, F1) ; side(F0, convex) ; surface(F2, plane))).
% smaller_radius(F2, F0) ; side(F1, convex) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), perpendicular(F0, F2).
clause(q959, (coaxial(F0, F1), face(F0), perpendicular(F0, F2)), (smaller_radius(F2, F0) ; side(F1, convex) ; surface(F2, plane))).
% ex_coaxial__side_convex(F0) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q960, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), ex_coaxial__side_convex(F0)).
% ex_parallel__side_concave(F2) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q961, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), ex_parallel__side_concave(F2)).
% ex_smaller_radius_inv__side_concave(F1) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q962, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), ex_smaller_radius_inv__side_concave(F1)).
% smaller_radius(F0, F1) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q963, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), smaller_radius(F0, F1)).
% coaxial(F0, F2) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q964, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F0, F2) ; smaller_radius(F2, F1))).
% parallel(F0, F2) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q965, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (parallel(F0, F2) ; smaller_radius(F2, F1))).
% coaxial(F0, F2) ; side(F2, concave) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q966, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F0, F2) ; side(F2, concave))).
% parallel(F0, F2) ; side(F2, concave) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q967, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (parallel(F0, F2) ; side(F2, concave))).
% smaller_radius(F2, F1) ; side(F2, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q968, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (smaller_radius(F2, F1) ; side(F2, convex))).
% coaxial(F0, F2) ; smaller_radius(F1, F2) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q969, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F0, F2) ; smaller_radius(F1, F2) ; smaller_radius(F2, F1))).
% parallel(F0, F2) ; smaller_radius(F1, F2) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q970, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (parallel(F0, F2) ; smaller_radius(F1, F2) ; smaller_radius(F2, F1))).
% congruent(F0, F2) ; surface(F0, cylinder) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q971, (congruent(F0, F1), face(F0), parallel(F0, F2)), (congruent(F0, F2) ; surface(F0, cylinder) ; surface(F2, cylinder))).
% same_area(F0, F2) ; surface(F0, cylinder) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q972, (congruent(F0, F1), face(F0), parallel(F0, F2)), (same_area(F0, F2) ; surface(F0, cylinder) ; surface(F2, cylinder))).
% ex_adjacent__convexity_concave(F1) :- face(F0), parallel(F0, F1), smaller_radius(F0, F1).
clause(q973, (face(F0), parallel(F0, F1), smaller_radius(F0, F1)), ex_adjacent__convexity_concave(F1)).
% ex_adjacent__convexity_smooth(F1) :- face(F0), parallel(F0, F1), smaller_radius(F0, F1).
clause(q974, (face(F0), parallel(F0, F1), smaller_radius(F0, F1)), ex_adjacent__convexity_smooth(F1)).
% ex_coaxial__side_concave(F1) :- face(F0), parallel(F0, F1), smaller_radius(F0, F1).
clause(q975, (face(F0), parallel(F0, F1), smaller_radius(F0, F1)), ex_coaxial__side_concave(F1)).
% coaxial(F0, F1) :- face(F0), parallel(F0, F1), smaller_radius(F0, F1).
clause(q976, (face(F0), parallel(F0, F1), smaller_radius(F0, F1)), coaxial(F0, F1)).
% coaxial(F0, F1) ; congruent(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q977, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; congruent(F0, F1) ; surface(F1, plane))).
% coaxial(F0, F1) ; perpendicular(F0, F2) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q978, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; perpendicular(F0, F2) ; surface(F1, plane))).
% coaxial(F0, F1) ; perpendicular(F1, F2) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q979, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; perpendicular(F1, F2) ; surface(F1, plane))).
% coaxial(F0, F1) ; same_area(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q980, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; same_area(F0, F1) ; surface(F1, plane))).
% coaxial(F0, F1) ; same_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q981, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; same_radius(F0, F1) ; surface(F1, plane))).
% coaxial(F0, F1) ; smaller_radius(F1, F2) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q982, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; smaller_radius(F1, F2) ; surface(F1, plane))).
% coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q983, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% coaxial(F0, F1) ; congruent(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q984, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; congruent(F0, F1) ; surface(F1, plane))).
% coaxial(F0, F1) ; perpendicular(F0, F2) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q985, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; perpendicular(F0, F2) ; surface(F1, plane))).
% coaxial(F0, F1) ; perpendicular(F1, F2) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q986, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; perpendicular(F1, F2) ; surface(F1, plane))).
% coaxial(F0, F1) ; same_area(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q987, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; same_area(F0, F1) ; surface(F1, plane))).
% coaxial(F0, F1) ; same_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q988, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; same_radius(F0, F1) ; surface(F1, plane))).
% coaxial(F0, F1) ; smaller_radius(F2, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q989, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; smaller_radius(F2, F1) ; surface(F1, plane))).
% coaxial(F0, F1) ; side(F0, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q990, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; side(F0, concave) ; surface(F1, plane))).
% congruent(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q991, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q992, (face(F0), parallel(F0, F1), same_area(F0, F2)), (same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% same_radius(F0, F1) ; side(F2, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), perpendicular(F0, F2).
clause(q993, (congruent(F0, F1), face(F0), perpendicular(F0, F2)), (same_radius(F0, F1) ; side(F2, concave) ; surface(F2, plane))).
% smaller_radius(F0, F2) ; side(F2, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), perpendicular(F0, F2).
clause(q994, (congruent(F0, F1), face(F0), perpendicular(F0, F2)), (smaller_radius(F0, F2) ; side(F2, concave) ; surface(F2, plane))).
% smaller_radius(F1, F2) ; side(F2, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), perpendicular(F0, F2).
clause(q995, (congruent(F0, F1), face(F0), perpendicular(F0, F2)), (smaller_radius(F1, F2) ; side(F2, concave) ; surface(F2, plane))).
% side(F0, concave) ; side(F2, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), perpendicular(F0, F2).
clause(q996, (congruent(F0, F1), face(F0), perpendicular(F0, F2)), (side(F0, concave) ; side(F2, concave) ; surface(F2, plane))).
% side(F1, concave) ; side(F2, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), perpendicular(F0, F2).
clause(q997, (congruent(F0, F1), face(F0), perpendicular(F0, F2)), (side(F1, concave) ; side(F2, concave) ; surface(F2, plane))).
% side(F2, concave) ; surface(F0, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), perpendicular(F0, F2).
clause(q998, (congruent(F0, F1), face(F0), perpendicular(F0, F2)), (side(F2, concave) ; surface(F0, cylinder) ; surface(F2, plane))).
% side(F2, concave) ; surface(F1, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), perpendicular(F0, F2).
clause(q999, (congruent(F0, F1), face(F0), perpendicular(F0, F2)), (side(F2, concave) ; surface(F1, cylinder) ; surface(F2, plane))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), same_radius(F0, F2).
clause(q1000, (face(F0), perpendicular(F0, F1), same_radius(F0, F2)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F2) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), same_radius(F0, F2).
clause(q1001, (face(F0), perpendicular(F0, F1), same_radius(F0, F2)), (smaller_radius(F0, F1) ; smaller_radius(F1, F2) ; surface(F1, plane))).
% smaller_radius(F1, F0) ; smaller_radius(F2, F1) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), same_radius(F0, F2).
clause(q1002, (face(F0), perpendicular(F0, F1), same_radius(F0, F2)), (smaller_radius(F1, F0) ; smaller_radius(F2, F1) ; surface(F1, plane))).
% smaller_radius(F1, F2) ; smaller_radius(F2, F1) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), same_radius(F0, F2).
clause(q1003, (face(F0), perpendicular(F0, F1), same_radius(F0, F2)), (smaller_radius(F1, F2) ; smaller_radius(F2, F1) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), same_radius(F0, F2).
clause(q1004, (face(F0), perpendicular(F0, F1), same_radius(F0, F2)), (smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F2, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), same_radius(F0, F2).
clause(q1005, (face(F0), perpendicular(F0, F1), same_radius(F0, F2)), (smaller_radius(F2, F1) ; side(F1, concave) ; surface(F1, plane))).
% coaxial(F1, F2) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q1006, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (coaxial(F1, F2) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% parallel(F1, F2) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q1007, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% perpendicular(F0, F2) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q1008, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (perpendicular(F0, F2) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q1009, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% smaller_radius(F1, F0) ; smaller_radius(F2, F1) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q1010, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (smaller_radius(F1, F0) ; smaller_radius(F2, F1) ; surface(F1, plane))).
% smaller_radius(F1, F0) ; side(F0, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q1011, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (smaller_radius(F1, F0) ; side(F0, concave) ; surface(F1, plane))).
% coaxial(F1, F2) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q1012, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (coaxial(F1, F2) ; side(F1, concave) ; surface(F1, plane))).
% parallel(F1, F2) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q1013, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, concave) ; surface(F1, plane))).
% perpendicular(F0, F2) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q1014, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (perpendicular(F0, F2) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q1015, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F2, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q1016, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (smaller_radius(F2, F1) ; side(F1, concave) ; surface(F1, plane))).
% side(F0, concave) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q1017, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (side(F0, concave) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F1, F0) ; side(F1, convex) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), smaller_radius(F2, F0).
clause(q1018, (face(F0), perpendicular(F0, F1), smaller_radius(F2, F0)), (smaller_radius(F1, F0) ; side(F1, convex) ; surface(F1, plane))).
% same_radius(F0, F2) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), same_area(F0, F2).
clause(q1019, (face(F0), perpendicular(F0, F1), same_area(F0, F2)), (same_radius(F0, F2) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), same_area(F0, F2).
clause(q1020, (face(F0), perpendicular(F0, F1), same_area(F0, F2)), (smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F2, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), same_area(F0, F2).
clause(q1021, (face(F0), perpendicular(F0, F1), same_area(F0, F2)), (smaller_radius(F2, F1) ; side(F1, concave) ; surface(F1, plane))).
% side(F0, concave) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), same_area(F0, F2).
clause(q1022, (face(F0), perpendicular(F0, F1), same_area(F0, F2)), (side(F0, concave) ; side(F1, concave) ; surface(F1, plane))).
% side(F1, concave) ; side(F2, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), same_area(F0, F2).
clause(q1023, (face(F0), perpendicular(F0, F1), same_area(F0, F2)), (side(F1, concave) ; side(F2, concave) ; surface(F1, plane))).
% side(F1, concave) ; surface(F0, cylinder) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), same_area(F0, F2).
clause(q1024, (face(F0), perpendicular(F0, F1), same_area(F0, F2)), (side(F1, concave) ; surface(F0, cylinder) ; surface(F1, plane))).
% side(F1, concave) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), same_area(F0, F2).
clause(q1025, (face(F0), perpendicular(F0, F1), same_area(F0, F2)), (side(F1, concave) ; surface(F2, cylinder) ; surface(F1, plane))).
% convexity(E0, concave) ; convexity(E0, smooth) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), perpendicular(F0, F1).
clause(q1026, (adjacent(F0, F1, E0), face(F0), perpendicular(F0, F1)), (convexity(E0, concave) ; convexity(E0, smooth) ; surface(F0, plane))).
% side(F0, convex) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), perpendicular(F0, F1).
clause(q1027, (adjacent(F0, F1, E0), face(F0), perpendicular(F0, F1)), (side(F0, convex) ; surface(F0, plane))).
% ex_coaxial__surface_cylinder(F2) :- face(F0), congruent(F0, F1), smaller_radius(F0, F2).
clause(q1028, (congruent(F0, F1), face(F0), smaller_radius(F0, F2)), ex_coaxial__surface_cylinder(F2)).
% coaxial(F0, F2) ; perpendicular(F0, F1) ; perpendicular(F1, F2) :- face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2).
clause(q1029, (face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F2) ; perpendicular(F0, F1) ; perpendicular(F1, F2))).
% parallel(F0, F2) ; perpendicular(F0, F1) ; perpendicular(F1, F2) :- face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2).
clause(q1030, (face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2)), (parallel(F0, F2) ; perpendicular(F0, F1) ; perpendicular(F1, F2))).
% coaxial(F0, F1) ; perpendicular(F0, F2) ; smaller_radius(F1, F2) :- face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2).
clause(q1031, (face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; perpendicular(F0, F2) ; smaller_radius(F1, F2))).
% parallel(F0, F1) ; perpendicular(F0, F2) ; smaller_radius(F1, F2) :- face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2).
clause(q1032, (face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2)), (parallel(F0, F1) ; perpendicular(F0, F2) ; smaller_radius(F1, F2))).
% coaxial(F0, F1) ; perpendicular(F0, F2) ; side(F1, concave) :- face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2).
clause(q1033, (face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; perpendicular(F0, F2) ; side(F1, concave))).
% parallel(F0, F1) ; perpendicular(F0, F2) ; side(F1, concave) :- face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2).
clause(q1034, (face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2)), (parallel(F0, F1) ; perpendicular(F0, F2) ; side(F1, concave))).
% perpendicular(F0, F2) ; perpendicular(F1, F2) ; side(F1, convex) :- face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2).
clause(q1035, (face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2)), (perpendicular(F0, F2) ; perpendicular(F1, F2) ; side(F1, convex))).
% perpendicular(F0, F2) ; smaller_radius(F1, F2) ; side(F1, convex) :- face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2).
clause(q1036, (face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2)), (perpendicular(F0, F2) ; smaller_radius(F1, F2) ; side(F1, convex))).
% coaxial(F0, F2) ; coaxial(F1, F2) :- face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2).
clause(q1037, (face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2)), (coaxial(F0, F2) ; coaxial(F1, F2))).
% coaxial(F1, F2) ; parallel(F0, F2) :- face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2).
clause(q1038, (face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2)), (coaxial(F1, F2) ; parallel(F0, F2))).
% coaxial(F0, F2) ; parallel(F1, F2) :- face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2).
clause(q1039, (face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2)), (coaxial(F0, F2) ; parallel(F1, F2))).
% parallel(F0, F2) ; parallel(F1, F2) :- face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2).
clause(q1040, (face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2)), (parallel(F0, F2) ; parallel(F1, F2))).
% coaxial(F0, F2) ; perpendicular(F0, F2) :- face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2).
clause(q1041, (face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2)), (coaxial(F0, F2) ; perpendicular(F0, F2))).
% parallel(F0, F2) ; perpendicular(F0, F2) :- face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2).
clause(q1042, (face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2)), (parallel(F0, F2) ; perpendicular(F0, F2))).
% perpendicular(F0, F2) ; perpendicular(F1, F2) :- face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2).
clause(q1043, (face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2)), (perpendicular(F0, F2) ; perpendicular(F1, F2))).
% parallel(F0, F1) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), convexity(E0, convex).
clause(q1044, (adjacent(F0, F1, E0), convexity(E0, convex), face(F0)), (parallel(F0, F1) ; surface(F0, plane))).
% curve(E0, circle) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), convexity(E0, convex).
clause(q1045, (adjacent(F0, F1, E0), convexity(E0, convex), face(F0)), (curve(E0, circle) ; surface(F0, plane))).
% perpendicular(F0, F1) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q1046, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), perpendicular(F0, F1)).
% perpendicular(F0, F1) :- face(F0), adjacent(F0, F1, E0), convexity(E0, smooth).
clause(q1047, (adjacent(F0, F1, E0), convexity(E0, smooth), face(F0)), perpendicular(F0, F1)).
% side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), convexity(E0, smooth).
clause(q1048, (adjacent(F0, F1, E0), convexity(E0, smooth), face(F0)), (side(F0, convex) ; side(F1, convex))).
% side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), convexity(E0, smooth).
clause(q1049, (adjacent(F0, F1, E0), convexity(E0, smooth), face(F0)), (side(F1, convex) ; surface(F0, cylinder))).
% surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), convexity(E0, smooth).
clause(q1050, (adjacent(F0, F1, E0), convexity(E0, smooth), face(F0)), (surface(F0, cylinder) ; surface(F1, cylinder))).
% side(F0, convex) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), convexity(E0, smooth).
clause(q1051, (adjacent(F0, F1, E0), convexity(E0, smooth), face(F0)), (side(F0, convex) ; surface(F0, plane))).
% convexity(E0, concave) ; convexity(E0, smooth) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), curve(E0, line).
clause(q1052, (adjacent(F0, F1, E0), curve(E0, line), face(F0)), (convexity(E0, concave) ; convexity(E0, smooth) ; surface(F0, plane))).
% side(F0, convex) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), curve(E0, line).
clause(q1053, (adjacent(F0, F1, E0), curve(E0, line), face(F0)), (side(F0, convex) ; surface(F0, plane))).
% convexity(E1, convex) ; convexity(E1, smooth) :- edge(E0), convexity(E0, concave), equal_length(E0, E1).
clause(q1054, (convexity(E0, concave), edge(E0), equal_length(E0, E1)), (convexity(E1, convex) ; convexity(E1, smooth))).
% convexity(E1, concave) ; convexity(E1, convex) :- edge(E0), convexity(E0, smooth), equal_length(E0, E1).
clause(q1055, (convexity(E0, smooth), edge(E0), equal_length(E0, E1)), (convexity(E1, concave) ; convexity(E1, convex))).
% convexity(E2, convex) ; curve(E1, line) :- edge(E0), equal_length(E0, E1), equal_length(E0, E2).
clause(q1056, (edge(E0), equal_length(E0, E1), equal_length(E0, E2)), (convexity(E2, convex) ; curve(E1, line))).
% false :- edge(E0), convexity(E0, smooth), curve(E0, circle).
clause(q1057, (convexity(E0, smooth), curve(E0, circle), edge(E0)), false).
% ex_congruent(F0) :- face(F0).
clause(q1058, (face(F0)), ex_congruent(F0)).
% convexity(E0, convex) ; convexity(E0, smooth) :- edge(E0).
clause(q1059, (edge(E0)), (convexity(E0, convex) ; convexity(E0, smooth))).
% ex_parallel__side_concave(F0) :- face(F0), surface(F0, cylinder).
clause(q1060, (face(F0), surface(F0, cylinder)), ex_parallel__side_concave(F0)).
% ex_congruent__side_concave(F0) :- face(F0), side(F0, concave).
clause(q1061, (face(F0), side(F0, concave)), ex_congruent__side_concave(F0)).
% ex_congruent__surface_cylinder(F0) :- face(F0), side(F0, concave).
clause(q1062, (face(F0), side(F0, concave)), ex_congruent__surface_cylinder(F0)).
% ex_parallel__side_concave(F0) :- face(F0), side(F0, concave).
clause(q1063, (face(F0), side(F0, concave)), ex_parallel__side_concave(F0)).
% convexity(E0, smooth) ; curve(E0, circle) ; surface(F0, plane) :- face(F0), face_edge(F0, E0).
clause(q1064, (face(F0), face_edge(F0, E0)), (convexity(E0, smooth) ; curve(E0, circle) ; surface(F0, plane))).
% side(F1, concave) ; side(F0, convex) :- face(F0), same_radius(F0, F1).
clause(q1065, (face(F0), same_radius(F0, F1)), (side(F1, concave) ; side(F0, convex))).
% parallel(F0, F1) ; convexity(E0, smooth) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q1066, (adjacent(F0, F1, E0), face(F0)), (parallel(F0, F1) ; convexity(E0, smooth) ; surface(F0, plane))).
% convexity(E0, smooth) ; curve(E0, circle) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q1067, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, smooth) ; curve(E0, circle) ; surface(F0, plane))).
% convexity(E1, convex) ; convexity(E0, smooth) :- edge(E0), equal_length(E0, E1).
clause(q1068, (edge(E0), equal_length(E0, E1)), (convexity(E1, convex) ; convexity(E0, smooth))).
% convexity(E0, smooth) ; curve(E0, circle) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
clause(q1069, (face(F0), face_edge(F0, E0), surface(F0, cylinder)), (convexity(E0, smooth) ; curve(E0, circle))).
% ex_adjacent__curve_circle(F1) :- face(F0), congruent(F0, F1), surface(F0, cylinder).
clause(q1070, (congruent(F0, F1), face(F0), surface(F0, cylinder)), ex_adjacent__curve_circle(F1)).
% ex_face_edge__curve_circle(F1) :- face(F0), congruent(F0, F1), surface(F0, cylinder).
clause(q1071, (congruent(F0, F1), face(F0), surface(F0, cylinder)), ex_face_edge__curve_circle(F1)).
% ex_adjacent__curve_circle(F1) :- face(F0), same_area(F0, F1), surface(F0, cylinder).
clause(q1072, (face(F0), same_area(F0, F1), surface(F0, cylinder)), ex_adjacent__curve_circle(F1)).
% ex_congruent__surface_plane(F1) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1073, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), ex_congruent__surface_plane(F1)).
% parallel(F0, F1) ; convexity(E0, smooth) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1074, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (parallel(F0, F1) ; convexity(E0, smooth))).
% convexity(E0, smooth) ; curve(E0, circle) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1075, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, smooth) ; curve(E0, circle))).
% ex_adjacent__curve_circle(F1) :- face(F0), congruent(F0, F1), side(F0, concave).
clause(q1076, (congruent(F0, F1), face(F0), side(F0, concave)), ex_adjacent__curve_circle(F1)).
% ex_face_edge__curve_circle(F1) :- face(F0), congruent(F0, F1), side(F0, concave).
clause(q1077, (congruent(F0, F1), face(F0), side(F0, concave)), ex_face_edge__curve_circle(F1)).
% ex_adjacent__curve_circle(F1) :- face(F0), same_area(F0, F1), side(F0, concave).
clause(q1078, (face(F0), same_area(F0, F1), side(F0, concave)), ex_adjacent__curve_circle(F1)).
% ex_face_edge__curve_circle(F1) :- face(F0), same_area(F0, F1), side(F0, concave).
clause(q1079, (face(F0), same_area(F0, F1), side(F0, concave)), ex_face_edge__curve_circle(F1)).
% convexity(E0, smooth) ; surface(F0, plane) :- face(F0), curve(E0, line), face_edge(F0, E0).
clause(q1080, (curve(E0, line), face(F0), face_edge(F0, E0)), (convexity(E0, smooth) ; surface(F0, plane))).
% ex_parallel__side_concave(F0) :- face(F0), curve(E0, circle), face_edge(F0, E0).
clause(q1081, (curve(E0, circle), face(F0), face_edge(F0, E0)), ex_parallel__side_concave(F0)).
% convexity(E1, convex) ; curve(E0, line) ; side(F0, convex) :- face(F0), face_edge(F0, E0), face_edge(F0, E1).
clause(q1082, (face(F0), face_edge(F0, E0), face_edge(F0, E1)), (convexity(E1, convex) ; curve(E0, line) ; side(F0, convex))).
% convexity(E1, convex) ; curve(E0, line) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0), face_edge(F0, E1).
clause(q1083, (face(F0), face_edge(F0, E0), face_edge(F0, E1)), (convexity(E1, convex) ; curve(E0, line) ; surface(F0, cylinder))).
% congruent(F0, F1) ; convexity(E0, convex) ; side(F0, convex) :- face(F0), face_edge(F0, E0), parallel(F0, F1).
clause(q1084, (face(F0), face_edge(F0, E0), parallel(F0, F1)), (congruent(F0, F1) ; convexity(E0, convex) ; side(F0, convex))).
% same_area(F0, F1) ; convexity(E0, convex) ; side(F0, convex) :- face(F0), face_edge(F0, E0), parallel(F0, F1).
clause(q1085, (face(F0), face_edge(F0, E0), parallel(F0, F1)), (same_area(F0, F1) ; convexity(E0, convex) ; side(F0, convex))).
% congruent(F0, F1) ; convexity(E0, convex) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0), parallel(F0, F1).
clause(q1086, (face(F0), face_edge(F0, E0), parallel(F0, F1)), (congruent(F0, F1) ; convexity(E0, convex) ; surface(F0, cylinder))).
% same_area(F0, F1) ; convexity(E0, convex) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0), parallel(F0, F1).
clause(q1087, (face(F0), face_edge(F0, E0), parallel(F0, F1)), (same_area(F0, F1) ; convexity(E0, convex) ; surface(F0, cylinder))).
% convexity(E0, convex) ; side(F0, convex) ; surface(F1, plane) :- face(F0), face_edge(F0, E0), parallel(F0, F1).
clause(q1088, (face(F0), face_edge(F0, E0), parallel(F0, F1)), (convexity(E0, convex) ; side(F0, convex) ; surface(F1, plane))).
% convexity(E0, convex) ; surface(F0, cylinder) ; surface(F1, plane) :- face(F0), face_edge(F0, E0), parallel(F0, F1).
clause(q1089, (face(F0), face_edge(F0, E0), parallel(F0, F1)), (convexity(E0, convex) ; surface(F0, cylinder) ; surface(F1, plane))).
% convexity(E0, convex) ; side(F1, convex) ; surface(F0, plane) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1090, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; side(F1, convex) ; surface(F0, plane))).
% curve(E0, circle) ; side(F1, convex) ; surface(F0, plane) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1091, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (curve(E0, circle) ; side(F1, convex) ; surface(F0, plane))).
% convexity(E0, smooth) ; curve(E0, circle) ; surface(F1, plane) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1092, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, smooth) ; curve(E0, circle) ; surface(F1, plane))).
% convexity(E0, convex) ; side(F0, convex) ; surface(F1, plane) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1093, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; side(F0, convex) ; surface(F1, plane))).
% curve(E0, circle) ; side(F0, convex) ; surface(F1, plane) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1094, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (curve(E0, circle) ; side(F0, convex) ; surface(F1, plane))).
% convexity(E0, convex) ; side(F1, convex) ; surface(F1, plane) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1095, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; side(F1, convex) ; surface(F1, plane))).
% curve(E0, circle) ; side(F1, convex) ; surface(F1, plane) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1096, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (curve(E0, circle) ; side(F1, convex) ; surface(F1, plane))).
% convexity(E0, smooth) ; curve(E0, circle) :- face(F0), face_edge(F0, E0), same_radius(F0, F1).
clause(q1097, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (convexity(E0, smooth) ; curve(E0, circle))).
% convexity(E0, convex) ; side(F0, convex) :- face(F0), face_edge(F0, E0), same_radius(F0, F1).
clause(q1098, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (convexity(E0, convex) ; side(F0, convex))).
% curve(E0, circle) ; side(F0, convex) :- face(F0), face_edge(F0, E0), same_radius(F0, F1).
clause(q1099, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (curve(E0, circle) ; side(F0, convex))).
% convexity(E0, convex) ; side(F1, convex) :- face(F0), face_edge(F0, E0), same_radius(F0, F1).
clause(q1100, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (convexity(E0, convex) ; side(F1, convex))).
% curve(E0, circle) ; side(F1, convex) :- face(F0), face_edge(F0, E0), same_radius(F0, F1).
clause(q1101, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (curve(E0, circle) ; side(F1, convex))).
% convexity(E0, convex) ; side(F1, convex) ; surface(F0, plane) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1102, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, convex) ; side(F1, convex) ; surface(F0, plane))).
% curve(E0, circle) ; side(F1, convex) ; surface(F0, plane) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1103, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (curve(E0, circle) ; side(F1, convex) ; surface(F0, plane))).
% convexity(E0, smooth) ; curve(E0, circle) ; surface(F1, plane) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1104, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, smooth) ; curve(E0, circle) ; surface(F1, plane))).
% convexity(E0, convex) ; side(F0, convex) ; surface(F1, plane) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1105, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, convex) ; side(F0, convex) ; surface(F1, plane))).
% curve(E0, circle) ; side(F0, convex) ; surface(F1, plane) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1106, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (curve(E0, circle) ; side(F0, convex) ; surface(F1, plane))).
% convexity(E0, convex) ; side(F1, convex) ; surface(F1, plane) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1107, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, convex) ; side(F1, convex) ; surface(F1, plane))).
% curve(E0, circle) ; side(F1, convex) ; surface(F1, plane) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1108, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (curve(E0, circle) ; side(F1, convex) ; surface(F1, plane))).
% convexity(E1, smooth) ; curve(E0, circle) ; surface(F0, plane) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q1109, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (convexity(E1, smooth) ; curve(E0, circle) ; surface(F0, plane))).
% convexity(E0, smooth) ; curve(E1, circle) ; surface(F0, plane) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q1110, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (convexity(E0, smooth) ; curve(E1, circle) ; surface(F0, plane))).
% convexity(E1, smooth) ; curve(E1, circle) ; surface(F0, plane) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q1111, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (convexity(E1, smooth) ; curve(E1, circle) ; surface(F0, plane))).
% parallel(F1, F2) ; side(F1, concave) ; side(F0, convex) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q1112, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; side(F1, concave) ; side(F0, convex))).
% parallel(F1, F2) ; side(F0, concave) ; side(F1, convex) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q1113, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; side(F0, concave) ; side(F1, convex))).
% parallel(F1, F2) ; side(F1, concave) ; side(F1, convex) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q1114, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; side(F1, concave) ; side(F1, convex))).
% parallel(F1, F2) ; side(F2, concave) ; side(F1, convex) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q1115, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; side(F1, convex))).
% parallel(F1, F2) ; side(F1, concave) ; side(F2, convex) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q1116, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; side(F1, concave) ; side(F2, convex))).
% ex_equal_length__convexity_convex(E0) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
clause(q1117, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), ex_equal_length__convexity_convex(E0)).
% ex_perpendicular__surface_cylinder(F1) :- face(F0), perpendicular(F0, F1), same_radius(F0, F2).
clause(q1118, (face(F0), perpendicular(F0, F1), same_radius(F0, F2)), ex_perpendicular__surface_cylinder(F1)).
% convexity(E0, smooth) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), perpendicular(F0, F1).
clause(q1119, (adjacent(F0, F1, E0), face(F0), perpendicular(F0, F1)), (convexity(E0, smooth) ; surface(F0, plane))).
% side(F2, concave) ; side(F1, convex) ; surface(F0, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1120, (congruent(F0, F1), congruent(F0, F2), face(F0)), (side(F2, concave) ; side(F1, convex) ; surface(F0, plane))).
% side(F2, concave) ; side(F0, convex) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1121, (congruent(F0, F1), congruent(F0, F2), face(F0)), (side(F2, concave) ; side(F0, convex) ; surface(F1, plane))).
% side(F2, concave) ; side(F1, convex) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1122, (congruent(F0, F1), congruent(F0, F2), face(F0)), (side(F2, concave) ; side(F1, convex) ; surface(F1, plane))).
% side(F0, concave) ; side(F2, convex) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1123, (congruent(F0, F1), congruent(F0, F2), face(F0)), (side(F0, concave) ; side(F2, convex) ; surface(F1, plane))).
% side(F1, concave) ; side(F2, convex) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1124, (congruent(F0, F1), congruent(F0, F2), face(F0)), (side(F1, concave) ; side(F2, convex) ; surface(F1, plane))).
% side(F2, concave) ; side(F2, convex) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1125, (congruent(F0, F1), congruent(F0, F2), face(F0)), (side(F2, concave) ; side(F2, convex) ; surface(F1, plane))).
% ex_adjacent__curve_circle(F1) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q1126, (congruent(F0, F1), face(F0), same_radius(F0, F2)), ex_adjacent__curve_circle(F1)).
% side(F1, concave) ; side(F0, convex) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q1127, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (side(F1, concave) ; side(F0, convex))).
% side(F0, concave) ; side(F1, convex) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q1128, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (side(F0, concave) ; side(F1, convex))).
% side(F1, concave) ; side(F1, convex) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q1129, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (side(F1, concave) ; side(F1, convex))).
% side(F2, concave) ; side(F1, convex) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q1130, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (side(F2, concave) ; side(F1, convex))).
% side(F1, concave) ; side(F2, convex) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q1131, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (side(F1, concave) ; side(F2, convex))).
% side(F2, concave) ; side(F1, convex) ; surface(F0, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1132, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F2, concave) ; side(F1, convex) ; surface(F0, plane))).
% side(F1, concave) ; side(F2, convex) ; surface(F0, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1133, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F1, concave) ; side(F2, convex) ; surface(F0, plane))).
% side(F2, concave) ; side(F0, convex) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1134, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F2, concave) ; side(F0, convex) ; surface(F1, plane))).
% side(F2, concave) ; side(F1, convex) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1135, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F2, concave) ; side(F1, convex) ; surface(F1, plane))).
% side(F0, concave) ; side(F2, convex) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1136, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F0, concave) ; side(F2, convex) ; surface(F1, plane))).
% side(F1, concave) ; side(F2, convex) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1137, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F1, concave) ; side(F2, convex) ; surface(F1, plane))).
% side(F2, concave) ; side(F2, convex) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1138, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F2, concave) ; side(F2, convex) ; surface(F1, plane))).
% side(F1, concave) ; side(F0, convex) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1139, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F1, concave) ; side(F0, convex) ; surface(F2, plane))).
% side(F0, concave) ; side(F1, convex) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1140, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F0, concave) ; side(F1, convex) ; surface(F2, plane))).
% side(F1, concave) ; side(F1, convex) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1141, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F1, concave) ; side(F1, convex) ; surface(F2, plane))).
% side(F2, concave) ; side(F1, convex) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1142, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F2, concave) ; side(F1, convex) ; surface(F2, plane))).
% side(F1, concave) ; side(F2, convex) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1143, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F1, concave) ; side(F2, convex) ; surface(F2, plane))).
% side(F2, concave) ; side(F1, convex) :- face(F0), same_radius(F0, F1), same_radius(F0, F2).
clause(q1144, (face(F0), same_radius(F0, F1), same_radius(F0, F2)), (side(F2, concave) ; side(F1, convex))).
% ex_adjacent__curve_circle(F1) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q1145, (face(F0), same_area(F0, F1), same_radius(F0, F2)), ex_adjacent__curve_circle(F1)).
% side(F1, concave) ; side(F0, convex) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q1146, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (side(F1, concave) ; side(F0, convex))).
% side(F0, concave) ; side(F1, convex) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q1147, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (side(F0, concave) ; side(F1, convex))).
% side(F1, concave) ; side(F1, convex) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q1148, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (side(F1, concave) ; side(F1, convex))).
% side(F2, concave) ; side(F1, convex) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q1149, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (side(F2, concave) ; side(F1, convex))).
% side(F1, concave) ; side(F2, convex) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q1150, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (side(F1, concave) ; side(F2, convex))).
% side(F2, concave) ; side(F1, convex) ; surface(F0, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1151, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F2, concave) ; side(F1, convex) ; surface(F0, plane))).
% side(F2, concave) ; side(F0, convex) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1152, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F2, concave) ; side(F0, convex) ; surface(F1, plane))).
% side(F2, concave) ; side(F1, convex) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1153, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F2, concave) ; side(F1, convex) ; surface(F1, plane))).
% side(F0, concave) ; side(F2, convex) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1154, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F0, concave) ; side(F2, convex) ; surface(F1, plane))).
% side(F1, concave) ; side(F2, convex) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1155, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F1, concave) ; side(F2, convex) ; surface(F1, plane))).
% side(F2, concave) ; side(F2, convex) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1156, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F2, concave) ; side(F2, convex) ; surface(F1, plane))).
% convexity(E0, smooth) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), curve(E0, line).
clause(q1157, (adjacent(F0, F1, E0), curve(E0, line), face(F0)), (convexity(E0, smooth) ; surface(F0, plane))).
% convexity(E1, convex) :- edge(E0), convexity(E0, convex), equal_length(E0, E1).
clause(q1158, (convexity(E0, convex), edge(E0), equal_length(E0, E1)), convexity(E1, convex)).
% convexity(E2, convex) ; convexity(E1, smooth) :- edge(E0), equal_length(E0, E1), equal_length(E0, E2).
clause(q1159, (edge(E0), equal_length(E0, E1), equal_length(E0, E2)), (convexity(E2, convex) ; convexity(E1, smooth))).
% ex_equal_length__convexity_concave(E0) :- edge(E0), convexity(E0, concave).
clause(q1160, (convexity(E0, concave), edge(E0)), ex_equal_length__convexity_concave(E0)).
% ex_adjacent__convexity_convex(F0) :- face(F0), convexity(E0, convex), face_edge(F0, E0).
clause(q1161, (convexity(E0, convex), face(F0), face_edge(F0, E0)), ex_adjacent__convexity_convex(F0)).
% false :- face(F0), coplanar(F0, F1), perpendicular(F0, F1).
clause(q1162, (coplanar(F0, F1), face(F0), perpendicular(F0, F1)), false).
% false :- face(F0), adjacent(F0, F1, E0), coplanar(F0, F1).
clause(q1163, (adjacent(F0, F1, E0), coplanar(F0, F1), face(F0)), false).
% ex_parallel__side_convex(F0) :- face(F0).
clause(q1164, (face(F0)), ex_parallel__side_convex(F0)).
% side(F0, convex) ; surface(F0, cylinder) ; surface(F0, plane) :- face(F0).
clause(q1165, (face(F0)), (side(F0, convex) ; surface(F0, cylinder) ; surface(F0, plane))).
% surface(F0, cylinder) ; surface(F0, plane) ; surface(F0, torus) :- face(F0).
clause(q1166, (face(F0)), (surface(F0, cylinder) ; surface(F0, plane) ; surface(F0, torus))).
% convexity(E0, concave) ; convexity(E0, convex) ; curve(E0, circle) :- edge(E0).
clause(q1167, (edge(E0)), (convexity(E0, concave) ; convexity(E0, convex) ; curve(E0, circle))).
% ex_adjacent__convexity_convex(F0) :- face(F0), surface(F0, cylinder).
clause(q1168, (face(F0), surface(F0, cylinder)), ex_adjacent__convexity_convex(F0)).
% ex_adjacent__convexity_convex(F0) :- face(F0), side(F0, convex).
clause(q1169, (face(F0), side(F0, convex)), ex_adjacent__convexity_convex(F0)).
% ex_coaxial__side_convex(F0) :- face(F0), side(F0, convex).
clause(q1170, (face(F0), side(F0, convex)), ex_coaxial__side_convex(F0)).
% surface(F0, cylinder) ; surface(F0, torus) :- face(F0), side(F0, convex).
clause(q1171, (face(F0), side(F0, convex)), (surface(F0, cylinder) ; surface(F0, torus))).
% ex_adjacent__convexity_convex(F0) :- face(F0), side(F0, concave).
clause(q1172, (face(F0), side(F0, concave)), ex_adjacent__convexity_convex(F0)).
% curve(E0, circle) ; side(F0, concave) ; side(F0, convex) :- face(F0), face_edge(F0, E0).
clause(q1173, (face(F0), face_edge(F0, E0)), (curve(E0, circle) ; side(F0, concave) ; side(F0, convex))).
% curve(E0, circle) ; side(F0, convex) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0).
clause(q1174, (face(F0), face_edge(F0, E0)), (curve(E0, circle) ; side(F0, convex) ; surface(F0, cylinder))).
% curve(E0, circle) ; surface(F0, cylinder) ; surface(F0, torus) :- face(F0), face_edge(F0, E0).
clause(q1175, (face(F0), face_edge(F0, E0)), (curve(E0, circle) ; surface(F0, cylinder) ; surface(F0, torus))).
% ex_adjacent__convexity_convex(F0) :- face(F0), coaxial(F0, F1).
clause(q1176, (coaxial(F0, F1), face(F0)), ex_adjacent__convexity_convex(F0)).
% ex_adjacent__surface_plane(F0) :- face(F0), coaxial(F0, F1).
clause(q1177, (coaxial(F0, F1), face(F0)), ex_adjacent__surface_plane(F0)).
% ex_coaxial__side_convex(F0) :- face(F0), coaxial(F0, F1).
clause(q1178, (coaxial(F0, F1), face(F0)), ex_coaxial__side_convex(F0)).
% side(F0, convex) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1).
clause(q1179, (coaxial(F0, F1), face(F0)), (side(F0, convex) ; surface(F0, cylinder))).
% concentric(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1).
clause(q1180, (coaxial(F0, F1), face(F0)), (concentric(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% smaller_radius(F1, F0) ; side(F1, convex) ; surface(F0, torus) :- face(F0), coaxial(F0, F1).
clause(q1181, (coaxial(F0, F1), face(F0)), (smaller_radius(F1, F0) ; side(F1, convex) ; surface(F0, torus))).
% surface(F0, cylinder) ; surface(F0, torus) :- face(F0), coaxial(F0, F1).
clause(q1182, (coaxial(F0, F1), face(F0)), (surface(F0, cylinder) ; surface(F0, torus))).
% ex_adjacent__convexity_convex(F0) :- face(F0), congruent(F0, F1).
clause(q1183, (congruent(F0, F1), face(F0)), ex_adjacent__convexity_convex(F0)).
% side(F1, concave) ; side(F0, convex) :- face(F0), congruent(F0, F1).
clause(q1184, (congruent(F0, F1), face(F0)), (side(F1, concave) ; side(F0, convex))).
% side(F1, convex) ; surface(F0, cylinder) :- face(F0), congruent(F0, F1).
clause(q1185, (congruent(F0, F1), face(F0)), (side(F1, convex) ; surface(F0, cylinder))).
% surface(F1, cylinder) ; surface(F0, torus) :- face(F0), congruent(F0, F1).
clause(q1186, (congruent(F0, F1), face(F0)), (surface(F1, cylinder) ; surface(F0, torus))).
% ex_adjacent__convexity_convex(F0) :- face(F0), same_radius(F0, F1).
clause(q1187, (face(F0), same_radius(F0, F1)), ex_adjacent__convexity_convex(F0)).
% ex_adjacent__curve_line(F0) :- face(F0), same_radius(F0, F1).
clause(q1188, (face(F0), same_radius(F0, F1)), ex_adjacent__curve_line(F0)).
% ex_adjacent__surface_plane(F0) :- face(F0), same_radius(F0, F1).
clause(q1189, (face(F0), same_radius(F0, F1)), ex_adjacent__surface_plane(F0)).
% ex_adjacent__convexity_convex(F0) :- face(F0), smaller_radius(F0, F1).
clause(q1190, (face(F0), smaller_radius(F0, F1)), ex_adjacent__convexity_convex(F0)).
% ex_adjacent__convexity_convex(F1) :- face(F0), smaller_radius(F0, F1).
clause(q1191, (face(F0), smaller_radius(F0, F1)), ex_adjacent__convexity_convex(F1)).
% ex_coaxial__side_convex(F1) :- face(F0), smaller_radius(F0, F1).
clause(q1192, (face(F0), smaller_radius(F0, F1)), ex_coaxial__side_convex(F1)).
% ex_adjacent__convexity_convex(F0) :- face(F0), same_area(F0, F1).
clause(q1193, (face(F0), same_area(F0, F1)), ex_adjacent__convexity_convex(F0)).
% side(F1, concave) ; side(F0, convex) :- face(F0), same_area(F0, F1).
clause(q1194, (face(F0), same_area(F0, F1)), (side(F1, concave) ; side(F0, convex))).
% side(F1, convex) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1).
clause(q1195, (face(F0), same_area(F0, F1)), (side(F1, convex) ; surface(F0, cylinder))).
% surface(F1, cylinder) ; surface(F0, torus) :- face(F0), same_area(F0, F1).
clause(q1196, (face(F0), same_area(F0, F1)), (surface(F1, cylinder) ; surface(F0, torus))).
% curve(E0, circle) ; side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0).
clause(q1197, (adjacent(F0, F1, E0), face(F0)), (curve(E0, circle) ; side(F0, concave) ; side(F1, concave))).
% curve(E0, circle) ; side(F0, concave) ; side(F0, convex) :- face(F0), adjacent(F0, F1, E0).
clause(q1198, (adjacent(F0, F1, E0), face(F0)), (curve(E0, circle) ; side(F0, concave) ; side(F0, convex))).
% curve(E0, circle) ; side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0).
clause(q1199, (adjacent(F0, F1, E0), face(F0)), (curve(E0, circle) ; side(F0, convex) ; side(F1, convex))).
% curve(E0, circle) ; side(F1, concave) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q1200, (adjacent(F0, F1, E0), face(F0)), (curve(E0, circle) ; side(F1, concave) ; surface(F0, cylinder))).
% curve(E0, circle) ; side(F0, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q1201, (adjacent(F0, F1, E0), face(F0)), (curve(E0, circle) ; side(F0, convex) ; surface(F0, cylinder))).
% convexity(E0, smooth) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q1202, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, smooth) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% curve(E0, circle) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q1203, (adjacent(F0, F1, E0), face(F0)), (curve(E0, circle) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% curve(E0, circle) ; surface(F0, cylinder) ; surface(F0, torus) :- face(F0), adjacent(F0, F1, E0).
clause(q1204, (adjacent(F0, F1, E0), face(F0)), (curve(E0, circle) ; surface(F0, cylinder) ; surface(F0, torus))).
% ex_adjacent_edge__surface_cylinder(E0) :- edge(E0), convexity(E0, convex).
clause(q1205, (convexity(E0, convex), edge(E0)), ex_adjacent_edge__surface_cylinder(E0)).
% ex_adjacent_edge__side_concave(E0) :- edge(E0), convexity(E0, concave).
clause(q1206, (convexity(E0, concave), edge(E0)), ex_adjacent_edge__side_concave(E0)).
% ex_adjacent_edge__side_concave(E0) :- edge(E0), curve(E0, line).
clause(q1207, (curve(E0, line), edge(E0)), ex_adjacent_edge__side_concave(E0)).
% ex_adjacent_edge__side_convex(E0) :- edge(E0), curve(E0, line).
clause(q1208, (curve(E0, line), edge(E0)), ex_adjacent_edge__side_convex(E0)).
% ex_adjacent_edge__surface_cylinder(E0) :- edge(E0), curve(E0, line).
clause(q1209, (curve(E0, line), edge(E0)), ex_adjacent_edge__surface_cylinder(E0)).
% convexity(E1, concave) ; convexity(E1, convex) ; curve(E0, circle) :- edge(E0), equal_length(E0, E1).
clause(q1210, (edge(E0), equal_length(E0, E1)), (convexity(E1, concave) ; convexity(E1, convex) ; curve(E0, circle))).
% ex_adjacent__convexity_convex(F1) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q1211, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), ex_adjacent__convexity_convex(F1)).
% convexity(E0, convex) ; convexity(E0, smooth) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q1212, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (convexity(E0, convex) ; convexity(E0, smooth) ; side(F1, concave))).
% convexity(E0, concave) ; convexity(E0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q1213, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (convexity(E0, concave) ; convexity(E0, convex) ; side(F1, convex))).
% convexity(E0, smooth) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q1214, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (convexity(E0, smooth) ; surface(F1, cylinder))).
% side(F1, convex) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q1215, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (side(F1, convex) ; surface(F1, cylinder))).
% convexity(E0, concave) ; convexity(E0, convex) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q1216, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (convexity(E0, concave) ; convexity(E0, convex) ; surface(F1, torus))).
% convexity(E0, convex) ; side(F1, concave) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q1217, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (convexity(E0, convex) ; side(F1, concave) ; surface(F1, torus))).
% surface(F1, cylinder) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q1218, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (surface(F1, cylinder) ; surface(F1, torus))).
% ex_adjacent__curve_line(F0) :- face(F0), side(F0, convex), surface(F0, cylinder).
clause(q1219, (face(F0), side(F0, convex), surface(F0, cylinder)), ex_adjacent__curve_line(F0)).
% ex_congruent__side_convex(F0) :- face(F0), side(F0, convex), surface(F0, cylinder).
clause(q1220, (face(F0), side(F0, convex), surface(F0, cylinder)), ex_congruent__side_convex(F0)).
% ex_smaller_radius_inv__side_concave(F0) :- face(F0), side(F0, convex), surface(F0, cylinder).
clause(q1221, (face(F0), side(F0, convex), surface(F0, cylinder)), ex_smaller_radius_inv__side_concave(F0)).
% convexity(E0, convex) ; convexity(E0, smooth) ; side(F0, concave) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
clause(q1222, (face(F0), face_edge(F0, E0), surface(F0, cylinder)), (convexity(E0, convex) ; convexity(E0, smooth) ; side(F0, concave))).
% convexity(E0, convex) ; curve(E0, circle) ; side(F0, concave) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
clause(q1223, (face(F0), face_edge(F0, E0), surface(F0, cylinder)), (convexity(E0, convex) ; curve(E0, circle) ; side(F0, concave))).
% curve(E0, circle) ; curve(E0, line) ; side(F0, concave) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
clause(q1224, (face(F0), face_edge(F0, E0), surface(F0, cylinder)), (curve(E0, circle) ; curve(E0, line) ; side(F0, concave))).
% ex_smaller_radius_inv__side_concave(F0) :- face(F0), coaxial(F0, F1), surface(F0, cylinder).
clause(q1225, (coaxial(F0, F1), face(F0), surface(F0, cylinder)), ex_smaller_radius_inv__side_concave(F0)).
% smaller_radius(F1, F0) ; side(F1, convex) :- face(F0), coaxial(F0, F1), surface(F0, cylinder).
clause(q1226, (coaxial(F0, F1), face(F0), surface(F0, cylinder)), (smaller_radius(F1, F0) ; side(F1, convex))).
% coaxial(F0, F1) ; convexity(E0, concave) ; convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1227, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (coaxial(F0, F1) ; convexity(E0, concave) ; convexity(E0, convex))).
% coaxial(F0, F1) ; convexity(E0, convex) ; side(F0, concave) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1228, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (coaxial(F0, F1) ; convexity(E0, convex) ; side(F0, concave))).
% convexity(E0, convex) ; convexity(E0, smooth) ; side(F0, concave) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1229, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, convex) ; convexity(E0, smooth) ; side(F0, concave))).
% smaller_radius(F1, F0) ; curve(E0, circle) ; side(F0, concave) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1230, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (smaller_radius(F1, F0) ; curve(E0, circle) ; side(F0, concave))).
% convexity(E0, convex) ; curve(E0, circle) ; side(F0, concave) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1231, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, convex) ; curve(E0, circle) ; side(F0, concave))).
% curve(E0, circle) ; curve(E0, line) ; side(F0, concave) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1232, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (curve(E0, circle) ; curve(E0, line) ; side(F0, concave))).
% convexity(E0, concave) ; convexity(E0, convex) ; side(F0, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1233, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, concave) ; convexity(E0, convex) ; side(F0, convex))).
% convexity(E0, concave) ; convexity(E0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1234, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, concave) ; convexity(E0, convex) ; side(F1, convex))).
% smaller_radius(F1, F0) ; curve(E0, circle) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1235, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (smaller_radius(F1, F0) ; curve(E0, circle) ; side(F1, convex))).
% convexity(E0, convex) ; curve(E0, circle) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1236, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, convex) ; curve(E0, circle) ; side(F1, convex))).
% curve(E0, circle) ; curve(E0, line) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1237, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (curve(E0, circle) ; curve(E0, line) ; side(F1, convex))).
% convexity(E0, convex) ; side(F0, concave) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1238, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, convex) ; side(F0, concave) ; side(F1, convex))).
% convexity(E0, convex) ; side(F1, convex) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1239, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, convex) ; side(F1, convex) ; surface(F1, plane))).
% curve(E0, line) ; side(F1, convex) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1240, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (curve(E0, line) ; side(F1, convex) ; surface(F1, plane))).
% convexity(E0, concave) ; convexity(E0, convex) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1241, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, concave) ; convexity(E0, convex) ; surface(F1, torus))).
% convexity(E0, convex) ; curve(E0, circle) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1242, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, convex) ; curve(E0, circle) ; surface(F1, torus))).
% curve(E0, circle) ; curve(E0, line) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1243, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (curve(E0, circle) ; curve(E0, line) ; surface(F1, torus))).
% convexity(E0, convex) ; side(F0, concave) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1244, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, convex) ; side(F0, concave) ; surface(F1, torus))).
% convexity(E0, convex) ; surface(F1, plane) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1245, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, convex) ; surface(F1, plane) ; surface(F1, torus))).
% curve(E0, line) ; surface(F1, plane) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1246, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (curve(E0, line) ; surface(F1, plane) ; surface(F1, torus))).
% convexity(E0, convex) ; convexity(E0, smooth) ; surface(F0, torus) :- face(F0), face_edge(F0, E0), side(F0, convex).
clause(q1247, (face(F0), face_edge(F0, E0), side(F0, convex)), (convexity(E0, convex) ; convexity(E0, smooth) ; surface(F0, torus))).
% convexity(E0, convex) ; curve(E0, circle) ; surface(F0, torus) :- face(F0), face_edge(F0, E0), side(F0, convex).
clause(q1248, (face(F0), face_edge(F0, E0), side(F0, convex)), (convexity(E0, convex) ; curve(E0, circle) ; surface(F0, torus))).
% curve(E0, circle) ; curve(E0, line) ; surface(F0, torus) :- face(F0), face_edge(F0, E0), side(F0, convex).
clause(q1249, (face(F0), face_edge(F0, E0), side(F0, convex)), (curve(E0, circle) ; curve(E0, line) ; surface(F0, torus))).
% coaxial(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, convex).
clause(q1250, (face(F0), parallel(F0, F1), side(F0, convex)), (coaxial(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane))).
% side(F1, convex) :- face(F0), congruent(F0, F1), side(F0, convex).
clause(q1251, (congruent(F0, F1), face(F0), side(F0, convex)), side(F1, convex)).
% ex_coaxial__side_concave(F1) :- face(F0), same_radius(F0, F1), side(F0, convex).
clause(q1252, (face(F0), same_radius(F0, F1), side(F0, convex)), ex_coaxial__side_concave(F1)).
% convexity(E0, convex) ; convexity(E0, smooth) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1253, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (convexity(E0, convex) ; convexity(E0, smooth) ; side(F1, concave))).
% curve(E0, circle) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1254, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (curve(E0, circle) ; side(F1, concave))).
% convexity(E0, smooth) ; side(F1, concave) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1255, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (convexity(E0, smooth) ; side(F1, concave) ; surface(F0, cylinder))).
% convexity(E0, convex) ; convexity(E0, smooth) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1256, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (convexity(E0, convex) ; convexity(E0, smooth) ; surface(F1, cylinder))).
% curve(E0, circle) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1257, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (curve(E0, circle) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1258, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% convexity(E0, smooth) ; side(F1, concave) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1259, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (convexity(E0, smooth) ; side(F1, concave) ; surface(F1, plane))).
% coaxial(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1260, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (coaxial(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane))).
% convexity(E0, smooth) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1261, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (convexity(E0, smooth) ; surface(F1, cylinder) ; surface(F1, plane))).
% coaxial(F0, F1) ; convexity(E0, convex) ; surface(F0, torus) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1262, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (coaxial(F0, F1) ; convexity(E0, convex) ; surface(F0, torus))).
% convexity(E0, convex) ; convexity(E0, smooth) ; surface(F0, torus) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1263, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (convexity(E0, convex) ; convexity(E0, smooth) ; surface(F0, torus))).
% smaller_radius(F1, F0) ; curve(E0, circle) ; surface(F0, torus) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1264, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (smaller_radius(F1, F0) ; curve(E0, circle) ; surface(F0, torus))).
% convexity(E0, convex) ; curve(E0, circle) ; surface(F0, torus) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1265, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (convexity(E0, convex) ; curve(E0, circle) ; surface(F0, torus))).
% curve(E0, circle) ; curve(E0, line) ; surface(F0, torus) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1266, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (curve(E0, circle) ; curve(E0, line) ; surface(F0, torus))).
% convexity(E0, convex) ; side(F1, convex) ; surface(F0, torus) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1267, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (convexity(E0, convex) ; side(F1, convex) ; surface(F0, torus))).
% convexity(E0, convex) ; surface(F0, torus) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1268, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (convexity(E0, convex) ; surface(F0, torus) ; surface(F1, torus))).
% convexity(E0, concave) ; convexity(E0, convex) :- face(F0), face_edge(F0, E0), side(F0, concave).
clause(q1269, (face(F0), face_edge(F0, E0), side(F0, concave)), (convexity(E0, concave) ; convexity(E0, convex))).
% ex_adjacent__convexity_concave(F0) :- face(F0), coaxial(F0, F1), side(F0, concave).
clause(q1270, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_adjacent__convexity_concave(F0)).
% ex_adjacent__side_concave(F1) :- face(F0), coaxial(F0, F1), side(F0, concave).
clause(q1271, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_adjacent__side_concave(F1)).
% ex_smaller_radius_inv__side_concave(F0) :- face(F0), coaxial(F0, F1), side(F0, concave).
clause(q1272, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_smaller_radius_inv__side_concave(F0)).
% smaller_radius(F0, F1) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), side(F0, concave).
clause(q1273, (coaxial(F0, F1), face(F0), side(F0, concave)), (smaller_radius(F0, F1) ; surface(F1, torus))).
% ex_adjacent__side_convex(F1) :- face(F0), congruent(F0, F1), side(F0, concave).
clause(q1274, (congruent(F0, F1), face(F0), side(F0, concave)), ex_adjacent__side_convex(F1)).
% ex_adjacent__curve_line(F1) :- face(F0), side(F0, concave), smaller_radius(F1, F0).
clause(q1275, (face(F0), side(F0, concave), smaller_radius(F1, F0)), ex_adjacent__curve_line(F1)).
% convexity(E0, concave) ; convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q1276, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (convexity(E0, concave) ; convexity(E0, convex))).
% curve(E0, circle) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q1277, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (curve(E0, circle) ; side(F1, convex))).
% smaller_radius(F0, F1) ; curve(E0, circle) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q1278, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (smaller_radius(F0, F1) ; curve(E0, circle) ; surface(F1, torus))).
% convexity(E0, convex) ; curve(E0, circle) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q1279, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (convexity(E0, convex) ; curve(E0, circle) ; surface(F1, torus))).
% curve(E0, circle) ; curve(E0, line) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q1280, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (curve(E0, circle) ; curve(E0, line) ; surface(F1, torus))).
% smaller_radius(F0, F1) ; surface(F1, plane) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q1281, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (smaller_radius(F0, F1) ; surface(F1, plane) ; surface(F1, torus))).
% convexity(E0, convex) ; surface(F1, plane) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q1282, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (convexity(E0, convex) ; surface(F1, plane) ; surface(F1, torus))).
% curve(E0, line) ; surface(F1, plane) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
clause(q1283, (adjacent(F0, F1, E0), face(F0), side(F0, concave)), (curve(E0, line) ; surface(F1, plane) ; surface(F1, torus))).
% side(F0, concave) ; surface(F0, plane) ; surface(F0, torus) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
clause(q1284, (convexity(E0, concave), face(F0), face_edge(F0, E0)), (side(F0, concave) ; surface(F0, plane) ; surface(F0, torus))).
% ex_adjacent__surface_cylinder(F0) :- face(F0), curve(E0, line), face_edge(F0, E0).
clause(q1285, (curve(E0, line), face(F0), face_edge(F0, E0)), ex_adjacent__surface_cylinder(F0)).
% ex_congruent__surface_cylinder(F0) :- face(F0), curve(E0, line), face_edge(F0, E0).
clause(q1286, (curve(E0, line), face(F0), face_edge(F0, E0)), ex_congruent__surface_cylinder(F0)).
% side(F0, concave) ; side(F0, convex) :- face(F0), curve(E0, line), face_edge(F0, E0).
clause(q1287, (curve(E0, line), face(F0), face_edge(F0, E0)), (side(F0, concave) ; side(F0, convex))).
% convexity(E0, smooth) ; surface(F0, cylinder) ; surface(F0, plane) :- face(F0), curve(E0, circle), face_edge(F0, E0).
clause(q1288, (curve(E0, circle), face(F0), face_edge(F0, E0)), (convexity(E0, smooth) ; surface(F0, cylinder) ; surface(F0, plane))).
% convexity(E0, concave) ; convexity(E0, convex) ; side(F0, convex) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q1289, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, concave) ; convexity(E0, convex) ; side(F0, convex))).
% convexity(E0, convex) ; curve(E0, circle) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q1290, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; curve(E0, circle) ; surface(F1, cylinder))).
% convexity(E0, convex) ; curve(E0, circle) ; surface(F0, torus) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q1291, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; curve(E0, circle) ; surface(F0, torus))).
% curve(E0, circle) ; curve(E0, line) ; surface(F0, torus) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q1292, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (curve(E0, circle) ; curve(E0, line) ; surface(F0, torus))).
% coaxial(F0, F1) ; convexity(E0, concave) ; convexity(E0, convex) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1293, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (coaxial(F0, F1) ; convexity(E0, concave) ; convexity(E0, convex))).
% same_radius(F0, F1) ; convexity(E0, convex) ; convexity(E0, smooth) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1294, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (same_radius(F0, F1) ; convexity(E0, convex) ; convexity(E0, smooth))).
% same_radius(F0, F1) ; convexity(E0, convex) ; curve(E0, circle) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1295, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (same_radius(F0, F1) ; convexity(E0, convex) ; curve(E0, circle))).
% convexity(E0, convex) ; convexity(E0, smooth) ; side(F0, concave) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1296, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; convexity(E0, smooth) ; side(F0, concave))).
% convexity(E0, convex) ; curve(E0, circle) ; side(F0, concave) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1297, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; curve(E0, circle) ; side(F0, concave))).
% convexity(E0, convex) ; convexity(E0, smooth) ; side(F1, concave) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1298, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; convexity(E0, smooth) ; side(F1, concave))).
% convexity(E0, convex) ; curve(E0, circle) ; side(F1, concave) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1299, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; curve(E0, circle) ; side(F1, concave))).
% convexity(E0, concave) ; convexity(E0, convex) ; side(F0, convex) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1300, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, concave) ; convexity(E0, convex) ; side(F0, convex))).
% convexity(E0, concave) ; convexity(E0, convex) ; side(F1, convex) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1301, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, concave) ; convexity(E0, convex) ; side(F1, convex))).
% convexity(E0, convex) ; convexity(E0, smooth) ; surface(F0, cylinder) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1302, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; convexity(E0, smooth) ; surface(F0, cylinder))).
% convexity(E0, convex) ; curve(E0, circle) ; surface(F0, cylinder) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1303, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; curve(E0, circle) ; surface(F0, cylinder))).
% convexity(E0, convex) ; convexity(E0, smooth) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1304, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; convexity(E0, smooth) ; surface(F1, cylinder))).
% convexity(E0, convex) ; curve(E0, circle) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1305, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; curve(E0, circle) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; convexity(E0, concave) ; convexity(E0, convex) :- face(F0), face_edge(F0, E0), same_radius(F0, F1).
clause(q1306, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (coaxial(F0, F1) ; convexity(E0, concave) ; convexity(E0, convex))).
% convexity(E0, convex) ; convexity(E0, smooth) ; side(F0, concave) :- face(F0), face_edge(F0, E0), same_radius(F0, F1).
clause(q1307, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (convexity(E0, convex) ; convexity(E0, smooth) ; side(F0, concave))).
% convexity(E0, convex) ; curve(E0, circle) ; side(F0, concave) :- face(F0), face_edge(F0, E0), same_radius(F0, F1).
clause(q1308, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (convexity(E0, convex) ; curve(E0, circle) ; side(F0, concave))).
% curve(E0, circle) ; curve(E0, line) ; side(F0, concave) :- face(F0), face_edge(F0, E0), same_radius(F0, F1).
clause(q1309, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (curve(E0, circle) ; curve(E0, line) ; side(F0, concave))).
% convexity(E0, convex) ; convexity(E0, smooth) ; side(F1, concave) :- face(F0), face_edge(F0, E0), same_radius(F0, F1).
clause(q1310, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (convexity(E0, convex) ; convexity(E0, smooth) ; side(F1, concave))).
% convexity(E0, convex) ; curve(E0, circle) ; side(F1, concave) :- face(F0), face_edge(F0, E0), same_radius(F0, F1).
clause(q1311, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (convexity(E0, convex) ; curve(E0, circle) ; side(F1, concave))).
% curve(E0, circle) ; curve(E0, line) ; side(F1, concave) :- face(F0), face_edge(F0, E0), same_radius(F0, F1).
clause(q1312, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (curve(E0, circle) ; curve(E0, line) ; side(F1, concave))).
% convexity(E0, concave) ; convexity(E0, convex) ; side(F0, convex) :- face(F0), face_edge(F0, E0), same_radius(F0, F1).
clause(q1313, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (convexity(E0, concave) ; convexity(E0, convex) ; side(F0, convex))).
% convexity(E0, concave) ; convexity(E0, convex) ; side(F1, convex) :- face(F0), face_edge(F0, E0), same_radius(F0, F1).
clause(q1314, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (convexity(E0, concave) ; convexity(E0, convex) ; side(F1, convex))).
% convexity(E0, concave) ; convexity(E0, convex) :- face(F0), face_edge(F0, E0), smaller_radius(F0, F1).
clause(q1315, (face(F0), face_edge(F0, E0), smaller_radius(F0, F1)), (convexity(E0, concave) ; convexity(E0, convex))).
% convexity(E0, convex) ; curve(E0, circle) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q1316, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (convexity(E0, convex) ; curve(E0, circle))).
% curve(E0, circle) ; curve(E0, line) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q1317, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (curve(E0, circle) ; curve(E0, line))).
% convexity(E0, convex) ; convexity(E0, smooth) ; side(F0, concave) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q1318, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (convexity(E0, convex) ; convexity(E0, smooth) ; side(F0, concave))).
% convexity(E0, concave) ; convexity(E0, convex) ; side(F0, convex) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q1319, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (convexity(E0, concave) ; convexity(E0, convex) ; side(F0, convex))).
% coaxial(F0, F1) ; convexity(E0, concave) ; convexity(E0, convex) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1320, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (coaxial(F0, F1) ; convexity(E0, concave) ; convexity(E0, convex))).
% same_radius(F0, F1) ; convexity(E0, convex) ; convexity(E0, smooth) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1321, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (same_radius(F0, F1) ; convexity(E0, convex) ; convexity(E0, smooth))).
% same_radius(F0, F1) ; convexity(E0, convex) ; curve(E0, circle) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1322, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (same_radius(F0, F1) ; convexity(E0, convex) ; curve(E0, circle))).
% convexity(E0, convex) ; convexity(E0, smooth) ; side(F0, concave) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1323, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, convex) ; convexity(E0, smooth) ; side(F0, concave))).
% convexity(E0, convex) ; curve(E0, circle) ; side(F0, concave) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1324, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, convex) ; curve(E0, circle) ; side(F0, concave))).
% convexity(E0, convex) ; convexity(E0, smooth) ; side(F1, concave) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1325, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, convex) ; convexity(E0, smooth) ; side(F1, concave))).
% convexity(E0, convex) ; curve(E0, circle) ; side(F1, concave) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1326, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, convex) ; curve(E0, circle) ; side(F1, concave))).
% convexity(E0, concave) ; convexity(E0, convex) ; side(F0, convex) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1327, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, concave) ; convexity(E0, convex) ; side(F0, convex))).
% convexity(E0, concave) ; convexity(E0, convex) ; side(F1, convex) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1328, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, concave) ; convexity(E0, convex) ; side(F1, convex))).
% convexity(E0, convex) ; convexity(E0, smooth) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1329, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, convex) ; convexity(E0, smooth) ; surface(F0, cylinder))).
% convexity(E0, convex) ; curve(E0, circle) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1330, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, convex) ; curve(E0, circle) ; surface(F0, cylinder))).
% convexity(E0, convex) ; convexity(E0, smooth) ; surface(F1, cylinder) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1331, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, convex) ; convexity(E0, smooth) ; surface(F1, cylinder))).
% convexity(E0, convex) ; curve(E0, circle) ; surface(F1, cylinder) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1332, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, convex) ; curve(E0, circle) ; surface(F1, cylinder))).
% curve(E1, circle) ; side(F0, concave) ; side(F0, convex) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q1333, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (curve(E1, circle) ; side(F0, concave) ; side(F0, convex))).
% curve(E1, circle) ; side(F0, convex) ; surface(F0, cylinder) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q1334, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (curve(E1, circle) ; side(F0, convex) ; surface(F0, cylinder))).
% curve(E1, circle) ; surface(F0, cylinder) ; surface(F0, torus) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q1335, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (curve(E1, circle) ; surface(F0, cylinder) ; surface(F0, torus))).
% coaxial(F1, F2) ; side(F2, convex) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q1336, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (coaxial(F1, F2) ; side(F2, convex) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q1337, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q1338, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (coaxial(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus))).
% parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q1339, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus))).
% parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q1340, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F1, convex) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q1341, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F1, convex) ; surface(F2, cylinder))).
% parallel(F1, F2) ; side(F2, convex) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q1342, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, convex) ; surface(F2, cylinder))).
% coaxial(F0, F2) ; side(F2, concave) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q1343, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F2) ; side(F2, concave) ; surface(F2, plane))).
% coaxial(F0, F2) ; surface(F2, cylinder) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q1344, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F2) ; surface(F2, cylinder) ; surface(F2, plane))).
% parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q1345, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus))).
% parallel(F1, F2) ; surface(F1, cylinder) ; surface(F2, torus) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q1346, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F1, cylinder) ; surface(F2, torus))).
% parallel(F1, F2) ; surface(F2, cylinder) ; surface(F2, torus) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q1347, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F2, cylinder) ; surface(F2, torus))).
% ex_adjacent__side_concave(F0) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1348, (coaxial(F0, F1), congruent(F0, F2), face(F0)), ex_adjacent__side_concave(F0)).
% ex_adjacent__side_concave(F2) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1349, (coaxial(F0, F1), congruent(F0, F2), face(F0)), ex_adjacent__side_concave(F2)).
% coaxial(F1, F2) ; congruent(F0, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1350, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; congruent(F0, F1))).
% congruent(F0, F1) ; parallel(F1, F2) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1351, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (congruent(F0, F1) ; parallel(F1, F2))).
% coaxial(F1, F2) ; same_area(F0, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1352, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; same_area(F0, F1))).
% parallel(F1, F2) ; same_area(F0, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1353, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (parallel(F1, F2) ; same_area(F0, F1))).
% coaxial(F1, F2) ; concentric(F0, F1) ; same_radius(F0, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1354, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; concentric(F0, F1) ; same_radius(F0, F1))).
% coaxial(F1, F2) ; concentric(F0, F2) ; same_radius(F0, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1355, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; concentric(F0, F2) ; same_radius(F0, F1))).
% concentric(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1356, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (concentric(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F1))).
% concentric(F0, F2) ; parallel(F1, F2) ; same_radius(F0, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1357, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (concentric(F0, F2) ; parallel(F1, F2) ; same_radius(F0, F1))).
% coaxial(F1, F2) ; concentric(F0, F1) ; same_radius(F0, F2) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1358, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; concentric(F0, F1) ; same_radius(F0, F2))).
% concentric(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F2) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1359, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (concentric(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F2))).
% coaxial(F1, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1360, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; side(F1, convex))).
% parallel(F1, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1361, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (parallel(F1, F2) ; side(F1, convex))).
% concentric(F0, F2) ; smaller_radius(F1, F0) ; side(F1, convex) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1362, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (concentric(F0, F2) ; smaller_radius(F1, F0) ; side(F1, convex))).
% concentric(F0, F2) ; smaller_radius(F1, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1363, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (concentric(F0, F2) ; smaller_radius(F1, F2) ; side(F1, convex))).
% coaxial(F1, F2) ; concentric(F0, F1) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1364, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; concentric(F0, F1) ; surface(F0, cylinder))).
% concentric(F0, F1) ; parallel(F1, F2) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1365, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (concentric(F0, F1) ; parallel(F1, F2) ; surface(F0, cylinder))).
% coaxial(F1, F2) ; concentric(F0, F1) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1366, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; concentric(F0, F1) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; concentric(F0, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1367, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; concentric(F0, F2) ; surface(F1, cylinder))).
% concentric(F0, F1) ; parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1368, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (concentric(F0, F1) ; parallel(F1, F2) ; surface(F1, cylinder))).
% concentric(F0, F2) ; parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1369, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (concentric(F0, F2) ; parallel(F1, F2) ; surface(F1, cylinder))).
% concentric(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1370, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (concentric(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder))).
% congruent(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1371, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (congruent(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder))).
% same_area(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1372, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (same_area(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; concentric(F0, F1) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1373, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; concentric(F0, F1) ; surface(F2, cylinder))).
% concentric(F0, F1) ; parallel(F1, F2) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1374, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (concentric(F0, F1) ; parallel(F1, F2) ; surface(F2, cylinder))).
% concentric(F0, F1) ; surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1375, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (concentric(F0, F1) ; surface(F1, cylinder) ; surface(F2, cylinder))).
% congruent(F0, F1) ; surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1376, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (congruent(F0, F1) ; surface(F1, cylinder) ; surface(F2, cylinder))).
% same_area(F0, F1) ; surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1377, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (same_area(F0, F1) ; surface(F1, cylinder) ; surface(F2, cylinder))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F0, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1378, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F0, torus))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F0, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1379, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F0, torus))).
% smaller_radius(F1, F2) ; side(F1, convex) ; surface(F0, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1380, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (smaller_radius(F1, F2) ; side(F1, convex) ; surface(F0, torus))).
% coaxial(F1, F2) ; surface(F1, cylinder) ; surface(F0, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1381, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; surface(F1, cylinder) ; surface(F0, torus))).
% parallel(F1, F2) ; surface(F1, cylinder) ; surface(F0, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1382, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (parallel(F1, F2) ; surface(F1, cylinder) ; surface(F0, torus))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1383, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F1, torus))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1384, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F1, torus))).
% coaxial(F1, F2) ; same_radius(F0, F2) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1385, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; same_radius(F0, F2) ; surface(F1, torus))).
% parallel(F1, F2) ; same_radius(F0, F2) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1386, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (parallel(F1, F2) ; same_radius(F0, F2) ; surface(F1, torus))).
% coaxial(F1, F2) ; surface(F0, cylinder) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1387, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; surface(F0, cylinder) ; surface(F1, torus))).
% parallel(F1, F2) ; surface(F0, cylinder) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1388, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (parallel(F1, F2) ; surface(F0, cylinder) ; surface(F1, torus))).
% coaxial(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1389, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus))).
% parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1390, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F2, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1391, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F2, torus))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F2, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1392, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F2, torus))).
% smaller_radius(F1, F0) ; side(F1, convex) ; surface(F2, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1393, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (smaller_radius(F1, F0) ; side(F1, convex) ; surface(F2, torus))).
% smaller_radius(F1, F2) ; side(F1, convex) ; surface(F2, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1394, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (smaller_radius(F1, F2) ; side(F1, convex) ; surface(F2, torus))).
% coaxial(F1, F2) ; surface(F1, cylinder) ; surface(F2, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1395, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; surface(F1, cylinder) ; surface(F2, torus))).
% parallel(F1, F2) ; surface(F1, cylinder) ; surface(F2, torus) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1396, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (parallel(F1, F2) ; surface(F1, cylinder) ; surface(F2, torus))).
% coaxial(F1, F2) ; congruent(F0, F1) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1397, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; congruent(F0, F1))).
% congruent(F0, F1) ; parallel(F1, F2) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1398, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2))).
% coaxial(F1, F2) ; same_area(F0, F1) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1399, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F1))).
% parallel(F1, F2) ; same_area(F0, F1) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1400, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (parallel(F1, F2) ; same_area(F0, F1))).
% coaxial(F1, F2) ; same_radius(F0, F1) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1401, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; same_radius(F0, F1))).
% parallel(F1, F2) ; same_radius(F0, F1) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1402, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1))).
% coaxial(F1, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1403, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; side(F1, convex))).
% parallel(F1, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1404, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (parallel(F1, F2) ; side(F1, convex))).
% smaller_radius(F1, F0) ; side(F1, convex) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1405, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (smaller_radius(F1, F0) ; side(F1, convex))).
% smaller_radius(F1, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1406, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (smaller_radius(F1, F2) ; side(F1, convex))).
% coaxial(F1, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1407, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1408, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F1, cylinder))).
% congruent(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1409, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (congruent(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, torus))).
% same_area(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1410, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_area(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, torus))).
% same_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1411, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, torus))).
% congruent(F0, F1) ; smaller_radius(F1, F2) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1412, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (congruent(F0, F1) ; smaller_radius(F1, F2) ; surface(F1, torus))).
% same_area(F0, F1) ; smaller_radius(F1, F2) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1413, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_area(F0, F1) ; smaller_radius(F1, F2) ; surface(F1, torus))).
% same_radius(F0, F1) ; smaller_radius(F1, F2) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1414, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F1, F2) ; surface(F1, torus))).
% congruent(F0, F1) ; side(F1, concave) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1415, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (congruent(F0, F1) ; side(F1, concave) ; surface(F1, torus))).
% same_area(F0, F1) ; side(F1, concave) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1416, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_area(F0, F1) ; side(F1, concave) ; surface(F1, torus))).
% same_radius(F0, F1) ; side(F1, concave) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1417, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F0, F1) ; side(F1, concave) ; surface(F1, torus))).
% ex_coaxial__side_concave(F2) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1418, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), ex_coaxial__side_concave(F2)).
% coaxial(F0, F2) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1419, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), coaxial(F0, F2)).
% coaxial(F1, F2) ; smaller_radius(F0, F1) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1420, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F1, F2) ; smaller_radius(F0, F1))).
% coaxial(F1, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1421, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F1, F2) ; surface(F1, cylinder))).
% smaller_radius(F0, F1) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1422, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; surface(F1, torus))).
% parallel(F1, F2) ; side(F1, concave) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q1423, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, concave))).
% coaxial(F0, F2) ; smaller_radius(F2, F1) ; side(F1, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q1424, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F0, F2) ; smaller_radius(F2, F1) ; side(F1, convex))).
% parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q1425, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (parallel(F1, F2) ; surface(F1, cylinder))).
% coaxial(F0, F2) ; smaller_radius(F2, F1) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q1426, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F0, F2) ; smaller_radius(F2, F1) ; surface(F1, torus))).
% smaller_radius(F1, F0) ; smaller_radius(F2, F1) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q1427, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F1, F0) ; smaller_radius(F2, F1) ; surface(F1, torus))).
% smaller_radius(F2, F1) ; side(F1, concave) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q1428, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F2, F1) ; side(F1, concave) ; surface(F1, torus))).
% smaller_radius(F2, F1) ; side(F0, convex) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q1429, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F2, F1) ; side(F0, convex) ; surface(F1, torus))).
% coaxial(F1, F2) ; congruent(F0, F1) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1430, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; congruent(F0, F1))).
% congruent(F0, F1) ; parallel(F1, F2) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1431, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2))).
% coaxial(F1, F2) ; same_area(F0, F1) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1432, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F1))).
% parallel(F1, F2) ; same_area(F0, F1) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1433, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; same_area(F0, F1))).
% coaxial(F1, F2) ; concentric(F0, F1) ; same_radius(F0, F1) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1434, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; concentric(F0, F1) ; same_radius(F0, F1))).
% coaxial(F1, F2) ; concentric(F0, F2) ; same_radius(F0, F1) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1435, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; concentric(F0, F2) ; same_radius(F0, F1))).
% concentric(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F1) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1436, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (concentric(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F1))).
% concentric(F0, F2) ; parallel(F1, F2) ; same_radius(F0, F1) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1437, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (concentric(F0, F2) ; parallel(F1, F2) ; same_radius(F0, F1))).
% coaxial(F1, F2) ; concentric(F0, F1) ; same_radius(F0, F2) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1438, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; concentric(F0, F1) ; same_radius(F0, F2))).
% concentric(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F2) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1439, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (concentric(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F2))).
% coaxial(F1, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1440, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; side(F1, convex))).
% parallel(F1, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1441, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; side(F1, convex))).
% concentric(F0, F2) ; smaller_radius(F1, F0) ; side(F1, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1442, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (concentric(F0, F2) ; smaller_radius(F1, F0) ; side(F1, convex))).
% concentric(F0, F2) ; smaller_radius(F1, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1443, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (concentric(F0, F2) ; smaller_radius(F1, F2) ; side(F1, convex))).
% coaxial(F1, F2) ; concentric(F0, F1) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1444, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; concentric(F0, F1) ; surface(F0, cylinder))).
% concentric(F0, F1) ; parallel(F1, F2) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1445, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (concentric(F0, F1) ; parallel(F1, F2) ; surface(F0, cylinder))).
% coaxial(F1, F2) ; concentric(F0, F1) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1446, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; concentric(F0, F1) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; concentric(F0, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1447, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; concentric(F0, F2) ; surface(F1, cylinder))).
% concentric(F0, F1) ; parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1448, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (concentric(F0, F1) ; parallel(F1, F2) ; surface(F1, cylinder))).
% concentric(F0, F2) ; parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1449, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (concentric(F0, F2) ; parallel(F1, F2) ; surface(F1, cylinder))).
% concentric(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1450, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (concentric(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder))).
% congruent(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1451, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (congruent(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder))).
% same_area(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1452, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (same_area(F0, F1) ; same_radius(F0, F2) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; concentric(F0, F1) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1453, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; concentric(F0, F1) ; surface(F2, cylinder))).
% concentric(F0, F1) ; parallel(F1, F2) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1454, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (concentric(F0, F1) ; parallel(F1, F2) ; surface(F2, cylinder))).
% concentric(F0, F1) ; surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1455, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (concentric(F0, F1) ; surface(F1, cylinder) ; surface(F2, cylinder))).
% congruent(F0, F1) ; surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1456, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (congruent(F0, F1) ; surface(F1, cylinder) ; surface(F2, cylinder))).
% same_area(F0, F1) ; surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1457, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (same_area(F0, F1) ; surface(F1, cylinder) ; surface(F2, cylinder))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F0, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1458, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F0, torus))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F0, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1459, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F0, torus))).
% smaller_radius(F1, F2) ; side(F1, convex) ; surface(F0, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1460, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (smaller_radius(F1, F2) ; side(F1, convex) ; surface(F0, torus))).
% coaxial(F1, F2) ; surface(F1, cylinder) ; surface(F0, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1461, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; surface(F1, cylinder) ; surface(F0, torus))).
% parallel(F1, F2) ; surface(F1, cylinder) ; surface(F0, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1462, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; surface(F1, cylinder) ; surface(F0, torus))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1463, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F1, torus))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1464, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F1, torus))).
% coaxial(F1, F2) ; same_radius(F0, F2) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1465, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; same_radius(F0, F2) ; surface(F1, torus))).
% parallel(F1, F2) ; same_radius(F0, F2) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1466, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; surface(F1, torus))).
% coaxial(F1, F2) ; surface(F0, cylinder) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1467, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; surface(F0, cylinder) ; surface(F1, torus))).
% parallel(F1, F2) ; surface(F0, cylinder) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1468, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; surface(F0, cylinder) ; surface(F1, torus))).
% coaxial(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1469, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus))).
% parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1470, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F2, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1471, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F2, torus))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F2, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1472, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F2, torus))).
% smaller_radius(F1, F0) ; side(F1, convex) ; surface(F2, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1473, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (smaller_radius(F1, F0) ; side(F1, convex) ; surface(F2, torus))).
% smaller_radius(F1, F2) ; side(F1, convex) ; surface(F2, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1474, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (smaller_radius(F1, F2) ; side(F1, convex) ; surface(F2, torus))).
% coaxial(F1, F2) ; surface(F1, cylinder) ; surface(F2, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1475, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; surface(F1, cylinder) ; surface(F2, torus))).
% parallel(F1, F2) ; surface(F1, cylinder) ; surface(F2, torus) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q1476, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; surface(F1, cylinder) ; surface(F2, torus))).
% coaxial(F0, F2) ; parallel(F1, F2) ; same_radius(F0, F1) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1477, (congruent(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2) ; same_radius(F0, F1))).
% concentric(F0, F2) ; parallel(F1, F2) ; same_radius(F0, F1) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1478, (congruent(F0, F1), face(F0), parallel(F0, F2)), (concentric(F0, F2) ; parallel(F1, F2) ; same_radius(F0, F1))).
% coaxial(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F2) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1479, (congruent(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F2))).
% coaxial(F0, F2) ; parallel(F1, F2) ; same_radius(F0, F2) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1480, (congruent(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2) ; same_radius(F0, F2))).
% concentric(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F2) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1481, (congruent(F0, F1), face(F0), parallel(F0, F2)), (concentric(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F2))).
% concentric(F0, F2) ; parallel(F1, F2) ; same_radius(F0, F2) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1482, (congruent(F0, F1), face(F0), parallel(F0, F2)), (concentric(F0, F2) ; parallel(F1, F2) ; same_radius(F0, F2))).
% coaxial(F0, F2) ; parallel(F1, F2) ; side(F0, concave) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1483, (congruent(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2) ; side(F0, concave))).
% coaxial(F0, F2) ; parallel(F1, F2) ; side(F1, concave) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1484, (congruent(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2) ; side(F1, concave))).
% coaxial(F0, F1) ; parallel(F1, F2) ; side(F2, concave) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1485, (congruent(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; side(F2, concave))).
% coaxial(F0, F2) ; parallel(F1, F2) ; side(F2, concave) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1486, (congruent(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2) ; side(F2, concave))).
% parallel(F1, F2) ; same_radius(F0, F2) ; side(F0, convex) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1487, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; side(F0, convex))).
% parallel(F1, F2) ; side(F2, concave) ; side(F0, convex) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1488, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; side(F0, convex))).
% parallel(F1, F2) ; same_radius(F0, F2) ; side(F1, convex) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1489, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; side(F1, convex))).
% parallel(F1, F2) ; side(F2, concave) ; side(F1, convex) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1490, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; side(F1, convex))).
% parallel(F1, F2) ; same_radius(F0, F1) ; side(F2, convex) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1491, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; side(F2, convex))).
% parallel(F1, F2) ; same_radius(F0, F2) ; side(F2, convex) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1492, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; side(F2, convex))).
% parallel(F1, F2) ; side(F0, concave) ; side(F2, convex) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1493, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F0, concave) ; side(F2, convex))).
% parallel(F1, F2) ; side(F1, concave) ; side(F2, convex) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1494, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F1, concave) ; side(F2, convex))).
% parallel(F1, F2) ; side(F2, concave) ; side(F2, convex) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1495, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; side(F2, convex))).
% coaxial(F0, F2) ; parallel(F1, F2) ; surface(F0, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1496, (congruent(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2) ; surface(F0, cylinder))).
% concentric(F0, F2) ; parallel(F1, F2) ; surface(F0, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1497, (congruent(F0, F1), face(F0), parallel(F0, F2)), (concentric(F0, F2) ; parallel(F1, F2) ; surface(F0, cylinder))).
% parallel(F1, F2) ; side(F2, convex) ; surface(F0, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1498, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, convex) ; surface(F0, cylinder))).
% coaxial(F0, F2) ; parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1499, (congruent(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2) ; surface(F1, cylinder))).
% concentric(F0, F2) ; parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1500, (congruent(F0, F1), face(F0), parallel(F0, F2)), (concentric(F0, F2) ; parallel(F1, F2) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1501, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; parallel(F1, F2) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1502, (congruent(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; surface(F2, cylinder))).
% coaxial(F0, F2) ; parallel(F1, F2) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1503, (congruent(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2) ; surface(F2, cylinder))).
% concentric(F0, F1) ; parallel(F1, F2) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1504, (congruent(F0, F1), face(F0), parallel(F0, F2)), (concentric(F0, F1) ; parallel(F1, F2) ; surface(F2, cylinder))).
% concentric(F0, F2) ; parallel(F1, F2) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1505, (congruent(F0, F1), face(F0), parallel(F0, F2)), (concentric(F0, F2) ; parallel(F1, F2) ; surface(F2, cylinder))).
% parallel(F1, F2) ; side(F0, convex) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1506, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F0, convex) ; surface(F2, cylinder))).
% parallel(F1, F2) ; side(F1, convex) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1507, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F1, convex) ; surface(F2, cylinder))).
% parallel(F1, F2) ; side(F2, convex) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1508, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, convex) ; surface(F2, cylinder))).
% parallel(F1, F2) ; same_radius(F0, F2) ; surface(F0, torus) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1509, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; surface(F0, torus))).
% parallel(F1, F2) ; surface(F2, cylinder) ; surface(F0, torus) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1510, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F2, cylinder) ; surface(F0, torus))).
% parallel(F1, F2) ; same_radius(F0, F2) ; surface(F1, torus) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1511, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; surface(F1, torus))).
% parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1512, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F2, torus) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1513, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F2, torus))).
% parallel(F1, F2) ; same_radius(F0, F2) ; surface(F2, torus) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1514, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; surface(F2, torus))).
% parallel(F1, F2) ; surface(F0, cylinder) ; surface(F2, torus) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1515, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F0, cylinder) ; surface(F2, torus))).
% parallel(F1, F2) ; surface(F1, cylinder) ; surface(F2, torus) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1516, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F1, cylinder) ; surface(F2, torus))).
% parallel(F1, F2) ; surface(F2, cylinder) ; surface(F2, torus) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1517, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F2, cylinder) ; surface(F2, torus))).
% coaxial(F0, F1) ; parallel(F1, F2) ; side(F0, concave) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q1518, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; side(F0, concave))).
% coaxial(F0, F1) ; parallel(F1, F2) ; side(F1, concave) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q1519, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; side(F1, concave))).
% coaxial(F0, F2) ; parallel(F1, F2) ; side(F1, concave) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q1520, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2) ; side(F1, concave))).
% coaxial(F0, F1) ; parallel(F1, F2) ; side(F2, concave) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q1521, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; side(F2, concave))).
% coaxial(F1, F2) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q1522, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; surface(F1, cylinder) ; surface(F1, plane))).
% parallel(F1, F2) ; side(F1, concave) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q1523, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, concave))).
% coaxial(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q1524, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane))).
% coaxial(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F1) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1525, (face(F0), parallel(F0, F1), same_area(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F1))).
% coaxial(F0, F2) ; parallel(F1, F2) ; same_radius(F0, F1) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1526, (face(F0), parallel(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2) ; same_radius(F0, F1))).
% concentric(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F1) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1527, (face(F0), parallel(F0, F1), same_area(F0, F2)), (concentric(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F1))).
% concentric(F0, F2) ; parallel(F1, F2) ; same_radius(F0, F1) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1528, (face(F0), parallel(F0, F1), same_area(F0, F2)), (concentric(F0, F2) ; parallel(F1, F2) ; same_radius(F0, F1))).
% coaxial(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F2) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1529, (face(F0), parallel(F0, F1), same_area(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F2))).
% concentric(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F2) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1530, (face(F0), parallel(F0, F1), same_area(F0, F2)), (concentric(F0, F1) ; parallel(F1, F2) ; same_radius(F0, F2))).
% coaxial(F0, F1) ; parallel(F1, F2) ; side(F0, concave) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1531, (face(F0), parallel(F0, F1), same_area(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; side(F0, concave))).
% coaxial(F0, F1) ; parallel(F1, F2) ; side(F1, concave) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1532, (face(F0), parallel(F0, F1), same_area(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; side(F1, concave))).
% coaxial(F0, F2) ; parallel(F1, F2) ; side(F1, concave) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1533, (face(F0), parallel(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2) ; side(F1, concave))).
% coaxial(F0, F1) ; parallel(F1, F2) ; side(F2, concave) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1534, (face(F0), parallel(F0, F1), same_area(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; side(F2, concave))).
% parallel(F1, F2) ; same_radius(F0, F1) ; side(F0, convex) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1535, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; side(F0, convex))).
% parallel(F1, F2) ; side(F1, concave) ; side(F0, convex) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1536, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; side(F1, concave) ; side(F0, convex))).
% parallel(F1, F2) ; same_radius(F0, F1) ; side(F1, convex) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1537, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; side(F1, convex))).
% parallel(F1, F2) ; same_radius(F0, F2) ; side(F1, convex) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1538, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; side(F1, convex))).
% parallel(F1, F2) ; side(F0, concave) ; side(F1, convex) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1539, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; side(F0, concave) ; side(F1, convex))).
% parallel(F1, F2) ; side(F1, concave) ; side(F1, convex) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1540, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; side(F1, concave) ; side(F1, convex))).
% parallel(F1, F2) ; side(F2, concave) ; side(F1, convex) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1541, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; side(F2, concave) ; side(F1, convex))).
% parallel(F1, F2) ; same_radius(F0, F1) ; side(F2, convex) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1542, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; side(F2, convex))).
% parallel(F1, F2) ; side(F1, concave) ; side(F2, convex) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1543, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; side(F1, concave) ; side(F2, convex))).
% coaxial(F0, F1) ; parallel(F1, F2) ; surface(F0, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1544, (face(F0), parallel(F0, F1), same_area(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; surface(F0, cylinder))).
% concentric(F0, F1) ; parallel(F1, F2) ; surface(F0, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1545, (face(F0), parallel(F0, F1), same_area(F0, F2)), (concentric(F0, F1) ; parallel(F1, F2) ; surface(F0, cylinder))).
% parallel(F1, F2) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1546, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; side(F1, convex) ; surface(F0, cylinder))).
% coaxial(F0, F1) ; parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1547, (face(F0), parallel(F0, F1), same_area(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; surface(F1, cylinder))).
% coaxial(F0, F2) ; parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1548, (face(F0), parallel(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2) ; surface(F1, cylinder))).
% concentric(F0, F1) ; parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1549, (face(F0), parallel(F0, F1), same_area(F0, F2)), (concentric(F0, F1) ; parallel(F1, F2) ; surface(F1, cylinder))).
% concentric(F0, F2) ; parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1550, (face(F0), parallel(F0, F1), same_area(F0, F2)), (concentric(F0, F2) ; parallel(F1, F2) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F0, convex) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1551, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; side(F0, convex) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F1, convex) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1552, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; side(F1, convex) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1553, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; parallel(F1, F2) ; surface(F2, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1554, (face(F0), parallel(F0, F1), same_area(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; surface(F2, cylinder))).
% concentric(F0, F1) ; parallel(F1, F2) ; surface(F2, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1555, (face(F0), parallel(F0, F1), same_area(F0, F2)), (concentric(F0, F1) ; parallel(F1, F2) ; surface(F2, cylinder))).
% parallel(F1, F2) ; side(F1, convex) ; surface(F2, cylinder) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1556, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; side(F1, convex) ; surface(F2, cylinder))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F0, torus) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1557, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F0, torus))).
% parallel(F1, F2) ; surface(F1, cylinder) ; surface(F0, torus) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1558, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; surface(F1, cylinder) ; surface(F0, torus))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F1, torus) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1559, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F1, torus))).
% parallel(F1, F2) ; same_radius(F0, F2) ; surface(F1, torus) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1560, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; surface(F1, torus))).
% parallel(F1, F2) ; surface(F0, cylinder) ; surface(F1, torus) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1561, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; surface(F0, cylinder) ; surface(F1, torus))).
% parallel(F1, F2) ; surface(F1, cylinder) ; surface(F1, torus) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1562, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; surface(F1, cylinder) ; surface(F1, torus))).
% parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1563, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; surface(F2, cylinder) ; surface(F1, torus))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F2, torus) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1564, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F2, torus))).
% parallel(F1, F2) ; surface(F1, cylinder) ; surface(F2, torus) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1565, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; surface(F1, cylinder) ; surface(F2, torus))).
% coaxial(F0, F2) ; same_radius(F0, F1) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1566, (congruent(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F0, F2) ; same_radius(F0, F1))).
% concentric(F0, F2) ; same_radius(F0, F1) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1567, (congruent(F0, F1), congruent(F0, F2), face(F0)), (concentric(F0, F2) ; same_radius(F0, F1))).
% coaxial(F0, F2) ; side(F1, concave) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1568, (congruent(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F0, F2) ; side(F1, concave))).
% same_radius(F0, F2) ; side(F1, convex) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1569, (congruent(F0, F1), congruent(F0, F2), face(F0)), (same_radius(F0, F2) ; side(F1, convex))).
% side(F2, concave) ; side(F1, convex) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1570, (congruent(F0, F1), congruent(F0, F2), face(F0)), (side(F2, concave) ; side(F1, convex))).
% coaxial(F0, F2) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1571, (congruent(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F0, F2) ; surface(F1, cylinder))).
% concentric(F0, F2) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1572, (congruent(F0, F1), congruent(F0, F2), face(F0)), (concentric(F0, F2) ; surface(F1, cylinder))).
% side(F2, convex) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1573, (congruent(F0, F1), congruent(F0, F2), face(F0)), (side(F2, convex) ; surface(F1, cylinder))).
% same_radius(F0, F2) ; surface(F1, torus) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1574, (congruent(F0, F1), congruent(F0, F2), face(F0)), (same_radius(F0, F2) ; surface(F1, torus))).
% surface(F2, cylinder) ; surface(F1, torus) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1575, (congruent(F0, F1), congruent(F0, F2), face(F0)), (surface(F2, cylinder) ; surface(F1, torus))).
% coaxial(F0, F2) ; side(F1, concave) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q1576, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F0, F2) ; side(F1, concave))).
% coaxial(F0, F1) ; side(F2, concave) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q1577, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F0, F1) ; side(F2, concave))).
% ex_same_radius__surface_cylinder(F0) :- face(F0), congruent(F0, F1), smaller_radius(F2, F0).
clause(q1578, (congruent(F0, F1), face(F0), smaller_radius(F2, F0)), ex_same_radius__surface_cylinder(F0)).
% ex_smaller_radius_inv__surface_cylinder(F1) :- face(F0), congruent(F0, F1), smaller_radius(F2, F0).
clause(q1579, (congruent(F0, F1), face(F0), smaller_radius(F2, F0)), ex_smaller_radius_inv__surface_cylinder(F1)).
% smaller_radius(F2, F1) :- face(F0), congruent(F0, F1), smaller_radius(F2, F0).
clause(q1580, (congruent(F0, F1), face(F0), smaller_radius(F2, F0)), smaller_radius(F2, F1)).
% coaxial(F0, F2) ; same_radius(F0, F1) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1581, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; same_radius(F0, F1))).
% concentric(F0, F2) ; same_radius(F0, F1) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1582, (congruent(F0, F1), face(F0), same_area(F0, F2)), (concentric(F0, F2) ; same_radius(F0, F1))).
% coaxial(F0, F1) ; same_radius(F0, F2) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1583, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F1) ; same_radius(F0, F2))).
% concentric(F0, F1) ; same_radius(F0, F2) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1584, (congruent(F0, F1), face(F0), same_area(F0, F2)), (concentric(F0, F1) ; same_radius(F0, F2))).
% coaxial(F0, F2) ; side(F1, concave) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1585, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; side(F1, concave))).
% coaxial(F0, F1) ; side(F2, concave) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1586, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F1) ; side(F2, concave))).
% same_radius(F0, F2) ; side(F1, convex) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1587, (congruent(F0, F1), face(F0), same_area(F0, F2)), (same_radius(F0, F2) ; side(F1, convex))).
% side(F2, concave) ; side(F1, convex) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1588, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F2, concave) ; side(F1, convex))).
% same_radius(F0, F1) ; side(F2, convex) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1589, (congruent(F0, F1), face(F0), same_area(F0, F2)), (same_radius(F0, F1) ; side(F2, convex))).
% side(F1, concave) ; side(F2, convex) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1590, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F1, concave) ; side(F2, convex))).
% coaxial(F0, F2) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1591, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; surface(F1, cylinder))).
% concentric(F0, F2) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1592, (congruent(F0, F1), face(F0), same_area(F0, F2)), (concentric(F0, F2) ; surface(F1, cylinder))).
% side(F2, convex) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1593, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F2, convex) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1594, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F1) ; surface(F2, cylinder))).
% concentric(F0, F1) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1595, (congruent(F0, F1), face(F0), same_area(F0, F2)), (concentric(F0, F1) ; surface(F2, cylinder))).
% side(F1, convex) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1596, (congruent(F0, F1), face(F0), same_area(F0, F2)), (side(F1, convex) ; surface(F2, cylinder))).
% same_radius(F0, F2) ; surface(F1, torus) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1597, (congruent(F0, F1), face(F0), same_area(F0, F2)), (same_radius(F0, F2) ; surface(F1, torus))).
% surface(F2, cylinder) ; surface(F1, torus) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1598, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F2, cylinder) ; surface(F1, torus))).
% same_radius(F0, F1) ; surface(F2, torus) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1599, (congruent(F0, F1), face(F0), same_area(F0, F2)), (same_radius(F0, F1) ; surface(F2, torus))).
% surface(F1, cylinder) ; surface(F2, torus) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1600, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F1, cylinder) ; surface(F2, torus))).
% coaxial(F0, F2) ; side(F1, concave) :- face(F0), same_radius(F0, F1), same_radius(F0, F2).
clause(q1601, (face(F0), same_radius(F0, F1), same_radius(F0, F2)), (coaxial(F0, F2) ; side(F1, concave))).
% ex_smaller_radius__surface_cylinder(F1) :- face(F0), same_radius(F0, F1), smaller_radius(F0, F2).
clause(q1602, (face(F0), same_radius(F0, F1), smaller_radius(F0, F2)), ex_smaller_radius__surface_cylinder(F1)).
% ex_smaller_radius_inv__surface_cylinder(F1) :- face(F0), same_radius(F0, F1), smaller_radius(F2, F0).
clause(q1603, (face(F0), same_radius(F0, F1), smaller_radius(F2, F0)), ex_smaller_radius_inv__surface_cylinder(F1)).
% coaxial(F0, F1) :- face(F0), same_radius(F0, F1), smaller_radius(F2, F0).
clause(q1604, (face(F0), same_radius(F0, F1), smaller_radius(F2, F0)), coaxial(F0, F1)).
% smaller_radius(F2, F1) :- face(F0), same_radius(F0, F1), smaller_radius(F2, F0).
clause(q1605, (face(F0), same_radius(F0, F1), smaller_radius(F2, F0)), smaller_radius(F2, F1)).
% side(F0, convex) :- face(F0), same_radius(F0, F1), smaller_radius(F2, F0).
clause(q1606, (face(F0), same_radius(F0, F1), smaller_radius(F2, F0)), side(F0, convex)).
% coaxial(F0, F2) ; side(F1, concave) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q1607, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F0, F2) ; side(F1, concave))).
% coaxial(F0, F1) ; side(F2, concave) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q1608, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; side(F2, concave))).
% ex_smaller_radius_inv__surface_cylinder(F2) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q1609, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), ex_smaller_radius_inv__surface_cylinder(F2)).
% ex_equal_length__convexity_convex(E0) :- face(F0), adjacent(F0, F1, E0), smaller_radius(F0, F1).
clause(q1610, (adjacent(F0, F1, E0), face(F0), smaller_radius(F0, F1)), ex_equal_length__convexity_convex(E0)).
% ex_equal_length__curve_line(E0) :- face(F0), adjacent(F0, F1, E0), smaller_radius(F0, F1).
clause(q1611, (adjacent(F0, F1, E0), face(F0), smaller_radius(F0, F1)), ex_equal_length__curve_line(E0)).
% coaxial(F0, F2) ; same_radius(F0, F1) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1612, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; same_radius(F0, F1))).
% concentric(F0, F2) ; same_radius(F0, F1) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1613, (face(F0), same_area(F0, F1), same_area(F0, F2)), (concentric(F0, F2) ; same_radius(F0, F1))).
% coaxial(F0, F2) ; side(F1, concave) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1614, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; side(F1, concave))).
% same_radius(F0, F2) ; side(F1, convex) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1615, (face(F0), same_area(F0, F1), same_area(F0, F2)), (same_radius(F0, F2) ; side(F1, convex))).
% side(F2, concave) ; side(F1, convex) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1616, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F2, concave) ; side(F1, convex))).
% coaxial(F0, F2) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1617, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; surface(F1, cylinder))).
% concentric(F0, F2) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1618, (face(F0), same_area(F0, F1), same_area(F0, F2)), (concentric(F0, F2) ; surface(F1, cylinder))).
% side(F2, convex) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1619, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F2, convex) ; surface(F1, cylinder))).
% same_radius(F0, F2) ; surface(F1, torus) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1620, (face(F0), same_area(F0, F1), same_area(F0, F2)), (same_radius(F0, F2) ; surface(F1, torus))).
% surface(F2, cylinder) ; surface(F1, torus) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1621, (face(F0), same_area(F0, F1), same_area(F0, F2)), (surface(F2, cylinder) ; surface(F1, torus))).
% side(F1, concave) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), convexity(E0, convex).
clause(q1622, (adjacent(F0, F1, E0), convexity(E0, convex), face(F0)), (side(F1, concave) ; side(F1, convex) ; surface(F0, cylinder))).
% surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), convexity(E0, convex).
clause(q1623, (adjacent(F0, F1, E0), convexity(E0, convex), face(F0)), (surface(F0, cylinder) ; surface(F1, cylinder))).
% side(F1, concave) ; surface(F0, cylinder) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), convexity(E0, convex).
clause(q1624, (adjacent(F0, F1, E0), convexity(E0, convex), face(F0)), (side(F1, concave) ; surface(F0, cylinder) ; surface(F0, plane))).
% side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q1625, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (side(F0, concave) ; side(F1, concave))).
% side(F1, concave) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q1626, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (side(F1, concave) ; surface(F0, cylinder))).
% curve(E0, circle) ; side(F0, concave) ; surface(F0, torus) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q1627, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (curve(E0, circle) ; side(F0, concave) ; surface(F0, torus))).
% curve(E0, circle) ; side(F1, convex) ; surface(F0, torus) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q1628, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (curve(E0, circle) ; side(F1, convex) ; surface(F0, torus))).
% side(F0, concave) ; surface(F0, plane) ; surface(F0, torus) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q1629, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (side(F0, concave) ; surface(F0, plane) ; surface(F0, torus))).
% curve(E0, circle) ; surface(F0, torus) ; surface(F1, torus) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q1630, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (curve(E0, circle) ; surface(F0, torus) ; surface(F1, torus))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) :- face(F0), adjacent(F0, F1, E0), curve(E0, line).
clause(q1631, (adjacent(F0, F1, E0), curve(E0, line), face(F0)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0))).
% smaller_radius(F1, F0) ; side(F0, concave) :- face(F0), adjacent(F0, F1, E0), curve(E0, line).
clause(q1632, (adjacent(F0, F1, E0), curve(E0, line), face(F0)), (smaller_radius(F1, F0) ; side(F0, concave))).
% side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0), curve(E0, line).
clause(q1633, (adjacent(F0, F1, E0), curve(E0, line), face(F0)), (side(F0, concave) ; side(F1, concave))).
% smaller_radius(F0, F1) ; side(F0, convex) :- face(F0), adjacent(F0, F1, E0), curve(E0, line).
clause(q1634, (adjacent(F0, F1, E0), curve(E0, line), face(F0)), (smaller_radius(F0, F1) ; side(F0, convex))).
% side(F0, concave) ; side(F0, convex) :- face(F0), adjacent(F0, F1, E0), curve(E0, line).
clause(q1635, (adjacent(F0, F1, E0), curve(E0, line), face(F0)), (side(F0, concave) ; side(F0, convex))).
% side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), curve(E0, line).
clause(q1636, (adjacent(F0, F1, E0), curve(E0, line), face(F0)), (side(F0, convex) ; side(F1, convex))).
% convexity(E0, smooth) ; surface(F0, cylinder) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle).
clause(q1637, (adjacent(F0, F1, E0), curve(E0, circle), face(F0)), (convexity(E0, smooth) ; surface(F0, cylinder) ; surface(F0, plane))).
% coaxial(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle).
clause(q1638, (adjacent(F0, F1, E0), curve(E0, circle), face(F0)), (coaxial(F0, F1) ; surface(F0, plane) ; surface(F1, plane))).
% convexity(E0, smooth) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle).
clause(q1639, (adjacent(F0, F1, E0), curve(E0, circle), face(F0)), (convexity(E0, smooth) ; surface(F0, plane) ; surface(F1, plane))).
% side(F0, convex) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle).
clause(q1640, (adjacent(F0, F1, E0), curve(E0, circle), face(F0)), (side(F0, convex) ; surface(F0, plane) ; surface(F1, plane))).
% ex_adjacent_edge__surface_plane(E0) :- edge(E0), convexity(E0, convex), curve(E0, circle).
clause(q1641, (convexity(E0, convex), curve(E0, circle), edge(E0)), ex_adjacent_edge__surface_plane(E0)).
% ex_adjacent_edge__surface_cylinder(E1) :- edge(E0), convexity(E0, convex), equal_length(E0, E1).
clause(q1642, (convexity(E0, convex), edge(E0), equal_length(E0, E1)), ex_adjacent_edge__surface_cylinder(E1)).
% ex_adjacent_edge__side_concave(E1) :- edge(E0), convexity(E0, concave), equal_length(E0, E1).
clause(q1643, (convexity(E0, concave), edge(E0), equal_length(E0, E1)), ex_adjacent_edge__side_concave(E1)).
% convexity(E1, concave) ; convexity(E1, convex) :- edge(E0), convexity(E0, concave), equal_length(E0, E1).
clause(q1644, (convexity(E0, concave), edge(E0), equal_length(E0, E1)), (convexity(E1, concave) ; convexity(E1, convex))).
% convexity(E2, concave) ; convexity(E2, convex) ; curve(E1, circle) :- edge(E0), equal_length(E0, E1), equal_length(E0, E2).
clause(q1645, (edge(E0), equal_length(E0, E1), equal_length(E0, E2)), (convexity(E2, concave) ; convexity(E2, convex) ; curve(E1, circle))).
% false :- face(F0), concentric(F0, F1), surface(F0, plane).
clause(q1646, (concentric(F0, F1), face(F0), surface(F0, plane)), false).
% false :- face(F0), congruent(F0, F1), surface(F0, plane).
clause(q1647, (congruent(F0, F1), face(F0), surface(F0, plane)), false).
% false :- face(F0), concentric(F0, F1), surface(F0, cylinder).
clause(q1648, (concentric(F0, F1), face(F0), surface(F0, cylinder)), false).
% false :- face(F0), side(F0, concave), surface(F0, torus).
clause(q1649, (face(F0), side(F0, concave), surface(F0, torus)), false).
% false :- face(F0), same_radius(F0, F1), surface(F0, torus).
clause(q1650, (face(F0), same_radius(F0, F1), surface(F0, torus)), false).
% false :- face(F0), smaller_radius(F1, F0), surface(F0, torus).
clause(q1651, (face(F0), smaller_radius(F1, F0), surface(F0, torus)), false).
% false :- face(F0), concentric(F0, F1), side(F0, concave).
clause(q1652, (concentric(F0, F1), face(F0), side(F0, concave)), false).
% false :- face(F0), adjacent(F0, F1, E0), concentric(F0, F1).
clause(q1653, (adjacent(F0, F1, E0), concentric(F0, F1), face(F0)), false).
% false :- edge(E0), convexity(E0, smooth), curve(E0, line).
clause(q1654, (convexity(E0, smooth), curve(E0, line), edge(E0)), false).
% parallel(F0, F1) ; perpendicular(F0, F1) :- face(F0), congruent(F0, F1).
clause(q1655, (congruent(F0, F1), face(F0)), (parallel(F0, F1) ; perpendicular(F0, F1))).
% parallel(F0, F1) ; perpendicular(F0, F1) :- face(F0), same_area(F0, F1).
clause(q1656, (face(F0), same_area(F0, F1)), (parallel(F0, F1) ; perpendicular(F0, F1))).
% parallel(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q1657, (adjacent(F0, F1, E0), face(F0)), (parallel(F0, F1) ; surface(F0, plane) ; surface(F1, plane))).
% parallel(F0, F1) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1658, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (parallel(F0, F1) ; surface(F1, plane))).
% congruent(F0, F2) ; parallel(F1, F2) ; perpendicular(F0, F1) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1659, (congruent(F0, F1), face(F0), parallel(F0, F2)), (congruent(F0, F2) ; parallel(F1, F2) ; perpendicular(F0, F1))).
% parallel(F0, F1) ; perpendicular(F1, F2) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1660, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F0, F1) ; perpendicular(F1, F2))).
% congruent(F0, F2) ; parallel(F1, F2) ; perpendicular(F1, F2) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1661, (congruent(F0, F1), face(F0), parallel(F0, F2)), (congruent(F0, F2) ; parallel(F1, F2) ; perpendicular(F1, F2))).
% parallel(F1, F2) ; perpendicular(F0, F1) ; same_area(F0, F2) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1662, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; perpendicular(F0, F1) ; same_area(F0, F2))).
% parallel(F1, F2) ; perpendicular(F1, F2) ; same_area(F0, F2) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1663, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; perpendicular(F1, F2) ; same_area(F0, F2))).
% congruent(F0, F1) ; parallel(F1, F2) ; perpendicular(F0, F2) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1664, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2) ; perpendicular(F0, F2))).
% parallel(F0, F2) ; perpendicular(F1, F2) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1665, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F0, F2) ; perpendicular(F1, F2))).
% congruent(F0, F1) ; parallel(F1, F2) ; perpendicular(F1, F2) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1666, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2) ; perpendicular(F1, F2))).
% parallel(F1, F2) ; perpendicular(F0, F2) ; same_area(F0, F1) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1667, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; perpendicular(F0, F2) ; same_area(F0, F1))).
% parallel(F1, F2) ; perpendicular(F1, F2) ; same_area(F0, F1) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1668, (face(F0), parallel(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; perpendicular(F1, F2) ; same_area(F0, F1))).
% congruent(F0, F2) ; parallel(F1, F2) ; perpendicular(F1, F2) :- face(F0), congruent(F0, F1), perpendicular(F0, F2).
clause(q1669, (congruent(F0, F1), face(F0), perpendicular(F0, F2)), (congruent(F0, F2) ; parallel(F1, F2) ; perpendicular(F1, F2))).
% perpendicular(F0, F1) ; perpendicular(F1, F2) :- face(F0), congruent(F0, F1), perpendicular(F0, F2).
clause(q1670, (congruent(F0, F1), face(F0), perpendicular(F0, F2)), (perpendicular(F0, F1) ; perpendicular(F1, F2))).
% parallel(F1, F2) ; perpendicular(F1, F2) ; same_area(F0, F2) :- face(F0), congruent(F0, F1), perpendicular(F0, F2).
clause(q1671, (congruent(F0, F1), face(F0), perpendicular(F0, F2)), (parallel(F1, F2) ; perpendicular(F1, F2) ; same_area(F0, F2))).
% congruent(F0, F1) ; parallel(F1, F2) ; perpendicular(F1, F2) :- face(F0), perpendicular(F0, F1), same_area(F0, F2).
clause(q1672, (face(F0), perpendicular(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2) ; perpendicular(F1, F2))).
% perpendicular(F0, F2) ; perpendicular(F1, F2) :- face(F0), perpendicular(F0, F1), same_area(F0, F2).
clause(q1673, (face(F0), perpendicular(F0, F1), same_area(F0, F2)), (perpendicular(F0, F2) ; perpendicular(F1, F2))).
% parallel(F1, F2) ; perpendicular(F1, F2) ; same_area(F0, F1) :- face(F0), perpendicular(F0, F1), same_area(F0, F2).
clause(q1674, (face(F0), perpendicular(F0, F1), same_area(F0, F2)), (parallel(F1, F2) ; perpendicular(F1, F2) ; same_area(F0, F1))).
% congruent(F1, F2) ; parallel(F0, F2) ; perpendicular(F0, F1) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1675, (congruent(F0, F1), congruent(F0, F2), face(F0)), (congruent(F1, F2) ; parallel(F0, F2) ; perpendicular(F0, F1))).
% parallel(F0, F2) ; perpendicular(F0, F1) ; perpendicular(F1, F2) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1676, (congruent(F0, F1), congruent(F0, F2), face(F0)), (parallel(F0, F2) ; perpendicular(F0, F1) ; perpendicular(F1, F2))).
% parallel(F0, F2) ; perpendicular(F0, F1) ; same_area(F1, F2) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q1677, (congruent(F0, F1), congruent(F0, F2), face(F0)), (parallel(F0, F2) ; perpendicular(F0, F1) ; same_area(F1, F2))).
% congruent(F1, F2) ; parallel(F0, F2) ; perpendicular(F0, F1) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1678, (congruent(F0, F1), face(F0), same_area(F0, F2)), (congruent(F1, F2) ; parallel(F0, F2) ; perpendicular(F0, F1))).
% congruent(F1, F2) ; parallel(F0, F1) ; perpendicular(F0, F2) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1679, (congruent(F0, F1), face(F0), same_area(F0, F2)), (congruent(F1, F2) ; parallel(F0, F1) ; perpendicular(F0, F2))).
% parallel(F0, F2) ; perpendicular(F0, F1) ; perpendicular(F1, F2) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1680, (congruent(F0, F1), face(F0), same_area(F0, F2)), (parallel(F0, F2) ; perpendicular(F0, F1) ; perpendicular(F1, F2))).
% parallel(F0, F1) ; perpendicular(F0, F2) ; perpendicular(F1, F2) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1681, (congruent(F0, F1), face(F0), same_area(F0, F2)), (parallel(F0, F1) ; perpendicular(F0, F2) ; perpendicular(F1, F2))).
% parallel(F0, F2) ; perpendicular(F0, F1) ; same_area(F1, F2) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1682, (congruent(F0, F1), face(F0), same_area(F0, F2)), (parallel(F0, F2) ; perpendicular(F0, F1) ; same_area(F1, F2))).
% parallel(F0, F1) ; perpendicular(F0, F2) ; same_area(F1, F2) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q1683, (congruent(F0, F1), face(F0), same_area(F0, F2)), (parallel(F0, F1) ; perpendicular(F0, F2) ; same_area(F1, F2))).
% congruent(F1, F2) ; parallel(F0, F2) ; perpendicular(F0, F1) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1684, (face(F0), same_area(F0, F1), same_area(F0, F2)), (congruent(F1, F2) ; parallel(F0, F2) ; perpendicular(F0, F1))).
% parallel(F0, F2) ; perpendicular(F0, F1) ; perpendicular(F1, F2) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1685, (face(F0), same_area(F0, F1), same_area(F0, F2)), (parallel(F0, F2) ; perpendicular(F0, F1) ; perpendicular(F1, F2))).
% parallel(F0, F2) ; perpendicular(F0, F1) ; same_area(F1, F2) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1686, (face(F0), same_area(F0, F1), same_area(F0, F2)), (parallel(F0, F2) ; perpendicular(F0, F1) ; same_area(F1, F2))).
% ex_congruent__side_concave(F0) :- face(F0), surface(F0, cylinder).
clause(q1687, (face(F0), surface(F0, cylinder)), ex_congruent__side_concave(F0)).
% convexity(E0, convex) ; surface(F0, plane) :- face(F0), face_edge(F0, E0).
clause(q1688, (face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; surface(F0, plane))).
% ex_adjacent__convexity_concave(F0) :- face(F0), coplanar(F0, F1).
clause(q1689, (coplanar(F0, F1), face(F0)), ex_adjacent__convexity_concave(F0)).
% ex_coplanar__surface_plane(F0) :- face(F0), coplanar(F0, F1).
clause(q1690, (coplanar(F0, F1), face(F0)), ex_coplanar__surface_plane(F0)).
% parallel(F0, F1) :- face(F0), coplanar(F0, F1).
clause(q1691, (coplanar(F0, F1), face(F0)), parallel(F0, F1)).
% surface(F0, plane) :- face(F0), coplanar(F0, F1).
clause(q1692, (coplanar(F0, F1), face(F0)), surface(F0, plane)).
% perpendicular(F0, F1) ; side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0).
clause(q1693, (adjacent(F0, F1, E0), face(F0)), (perpendicular(F0, F1) ; side(F0, concave) ; side(F1, concave))).
% perpendicular(F0, F1) ; side(F1, concave) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q1694, (adjacent(F0, F1, E0), face(F0)), (perpendicular(F0, F1) ; side(F1, concave) ; surface(F0, cylinder))).
% curve(E0, line) ; side(F1, concave) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q1695, (adjacent(F0, F1, E0), face(F0)), (curve(E0, line) ; side(F1, concave) ; surface(F0, cylinder))).
% convexity(E0, convex) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q1696, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, convex) ; surface(F0, plane))).
% ex_perpendicular__side_concave(F1) :- face(F0), congruent(F0, F1), surface(F0, plane).
clause(q1697, (congruent(F0, F1), face(F0), surface(F0, plane)), ex_perpendicular__side_concave(F1)).
% perpendicular(F0, F1) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q1698, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (perpendicular(F0, F1) ; side(F1, concave))).
% ex_adjacent__convexity_convex(F1) :- face(F0), perpendicular(F0, F1), side(F0, concave).
clause(q1699, (face(F0), perpendicular(F0, F1), side(F0, concave)), ex_adjacent__convexity_convex(F1)).
% surface(F0, plane) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
clause(q1700, (convexity(E0, concave), face(F0), face_edge(F0, E0)), surface(F0, plane)).
% same_radius(F0, F1) ; curve(E0, line) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1701, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (same_radius(F0, F1) ; curve(E0, line))).
% curve(E0, line) ; side(F0, concave) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1702, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (curve(E0, line) ; side(F0, concave))).
% curve(E0, line) ; side(F1, concave) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1703, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (curve(E0, line) ; side(F1, concave))).
% curve(E0, line) ; surface(F0, cylinder) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1704, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (curve(E0, line) ; surface(F0, cylinder))).
% curve(E0, line) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
clause(q1705, (congruent(F0, F1), face(F0), face_edge(F0, E0)), (curve(E0, line) ; surface(F1, cylinder))).
% same_radius(F0, F1) ; curve(E0, line) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1706, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (same_radius(F0, F1) ; curve(E0, line))).
% curve(E0, line) ; side(F0, concave) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1707, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (curve(E0, line) ; side(F0, concave))).
% curve(E0, line) ; side(F1, concave) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1708, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (curve(E0, line) ; side(F1, concave))).
% curve(E0, line) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1709, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (curve(E0, line) ; surface(F0, cylinder))).
% curve(E0, line) ; surface(F1, cylinder) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1710, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (curve(E0, line) ; surface(F1, cylinder))).
% coplanar(F0, F2) ; parallel(F1, F2) :- face(F0), coplanar(F0, F1), parallel(F0, F2).
clause(q1711, (coplanar(F0, F1), face(F0), parallel(F0, F2)), (coplanar(F0, F2) ; parallel(F1, F2))).
% parallel(F1, F2) ; surface(F2, plane) :- face(F0), coplanar(F0, F1), parallel(F0, F2).
clause(q1712, (coplanar(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F2, plane))).
% same_radius(F0, F1) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1713, (congruent(F0, F1), face(F0), parallel(F0, F2)), (same_radius(F0, F1) ; surface(F2, plane))).
% same_radius(F0, F2) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1714, (congruent(F0, F1), face(F0), parallel(F0, F2)), (same_radius(F0, F2) ; surface(F2, plane))).
% congruent(F0, F2) ; same_radius(F1, F2) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1715, (congruent(F0, F1), face(F0), parallel(F0, F2)), (congruent(F0, F2) ; same_radius(F1, F2) ; surface(F2, plane))).
% same_area(F0, F2) ; same_radius(F1, F2) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1716, (congruent(F0, F1), face(F0), parallel(F0, F2)), (same_area(F0, F2) ; same_radius(F1, F2) ; surface(F2, plane))).
% side(F0, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1717, (congruent(F0, F1), face(F0), parallel(F0, F2)), (side(F0, concave) ; surface(F2, plane))).
% side(F1, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1718, (congruent(F0, F1), face(F0), parallel(F0, F2)), (side(F1, concave) ; surface(F2, plane))).
% surface(F0, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1719, (congruent(F0, F1), face(F0), parallel(F0, F2)), (surface(F0, cylinder) ; surface(F2, plane))).
% surface(F1, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q1720, (congruent(F0, F1), face(F0), parallel(F0, F2)), (surface(F1, cylinder) ; surface(F2, plane))).
% same_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1721, (face(F0), parallel(F0, F1), same_area(F0, F2)), (same_radius(F0, F1) ; surface(F1, plane))).
% same_radius(F0, F2) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1722, (face(F0), parallel(F0, F1), same_area(F0, F2)), (same_radius(F0, F2) ; surface(F1, plane))).
% congruent(F0, F1) ; same_radius(F1, F2) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1723, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; same_radius(F1, F2) ; surface(F1, plane))).
% same_area(F0, F1) ; same_radius(F1, F2) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1724, (face(F0), parallel(F0, F1), same_area(F0, F2)), (same_area(F0, F1) ; same_radius(F1, F2) ; surface(F1, plane))).
% side(F0, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1725, (face(F0), parallel(F0, F1), same_area(F0, F2)), (side(F0, concave) ; surface(F1, plane))).
% side(F2, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1726, (face(F0), parallel(F0, F1), same_area(F0, F2)), (side(F2, concave) ; surface(F1, plane))).
% surface(F0, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1727, (face(F0), parallel(F0, F1), same_area(F0, F2)), (surface(F0, cylinder) ; surface(F1, plane))).
% surface(F2, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q1728, (face(F0), parallel(F0, F1), same_area(F0, F2)), (surface(F2, cylinder) ; surface(F1, plane))).
% side(F1, concave) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
clause(q1729, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), (side(F1, concave) ; surface(F0, cylinder))).
% perpendicular(F1, F2) :- face(F0), coplanar(F0, F1), perpendicular(F0, F2).
clause(q1730, (coplanar(F0, F1), face(F0), perpendicular(F0, F2)), perpendicular(F1, F2)).
% side(F1, concave) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle).
clause(q1731, (adjacent(F0, F1, E0), curve(E0, circle), face(F0)), (side(F1, concave) ; surface(F0, cylinder))).
% congruent(F0, F1) :- face(F0), coplanar(F0, F1).
clause(q1732, (coplanar(F0, F1), face(F0)), congruent(F0, F1)).
% ex_adjacent__surface_cylinder(F0) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
clause(q1733, (convexity(E0, concave), face(F0), face_edge(F0, E0)), ex_adjacent__surface_cylinder(F0)).
% ex_congruent__surface_plane(F0) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
clause(q1734, (convexity(E0, concave), face(F0), face_edge(F0, E0)), ex_congruent__surface_plane(F0)).
% congruent(F0, F2) ; parallel(F1, F2) :- face(F0), coplanar(F0, F1), parallel(F0, F2).
clause(q1735, (coplanar(F0, F1), face(F0), parallel(F0, F2)), (congruent(F0, F2) ; parallel(F1, F2))).
% parallel(F1, F2) ; same_area(F0, F2) :- face(F0), coplanar(F0, F1), parallel(F0, F2).
clause(q1736, (coplanar(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; same_area(F0, F2))).
% F1 = F2 :- face(F0), coplanar(F0, F1), coplanar(F0, F2).
clause(q1737, (coplanar(F0, F1), coplanar(F0, F2), face(F0)), F1 = F2).
% ex_coplanar__surface_plane(F1) :- face(F0), congruent(F0, F1), coplanar(F0, F2).
clause(q1738, (congruent(F0, F1), coplanar(F0, F2), face(F0)), ex_coplanar__surface_plane(F1)).
% coplanar(F0, F1) :- face(F0), congruent(F0, F1), coplanar(F0, F2).
clause(q1739, (congruent(F0, F1), coplanar(F0, F2), face(F0)), coplanar(F0, F1)).
% curve(E0, circle) ; surface(F0, cylinder) ; surface(F0, plane) :- face(F0), face_edge(F0, E0).
clause(q1740, (face(F0), face_edge(F0, E0)), (curve(E0, circle) ; surface(F0, cylinder) ; surface(F0, plane))).
% curve(E0, circle) ; surface(F0, cylinder) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q1741, (adjacent(F0, F1, E0), face(F0)), (curve(E0, circle) ; surface(F0, cylinder) ; surface(F0, plane))).
% curve(E0, circle) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q1742, (adjacent(F0, F1, E0), face(F0)), (curve(E0, circle) ; surface(F0, plane) ; surface(F1, plane))).
% curve(E0, circle) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1743, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (curve(E0, circle) ; surface(F1, plane))).
% same_radius(F0, F2) ; side(F1, convex) ; surface(F0, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1744, (face(F0), same_area(F0, F1), same_area(F0, F2)), (same_radius(F0, F2) ; side(F1, convex) ; surface(F0, plane))).
% same_radius(F0, F2) ; side(F0, convex) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1745, (face(F0), same_area(F0, F1), same_area(F0, F2)), (same_radius(F0, F2) ; side(F0, convex) ; surface(F1, plane))).
% same_radius(F0, F2) ; side(F1, convex) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1746, (face(F0), same_area(F0, F1), same_area(F0, F2)), (same_radius(F0, F2) ; side(F1, convex) ; surface(F1, plane))).
% same_radius(F0, F1) ; side(F2, convex) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1747, (face(F0), same_area(F0, F1), same_area(F0, F2)), (same_radius(F0, F1) ; side(F2, convex) ; surface(F1, plane))).
% same_radius(F0, F2) ; side(F2, convex) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q1748, (face(F0), same_area(F0, F1), same_area(F0, F2)), (same_radius(F0, F2) ; side(F2, convex) ; surface(F1, plane))).
% surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1).
clause(q1749, (face(F0), parallel(F0, F1)), (surface(F0, plane) ; surface(F1, plane))).
% ex_perpendicular__side_concave(F0) :- face(F0), coplanar(F0, F1).
clause(q1750, (coplanar(F0, F1), face(F0)), ex_perpendicular__side_concave(F0)).
% ex_adjacent__curve_line(F1) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(q1751, (face(F0), parallel(F0, F1), side(F0, concave)), ex_adjacent__curve_line(F1)).
% ex_perpendicular__side_concave(F0) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
clause(q1752, (convexity(E0, concave), face(F0), face_edge(F0, E0)), ex_perpendicular__side_concave(F0)).
% convexity(E1, convex) ; curve(E0, line) :- face(F0), face_edge(F0, E0), face_edge(F0, E1).
clause(q1753, (face(F0), face_edge(F0, E0), face_edge(F0, E1)), (convexity(E1, convex) ; curve(E0, line))).
% convexity(E0, convex) ; surface(F1, plane) :- face(F0), face_edge(F0, E0), parallel(F0, F1).
clause(q1754, (face(F0), face_edge(F0, E0), parallel(F0, F1)), (convexity(E0, convex) ; surface(F1, plane))).
% adjacent(F0, F1, E0) ; curve(E0, line) ; surface(F1, plane) :- face(F0), face_edge(F0, E0), parallel(F0, F1).
clause(q1755, (face(F0), face_edge(F0, E0), parallel(F0, F1)), (adjacent(F0, F1, E0) ; curve(E0, line) ; surface(F1, plane))).
% face_edge(F1, E0) ; curve(E0, line) ; surface(F1, plane) :- face(F0), face_edge(F0, E0), parallel(F0, F1).
clause(q1756, (face(F0), face_edge(F0, E0), parallel(F0, F1)), (face_edge(F1, E0) ; curve(E0, line) ; surface(F1, plane))).
% ex_equal_length__curve_line(E0) :- face(F0), coplanar(F0, F1), face_edge(F0, E0).
clause(q1757, (coplanar(F0, F1), face(F0), face_edge(F0, E0)), ex_equal_length__curve_line(E0)).
% convexity(E1, convex) ; surface(F0, plane) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q1758, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (convexity(E1, convex) ; surface(F0, plane))).
% congruent(F0, F2) ; side(F2, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), parallel(F0, F2).
clause(q1759, (face(F0), parallel(F0, F1), parallel(F0, F2)), (congruent(F0, F2) ; side(F2, concave) ; surface(F1, plane))).
% same_area(F0, F2) ; side(F2, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), parallel(F0, F2).
clause(q1760, (face(F0), parallel(F0, F1), parallel(F0, F2)), (same_area(F0, F2) ; side(F2, concave) ; surface(F1, plane))).
% congruent(F0, F2) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), parallel(F0, F2).
clause(q1761, (face(F0), parallel(F0, F1), parallel(F0, F2)), (congruent(F0, F2) ; surface(F2, cylinder) ; surface(F1, plane))).
% same_area(F0, F2) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), parallel(F0, F2).
clause(q1762, (face(F0), parallel(F0, F1), parallel(F0, F2)), (same_area(F0, F2) ; surface(F2, cylinder) ; surface(F1, plane))).
% ex_perpendicular__side_concave(F1) :- face(F0), congruent(F0, F1), coplanar(F0, F2).
clause(q1763, (congruent(F0, F1), coplanar(F0, F2), face(F0)), ex_perpendicular__side_concave(F1)).
% congruent(F1, F2) ; coplanar(F0, F1) :- face(F0), congruent(F0, F1), coplanar(F0, F2).
clause(q1764, (congruent(F0, F1), coplanar(F0, F2), face(F0)), (congruent(F1, F2) ; coplanar(F0, F1))).
% congruent(F1, F2) ; parallel(F0, F1) :- face(F0), congruent(F0, F1), coplanar(F0, F2).
clause(q1765, (congruent(F0, F1), coplanar(F0, F2), face(F0)), (congruent(F1, F2) ; parallel(F0, F1))).
% coplanar(F0, F1) ; parallel(F1, F2) ; perpendicular(F0, F1) :- face(F0), congruent(F0, F1), coplanar(F0, F2).
clause(q1766, (congruent(F0, F1), coplanar(F0, F2), face(F0)), (coplanar(F0, F1) ; parallel(F1, F2) ; perpendicular(F0, F1))).
% parallel(F0, F1) ; perpendicular(F1, F2) :- face(F0), congruent(F0, F1), coplanar(F0, F2).
clause(q1767, (congruent(F0, F1), coplanar(F0, F2), face(F0)), (parallel(F0, F1) ; perpendicular(F1, F2))).
% coplanar(F0, F1) ; parallel(F1, F2) ; perpendicular(F1, F2) :- face(F0), congruent(F0, F1), coplanar(F0, F2).
clause(q1768, (congruent(F0, F1), coplanar(F0, F2), face(F0)), (coplanar(F0, F1) ; parallel(F1, F2) ; perpendicular(F1, F2))).
% coplanar(F0, F1) ; same_area(F1, F2) :- face(F0), congruent(F0, F1), coplanar(F0, F2).
clause(q1769, (congruent(F0, F1), coplanar(F0, F2), face(F0)), (coplanar(F0, F1) ; same_area(F1, F2))).
% parallel(F0, F1) ; same_area(F1, F2) :- face(F0), congruent(F0, F1), coplanar(F0, F2).
clause(q1770, (congruent(F0, F1), coplanar(F0, F2), face(F0)), (parallel(F0, F1) ; same_area(F1, F2))).
% congruent(F1, F2) ; coplanar(F0, F2) :- face(F0), coplanar(F0, F1), same_area(F0, F2).
clause(q1771, (coplanar(F0, F1), face(F0), same_area(F0, F2)), (congruent(F1, F2) ; coplanar(F0, F2))).
% congruent(F1, F2) ; parallel(F0, F2) :- face(F0), coplanar(F0, F1), same_area(F0, F2).
clause(q1772, (coplanar(F0, F1), face(F0), same_area(F0, F2)), (congruent(F1, F2) ; parallel(F0, F2))).
% coplanar(F0, F2) ; parallel(F1, F2) ; perpendicular(F0, F2) :- face(F0), coplanar(F0, F1), same_area(F0, F2).
clause(q1773, (coplanar(F0, F1), face(F0), same_area(F0, F2)), (coplanar(F0, F2) ; parallel(F1, F2) ; perpendicular(F0, F2))).
% parallel(F0, F2) ; perpendicular(F1, F2) :- face(F0), coplanar(F0, F1), same_area(F0, F2).
clause(q1774, (coplanar(F0, F1), face(F0), same_area(F0, F2)), (parallel(F0, F2) ; perpendicular(F1, F2))).
% coplanar(F0, F2) ; parallel(F1, F2) ; perpendicular(F1, F2) :- face(F0), coplanar(F0, F1), same_area(F0, F2).
clause(q1775, (coplanar(F0, F1), face(F0), same_area(F0, F2)), (coplanar(F0, F2) ; parallel(F1, F2) ; perpendicular(F1, F2))).
% coplanar(F0, F2) ; same_area(F1, F2) :- face(F0), coplanar(F0, F1), same_area(F0, F2).
clause(q1776, (coplanar(F0, F1), face(F0), same_area(F0, F2)), (coplanar(F0, F2) ; same_area(F1, F2))).
% parallel(F0, F2) ; same_area(F1, F2) :- face(F0), coplanar(F0, F1), same_area(F0, F2).
clause(q1777, (coplanar(F0, F1), face(F0), same_area(F0, F2)), (parallel(F0, F2) ; same_area(F1, F2))).
% ex_parallel__surface_cone(F0) :- face(F0).
clause(q1778, (face(F0)), ex_parallel__surface_cone(F0)).
% ex_adjacent__convexity_concave(F0) :- face(F0), surface(F0, cone).
clause(q1779, (face(F0), surface(F0, cone)), ex_adjacent__convexity_concave(F0)).
% ex_adjacent__side_convex(F0) :- face(F0), surface(F0, cone).
clause(q1780, (face(F0), surface(F0, cone)), ex_adjacent__side_convex(F0)).
% ex_adjacent__surface_cone(F0) :- face(F0), surface(F0, cone).
clause(q1781, (face(F0), surface(F0, cone)), ex_adjacent__surface_cone(F0)).
% ex_adjacent__surface_cylinder(F0) :- face(F0), surface(F0, cone).
clause(q1782, (face(F0), surface(F0, cone)), ex_adjacent__surface_cylinder(F0)).
% ex_coaxial__side_convex(F0) :- face(F0), surface(F0, cone).
clause(q1783, (face(F0), surface(F0, cone)), ex_coaxial__side_convex(F0)).
% ex_coaxial__surface_cylinder(F0) :- face(F0), surface(F0, cone).
clause(q1784, (face(F0), surface(F0, cone)), ex_coaxial__surface_cylinder(F0)).
% ex_same_area__side_convex(F0) :- face(F0), surface(F0, cone).
clause(q1785, (face(F0), surface(F0, cone)), ex_same_area__side_convex(F0)).
% ex_smaller_radius_inv__side_concave(F0) :- face(F0), surface(F0, cone).
clause(q1786, (face(F0), surface(F0, cone)), ex_smaller_radius_inv__side_concave(F0)).
% side(F0, convex) :- face(F0), surface(F0, cone).
clause(q1787, (face(F0), surface(F0, cone)), side(F0, convex)).
% ex_adjacent__side_convex(F0) :- face(F0), side(F0, convex).
clause(q1788, (face(F0), side(F0, convex)), ex_adjacent__side_convex(F0)).
% ex_adjacent__surface_cone(F0) :- face(F0), side(F0, convex).
clause(q1789, (face(F0), side(F0, convex)), ex_adjacent__surface_cone(F0)).
% ex_coaxial__surface_cone(F0) :- face(F0), side(F0, convex).
clause(q1790, (face(F0), side(F0, convex)), ex_coaxial__surface_cone(F0)).
% ex_same_area__side_convex(F0) :- face(F0), side(F0, convex).
clause(q1791, (face(F0), side(F0, convex)), ex_same_area__side_convex(F0)).
% ex_smaller_radius__surface_cone(F0) :- face(F0), side(F0, concave).
clause(q1792, (face(F0), side(F0, concave)), ex_smaller_radius__surface_cone(F0)).
% convexity(E0, convex) ; surface(F0, cone) :- face(F0), face_edge(F0, E0).
clause(q1793, (face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; surface(F0, cone))).
% ex_coaxial__surface_cone(F0) :- face(F0), coaxial(F0, F1).
clause(q1794, (coaxial(F0, F1), face(F0)), ex_coaxial__surface_cone(F0)).
% same_radius(F0, F1) ; smaller_radius(F0, F1) ; smaller_radius(F1, F0) :- face(F0), coaxial(F0, F1).
clause(q1795, (coaxial(F0, F1), face(F0)), (same_radius(F0, F1) ; smaller_radius(F0, F1) ; smaller_radius(F1, F0))).
% smaller_radius(F0, F1) ; side(F0, convex) :- face(F0), coaxial(F0, F1).
clause(q1796, (coaxial(F0, F1), face(F0)), (smaller_radius(F0, F1) ; side(F0, convex))).
% side(F1, convex) ; surface(F0, cylinder) :- face(F0), same_radius(F0, F1).
clause(q1797, (face(F0), same_radius(F0, F1)), (side(F1, convex) ; surface(F0, cylinder))).
% surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), same_radius(F0, F1).
clause(q1798, (face(F0), same_radius(F0, F1)), (surface(F0, cylinder) ; surface(F1, cylinder))).
% ex_smaller_radius__surface_cone(F0) :- face(F0), smaller_radius(F0, F1).
clause(q1799, (face(F0), smaller_radius(F0, F1)), ex_smaller_radius__surface_cone(F0)).
% side(F0, concave) ; surface(F0, cone) :- face(F0), smaller_radius(F0, F1).
clause(q1800, (face(F0), smaller_radius(F0, F1)), (side(F0, concave) ; surface(F0, cone))).
% coaxial(F0, F1) ; surface(F0, cylinder) :- face(F0), smaller_radius(F0, F1).
clause(q1801, (face(F0), smaller_radius(F0, F1)), (coaxial(F0, F1) ; surface(F0, cylinder))).
% side(F0, convex) ; surface(F0, cylinder) :- face(F0), smaller_radius(F0, F1).
clause(q1802, (face(F0), smaller_radius(F0, F1)), (side(F0, convex) ; surface(F0, cylinder))).
% side(F1, convex) ; surface(F0, cylinder) :- face(F0), smaller_radius(F0, F1).
clause(q1803, (face(F0), smaller_radius(F0, F1)), (side(F1, convex) ; surface(F0, cylinder))).
% same_area(F0, F1) ; side(F0, concave) ; surface(F1, cylinder) :- face(F0), smaller_radius(F0, F1).
clause(q1804, (face(F0), smaller_radius(F0, F1)), (same_area(F0, F1) ; side(F0, concave) ; surface(F1, cylinder))).
% side(F1, convex) ; surface(F1, cylinder) :- face(F0), smaller_radius(F0, F1).
clause(q1805, (face(F0), smaller_radius(F0, F1)), (side(F1, convex) ; surface(F1, cylinder))).
% surface(F1, cone) ; surface(F1, cylinder) :- face(F0), smaller_radius(F0, F1).
clause(q1806, (face(F0), smaller_radius(F0, F1)), (surface(F1, cone) ; surface(F1, cylinder))).
% same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), smaller_radius(F0, F1).
clause(q1807, (face(F0), smaller_radius(F0, F1)), (same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0).
clause(q1808, (adjacent(F0, F1, E0), face(F0)), (coaxial(F0, F1) ; convexity(E0, convex))).
% same_area(F0, F1) ; convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0).
clause(q1809, (adjacent(F0, F1, E0), face(F0)), (same_area(F0, F1) ; convexity(E0, convex))).
% convexity(E0, convex) ; surface(F0, cone) :- face(F0), adjacent(F0, F1, E0).
clause(q1810, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, convex) ; surface(F0, cone))).
% coaxial(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q1811, (adjacent(F0, F1, E0), face(F0)), (coaxial(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q1812, (adjacent(F0, F1, E0), face(F0)), (same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% convexity(E0, concave) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q1813, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, concave) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% side(F0, convex) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q1814, (adjacent(F0, F1, E0), face(F0)), (side(F0, convex) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% surface(F0, cone) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
clause(q1815, (adjacent(F0, F1, E0), face(F0)), (surface(F0, cone) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; surface(F0, cylinder) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q1816, (adjacent(F0, F1, E0), face(F0)), (coaxial(F0, F1) ; surface(F0, cylinder) ; surface(F0, plane))).
% side(F1, convex) ; surface(F0, cylinder) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q1817, (adjacent(F0, F1, E0), face(F0)), (side(F1, convex) ; surface(F0, cylinder) ; surface(F0, plane))).
% ex_adjacent_edge__surface_cone(E0) :- edge(E0), convexity(E0, concave).
clause(q1818, (convexity(E0, concave), edge(E0)), ex_adjacent_edge__surface_cone(E0)).
% ex_adjacent_edge__surface_cylinder(E0) :- edge(E0), equal_length(E0, E1).
clause(q1819, (edge(E0), equal_length(E0, E1)), ex_adjacent_edge__surface_cylinder(E0)).
% congruent(F0, F1) ; side(F1, convex) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), surface(F0, plane).
clause(q1820, (face(F0), parallel(F0, F1), surface(F0, plane)), (congruent(F0, F1) ; side(F1, convex) ; surface(F1, cylinder))).
% same_area(F0, F1) ; side(F1, convex) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), surface(F0, plane).
clause(q1821, (face(F0), parallel(F0, F1), surface(F0, plane)), (same_area(F0, F1) ; side(F1, convex) ; surface(F1, cylinder))).
% ex_smaller_radius_inv__side_convex(F0) :- face(F0), side(F0, convex), surface(F0, cylinder).
clause(q1822, (face(F0), side(F0, convex), surface(F0, cylinder)), ex_smaller_radius_inv__side_convex(F0)).
% ex_smaller_radius_inv__surface_cone(F0) :- face(F0), side(F0, convex), surface(F0, cylinder).
clause(q1823, (face(F0), side(F0, convex), surface(F0, cylinder)), ex_smaller_radius_inv__surface_cone(F0)).
% ex_equal_length__convexity_convex(E0) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
clause(q1824, (face(F0), face_edge(F0, E0), surface(F0, cylinder)), ex_equal_length__convexity_convex(E0)).
% same_radius(F0, F1) ; smaller_radius(F1, F0) ; side(F0, concave) :- face(F0), coaxial(F0, F1), surface(F0, cylinder).
clause(q1825, (coaxial(F0, F1), face(F0), surface(F0, cylinder)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; side(F0, concave))).
% side(F0, concave) :- face(F0), smaller_radius(F0, F1), surface(F0, cylinder).
clause(q1826, (face(F0), smaller_radius(F0, F1), surface(F0, cylinder)), side(F0, concave)).
% same_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q1827, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% ex_adjacent_edge__surface_cone(E0) :- face(F0), face_edge(F0, E0), surface(F0, cone).
clause(q1828, (face(F0), face_edge(F0, E0), surface(F0, cone)), ex_adjacent_edge__surface_cone(E0)).
% same_area(F0, F1) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), surface(F0, cone).
clause(q1829, (coaxial(F0, F1), face(F0), surface(F0, cone)), (same_area(F0, F1) ; surface(F1, cylinder))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), surface(F0, cone).
clause(q1830, (coaxial(F0, F1), face(F0), surface(F0, cone)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cone).
clause(q1831, (face(F0), parallel(F0, F1), surface(F0, cone)), (coaxial(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cone).
clause(q1832, (face(F0), parallel(F0, F1), surface(F0, cone)), (coaxial(F0, F1) ; side(F1, concave) ; surface(F1, plane))).
% smaller_radius(F1, F0) ; side(F1, convex) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cone).
clause(q1833, (face(F0), parallel(F0, F1), surface(F0, cone)), (smaller_radius(F1, F0) ; side(F1, convex) ; surface(F1, plane))).
% coaxial(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cone).
clause(q1834, (face(F0), parallel(F0, F1), surface(F0, cone)), (coaxial(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane))).
% same_area(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cone).
clause(q1835, (face(F0), parallel(F0, F1), surface(F0, cone)), (same_area(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane))).
% ex_coaxial__surface_cone(F1) :- face(F0), same_radius(F0, F1), surface(F0, cone).
clause(q1836, (face(F0), same_radius(F0, F1), surface(F0, cone)), ex_coaxial__surface_cone(F1)).
% ex_same_area__surface_cylinder(F1) :- face(F0), same_radius(F0, F1), surface(F0, cone).
clause(q1837, (face(F0), same_radius(F0, F1), surface(F0, cone)), ex_same_area__surface_cylinder(F1)).
% same_area(F0, F1) ; surface(F1, cylinder) :- face(F0), smaller_radius(F0, F1), surface(F0, cone).
clause(q1838, (face(F0), smaller_radius(F0, F1), surface(F0, cone)), (same_area(F0, F1) ; surface(F1, cylinder))).
% same_area(F0, F1) ; side(F1, concave) :- face(F0), smaller_radius(F1, F0), surface(F0, cone).
clause(q1839, (face(F0), smaller_radius(F1, F0), surface(F0, cone)), (same_area(F0, F1) ; side(F1, concave))).
% same_area(F0, F1) ; surface(F1, cylinder) :- face(F0), smaller_radius(F1, F0), surface(F0, cone).
clause(q1840, (face(F0), smaller_radius(F1, F0), surface(F0, cone)), (same_area(F0, F1) ; surface(F1, cylinder))).
% ex_adjacent__surface_cylinder(F1) :- face(F0), same_area(F0, F1), surface(F0, cone).
clause(q1841, (face(F0), same_area(F0, F1), surface(F0, cone)), ex_adjacent__surface_cylinder(F1)).
% ex_coaxial__side_concave(F1) :- face(F0), same_area(F0, F1), surface(F0, cone).
clause(q1842, (face(F0), same_area(F0, F1), surface(F0, cone)), ex_coaxial__side_concave(F1)).
% ex_coaxial__surface_cone(F1) :- face(F0), same_area(F0, F1), surface(F0, cone).
clause(q1843, (face(F0), same_area(F0, F1), surface(F0, cone)), ex_coaxial__surface_cone(F1)).
% ex_coaxial__surface_cylinder(F1) :- face(F0), same_area(F0, F1), surface(F0, cone).
clause(q1844, (face(F0), same_area(F0, F1), surface(F0, cone)), ex_coaxial__surface_cylinder(F1)).
% surface(F1, cone) :- face(F0), same_area(F0, F1), surface(F0, cone).
clause(q1845, (face(F0), same_area(F0, F1), surface(F0, cone)), surface(F1, cone)).
% ex_coaxial__side_concave(F1) :- face(F0), adjacent(F0, F1, E0), surface(F0, cone).
clause(q1846, (adjacent(F0, F1, E0), face(F0), surface(F0, cone)), ex_coaxial__side_concave(F1)).
% coaxial(F0, F1) :- face(F0), adjacent(F0, F1, E0), surface(F0, cone).
clause(q1847, (adjacent(F0, F1, E0), face(F0), surface(F0, cone)), coaxial(F0, F1)).
% same_area(F0, F1) ; same_radius(F0, F1) ; smaller_radius(F0, F1) :- face(F0), adjacent(F0, F1, E0), surface(F0, cone).
clause(q1848, (adjacent(F0, F1, E0), face(F0), surface(F0, cone)), (same_area(F0, F1) ; same_radius(F0, F1) ; smaller_radius(F0, F1))).
% same_radius(F0, F1) ; smaller_radius(F0, F1) ; smaller_radius(F1, F0) :- face(F0), adjacent(F0, F1, E0), surface(F0, cone).
clause(q1849, (adjacent(F0, F1, E0), face(F0), surface(F0, cone)), (same_radius(F0, F1) ; smaller_radius(F0, F1) ; smaller_radius(F1, F0))).
% same_radius(F0, F1) ; smaller_radius(F0, F1) ; convexity(E0, concave) :- face(F0), adjacent(F0, F1, E0), surface(F0, cone).
clause(q1850, (adjacent(F0, F1, E0), face(F0), surface(F0, cone)), (same_radius(F0, F1) ; smaller_radius(F0, F1) ; convexity(E0, concave))).
% same_radius(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, cone) :- face(F0), adjacent(F0, F1, E0), surface(F0, cone).
clause(q1851, (adjacent(F0, F1, E0), face(F0), surface(F0, cone)), (same_radius(F0, F1) ; smaller_radius(F0, F1) ; surface(F1, cone))).
% same_area(F0, F1) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, cone).
clause(q1852, (adjacent(F0, F1, E0), face(F0), surface(F0, cone)), (same_area(F0, F1) ; surface(F1, cylinder))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, cone).
clause(q1853, (adjacent(F0, F1, E0), face(F0), surface(F0, cone)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, cylinder))).
% convexity(E0, concave) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, cone).
clause(q1854, (adjacent(F0, F1, E0), face(F0), surface(F0, cone)), (convexity(E0, concave) ; surface(F1, cylinder))).
% surface(F1, cone) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, cone).
clause(q1855, (adjacent(F0, F1, E0), face(F0), surface(F0, cone)), (surface(F1, cone) ; surface(F1, cylinder))).
% same_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F0, cone) :- face(F0), coaxial(F0, F1), side(F0, convex).
clause(q1856, (coaxial(F0, F1), face(F0), side(F0, convex)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F0, cone))).
% ex_adjacent__surface_plane(F1) :- face(F0), congruent(F0, F1), side(F0, convex).
clause(q1857, (congruent(F0, F1), face(F0), side(F0, convex)), ex_adjacent__surface_plane(F1)).
% ex_congruent__surface_cylinder(F1) :- face(F0), congruent(F0, F1), side(F0, convex).
clause(q1858, (congruent(F0, F1), face(F0), side(F0, convex)), ex_congruent__surface_cylinder(F1)).
% ex_adjacent__side_convex(F1) :- face(F0), same_radius(F0, F1), side(F0, convex).
clause(q1859, (face(F0), same_radius(F0, F1), side(F0, convex)), ex_adjacent__side_convex(F1)).
% ex_adjacent__surface_cone(F1) :- face(F0), same_radius(F0, F1), side(F0, convex).
clause(q1860, (face(F0), same_radius(F0, F1), side(F0, convex)), ex_adjacent__surface_cone(F1)).
% ex_smaller_radius_inv__side_convex(F1) :- face(F0), same_radius(F0, F1), side(F0, convex).
clause(q1861, (face(F0), same_radius(F0, F1), side(F0, convex)), ex_smaller_radius_inv__side_convex(F1)).
% ex_smaller_radius_inv__surface_cone(F1) :- face(F0), same_radius(F0, F1), side(F0, convex).
clause(q1862, (face(F0), same_radius(F0, F1), side(F0, convex)), ex_smaller_radius_inv__surface_cone(F1)).
% ex_adjacent__convexity_concave(F0) :- face(F0), side(F0, convex), smaller_radius(F0, F1).
clause(q1863, (face(F0), side(F0, convex), smaller_radius(F0, F1)), ex_adjacent__convexity_concave(F0)).
% same_area(F0, F1) ; surface(F1, cylinder) :- face(F0), side(F0, convex), smaller_radius(F0, F1).
clause(q1864, (face(F0), side(F0, convex), smaller_radius(F0, F1)), (same_area(F0, F1) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1865, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (coaxial(F0, F1) ; surface(F0, cylinder))).
% side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q1866, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (side(F1, convex) ; surface(F0, cylinder))).
% ex_adjacent__side_convex(F1) :- face(F0), coaxial(F0, F1), side(F0, concave).
clause(q1867, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_adjacent__side_convex(F1)).
% ex_adjacent__surface_cone(F1) :- face(F0), coaxial(F0, F1), side(F0, concave).
clause(q1868, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_adjacent__surface_cone(F1)).
% ex_same_area__side_convex(F1) :- face(F0), coaxial(F0, F1), side(F0, concave).
clause(q1869, (coaxial(F0, F1), face(F0), side(F0, concave)), ex_same_area__side_convex(F1)).
% smaller_radius(F0, F1) :- face(F0), coaxial(F0, F1), side(F0, concave).
clause(q1870, (coaxial(F0, F1), face(F0), side(F0, concave)), smaller_radius(F0, F1)).
% smaller_radius(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).
clause(q1871, (face(F0), parallel(F0, F1), side(F0, concave)), (smaller_radius(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane))).
% ex_adjacent__side_convex(F0) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
clause(q1872, (convexity(E0, concave), face(F0), face_edge(F0, E0)), ex_adjacent__side_convex(F0)).
% ex_adjacent__surface_cone(F0) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
clause(q1873, (convexity(E0, concave), face(F0), face_edge(F0, E0)), ex_adjacent__surface_cone(F0)).
% ex_coaxial__side_concave(F0) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
clause(q1874, (convexity(E0, concave), face(F0), face_edge(F0, E0)), ex_coaxial__side_concave(F0)).
% ex_same_area__surface_cone(F0) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
clause(q1875, (convexity(E0, concave), face(F0), face_edge(F0, E0)), ex_same_area__surface_cone(F0)).
% side(F1, convex) ; surface(F0, cylinder) ; surface(F0, plane) :- face(F0), face_edge(F0, E0), face_edge(F1, E0).
clause(q1876, (face(F0), face_edge(F0, E0), face_edge(F1, E0)), (side(F1, convex) ; surface(F0, cylinder) ; surface(F0, plane))).
% adjacent(F0, F1, E0) ; convexity(E0, convex) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q1877, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (adjacent(F0, F1, E0) ; convexity(E0, convex) ; surface(F1, cylinder))).
% face_edge(F1, E0) ; convexity(E0, convex) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q1878, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (face_edge(F1, E0) ; convexity(E0, convex) ; surface(F1, cylinder))).
% same_area(F0, F1) ; convexity(E0, convex) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q1879, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (same_area(F0, F1) ; convexity(E0, convex) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; convexity(E0, convex) :- face(F0), face_edge(F0, E0), same_radius(F0, F1).
clause(q1880, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (coaxial(F0, F1) ; convexity(E0, convex))).
% convexity(E0, convex) ; surface(F1, cylinder) :- face(F0), face_edge(F0, E0), same_radius(F0, F1).
clause(q1881, (face(F0), face_edge(F0, E0), same_radius(F0, F1)), (convexity(E0, convex) ; surface(F1, cylinder))).
% adjacent(F0, F1, E0) ; convexity(E0, convex) ; surface(F1, cylinder) :- face(F0), face_edge(F0, E0), smaller_radius(F0, F1).
clause(q1882, (face(F0), face_edge(F0, E0), smaller_radius(F0, F1)), (adjacent(F0, F1, E0) ; convexity(E0, convex) ; surface(F1, cylinder))).
% face_edge(F1, E0) ; convexity(E0, convex) ; surface(F1, cylinder) :- face(F0), face_edge(F0, E0), smaller_radius(F0, F1).
clause(q1883, (face(F0), face_edge(F0, E0), smaller_radius(F0, F1)), (face_edge(F1, E0) ; convexity(E0, convex) ; surface(F1, cylinder))).
% same_area(F0, F1) ; convexity(E0, convex) ; surface(F1, cylinder) :- face(F0), face_edge(F0, E0), smaller_radius(F0, F1).
clause(q1884, (face(F0), face_edge(F0, E0), smaller_radius(F0, F1)), (same_area(F0, F1) ; convexity(E0, convex) ; surface(F1, cylinder))).
% same_area(F0, F1) ; convexity(E0, convex) ; side(F1, concave) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q1885, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (same_area(F0, F1) ; convexity(E0, convex) ; side(F1, concave))).
% adjacent(F0, F1, E0) ; convexity(E0, convex) ; surface(F1, cylinder) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q1886, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (adjacent(F0, F1, E0) ; convexity(E0, convex) ; surface(F1, cylinder))).
% face_edge(F1, E0) ; convexity(E0, convex) ; surface(F1, cylinder) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q1887, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (face_edge(F1, E0) ; convexity(E0, convex) ; surface(F1, cylinder))).
% same_area(F0, F1) ; convexity(E0, convex) ; surface(F1, cylinder) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q1888, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (same_area(F0, F1) ; convexity(E0, convex) ; surface(F1, cylinder))).
% adjacent(F0, F1, E0) ; convexity(E0, convex) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1889, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (adjacent(F0, F1, E0) ; convexity(E0, convex))).
% coaxial(F0, F1) ; convexity(E0, convex) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1890, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (coaxial(F0, F1) ; convexity(E0, convex))).
% face_edge(F1, E0) ; convexity(E0, convex) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1891, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (face_edge(F1, E0) ; convexity(E0, convex))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; convexity(E0, convex) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1892, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; convexity(E0, convex))).
% convexity(E0, convex) ; side(F1, convex) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1893, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, convex) ; side(F1, convex))).
% convexity(E0, convex) ; surface(F1, cone) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
clause(q1894, (face(F0), face_edge(F0, E0), same_area(F0, F1)), (convexity(E0, convex) ; surface(F1, cone))).
% coaxial(F1, F2) ; smaller_radius(F2, F0) ; side(F1, convex) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q1895, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (coaxial(F1, F2) ; smaller_radius(F2, F0) ; side(F1, convex))).
% parallel(F1, F2) ; smaller_radius(F2, F0) ; side(F1, convex) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q1896, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (parallel(F1, F2) ; smaller_radius(F2, F0) ; side(F1, convex))).
% smaller_radius(F1, F2) ; smaller_radius(F2, F0) ; side(F1, convex) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q1897, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (smaller_radius(F1, F2) ; smaller_radius(F2, F0) ; side(F1, convex))).
% smaller_radius(F2, F1) ; side(F2, convex) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q1898, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (smaller_radius(F2, F1) ; side(F2, convex) ; surface(F1, cylinder))).
% ex_adjacent__surface_plane(F0) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1899, (coaxial(F0, F1), congruent(F0, F2), face(F0)), ex_adjacent__surface_plane(F0)).
% ex_adjacent__surface_plane(F2) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1900, (coaxial(F0, F1), congruent(F0, F2), face(F0)), ex_adjacent__surface_plane(F2)).
% coaxial(F0, F2) ; parallel(F1, F2) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1901, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F0, F2) ; parallel(F1, F2))).
% parallel(F1, F2) ; same_radius(F0, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1902, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (parallel(F1, F2) ; same_radius(F0, F1))).
% coaxial(F0, F2) ; smaller_radius(F0, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1903, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F0, F2) ; smaller_radius(F0, F1))).
% coaxial(F1, F2) ; congruent(F0, F1) ; smaller_radius(F0, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1904, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; congruent(F0, F1) ; smaller_radius(F0, F1))).
% coaxial(F1, F2) ; same_area(F0, F1) ; smaller_radius(F0, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1905, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; same_area(F0, F1) ; smaller_radius(F0, F1))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; smaller_radius(F0, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1906, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; same_radius(F0, F1) ; smaller_radius(F0, F1))).
% same_radius(F0, F1) ; smaller_radius(F0, F1) ; smaller_radius(F1, F2) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1907, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (same_radius(F0, F1) ; smaller_radius(F0, F1) ; smaller_radius(F1, F2))).
% coaxial(F0, F2) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1908, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F0, F2) ; smaller_radius(F2, F1))).
% coaxial(F1, F2) ; congruent(F0, F1) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1909, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; congruent(F0, F1) ; smaller_radius(F2, F1))).
% coaxial(F1, F2) ; same_area(F0, F1) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1910, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; same_area(F0, F1) ; smaller_radius(F2, F1))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1911, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; same_radius(F0, F1) ; smaller_radius(F2, F1))).
% same_radius(F0, F1) ; smaller_radius(F1, F0) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1912, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; smaller_radius(F2, F1))).
% same_radius(F0, F1) ; smaller_radius(F1, F2) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1913, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (same_radius(F0, F1) ; smaller_radius(F1, F2) ; smaller_radius(F2, F1))).
% coaxial(F0, F2) ; side(F0, concave) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1914, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F0, F2) ; side(F0, concave))).
% coaxial(F1, F2) ; congruent(F0, F1) ; side(F0, concave) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1915, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; congruent(F0, F1) ; side(F0, concave))).
% coaxial(F1, F2) ; same_area(F0, F1) ; side(F0, concave) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1916, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; same_area(F0, F1) ; side(F0, concave))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; side(F0, concave) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1917, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; same_radius(F0, F1) ; side(F0, concave))).
% same_radius(F0, F1) ; smaller_radius(F1, F0) ; side(F0, concave) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1918, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; side(F0, concave))).
% same_radius(F0, F1) ; smaller_radius(F1, F2) ; side(F0, concave) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1919, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (same_radius(F0, F1) ; smaller_radius(F1, F2) ; side(F0, concave))).
% coaxial(F0, F2) ; side(F2, concave) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1920, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F0, F2) ; side(F2, concave))).
% coaxial(F1, F2) ; congruent(F0, F1) ; side(F2, concave) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1921, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; congruent(F0, F1) ; side(F2, concave))).
% coaxial(F1, F2) ; same_area(F0, F1) ; side(F2, concave) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1922, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; same_area(F0, F1) ; side(F2, concave))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; side(F2, concave) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1923, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; same_radius(F0, F1) ; side(F2, concave))).
% same_radius(F0, F1) ; smaller_radius(F1, F0) ; side(F2, concave) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1924, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; side(F2, concave))).
% same_radius(F0, F1) ; smaller_radius(F1, F2) ; side(F2, concave) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1925, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (same_radius(F0, F1) ; smaller_radius(F1, F2) ; side(F2, concave))).
% parallel(F1, F2) ; side(F0, convex) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1926, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (parallel(F1, F2) ; side(F0, convex))).
% smaller_radius(F2, F1) ; side(F0, convex) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1927, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (smaller_radius(F2, F1) ; side(F0, convex))).
% side(F2, concave) ; side(F0, convex) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1928, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (side(F2, concave) ; side(F0, convex))).
% coaxial(F0, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1929, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F0, F2) ; side(F1, convex))).
% smaller_radius(F1, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1930, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (smaller_radius(F1, F2) ; side(F1, convex))).
% parallel(F1, F2) ; side(F2, convex) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1931, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (parallel(F1, F2) ; side(F2, convex))).
% smaller_radius(F0, F1) ; side(F2, convex) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1932, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (smaller_radius(F0, F1) ; side(F2, convex))).
% smaller_radius(F2, F1) ; side(F2, convex) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1933, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (smaller_radius(F2, F1) ; side(F2, convex))).
% side(F0, concave) ; side(F2, convex) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1934, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (side(F0, concave) ; side(F2, convex))).
% side(F2, concave) ; side(F2, convex) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1935, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (side(F2, concave) ; side(F2, convex))).
% side(F1, convex) ; side(F2, convex) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1936, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (side(F1, convex) ; side(F2, convex))).
% parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1937, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (parallel(F1, F2) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; smaller_radius(F0, F1) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1938, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; smaller_radius(F0, F1) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; smaller_radius(F2, F1) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1939, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; smaller_radius(F2, F1) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; side(F0, concave) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1940, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; side(F0, concave) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; side(F2, concave) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), congruent(F0, F2).
clause(q1941, (coaxial(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F1, F2) ; side(F2, concave) ; surface(F1, cylinder))).
% coaxial(F0, F2) ; parallel(F1, F2) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1942, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2))).
% coaxial(F1, F2) ; congruent(F0, F2) ; same_radius(F0, F1) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1943, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; congruent(F0, F2) ; same_radius(F0, F1))).
% coaxial(F1, F2) ; same_area(F0, F2) ; same_radius(F0, F1) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1944, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F2) ; same_radius(F0, F1))).
% coaxial(F0, F2) ; smaller_radius(F0, F1) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1945, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F0, F2) ; smaller_radius(F0, F1))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; smaller_radius(F0, F1) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1946, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; same_radius(F0, F1) ; smaller_radius(F0, F1))).
% congruent(F0, F2) ; same_radius(F0, F1) ; smaller_radius(F1, F0) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1947, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (congruent(F0, F2) ; same_radius(F0, F1) ; smaller_radius(F1, F0))).
% same_area(F0, F2) ; same_radius(F0, F1) ; smaller_radius(F1, F0) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1948, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_area(F0, F2) ; same_radius(F0, F1) ; smaller_radius(F1, F0))).
% congruent(F0, F2) ; same_radius(F0, F1) ; smaller_radius(F1, F2) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1949, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (congruent(F0, F2) ; same_radius(F0, F1) ; smaller_radius(F1, F2))).
% same_area(F0, F2) ; same_radius(F0, F1) ; smaller_radius(F1, F2) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1950, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_area(F0, F2) ; same_radius(F0, F1) ; smaller_radius(F1, F2))).
% same_radius(F0, F1) ; smaller_radius(F0, F1) ; smaller_radius(F1, F2) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1951, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F0, F1) ; smaller_radius(F1, F2))).
% coaxial(F0, F2) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1952, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F0, F2) ; smaller_radius(F2, F1))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1953, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; same_radius(F0, F1) ; smaller_radius(F2, F1))).
% same_radius(F0, F1) ; smaller_radius(F1, F0) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1954, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; smaller_radius(F2, F1))).
% same_radius(F0, F1) ; smaller_radius(F1, F2) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1955, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F1, F2) ; smaller_radius(F2, F1))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; side(F0, concave) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1956, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; same_radius(F0, F1) ; side(F0, concave))).
% same_radius(F0, F1) ; smaller_radius(F1, F0) ; side(F0, concave) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1957, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; side(F0, concave))).
% same_radius(F0, F1) ; smaller_radius(F1, F2) ; side(F0, concave) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1958, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F1, F2) ; side(F0, concave))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; side(F2, concave) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1959, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; same_radius(F0, F1) ; side(F2, concave))).
% same_radius(F0, F1) ; smaller_radius(F1, F0) ; side(F2, concave) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1960, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; side(F2, concave))).
% same_radius(F0, F1) ; smaller_radius(F1, F2) ; side(F2, concave) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1961, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F1, F2) ; side(F2, concave))).
% parallel(F1, F2) ; side(F0, convex) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1962, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (parallel(F1, F2) ; side(F0, convex))).
% smaller_radius(F2, F1) ; side(F0, convex) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1963, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (smaller_radius(F2, F1) ; side(F0, convex))).
% coaxial(F0, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1964, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F0, F2) ; side(F1, convex))).
% parallel(F1, F2) ; side(F2, convex) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1965, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (parallel(F1, F2) ; side(F2, convex))).
% smaller_radius(F0, F1) ; side(F2, convex) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1966, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (smaller_radius(F0, F1) ; side(F2, convex))).
% smaller_radius(F2, F1) ; side(F2, convex) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1967, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (smaller_radius(F2, F1) ; side(F2, convex))).
% side(F1, convex) ; side(F2, convex) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1968, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (side(F1, convex) ; side(F2, convex))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1969, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F0, cylinder))).
% same_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1970, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F0, cylinder))).
% same_radius(F0, F1) ; smaller_radius(F1, F2) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1971, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F1, F2) ; surface(F0, cylinder))).
% parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1972, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1973, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1974, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% smaller_radius(F1, F0) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1975, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (smaller_radius(F1, F0) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% smaller_radius(F1, F2) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1976, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (smaller_radius(F1, F2) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1977, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F2, cylinder))).
% same_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1978, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F2, cylinder))).
% same_radius(F0, F1) ; smaller_radius(F1, F2) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1979, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F1, F2) ; surface(F2, cylinder))).
% coaxial(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1980, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
% parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_radius(F0, F2).
clause(q1981, (coaxial(F0, F1), face(F0), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
% ex_adjacent__side_convex(F2) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1982, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), ex_adjacent__side_convex(F2)).
% ex_adjacent__surface_cone(F2) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1983, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), ex_adjacent__surface_cone(F2)).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1984, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0))).
% coaxial(F1, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1985, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F1, F2) ; side(F1, convex))).
% smaller_radius(F0, F1) ; surface(F0, cone) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1986, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; surface(F0, cone))).
% side(F1, convex) ; surface(F0, cone) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1987, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (side(F1, convex) ; surface(F0, cone))).
% smaller_radius(F0, F1) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1988, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; surface(F1, cylinder))).
% same_area(F0, F1) ; side(F0, concave) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1989, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (same_area(F0, F1) ; side(F0, concave) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1990, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1991, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% same_area(F0, F2) ; smaller_radius(F0, F1) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1992, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (same_area(F0, F2) ; smaller_radius(F0, F1) ; surface(F2, cylinder))).
% same_area(F0, F2) ; side(F1, convex) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1993, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (same_area(F0, F2) ; side(F1, convex) ; surface(F2, cylinder))).
% coaxial(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1994, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (coaxial(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
% parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
clause(q1995, (coaxial(F0, F1), face(F0), smaller_radius(F0, F2)), (parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
% coaxial(F0, F2) ; congruent(F1, F2) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q1996, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F0, F2) ; congruent(F1, F2) ; smaller_radius(F2, F1))).
% coaxial(F0, F2) ; same_area(F1, F2) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q1997, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F0, F2) ; same_area(F1, F2) ; smaller_radius(F2, F1))).
% coaxial(F0, F2) ; same_radius(F1, F2) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q1998, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F0, F2) ; same_radius(F1, F2) ; smaller_radius(F2, F1))).
% coaxial(F0, F2) ; smaller_radius(F2, F1) ; side(F1, concave) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q1999, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F0, F2) ; smaller_radius(F2, F1) ; side(F1, concave))).
% coaxial(F1, F2) ; smaller_radius(F1, F0) ; side(F2, concave) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2000, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F1, F2) ; smaller_radius(F1, F0) ; side(F2, concave))).
% same_radius(F0, F1) ; smaller_radius(F1, F0) ; side(F2, concave) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2001, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; side(F2, concave))).
% parallel(F1, F2) ; side(F1, concave) ; surface(F1, cone) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2002, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, concave) ; surface(F1, cone))).
% smaller_radius(F2, F1) ; side(F1, concave) ; surface(F1, cone) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2003, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F2, F1) ; side(F1, concave) ; surface(F1, cone))).
% coaxial(F1, F2) ; side(F2, concave) ; surface(F1, cone) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2004, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F1, F2) ; side(F2, concave) ; surface(F1, cone))).
% parallel(F1, F2) ; side(F2, concave) ; surface(F1, cone) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2005, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F2, concave) ; surface(F1, cone))).
% parallel(F1, F2) ; side(F1, concave) ; surface(F2, cone) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2006, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, concave) ; surface(F2, cone))).
% smaller_radius(F2, F1) ; side(F1, concave) ; surface(F2, cone) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2007, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F2, F1) ; side(F1, concave) ; surface(F2, cone))).
% coaxial(F0, F2) ; smaller_radius(F2, F1) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2008, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F0, F2) ; smaller_radius(F2, F1) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2009, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder))).
% smaller_radius(F2, F1) ; side(F2, convex) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2010, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F2, F1) ; side(F2, convex) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2011, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% smaller_radius(F2, F1) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2012, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F2, F1) ; surface(F2, cone) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; smaller_radius(F1, F0) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2013, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F1, F2) ; smaller_radius(F1, F0) ; surface(F2, cylinder))).
% same_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2014, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F2, cylinder))).
% coaxial(F1, F2) ; side(F1, convex) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2015, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F1, F2) ; side(F1, convex) ; surface(F2, cylinder))).
% parallel(F1, F2) ; side(F1, convex) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2016, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, convex) ; surface(F2, cylinder))).
% smaller_radius(F1, F2) ; side(F1, convex) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2017, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (smaller_radius(F1, F2) ; side(F1, convex) ; surface(F2, cylinder))).
% coaxial(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2018, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
% parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2019, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
% coaxial(F0, F2) ; parallel(F1, F2) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2020, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2))).
% coaxial(F1, F2) ; congruent(F0, F2) ; same_area(F0, F1) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2021, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; congruent(F0, F2) ; same_area(F0, F1))).
% coaxial(F0, F2) ; same_radius(F0, F2) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2022, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; same_radius(F0, F2))).
% coaxial(F1, F2) ; same_area(F0, F1) ; same_radius(F0, F2) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2023, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F1) ; same_radius(F0, F2))).
% coaxial(F0, F2) ; smaller_radius(F0, F1) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2024, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; smaller_radius(F0, F1))).
% coaxial(F1, F2) ; same_area(F0, F1) ; smaller_radius(F0, F1) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2025, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F1) ; smaller_radius(F0, F1))).
% same_radius(F0, F2) ; smaller_radius(F0, F2) ; smaller_radius(F2, F0) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2026, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (same_radius(F0, F2) ; smaller_radius(F0, F2) ; smaller_radius(F2, F0))).
% coaxial(F0, F2) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2027, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; smaller_radius(F2, F1))).
% coaxial(F1, F2) ; same_area(F0, F1) ; smaller_radius(F2, F1) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2028, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F1) ; smaller_radius(F2, F1))).
% coaxial(F0, F2) ; side(F0, concave) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2029, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; side(F0, concave))).
% coaxial(F1, F2) ; same_area(F0, F1) ; side(F0, concave) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2030, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F1) ; side(F0, concave))).
% coaxial(F0, F2) ; side(F2, concave) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2031, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; side(F2, concave))).
% coaxial(F1, F2) ; same_area(F0, F1) ; side(F2, concave) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2032, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F1) ; side(F2, concave))).
% parallel(F1, F2) ; side(F0, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2033, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; side(F0, convex))).
% same_radius(F0, F2) ; side(F0, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2034, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (same_radius(F0, F2) ; side(F0, convex))).
% smaller_radius(F2, F1) ; side(F0, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2035, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (smaller_radius(F2, F1) ; side(F0, convex))).
% side(F2, concave) ; side(F0, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2036, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (side(F2, concave) ; side(F0, convex))).
% coaxial(F0, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2037, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; side(F1, convex))).
% smaller_radius(F1, F2) ; side(F1, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2038, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (smaller_radius(F1, F2) ; side(F1, convex))).
% parallel(F1, F2) ; side(F2, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2039, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; side(F2, convex))).
% same_radius(F0, F2) ; side(F2, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2040, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (same_radius(F0, F2) ; side(F2, convex))).
% smaller_radius(F0, F1) ; side(F2, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2041, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (smaller_radius(F0, F1) ; side(F2, convex))).
% smaller_radius(F2, F1) ; side(F2, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2042, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (smaller_radius(F2, F1) ; side(F2, convex))).
% side(F0, concave) ; side(F2, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2043, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (side(F0, concave) ; side(F2, convex))).
% side(F2, concave) ; side(F2, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2044, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (side(F2, concave) ; side(F2, convex))).
% side(F1, convex) ; side(F2, convex) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2045, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (side(F1, convex) ; side(F2, convex))).
% congruent(F0, F1) ; parallel(F1, F2) ; surface(F0, cone) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2046, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2) ; surface(F0, cone))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F0, cone) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2047, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F0, cone))).
% same_radius(F0, F2) ; surface(F0, cone) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2048, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (same_radius(F0, F2) ; surface(F0, cone))).
% coaxial(F1, F2) ; congruent(F0, F2) ; surface(F1, cone) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2049, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; congruent(F0, F2) ; surface(F1, cone))).
% congruent(F0, F1) ; parallel(F1, F2) ; surface(F1, cone) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2050, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2) ; surface(F1, cone))).
% congruent(F0, F2) ; parallel(F1, F2) ; surface(F1, cone) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2051, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (congruent(F0, F2) ; parallel(F1, F2) ; surface(F1, cone))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F1, cone) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2052, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F1, cone))).
% coaxial(F1, F2) ; same_radius(F0, F2) ; surface(F1, cone) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2053, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; same_radius(F0, F2) ; surface(F1, cone))).
% parallel(F1, F2) ; same_radius(F0, F2) ; surface(F1, cone) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2054, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F2) ; surface(F1, cone))).
% congruent(F0, F1) ; parallel(F1, F2) ; surface(F2, cone) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2055, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2) ; surface(F2, cone))).
% parallel(F1, F2) ; same_radius(F0, F1) ; surface(F2, cone) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2056, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1) ; surface(F2, cone))).
% same_radius(F0, F2) ; surface(F2, cone) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2057, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (same_radius(F0, F2) ; surface(F2, cone))).
% coaxial(F0, F2) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2058, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; surface(F0, cylinder))).
% coaxial(F1, F2) ; same_area(F0, F1) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2059, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F1) ; surface(F0, cylinder))).
% smaller_radius(F0, F2) ; smaller_radius(F2, F0) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2060, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (smaller_radius(F0, F2) ; smaller_radius(F2, F0) ; surface(F0, cylinder))).
% side(F2, convex) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2061, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (side(F2, convex) ; surface(F0, cylinder))).
% coaxial(F1, F2) ; surface(F1, cone) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2062, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; surface(F1, cone) ; surface(F0, cylinder))).
% parallel(F1, F2) ; surface(F1, cone) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2063, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; surface(F1, cone) ; surface(F0, cylinder))).
% surface(F2, cone) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2064, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (surface(F2, cone) ; surface(F0, cylinder))).
% congruent(F0, F2) ; same_area(F0, F1) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2065, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (congruent(F0, F2) ; same_area(F0, F1) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F0, cone) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2066, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; surface(F0, cone) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2067, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% coaxial(F0, F2) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2068, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; surface(F2, cylinder))).
% coaxial(F1, F2) ; same_area(F0, F1) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2069, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F1) ; surface(F2, cylinder))).
% smaller_radius(F0, F2) ; smaller_radius(F2, F0) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2070, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (smaller_radius(F0, F2) ; smaller_radius(F2, F0) ; surface(F2, cylinder))).
% side(F0, convex) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2071, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (side(F0, convex) ; surface(F2, cylinder))).
% side(F2, convex) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2072, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (side(F2, convex) ; surface(F2, cylinder))).
% surface(F0, cone) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2073, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (surface(F0, cone) ; surface(F2, cylinder))).
% coaxial(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2074, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
% parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2075, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
% surface(F2, cone) ; surface(F2, cylinder) :- face(F0), coaxial(F0, F1), same_area(F0, F2).
clause(q2076, (coaxial(F0, F1), face(F0), same_area(F0, F2)), (surface(F2, cone) ; surface(F2, cylinder))).
% ex_adjacent__side_convex(F0) :- face(F0), adjacent(F0, F1, E0), coaxial(F0, F1).
clause(q2077, (adjacent(F0, F1, E0), coaxial(F0, F1), face(F0)), ex_adjacent__side_convex(F0)).
% ex_adjacent__surface_cone(F0) :- face(F0), adjacent(F0, F1, E0), coaxial(F0, F1).
clause(q2078, (adjacent(F0, F1, E0), coaxial(F0, F1), face(F0)), ex_adjacent__surface_cone(F0)).
% ex_adjacent_edge__side_convex(E0) :- face(F0), adjacent(F0, F1, E0), coaxial(F0, F1).
clause(q2079, (adjacent(F0, F1, E0), coaxial(F0, F1), face(F0)), ex_adjacent_edge__side_convex(E0)).
% ex_adjacent_edge__surface_cone(E0) :- face(F0), adjacent(F0, F1, E0), coaxial(F0, F1).
clause(q2080, (adjacent(F0, F1, E0), coaxial(F0, F1), face(F0)), ex_adjacent_edge__surface_cone(E0)).
% ex_coaxial__side_concave(F0) :- face(F0), adjacent(F0, F1, E0), coaxial(F0, F1).
clause(q2081, (adjacent(F0, F1, E0), coaxial(F0, F1), face(F0)), ex_coaxial__side_concave(F0)).
% same_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F0, cone) :- face(F0), adjacent(F0, F1, E0), coaxial(F0, F1).
clause(q2082, (adjacent(F0, F1, E0), coaxial(F0, F1), face(F0)), (same_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F0, cone))).
% surface(F0, cone) ; surface(F1, cone) :- face(F0), adjacent(F0, F1, E0), coaxial(F0, F1).
clause(q2083, (adjacent(F0, F1, E0), coaxial(F0, F1), face(F0)), (surface(F0, cone) ; surface(F1, cone))).
% parallel(F1, F2) ; surface(F2, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
clause(q2084, (congruent(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; surface(F2, cylinder) ; surface(F2, plane))).
% coaxial(F0, F1) ; congruent(F0, F1) ; parallel(F1, F2) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2085, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; congruent(F0, F1) ; parallel(F1, F2))).
% coaxial(F0, F2) ; congruent(F0, F1) ; parallel(F1, F2) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2086, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (coaxial(F0, F2) ; congruent(F0, F1) ; parallel(F1, F2))).
% coaxial(F0, F1) ; congruent(F0, F2) ; parallel(F1, F2) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2087, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; congruent(F0, F2) ; parallel(F1, F2))).
% coaxial(F0, F1) ; parallel(F1, F2) ; same_area(F0, F1) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2088, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; same_area(F0, F1))).
% coaxial(F0, F2) ; parallel(F1, F2) ; same_area(F0, F1) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2089, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2) ; same_area(F0, F1))).
% coaxial(F0, F1) ; parallel(F1, F2) ; same_area(F0, F2) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2090, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; same_area(F0, F2))).
% congruent(F0, F1) ; parallel(F1, F2) ; side(F0, convex) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2091, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2) ; side(F0, convex))).
% parallel(F1, F2) ; same_area(F0, F1) ; side(F0, convex) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2092, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; same_area(F0, F1) ; side(F0, convex))).
% congruent(F0, F1) ; parallel(F1, F2) ; side(F1, convex) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2093, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2) ; side(F1, convex))).
% congruent(F0, F2) ; parallel(F1, F2) ; side(F1, convex) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2094, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (congruent(F0, F2) ; parallel(F1, F2) ; side(F1, convex))).
% parallel(F1, F2) ; same_area(F0, F1) ; side(F1, convex) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2095, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; same_area(F0, F1) ; side(F1, convex))).
% parallel(F1, F2) ; same_area(F0, F2) ; side(F1, convex) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2096, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; same_area(F0, F2) ; side(F1, convex))).
% congruent(F0, F1) ; parallel(F1, F2) ; side(F2, convex) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2097, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2) ; side(F2, convex))).
% parallel(F1, F2) ; same_area(F0, F1) ; side(F2, convex) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2098, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; same_area(F0, F1) ; side(F2, convex))).
% coaxial(F0, F1) ; parallel(F1, F2) ; surface(F0, cylinder) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2099, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; surface(F0, cylinder))).
% parallel(F1, F2) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2100, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; side(F1, convex) ; surface(F0, cylinder))).
% coaxial(F0, F1) ; parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2101, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; surface(F1, cylinder))).
% coaxial(F0, F2) ; parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2102, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F0, convex) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2103, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; side(F0, convex) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F1, convex) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2104, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; side(F1, convex) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2105, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2106, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; parallel(F1, F2) ; surface(F2, cylinder) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2107, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; surface(F2, cylinder))).
% parallel(F1, F2) ; side(F1, convex) ; surface(F2, cylinder) :- face(F0), parallel(F0, F1), same_radius(F0, F2).
clause(q2108, (face(F0), parallel(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; side(F1, convex) ; surface(F2, cylinder))).
% coaxial(F0, F1) ; parallel(F1, F2) ; surface(F0, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q2109, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2) ; surface(F0, cylinder))).
% parallel(F1, F2) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q2110, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; side(F1, convex) ; surface(F0, cylinder))).
% parallel(F1, F2) ; side(F1, convex) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q2111, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; side(F1, convex) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q2112, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F1, cone) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q2113, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; surface(F1, cone) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q2114, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F1, convex) ; surface(F2, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q2115, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; side(F1, convex) ; surface(F2, cylinder))).
% parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q2116, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; surface(F1, cone) ; surface(F2, cylinder))).
% smaller_radius(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q2117, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; surface(F1, cylinder) ; surface(F1, plane))).
% parallel(F1, F2) ; side(F1, concave) ; surface(F1, cone) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q2118, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, concave) ; surface(F1, cone))).
% parallel(F1, F2) ; side(F2, concave) ; surface(F1, cone) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q2119, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F2, concave) ; surface(F1, cone))).
% parallel(F1, F2) ; side(F1, concave) ; surface(F2, cone) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q2120, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, concave) ; surface(F2, cone))).
% coaxial(F0, F1) ; parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q2121, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; parallel(F1, F2) ; surface(F1, cylinder))).
% coaxial(F0, F2) ; parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q2122, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F2) ; parallel(F1, F2) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F0, convex) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q2123, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F0, convex) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F1, convex) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q2124, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, convex) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q2125, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; parallel(F1, F2) ; surface(F2, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q2126, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; parallel(F1, F2) ; surface(F2, cylinder))).
% parallel(F1, F2) ; side(F1, convex) ; surface(F2, cylinder) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q2127, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, convex) ; surface(F2, cylinder))).
% coaxial(F0, F1) ; congruent(F0, F1) ; parallel(F1, F2) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q2128, (face(F0), parallel(F0, F1), same_area(F0, F2)), (coaxial(F0, F1) ; congruent(F0, F1) ; parallel(F1, F2))).
% coaxial(F0, F2) ; congruent(F0, F1) ; parallel(F1, F2) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q2129, (face(F0), parallel(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; congruent(F0, F1) ; parallel(F1, F2))).
% coaxial(F0, F1) ; congruent(F0, F2) ; parallel(F1, F2) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q2130, (face(F0), parallel(F0, F1), same_area(F0, F2)), (coaxial(F0, F1) ; congruent(F0, F2) ; parallel(F1, F2))).
% congruent(F0, F1) ; parallel(F1, F2) ; side(F0, convex) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q2131, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2) ; side(F0, convex))).
% congruent(F0, F1) ; parallel(F1, F2) ; side(F1, convex) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q2132, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2) ; side(F1, convex))).
% congruent(F0, F2) ; parallel(F1, F2) ; side(F1, convex) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q2133, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F2) ; parallel(F1, F2) ; side(F1, convex))).
% congruent(F0, F1) ; parallel(F1, F2) ; side(F2, convex) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q2134, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2) ; side(F2, convex))).
% congruent(F0, F1) ; parallel(F1, F2) ; surface(F0, cone) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q2135, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2) ; surface(F0, cone))).
% congruent(F0, F1) ; parallel(F1, F2) ; surface(F1, cone) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q2136, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2) ; surface(F1, cone))).
% congruent(F0, F2) ; parallel(F1, F2) ; surface(F1, cone) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q2137, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F2) ; parallel(F1, F2) ; surface(F1, cone))).
% congruent(F0, F1) ; parallel(F1, F2) ; surface(F2, cone) :- face(F0), parallel(F0, F1), same_area(F0, F2).
clause(q2138, (face(F0), parallel(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2) ; surface(F2, cone))).
% coaxial(F0, F2) ; side(F1, concave) ; surface(F0, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q2139, (congruent(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F0, F2) ; side(F1, concave) ; surface(F0, plane))).
% coaxial(F0, F2) ; side(F0, concave) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q2140, (congruent(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F0, F2) ; side(F0, concave) ; surface(F1, plane))).
% coaxial(F0, F2) ; side(F1, concave) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q2141, (congruent(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F0, F2) ; side(F1, concave) ; surface(F1, plane))).
% coaxial(F0, F1) ; side(F2, concave) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q2142, (congruent(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F0, F1) ; side(F2, concave) ; surface(F1, plane))).
% coaxial(F0, F2) ; side(F2, concave) ; surface(F1, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
clause(q2143, (congruent(F0, F1), congruent(F0, F2), face(F0)), (coaxial(F0, F2) ; side(F2, concave) ; surface(F1, plane))).
% ex_adjacent__surface_plane(F0) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2144, (congruent(F0, F1), face(F0), same_radius(F0, F2)), ex_adjacent__surface_plane(F0)).
% ex_congruent__surface_cylinder(F0) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2145, (congruent(F0, F1), face(F0), same_radius(F0, F2)), ex_congruent__surface_cylinder(F0)).
% coaxial(F0, F1) ; congruent(F0, F2) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2146, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F0, F1) ; congruent(F0, F2))).
% coaxial(F1, F2) ; congruent(F0, F2) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2147, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; congruent(F0, F2))).
% coaxial(F0, F1) ; same_area(F0, F2) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2148, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F0, F1) ; same_area(F0, F2))).
% coaxial(F1, F2) ; same_area(F0, F2) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2149, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F2))).
% coaxial(F0, F1) ; side(F0, concave) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2150, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F0, F1) ; side(F0, concave))).
% coaxial(F0, F1) ; side(F1, concave) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2151, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F0, F1) ; side(F1, concave))).
% congruent(F0, F2) ; side(F1, convex) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2152, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (congruent(F0, F2) ; side(F1, convex))).
% same_area(F0, F2) ; side(F1, convex) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2153, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (same_area(F0, F2) ; side(F1, convex))).
% congruent(F0, F2) ; surface(F2, cone) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2154, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (congruent(F0, F2) ; surface(F2, cone))).
% same_area(F0, F2) ; surface(F2, cone) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2155, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (same_area(F0, F2) ; surface(F2, cone))).
% coaxial(F0, F1) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2156, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F0, F1) ; surface(F2, cylinder))).
% coaxial(F1, F2) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2157, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (coaxial(F1, F2) ; surface(F2, cylinder))).
% parallel(F1, F2) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2158, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F2, cylinder))).
% same_radius(F1, F2) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2159, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (same_radius(F1, F2) ; surface(F2, cylinder))).
% side(F1, convex) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), same_radius(F0, F2).
clause(q2160, (congruent(F0, F1), face(F0), same_radius(F0, F2)), (side(F1, convex) ; surface(F2, cylinder))).
% ex_adjacent__side_convex(F0) :- face(F0), congruent(F0, F1), smaller_radius(F2, F0).
clause(q2161, (congruent(F0, F1), face(F0), smaller_radius(F2, F0)), ex_adjacent__side_convex(F0)).
% ex_adjacent__surface_cone(F0) :- face(F0), congruent(F0, F1), smaller_radius(F2, F0).
clause(q2162, (congruent(F0, F1), face(F0), smaller_radius(F2, F0)), ex_adjacent__surface_cone(F0)).
% coaxial(F1, F2) ; side(F2, concave) :- face(F0), congruent(F0, F1), smaller_radius(F2, F0).
clause(q2163, (congruent(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F1, F2) ; side(F2, concave))).
% coaxial(F1, F2) ; surface(F2, cylinder) :- face(F0), congruent(F0, F1), smaller_radius(F2, F0).
clause(q2164, (congruent(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F1, F2) ; surface(F2, cylinder))).
% ex_congruent(F2) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2165, (congruent(F0, F1), face(F0), same_area(F0, F2)), ex_congruent(F2)).
% congruent(F0, F2) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2166, (congruent(F0, F1), face(F0), same_area(F0, F2)), congruent(F0, F2)).
% same_radius(F0, F2) ; surface(F0, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2167, (congruent(F0, F1), face(F0), same_area(F0, F2)), (same_radius(F0, F2) ; surface(F0, plane))).
% coaxial(F0, F2) ; side(F1, concave) ; surface(F0, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2168, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; side(F1, concave) ; surface(F0, plane))).
% coaxial(F0, F1) ; side(F2, concave) ; surface(F0, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2169, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F1) ; side(F2, concave) ; surface(F0, plane))).
% surface(F2, cylinder) ; surface(F0, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2170, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F2, cylinder) ; surface(F0, plane))).
% coaxial(F0, F2) ; side(F0, concave) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2171, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; side(F0, concave) ; surface(F1, plane))).
% coaxial(F0, F2) ; side(F1, concave) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2172, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; side(F1, concave) ; surface(F1, plane))).
% coaxial(F0, F1) ; side(F2, concave) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2173, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F1) ; side(F2, concave) ; surface(F1, plane))).
% coaxial(F0, F2) ; side(F2, concave) ; surface(F1, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2174, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; side(F2, concave) ; surface(F1, plane))).
% same_radius(F0, F2) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2175, (congruent(F0, F1), face(F0), same_area(F0, F2)), (same_radius(F0, F2) ; surface(F2, plane))).
% coaxial(F0, F1) ; side(F0, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2176, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F1) ; side(F0, concave) ; surface(F2, plane))).
% coaxial(F0, F1) ; side(F1, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2177, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F1) ; side(F1, concave) ; surface(F2, plane))).
% coaxial(F0, F2) ; side(F1, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2178, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F2) ; side(F1, concave) ; surface(F2, plane))).
% coaxial(F0, F1) ; side(F2, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2179, (congruent(F0, F1), face(F0), same_area(F0, F2)), (coaxial(F0, F1) ; side(F2, concave) ; surface(F2, plane))).
% surface(F0, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2180, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F0, cylinder) ; surface(F2, plane))).
% surface(F2, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), same_area(F0, F2).
clause(q2181, (congruent(F0, F1), face(F0), same_area(F0, F2)), (surface(F2, cylinder) ; surface(F2, plane))).
% coaxial(F0, F2) ; congruent(F0, F1) :- face(F0), same_radius(F0, F1), same_radius(F0, F2).
clause(q2182, (face(F0), same_radius(F0, F1), same_radius(F0, F2)), (coaxial(F0, F2) ; congruent(F0, F1))).
% coaxial(F0, F2) ; same_area(F0, F1) :- face(F0), same_radius(F0, F1), same_radius(F0, F2).
clause(q2183, (face(F0), same_radius(F0, F1), same_radius(F0, F2)), (coaxial(F0, F2) ; same_area(F0, F1))).
% congruent(F0, F2) ; side(F1, convex) :- face(F0), same_radius(F0, F1), same_radius(F0, F2).
clause(q2184, (face(F0), same_radius(F0, F1), same_radius(F0, F2)), (congruent(F0, F2) ; side(F1, convex))).
% same_area(F0, F2) ; side(F1, convex) :- face(F0), same_radius(F0, F1), same_radius(F0, F2).
clause(q2185, (face(F0), same_radius(F0, F1), same_radius(F0, F2)), (same_area(F0, F2) ; side(F1, convex))).
% coaxial(F0, F2) ; surface(F1, cylinder) :- face(F0), same_radius(F0, F1), same_radius(F0, F2).
clause(q2186, (face(F0), same_radius(F0, F1), same_radius(F0, F2)), (coaxial(F0, F2) ; surface(F1, cylinder))).
% side(F2, convex) ; surface(F1, cylinder) :- face(F0), same_radius(F0, F1), same_radius(F0, F2).
clause(q2187, (face(F0), same_radius(F0, F1), same_radius(F0, F2)), (side(F2, convex) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), same_radius(F0, F1), same_radius(F0, F2).
clause(q2188, (face(F0), same_radius(F0, F1), same_radius(F0, F2)), (coaxial(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% congruent(F0, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), same_radius(F0, F1), same_radius(F0, F2).
clause(q2189, (face(F0), same_radius(F0, F1), same_radius(F0, F2)), (congruent(F0, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% same_area(F0, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), same_radius(F0, F1), same_radius(F0, F2).
clause(q2190, (face(F0), same_radius(F0, F1), same_radius(F0, F2)), (same_area(F0, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; side(F2, concave) :- face(F0), same_radius(F0, F1), smaller_radius(F2, F0).
clause(q2191, (face(F0), same_radius(F0, F1), smaller_radius(F2, F0)), (coaxial(F1, F2) ; side(F2, concave))).
% same_area(F1, F2) ; side(F2, concave) ; surface(F1, cylinder) :- face(F0), same_radius(F0, F1), smaller_radius(F2, F0).
clause(q2192, (face(F0), same_radius(F0, F1), smaller_radius(F2, F0)), (same_area(F1, F2) ; side(F2, concave) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; surface(F2, cylinder) :- face(F0), same_radius(F0, F1), smaller_radius(F2, F0).
clause(q2193, (face(F0), same_radius(F0, F1), smaller_radius(F2, F0)), (coaxial(F1, F2) ; surface(F2, cylinder))).
% same_area(F1, F2) ; surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), same_radius(F0, F1), smaller_radius(F2, F0).
clause(q2194, (face(F0), same_radius(F0, F1), smaller_radius(F2, F0)), (same_area(F1, F2) ; surface(F1, cylinder) ; surface(F2, cylinder))).
% coaxial(F0, F2) ; congruent(F0, F1) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2195, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F0, F2) ; congruent(F0, F1))).
% coaxial(F1, F2) ; congruent(F0, F1) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2196, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F1, F2) ; congruent(F0, F1))).
% coaxial(F0, F1) ; congruent(F0, F2) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2197, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; congruent(F0, F2))).
% coaxial(F1, F2) ; congruent(F0, F2) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2198, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F1, F2) ; congruent(F0, F2))).
% congruent(F0, F1) ; parallel(F1, F2) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2199, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2))).
% coaxial(F0, F1) ; same_area(F0, F2) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2200, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; same_area(F0, F2))).
% coaxial(F1, F2) ; same_area(F0, F2) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2201, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F2))).
% coaxial(F0, F1) ; same_radius(F0, F1) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2202, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; same_radius(F0, F1))).
% coaxial(F0, F2) ; same_radius(F0, F1) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2203, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F0, F2) ; same_radius(F0, F1))).
% coaxial(F1, F2) ; same_radius(F0, F1) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2204, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F1, F2) ; same_radius(F0, F1))).
% parallel(F1, F2) ; same_radius(F0, F1) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2205, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; same_radius(F0, F1))).
% congruent(F0, F1) ; smaller_radius(F1, F0) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2206, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (congruent(F0, F1) ; smaller_radius(F1, F0))).
% same_radius(F0, F1) ; smaller_radius(F1, F0) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2207, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F1, F0))).
% congruent(F0, F2) ; same_radius(F1, F2) ; smaller_radius(F1, F0) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2208, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (congruent(F0, F2) ; same_radius(F1, F2) ; smaller_radius(F1, F0))).
% same_area(F0, F2) ; same_radius(F1, F2) ; smaller_radius(F1, F0) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2209, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_area(F0, F2) ; same_radius(F1, F2) ; smaller_radius(F1, F0))).
% congruent(F0, F1) ; smaller_radius(F1, F2) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2210, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (congruent(F0, F1) ; smaller_radius(F1, F2))).
% same_radius(F0, F1) ; smaller_radius(F1, F2) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2211, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F1, F2))).
% congruent(F0, F2) ; same_radius(F1, F2) ; smaller_radius(F1, F2) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2212, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (congruent(F0, F2) ; same_radius(F1, F2) ; smaller_radius(F1, F2))).
% same_area(F0, F2) ; same_radius(F1, F2) ; smaller_radius(F1, F2) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2213, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_area(F0, F2) ; same_radius(F1, F2) ; smaller_radius(F1, F2))).
% coaxial(F0, F1) ; side(F0, concave) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2214, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; side(F0, concave))).
% coaxial(F0, F1) ; side(F1, concave) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2215, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; side(F1, concave))).
% same_radius(F0, F1) ; side(F0, convex) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2216, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_radius(F0, F1) ; side(F0, convex))).
% congruent(F0, F2) ; side(F1, convex) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2217, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (congruent(F0, F2) ; side(F1, convex))).
% same_area(F0, F2) ; side(F1, convex) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2218, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_area(F0, F2) ; side(F1, convex))).
% same_radius(F0, F1) ; side(F1, convex) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2219, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_radius(F0, F1) ; side(F1, convex))).
% congruent(F0, F1) ; side(F2, convex) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2220, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (congruent(F0, F1) ; side(F2, convex))).
% same_radius(F0, F1) ; side(F2, convex) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2221, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_radius(F0, F1) ; side(F2, convex))).
% same_radius(F0, F1) ; surface(F0, cone) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2222, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_radius(F0, F1) ; surface(F0, cone))).
% congruent(F0, F2) ; same_radius(F1, F2) ; surface(F0, cone) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2223, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (congruent(F0, F2) ; same_radius(F1, F2) ; surface(F0, cone))).
% same_area(F0, F2) ; same_radius(F1, F2) ; surface(F0, cone) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2224, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_area(F0, F2) ; same_radius(F1, F2) ; surface(F0, cone))).
% same_radius(F0, F1) ; surface(F1, cone) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2225, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_radius(F0, F1) ; surface(F1, cone))).
% congruent(F0, F2) ; same_radius(F1, F2) ; surface(F1, cone) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2226, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (congruent(F0, F2) ; same_radius(F1, F2) ; surface(F1, cone))).
% same_area(F0, F2) ; same_radius(F1, F2) ; surface(F1, cone) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2227, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_area(F0, F2) ; same_radius(F1, F2) ; surface(F1, cone))).
% congruent(F0, F2) ; smaller_radius(F1, F0) ; surface(F2, cone) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2228, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (congruent(F0, F2) ; smaller_radius(F1, F0) ; surface(F2, cone))).
% same_area(F0, F2) ; smaller_radius(F1, F0) ; surface(F2, cone) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2229, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_area(F0, F2) ; smaller_radius(F1, F0) ; surface(F2, cone))).
% congruent(F0, F2) ; smaller_radius(F1, F2) ; surface(F2, cone) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2230, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (congruent(F0, F2) ; smaller_radius(F1, F2) ; surface(F2, cone))).
% same_area(F0, F2) ; smaller_radius(F1, F2) ; surface(F2, cone) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2231, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_area(F0, F2) ; smaller_radius(F1, F2) ; surface(F2, cone))).
% coaxial(F0, F1) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2232, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; surface(F0, cylinder))).
% coaxial(F1, F2) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2233, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F1, F2) ; surface(F0, cylinder))).
% parallel(F1, F2) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2234, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F0, cylinder))).
% smaller_radius(F1, F0) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2235, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (smaller_radius(F1, F0) ; surface(F0, cylinder))).
% smaller_radius(F1, F2) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2236, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (smaller_radius(F1, F2) ; surface(F0, cylinder))).
% side(F1, convex) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2237, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (side(F1, convex) ; surface(F0, cylinder))).
% coaxial(F0, F1) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2238, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; surface(F1, cylinder))).
% coaxial(F0, F2) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2239, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F0, F2) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2240, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F1, F2) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2241, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F1, cylinder))).
% smaller_radius(F1, F0) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2242, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (smaller_radius(F1, F0) ; surface(F1, cylinder))).
% smaller_radius(F1, F2) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2243, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (smaller_radius(F1, F2) ; surface(F1, cylinder))).
% side(F0, convex) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2244, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (side(F0, convex) ; surface(F1, cylinder))).
% side(F1, convex) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2245, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (side(F1, convex) ; surface(F1, cylinder))).
% side(F2, convex) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2246, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (side(F2, convex) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2247, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F0, F1) ; surface(F2, cylinder))).
% coaxial(F1, F2) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2248, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (coaxial(F1, F2) ; surface(F2, cylinder))).
% congruent(F0, F1) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2249, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (congruent(F0, F1) ; surface(F2, cylinder))).
% parallel(F1, F2) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2250, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (parallel(F1, F2) ; surface(F2, cylinder))).
% same_radius(F0, F1) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2251, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_radius(F0, F1) ; surface(F2, cylinder))).
% same_radius(F1, F2) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2252, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (same_radius(F1, F2) ; surface(F2, cylinder))).
% side(F1, convex) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2253, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (side(F1, convex) ; surface(F2, cylinder))).
% surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), same_radius(F0, F2).
clause(q2254, (face(F0), same_area(F0, F1), same_radius(F0, F2)), (surface(F1, cylinder) ; surface(F2, cylinder))).
% ex_adjacent__side_convex(F0) :- face(F0), adjacent(F0, F1, E0), same_radius(F0, F1).
clause(q2255, (adjacent(F0, F1, E0), face(F0), same_radius(F0, F1)), ex_adjacent__side_convex(F0)).
% ex_adjacent__surface_cone(F0) :- face(F0), adjacent(F0, F1, E0), same_radius(F0, F1).
clause(q2256, (adjacent(F0, F1, E0), face(F0), same_radius(F0, F1)), ex_adjacent__surface_cone(F0)).
% ex_adjacent_edge__side_convex(E0) :- face(F0), adjacent(F0, F1, E0), same_radius(F0, F1).
clause(q2257, (adjacent(F0, F1, E0), face(F0), same_radius(F0, F1)), ex_adjacent_edge__side_convex(E0)).
% ex_adjacent_edge__surface_cone(E0) :- face(F0), adjacent(F0, F1, E0), same_radius(F0, F1).
clause(q2258, (adjacent(F0, F1, E0), face(F0), same_radius(F0, F1)), ex_adjacent_edge__surface_cone(E0)).
% ex_adjacent_edge__surface_cylinder(E0) :- face(F0), adjacent(F0, F1, E0), same_radius(F0, F1).
clause(q2259, (adjacent(F0, F1, E0), face(F0), same_radius(F0, F1)), ex_adjacent_edge__surface_cylinder(E0)).
% ex_coaxial__side_concave(F0) :- face(F0), adjacent(F0, F1, E0), same_radius(F0, F1).
clause(q2260, (adjacent(F0, F1, E0), face(F0), same_radius(F0, F1)), ex_coaxial__side_concave(F0)).
% surface(F0, cone) ; surface(F1, cone) :- face(F0), adjacent(F0, F1, E0), same_radius(F0, F1).
clause(q2261, (adjacent(F0, F1, E0), face(F0), same_radius(F0, F1)), (surface(F0, cone) ; surface(F1, cone))).
% coaxial(F1, F2) ; side(F2, convex) ; surface(F1, cylinder) :- face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2).
clause(q2262, (face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; side(F2, convex) ; surface(F1, cylinder))).
% parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder) :- face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2).
clause(q2263, (face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; side(F2, convex) ; surface(F1, cylinder))).
% smaller_radius(F2, F1) ; side(F2, convex) ; surface(F1, cylinder) :- face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2).
clause(q2264, (face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F2, F1) ; side(F2, convex) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2).
clause(q2265, (face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2).
clause(q2266, (face(F0), smaller_radius(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% ex_adjacent__surface_plane(F0) :- face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2).
clause(q2267, (face(F0), smaller_radius(F0, F1), smaller_radius(F1, F2)), ex_adjacent__surface_plane(F0)).
% parallel(F0, F2) ; side(F2, concave) ; surface(F0, cone) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q2268, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (parallel(F0, F2) ; side(F2, concave) ; surface(F0, cone))).
% smaller_radius(F0, F2) ; side(F2, concave) ; surface(F0, cone) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q2269, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (smaller_radius(F0, F2) ; side(F2, concave) ; surface(F0, cone))).
% coaxial(F1, F2) ; parallel(F0, F2) ; surface(F0, cylinder) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q2270, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (coaxial(F1, F2) ; parallel(F0, F2) ; surface(F0, cylinder))).
% coaxial(F1, F2) ; smaller_radius(F2, F0) ; surface(F0, cylinder) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q2271, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (coaxial(F1, F2) ; smaller_radius(F2, F0) ; surface(F0, cylinder))).
% parallel(F0, F2) ; side(F2, convex) ; surface(F0, cylinder) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q2272, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (parallel(F0, F2) ; side(F2, convex) ; surface(F0, cylinder))).
% smaller_radius(F2, F0) ; side(F2, convex) ; surface(F0, cylinder) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q2273, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (smaller_radius(F2, F0) ; side(F2, convex) ; surface(F0, cylinder))).
% smaller_radius(F2, F0) ; surface(F2, cone) ; surface(F0, cylinder) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q2274, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (smaller_radius(F2, F0) ; surface(F2, cone) ; surface(F0, cylinder))).
% coaxial(F0, F2) ; congruent(F0, F1) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2275, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F2) ; congruent(F0, F1))).
% coaxial(F0, F1) ; parallel(F1, F2) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2276, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2))).
% coaxial(F0, F2) ; parallel(F1, F2) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2277, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F2) ; parallel(F1, F2))).
% coaxial(F1, F2) ; congruent(F0, F1) ; same_area(F0, F2) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2278, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; congruent(F0, F1) ; same_area(F0, F2))).
% parallel(F1, F2) ; same_area(F0, F2) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2279, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; same_area(F0, F2))).
% coaxial(F0, F1) ; same_radius(F0, F1) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2280, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; same_radius(F0, F1))).
% coaxial(F0, F2) ; same_radius(F0, F1) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2281, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F2) ; same_radius(F0, F1))).
% coaxial(F1, F2) ; same_area(F0, F2) ; same_radius(F0, F1) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2282, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F2) ; same_radius(F0, F1))).
% congruent(F0, F1) ; same_area(F0, F2) ; same_radius(F1, F2) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2283, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (congruent(F0, F1) ; same_area(F0, F2) ; same_radius(F1, F2))).
% same_area(F0, F2) ; same_radius(F0, F1) ; same_radius(F1, F2) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2284, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_area(F0, F2) ; same_radius(F0, F1) ; same_radius(F1, F2))).
% congruent(F0, F1) ; smaller_radius(F0, F1) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2285, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (congruent(F0, F1) ; smaller_radius(F0, F1))).
% parallel(F1, F2) ; smaller_radius(F0, F1) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2286, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; smaller_radius(F0, F1))).
% same_radius(F0, F1) ; smaller_radius(F0, F1) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2287, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_radius(F0, F1) ; smaller_radius(F0, F1))).
% coaxial(F0, F1) ; smaller_radius(F1, F2) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2288, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; smaller_radius(F1, F2))).
% coaxial(F0, F2) ; smaller_radius(F1, F2) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2289, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F2) ; smaller_radius(F1, F2))).
% coaxial(F1, F2) ; same_area(F0, F2) ; smaller_radius(F1, F2) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2290, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F2) ; smaller_radius(F1, F2))).
% same_area(F0, F2) ; same_radius(F1, F2) ; smaller_radius(F1, F2) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2291, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_area(F0, F2) ; same_radius(F1, F2) ; smaller_radius(F1, F2))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F2) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2292, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; smaller_radius(F1, F2))).
% coaxial(F0, F1) ; side(F0, concave) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2293, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; side(F0, concave))).
% coaxial(F1, F2) ; same_area(F0, F2) ; side(F0, concave) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2294, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F2) ; side(F0, concave))).
% same_area(F0, F2) ; same_radius(F1, F2) ; side(F0, concave) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2295, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_area(F0, F2) ; same_radius(F1, F2) ; side(F0, concave))).
% smaller_radius(F0, F1) ; side(F0, concave) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2296, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; side(F0, concave))).
% coaxial(F0, F1) ; side(F1, concave) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2297, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; side(F1, concave))).
% coaxial(F0, F2) ; side(F1, concave) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2298, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F2) ; side(F1, concave))).
% coaxial(F1, F2) ; same_area(F0, F2) ; side(F1, concave) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2299, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F2) ; side(F1, concave))).
% same_area(F0, F2) ; same_radius(F1, F2) ; side(F1, concave) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2300, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_area(F0, F2) ; same_radius(F1, F2) ; side(F1, concave))).
% smaller_radius(F0, F1) ; side(F1, concave) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2301, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; side(F1, concave))).
% parallel(F1, F2) ; side(F0, convex) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2302, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; side(F0, convex))).
% same_radius(F0, F1) ; side(F0, convex) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2303, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_radius(F0, F1) ; side(F0, convex))).
% smaller_radius(F1, F2) ; side(F0, convex) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2304, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F1, F2) ; side(F0, convex))).
% side(F1, concave) ; side(F0, convex) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2305, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (side(F1, concave) ; side(F0, convex))).
% parallel(F1, F2) ; side(F1, convex) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2306, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; side(F1, convex))).
% same_radius(F0, F1) ; side(F1, convex) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2307, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_radius(F0, F1) ; side(F1, convex))).
% smaller_radius(F1, F2) ; side(F1, convex) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2308, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F1, F2) ; side(F1, convex))).
% side(F0, concave) ; side(F1, convex) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2309, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (side(F0, concave) ; side(F1, convex))).
% side(F1, concave) ; side(F1, convex) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2310, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (side(F1, concave) ; side(F1, convex))).
% congruent(F0, F1) ; side(F2, convex) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2311, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (congruent(F0, F1) ; side(F2, convex))).
% parallel(F1, F2) ; side(F2, convex) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2312, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; side(F2, convex))).
% same_radius(F0, F1) ; side(F2, convex) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2313, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_radius(F0, F1) ; side(F2, convex))).
% smaller_radius(F1, F2) ; side(F2, convex) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2314, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F1, F2) ; side(F2, convex))).
% side(F1, concave) ; side(F2, convex) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2315, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (side(F1, concave) ; side(F2, convex))).
% parallel(F1, F2) ; surface(F0, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2316, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; surface(F0, cone))).
% same_radius(F0, F1) ; surface(F0, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2317, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_radius(F0, F1) ; surface(F0, cone))).
% smaller_radius(F1, F2) ; surface(F0, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2318, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F1, F2) ; surface(F0, cone))).
% side(F1, concave) ; surface(F0, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2319, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (side(F1, concave) ; surface(F0, cone))).
% parallel(F1, F2) ; surface(F1, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2320, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; surface(F1, cone))).
% same_radius(F0, F1) ; surface(F1, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2321, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_radius(F0, F1) ; surface(F1, cone))).
% smaller_radius(F1, F2) ; surface(F1, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2322, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F1, F2) ; surface(F1, cone))).
% side(F0, concave) ; surface(F1, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2323, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (side(F0, concave) ; surface(F1, cone))).
% side(F1, concave) ; surface(F1, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2324, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (side(F1, concave) ; surface(F1, cone))).
% coaxial(F1, F2) ; congruent(F0, F1) ; surface(F2, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2325, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; congruent(F0, F1) ; surface(F2, cone))).
% parallel(F1, F2) ; surface(F2, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2326, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (parallel(F1, F2) ; surface(F2, cone))).
% coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F2, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2327, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; same_radius(F0, F1) ; surface(F2, cone))).
% congruent(F0, F1) ; same_radius(F1, F2) ; surface(F2, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2328, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (congruent(F0, F1) ; same_radius(F1, F2) ; surface(F2, cone))).
% same_radius(F0, F1) ; same_radius(F1, F2) ; surface(F2, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2329, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_radius(F0, F1) ; same_radius(F1, F2) ; surface(F2, cone))).
% coaxial(F1, F2) ; smaller_radius(F1, F2) ; surface(F2, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2330, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; smaller_radius(F1, F2) ; surface(F2, cone))).
% same_radius(F1, F2) ; smaller_radius(F1, F2) ; surface(F2, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2331, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_radius(F1, F2) ; smaller_radius(F1, F2) ; surface(F2, cone))).
% coaxial(F1, F2) ; side(F0, concave) ; surface(F2, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2332, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; side(F0, concave) ; surface(F2, cone))).
% same_radius(F1, F2) ; side(F0, concave) ; surface(F2, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2333, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_radius(F1, F2) ; side(F0, concave) ; surface(F2, cone))).
% coaxial(F1, F2) ; side(F1, concave) ; surface(F2, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2334, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; side(F1, concave) ; surface(F2, cone))).
% same_radius(F1, F2) ; side(F1, concave) ; surface(F2, cone) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2335, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_radius(F1, F2) ; side(F1, concave) ; surface(F2, cone))).
% coaxial(F0, F1) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2336, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; surface(F0, cylinder))).
% coaxial(F1, F2) ; same_area(F0, F2) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2337, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F2) ; surface(F0, cylinder))).
% same_area(F0, F2) ; same_radius(F1, F2) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2338, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_area(F0, F2) ; same_radius(F1, F2) ; surface(F0, cylinder))).
% smaller_radius(F0, F1) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2339, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; surface(F0, cylinder))).
% side(F1, convex) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2340, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (side(F1, convex) ; surface(F0, cylinder))).
% coaxial(F1, F2) ; surface(F2, cone) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2341, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; surface(F2, cone) ; surface(F0, cylinder))).
% same_radius(F1, F2) ; surface(F2, cone) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2342, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_radius(F1, F2) ; surface(F2, cone) ; surface(F0, cylinder))).
% coaxial(F0, F1) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2343, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; surface(F1, cylinder))).
% coaxial(F0, F2) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2344, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F2) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; same_area(F0, F2) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2345, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; same_area(F0, F2) ; surface(F1, cylinder))).
% same_area(F0, F2) ; same_radius(F1, F2) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2346, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_area(F0, F2) ; same_radius(F1, F2) ; surface(F1, cylinder))).
% smaller_radius(F0, F1) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2347, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (smaller_radius(F0, F1) ; surface(F1, cylinder))).
% side(F0, convex) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2348, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (side(F0, convex) ; surface(F1, cylinder))).
% side(F1, convex) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2349, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (side(F1, convex) ; surface(F1, cylinder))).
% side(F2, convex) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2350, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (side(F2, convex) ; surface(F1, cylinder))).
% coaxial(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2351, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% same_radius(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2352, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_radius(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% congruent(F0, F1) ; same_area(F0, F2) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2353, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (congruent(F0, F1) ; same_area(F0, F2) ; surface(F2, cylinder))).
% same_area(F0, F2) ; same_radius(F0, F1) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2354, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_area(F0, F2) ; same_radius(F0, F1) ; surface(F2, cylinder))).
% same_area(F0, F2) ; smaller_radius(F1, F2) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2355, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_area(F0, F2) ; smaller_radius(F1, F2) ; surface(F2, cylinder))).
% same_area(F0, F2) ; side(F1, concave) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2356, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_area(F0, F2) ; side(F1, concave) ; surface(F2, cylinder))).
% same_area(F0, F2) ; surface(F1, cylinder) ; surface(F2, cylinder) :- face(F0), same_area(F0, F1), smaller_radius(F0, F2).
clause(q2357, (face(F0), same_area(F0, F1), smaller_radius(F0, F2)), (same_area(F0, F2) ; surface(F1, cylinder) ; surface(F2, cylinder))).
% ex_adjacent__side_convex(F1) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2358, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), ex_adjacent__side_convex(F1)).
% ex_adjacent__surface_cone(F1) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2359, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), ex_adjacent__surface_cone(F1)).
% coaxial(F0, F1) ; parallel(F0, F2) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2360, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (coaxial(F0, F1) ; parallel(F0, F2))).
% parallel(F0, F2) ; same_area(F0, F1) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2361, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (parallel(F0, F2) ; same_area(F0, F1))).
% coaxial(F0, F1) ; smaller_radius(F0, F2) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2362, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (coaxial(F0, F1) ; smaller_radius(F0, F2))).
% same_area(F0, F1) ; smaller_radius(F0, F2) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2363, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (same_area(F0, F1) ; smaller_radius(F0, F2))).
% parallel(F0, F2) ; smaller_radius(F2, F1) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2364, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (parallel(F0, F2) ; smaller_radius(F2, F1))).
% smaller_radius(F0, F2) ; smaller_radius(F2, F1) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2365, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (smaller_radius(F0, F2) ; smaller_radius(F2, F1))).
% same_radius(F1, F2) ; smaller_radius(F1, F2) ; smaller_radius(F2, F1) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2366, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (same_radius(F1, F2) ; smaller_radius(F1, F2) ; smaller_radius(F2, F1))).
% coaxial(F0, F2) ; same_area(F0, F1) ; side(F0, concave) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2367, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (coaxial(F0, F2) ; same_area(F0, F1) ; side(F0, concave))).
% congruent(F1, F2) ; same_area(F0, F1) ; side(F0, concave) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2368, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (congruent(F1, F2) ; same_area(F0, F1) ; side(F0, concave))).
% same_area(F0, F1) ; same_radius(F1, F2) ; side(F0, concave) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2369, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (same_area(F0, F1) ; same_radius(F1, F2) ; side(F0, concave))).
% coaxial(F0, F2) ; smaller_radius(F2, F1) ; side(F0, concave) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2370, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (coaxial(F0, F2) ; smaller_radius(F2, F1) ; side(F0, concave))).
% congruent(F1, F2) ; smaller_radius(F2, F1) ; side(F0, concave) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2371, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (congruent(F1, F2) ; smaller_radius(F2, F1) ; side(F0, concave))).
% same_radius(F1, F2) ; smaller_radius(F2, F1) ; side(F0, concave) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2372, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (same_radius(F1, F2) ; smaller_radius(F2, F1) ; side(F0, concave))).
% parallel(F0, F2) ; side(F0, convex) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2373, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (parallel(F0, F2) ; side(F0, convex))).
% smaller_radius(F0, F2) ; side(F0, convex) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2374, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (smaller_radius(F0, F2) ; side(F0, convex))).
% parallel(F0, F2) ; surface(F0, cone) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2375, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (parallel(F0, F2) ; surface(F0, cone))).
% smaller_radius(F0, F2) ; surface(F0, cone) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2376, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (smaller_radius(F0, F2) ; surface(F0, cone))).
% parallel(F0, F2) ; surface(F1, cone) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2377, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (parallel(F0, F2) ; surface(F1, cone))).
% same_radius(F1, F2) ; surface(F1, cone) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2378, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (same_radius(F1, F2) ; surface(F1, cone))).
% smaller_radius(F0, F2) ; surface(F1, cone) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2379, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (smaller_radius(F0, F2) ; surface(F1, cone))).
% coaxial(F0, F2) ; side(F0, concave) ; surface(F1, cone) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2380, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (coaxial(F0, F2) ; side(F0, concave) ; surface(F1, cone))).
% parallel(F0, F2) ; surface(F2, cone) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2381, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (parallel(F0, F2) ; surface(F2, cone))).
% same_radius(F1, F2) ; surface(F2, cone) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2382, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (same_radius(F1, F2) ; surface(F2, cone))).
% smaller_radius(F0, F2) ; surface(F2, cone) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2383, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (smaller_radius(F0, F2) ; surface(F2, cone))).
% coaxial(F0, F2) ; side(F0, concave) ; surface(F2, cone) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2384, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (coaxial(F0, F2) ; side(F0, concave) ; surface(F2, cone))).
% coaxial(F0, F2) ; same_area(F0, F1) ; surface(F0, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2385, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (coaxial(F0, F2) ; same_area(F0, F1) ; surface(F0, cylinder))).
% congruent(F1, F2) ; same_area(F0, F1) ; surface(F0, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2386, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (congruent(F1, F2) ; same_area(F0, F1) ; surface(F0, cylinder))).
% same_area(F0, F1) ; same_radius(F1, F2) ; surface(F0, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2387, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (same_area(F0, F1) ; same_radius(F1, F2) ; surface(F0, cylinder))).
% coaxial(F0, F2) ; smaller_radius(F2, F1) ; surface(F0, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2388, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (coaxial(F0, F2) ; smaller_radius(F2, F1) ; surface(F0, cylinder))).
% congruent(F1, F2) ; smaller_radius(F2, F1) ; surface(F0, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2389, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (congruent(F1, F2) ; smaller_radius(F2, F1) ; surface(F0, cylinder))).
% same_radius(F1, F2) ; smaller_radius(F2, F1) ; surface(F0, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2390, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (same_radius(F1, F2) ; smaller_radius(F2, F1) ; surface(F0, cylinder))).
% coaxial(F0, F2) ; surface(F1, cone) ; surface(F0, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2391, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (coaxial(F0, F2) ; surface(F1, cone) ; surface(F0, cylinder))).
% coaxial(F0, F2) ; surface(F2, cone) ; surface(F0, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2392, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (coaxial(F0, F2) ; surface(F2, cone) ; surface(F0, cylinder))).
% smaller_radius(F1, F2) ; smaller_radius(F2, F1) ; surface(F1, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2393, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (smaller_radius(F1, F2) ; smaller_radius(F2, F1) ; surface(F1, cylinder))).
% smaller_radius(F2, F1) ; side(F0, concave) ; surface(F1, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2394, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (smaller_radius(F2, F1) ; side(F0, concave) ; surface(F1, cylinder))).
% surface(F2, cone) ; surface(F1, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2395, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (surface(F2, cone) ; surface(F1, cylinder))).
% smaller_radius(F2, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2396, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (smaller_radius(F2, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% smaller_radius(F1, F2) ; smaller_radius(F2, F1) ; surface(F2, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2397, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (smaller_radius(F1, F2) ; smaller_radius(F2, F1) ; surface(F2, cylinder))).
% same_area(F0, F1) ; side(F0, concave) ; surface(F2, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2398, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (same_area(F0, F1) ; side(F0, concave) ; surface(F2, cylinder))).
% smaller_radius(F2, F1) ; side(F0, concave) ; surface(F2, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2399, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (smaller_radius(F2, F1) ; side(F0, concave) ; surface(F2, cylinder))).
% surface(F1, cone) ; surface(F2, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2400, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (surface(F1, cone) ; surface(F2, cylinder))).
% surface(F2, cone) ; surface(F2, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2401, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (surface(F2, cone) ; surface(F2, cylinder))).
% same_area(F0, F1) ; surface(F0, cylinder) ; surface(F2, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2402, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (same_area(F0, F1) ; surface(F0, cylinder) ; surface(F2, cylinder))).
% smaller_radius(F2, F1) ; surface(F0, cylinder) ; surface(F2, cylinder) :- face(F0), same_area(F1, F2), smaller_radius(F0, F1).
clause(q2403, (face(F0), same_area(F1, F2), smaller_radius(F0, F1)), (smaller_radius(F2, F1) ; surface(F0, cylinder) ; surface(F2, cylinder))).
% ex_adjacent__convexity_concave(F0) :- face(F0), adjacent(F0, F1, E0), smaller_radius(F0, F1).
clause(q2404, (adjacent(F0, F1, E0), face(F0), smaller_radius(F0, F1)), ex_adjacent__convexity_concave(F0)).
% same_area(F0, F1) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), smaller_radius(F0, F1).
clause(q2405, (adjacent(F0, F1, E0), face(F0), smaller_radius(F0, F1)), (same_area(F0, F1) ; surface(F1, cylinder))).
% convexity(E0, concave) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), smaller_radius(F0, F1).
clause(q2406, (adjacent(F0, F1, E0), face(F0), smaller_radius(F0, F1)), (convexity(E0, concave) ; surface(F1, cylinder))).
% coaxial(F0, F2) ; congruent(F0, F1) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2407, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; congruent(F0, F1))).
% congruent(F0, F2) ; smaller_radius(F0, F1) ; smaller_radius(F1, F0) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2408, (face(F0), same_area(F0, F1), same_area(F0, F2)), (congruent(F0, F2) ; smaller_radius(F0, F1) ; smaller_radius(F1, F0))).
% congruent(F0, F1) ; smaller_radius(F0, F2) ; smaller_radius(F1, F0) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2409, (face(F0), same_area(F0, F1), same_area(F0, F2)), (congruent(F0, F1) ; smaller_radius(F0, F2) ; smaller_radius(F1, F0))).
% congruent(F0, F2) ; smaller_radius(F0, F2) ; smaller_radius(F1, F0) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2410, (face(F0), same_area(F0, F1), same_area(F0, F2)), (congruent(F0, F2) ; smaller_radius(F0, F2) ; smaller_radius(F1, F0))).
% congruent(F0, F2) ; side(F1, convex) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2411, (face(F0), same_area(F0, F1), same_area(F0, F2)), (congruent(F0, F2) ; side(F1, convex))).
% congruent(F0, F2) ; surface(F1, cone) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2412, (face(F0), same_area(F0, F1), same_area(F0, F2)), (congruent(F0, F2) ; surface(F1, cone))).
% coaxial(F0, F2) ; same_radius(F0, F1) ; surface(F0, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2413, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; same_radius(F0, F1) ; surface(F0, plane))).
% coaxial(F0, F2) ; side(F1, concave) ; surface(F0, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2414, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; side(F1, concave) ; surface(F0, plane))).
% same_radius(F0, F2) ; surface(F1, cone) ; surface(F0, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2415, (face(F0), same_area(F0, F1), same_area(F0, F2)), (same_radius(F0, F2) ; surface(F1, cone) ; surface(F0, plane))).
% coaxial(F0, F2) ; surface(F1, cylinder) ; surface(F0, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2416, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; surface(F1, cylinder) ; surface(F0, plane))).
% side(F2, convex) ; surface(F1, cylinder) ; surface(F0, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2417, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F2, convex) ; surface(F1, cylinder) ; surface(F0, plane))).
% coaxial(F0, F2) ; same_radius(F0, F1) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2418, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; same_radius(F0, F1) ; surface(F1, plane))).
% coaxial(F0, F1) ; same_radius(F0, F2) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2419, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F1) ; same_radius(F0, F2) ; surface(F1, plane))).
% coaxial(F0, F2) ; same_radius(F0, F2) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2420, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; same_radius(F0, F2) ; surface(F1, plane))).
% coaxial(F0, F2) ; side(F0, concave) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2421, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; side(F0, concave) ; surface(F1, plane))).
% coaxial(F0, F2) ; side(F1, concave) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2422, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; side(F1, concave) ; surface(F1, plane))).
% coaxial(F0, F1) ; side(F2, concave) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2423, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F1) ; side(F2, concave) ; surface(F1, plane))).
% coaxial(F0, F2) ; side(F2, concave) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2424, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; side(F2, concave) ; surface(F1, plane))).
% same_radius(F0, F2) ; surface(F0, cone) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2425, (face(F0), same_area(F0, F1), same_area(F0, F2)), (same_radius(F0, F2) ; surface(F0, cone) ; surface(F1, plane))).
% same_radius(F0, F2) ; surface(F1, cone) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2426, (face(F0), same_area(F0, F1), same_area(F0, F2)), (same_radius(F0, F2) ; surface(F1, cone) ; surface(F1, plane))).
% same_radius(F0, F1) ; surface(F2, cone) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2427, (face(F0), same_area(F0, F1), same_area(F0, F2)), (same_radius(F0, F1) ; surface(F2, cone) ; surface(F1, plane))).
% same_radius(F0, F2) ; surface(F2, cone) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2428, (face(F0), same_area(F0, F1), same_area(F0, F2)), (same_radius(F0, F2) ; surface(F2, cone) ; surface(F1, plane))).
% coaxial(F0, F2) ; surface(F0, cylinder) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2429, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; surface(F0, cylinder) ; surface(F1, plane))).
% side(F2, convex) ; surface(F0, cylinder) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2430, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F2, convex) ; surface(F0, cylinder) ; surface(F1, plane))).
% coaxial(F0, F2) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2431, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; surface(F1, cylinder) ; surface(F1, plane))).
% side(F2, convex) ; surface(F1, cylinder) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2432, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F2, convex) ; surface(F1, cylinder) ; surface(F1, plane))).
% coaxial(F0, F1) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2433, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F1) ; surface(F2, cylinder) ; surface(F1, plane))).
% coaxial(F0, F2) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2434, (face(F0), same_area(F0, F1), same_area(F0, F2)), (coaxial(F0, F2) ; surface(F2, cylinder) ; surface(F1, plane))).
% side(F0, convex) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2435, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F0, convex) ; surface(F2, cylinder) ; surface(F1, plane))).
% side(F1, convex) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2436, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F1, convex) ; surface(F2, cylinder) ; surface(F1, plane))).
% side(F2, convex) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), same_area(F0, F1), same_area(F0, F2).
clause(q2437, (face(F0), same_area(F0, F1), same_area(F0, F2)), (side(F2, convex) ; surface(F2, cylinder) ; surface(F1, plane))).
% ex_adjacent__convexity_concave(F0) :- face(F0), adjacent(F0, F1, E0), same_area(F0, F1).
clause(q2438, (adjacent(F0, F1, E0), face(F0), same_area(F0, F1)), ex_adjacent__convexity_concave(F0)).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) :- face(F0), adjacent(F0, F1, E0), same_area(F0, F1).
clause(q2439, (adjacent(F0, F1, E0), face(F0), same_area(F0, F1)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0))).
% coaxial(F0, F1) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q2440, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), coaxial(F0, F1)).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q2441, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0))).
% ex_adjacent__curve_line(F0) :- face(F0).
clause(q2442, (face(F0)), ex_adjacent__curve_line(F0)).
% surface(F0, plane) :- face(F0).
clause(q2443, (face(F0)), surface(F0, plane)).
% ex_equal_length__curve_line(E0) :- edge(E0).
clause(q2444, (edge(E0)), ex_equal_length__curve_line(E0)).
% perpendicular(F0, F1) :- face(F0), adjacent(F0, F1, E0).
clause(q2445, (adjacent(F0, F1, E0), face(F0)), perpendicular(F0, F1)).
% ex_congruent__surface_plane(F2) :- face(F0), coplanar(F0, F1), perpendicular(F0, F2).
clause(q2446, (coplanar(F0, F1), face(F0), perpendicular(F0, F2)), ex_congruent__surface_plane(F2)).
% congruent(F0, F2) ; coplanar(F1, F2) :- face(F0), congruent(F0, F1), coplanar(F0, F2).
clause(q2447, (congruent(F0, F1), coplanar(F0, F2), face(F0)), (congruent(F0, F2) ; coplanar(F1, F2))).
% congruent(F0, F2) ; parallel(F1, F2) :- face(F0), congruent(F0, F1), coplanar(F0, F2).
clause(q2448, (congruent(F0, F1), coplanar(F0, F2), face(F0)), (congruent(F0, F2) ; parallel(F1, F2))).
% coplanar(F1, F2) ; same_area(F0, F2) :- face(F0), congruent(F0, F1), coplanar(F0, F2).
clause(q2449, (congruent(F0, F1), coplanar(F0, F2), face(F0)), (coplanar(F1, F2) ; same_area(F0, F2))).
% parallel(F1, F2) ; same_area(F0, F2) :- face(F0), congruent(F0, F1), coplanar(F0, F2).
clause(q2450, (congruent(F0, F1), coplanar(F0, F2), face(F0)), (parallel(F1, F2) ; same_area(F0, F2))).
% congruent(F0, F1) ; coplanar(F1, F2) :- face(F0), coplanar(F0, F1), same_area(F0, F2).
clause(q2451, (coplanar(F0, F1), face(F0), same_area(F0, F2)), (congruent(F0, F1) ; coplanar(F1, F2))).
% congruent(F0, F1) ; parallel(F1, F2) :- face(F0), coplanar(F0, F1), same_area(F0, F2).
clause(q2452, (coplanar(F0, F1), face(F0), same_area(F0, F2)), (congruent(F0, F1) ; parallel(F1, F2))).
% coplanar(F1, F2) ; same_area(F0, F1) :- face(F0), coplanar(F0, F1), same_area(F0, F2).
clause(q2453, (coplanar(F0, F1), face(F0), same_area(F0, F2)), (coplanar(F1, F2) ; same_area(F0, F1))).
% parallel(F1, F2) ; same_area(F0, F1) :- face(F0), coplanar(F0, F1), same_area(F0, F2).
clause(q2454, (coplanar(F0, F1), face(F0), same_area(F0, F2)), (parallel(F1, F2) ; same_area(F0, F1))).
% false :- edge(E0), curve(E0, circle).
clause(q2455, (curve(E0, circle), edge(E0)), false).
% ex_adjacent__convexity_convex(F0) :- face(F0), surface(F0, plane).
clause(q2456, (face(F0), surface(F0, plane)), ex_adjacent__convexity_convex(F0)).
% ex_coaxial__side_convex(F0) :- face(F0), surface(F0, cylinder).
clause(q2457, (face(F0), surface(F0, cylinder)), ex_coaxial__side_convex(F0)).
% convexity(E0, convex) ; curve(E0, circle) ; surface(F0, plane) :- face(F0), face_edge(F0, E0).
clause(q2458, (face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; curve(E0, circle) ; surface(F0, plane))).
% side(F0, convex) :- face(F0), coaxial(F0, F1).
clause(q2459, (coaxial(F0, F1), face(F0)), side(F0, convex)).
% ex_parallel__side_convex(F0) :- face(F0), parallel(F0, F1).
clause(q2460, (face(F0), parallel(F0, F1)), ex_parallel__side_convex(F0)).
% ex_coaxial__side_convex(F0) :- face(F0), smaller_radius(F0, F1).
clause(q2461, (face(F0), smaller_radius(F0, F1)), ex_coaxial__side_convex(F0)).
% coaxial(F0, F1) :- face(F0), smaller_radius(F0, F1).
clause(q2462, (face(F0), smaller_radius(F0, F1)), coaxial(F0, F1)).
% perpendicular(F0, F1) ; side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0).
clause(q2463, (adjacent(F0, F1, E0), face(F0)), (perpendicular(F0, F1) ; side(F0, convex) ; side(F1, convex))).
% convexity(E0, concave) ; side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0).
clause(q2464, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, concave) ; side(F0, convex) ; side(F1, convex))).
% parallel(F0, F1) ; convexity(E0, convex) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q2465, (adjacent(F0, F1, E0), face(F0)), (parallel(F0, F1) ; convexity(E0, convex) ; surface(F0, plane))).
% convexity(E0, convex) ; curve(E0, circle) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q2466, (adjacent(F0, F1, E0), face(F0)), (convexity(E0, convex) ; curve(E0, circle) ; surface(F0, plane))).
% parallel(F0, F1) ; surface(F0, cylinder) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
clause(q2467, (adjacent(F0, F1, E0), face(F0)), (parallel(F0, F1) ; surface(F0, cylinder) ; surface(F0, plane))).
% ex_adjacent_edge__side_convex(E0) :- edge(E0), convexity(E0, convex).
clause(q2468, (convexity(E0, convex), edge(E0)), ex_adjacent_edge__side_convex(E0)).
% convexity(E1, concave) ; curve(E0, circle) :- edge(E0), equal_length(E0, E1).
clause(q2469, (edge(E0), equal_length(E0, E1)), (convexity(E1, concave) ; curve(E0, circle))).
% perpendicular(F0, F1) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q2470, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (perpendicular(F0, F1) ; side(F1, convex))).
% convexity(E0, concave) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q2471, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (convexity(E0, concave) ; side(F1, convex))).
% parallel(F0, F1) ; convexity(E0, concave) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q2472, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (parallel(F0, F1) ; convexity(E0, concave) ; surface(F1, cylinder))).
% perpendicular(F0, F1) ; convexity(E0, convex) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q2473, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (perpendicular(F0, F1) ; convexity(E0, convex) ; surface(F1, cylinder))).
% convexity(E0, concave) ; curve(E0, circle) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q2474, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (convexity(E0, concave) ; curve(E0, circle) ; surface(F1, cylinder))).
% convexity(E0, convex) ; curve(E0, line) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q2475, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (convexity(E0, convex) ; curve(E0, line) ; surface(F1, cylinder))).
% perpendicular(F0, F1) ; surface(F1, cone) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q2476, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (perpendicular(F0, F1) ; surface(F1, cone) ; surface(F1, cylinder))).
% convexity(E0, concave) ; surface(F1, cone) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
clause(q2477, (adjacent(F0, F1, E0), face(F0), surface(F0, plane)), (convexity(E0, concave) ; surface(F1, cone) ; surface(F1, cylinder))).
% convexity(E0, convex) ; curve(E0, circle) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
clause(q2478, (face(F0), face_edge(F0, E0), surface(F0, cylinder)), (convexity(E0, convex) ; curve(E0, circle))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, cone) :- face(F0), coaxial(F0, F1), surface(F0, cylinder).
clause(q2479, (coaxial(F0, F1), face(F0), surface(F0, cylinder)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0) ; surface(F1, cone))).
% parallel(F0, F1) ; convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q2480, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (parallel(F0, F1) ; convexity(E0, convex))).
% convexity(E0, convex) ; curve(E0, circle) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
clause(q2481, (adjacent(F0, F1, E0), face(F0), surface(F0, cylinder)), (convexity(E0, convex) ; curve(E0, circle))).
% convexity(E0, convex) ; curve(E0, circle) :- face(F0), face_edge(F0, E0), side(F0, convex).
clause(q2482, (face(F0), face_edge(F0, E0), side(F0, convex)), (convexity(E0, convex) ; curve(E0, circle))).
% curve(E0, circle) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0), side(F0, convex).
clause(q2483, (face(F0), face_edge(F0, E0), side(F0, convex)), (curve(E0, circle) ; surface(F0, cylinder))).
% ex_adjacent__convexity_convex(F1) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q2484, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), ex_adjacent__convexity_convex(F1)).
% parallel(F0, F1) ; convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q2485, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (parallel(F0, F1) ; convexity(E0, convex))).
% convexity(E0, convex) ; curve(E0, circle) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q2486, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (convexity(E0, convex) ; curve(E0, circle))).
% parallel(F0, F1) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q2487, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (parallel(F0, F1) ; surface(F0, cylinder))).
% curve(E0, circle) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q2488, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (curve(E0, circle) ; surface(F0, cylinder))).
% parallel(F0, F1) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q2489, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (parallel(F0, F1) ; surface(F1, plane))).
% curve(E0, circle) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, convex).
clause(q2490, (adjacent(F0, F1, E0), face(F0), side(F0, convex)), (curve(E0, circle) ; surface(F1, plane))).
% curve(E0, circle) ; surface(F0, plane) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
clause(q2491, (convexity(E0, concave), face(F0), face_edge(F0, E0)), (curve(E0, circle) ; surface(F0, plane))).
% ex_parallel__side_convex(F0) :- face(F0), curve(E0, circle), face_edge(F0, E0).
clause(q2492, (curve(E0, circle), face(F0), face_edge(F0, E0)), ex_parallel__side_convex(F0)).
% convexity(E0, convex) ; curve(E0, circle) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q2493, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (convexity(E0, convex) ; curve(E0, circle))).
% curve(E0, circle) ; surface(F0, cylinder) :- face(F0), coaxial(F0, F1), face_edge(F0, E0).
clause(q2494, (coaxial(F0, F1), face(F0), face_edge(F0, E0)), (curve(E0, circle) ; surface(F0, cylinder))).
% convexity(E0, concave) ; curve(E0, circle) ; side(F0, convex) :- face(F0), face_edge(F0, E0), parallel(F0, F1).
clause(q2495, (face(F0), face_edge(F0, E0), parallel(F0, F1)), (convexity(E0, concave) ; curve(E0, circle) ; side(F0, convex))).
% convexity(E0, concave) ; curve(E0, circle) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0), parallel(F0, F1).
clause(q2496, (face(F0), face_edge(F0, E0), parallel(F0, F1)), (convexity(E0, concave) ; curve(E0, circle) ; surface(F0, cylinder))).
% convexity(E0, convex) ; curve(E0, circle) :- face(F0), face_edge(F0, E0), smaller_radius(F0, F1).
clause(q2497, (face(F0), face_edge(F0, E0), smaller_radius(F0, F1)), (convexity(E0, convex) ; curve(E0, circle))).
% curve(E0, circle) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0), smaller_radius(F0, F1).
clause(q2498, (face(F0), face_edge(F0, E0), smaller_radius(F0, F1)), (curve(E0, circle) ; surface(F0, cylinder))).
% convexity(E0, convex) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q2499, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (convexity(E0, convex) ; surface(F0, cylinder))).
% curve(E0, circle) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0), smaller_radius(F1, F0).
clause(q2500, (face(F0), face_edge(F0, E0), smaller_radius(F1, F0)), (curve(E0, circle) ; surface(F0, cylinder))).
% curve(E0, circle) ; surface(F0, plane) :- face(F0), equal_length(E0, E1), face_edge(F0, E0).
clause(q2501, (equal_length(E0, E1), face(F0), face_edge(F0, E0)), (curve(E0, circle) ; surface(F0, plane))).
% parallel(F1, F2) ; side(F2, convex) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q2502, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (parallel(F1, F2) ; side(F2, convex))).
% coaxial(F1, F2) ; smaller_radius(F1, F0) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2503, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F1, F2) ; smaller_radius(F1, F0))).
% coaxial(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2504, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), (coaxial(F1, F2) ; surface(F2, cone) ; surface(F1, cylinder))).
% coaxial(F0, F1) ; parallel(F1, F2) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q2505, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (coaxial(F0, F1) ; parallel(F1, F2))).
% coaxial(F1, F2) ; smaller_radius(F0, F1) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F0, F2).
clause(q2506, (face(F0), parallel(F0, F1), smaller_radius(F0, F2)), (coaxial(F1, F2) ; smaller_radius(F0, F1) ; surface(F1, plane))).
% coaxial(F0, F1) ; parallel(F1, F2) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q2507, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F0, F1) ; parallel(F1, F2))).
% parallel(F1, F2) ; side(F1, convex) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q2508, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (parallel(F1, F2) ; side(F1, convex))).
% coaxial(F1, F2) ; smaller_radius(F1, F0) ; surface(F1, plane) :- face(F0), parallel(F0, F1), smaller_radius(F2, F0).
clause(q2509, (face(F0), parallel(F0, F1), smaller_radius(F2, F0)), (coaxial(F1, F2) ; smaller_radius(F1, F0) ; surface(F1, plane))).
% convexity(E0, convex) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
clause(q2510, (adjacent(F0, F1, E0), face(F0), parallel(F0, F1)), (convexity(E0, convex) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% coaxial(F0, F2) ; surface(F2, cone) ; surface(F0, cylinder) :- face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1).
clause(q2511, (face(F0), smaller_radius(F0, F1), smaller_radius(F2, F1)), (coaxial(F0, F2) ; surface(F2, cone) ; surface(F0, cylinder))).
% side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0), convexity(E0, convex).
clause(q2512, (adjacent(F0, F1, E0), convexity(E0, convex), face(F0)), (side(F0, convex) ; side(F1, convex))).
% parallel(F0, F1) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), convexity(E0, convex).
clause(q2513, (adjacent(F0, F1, E0), convexity(E0, convex), face(F0)), (parallel(F0, F1) ; side(F1, convex) ; surface(F0, cylinder))).
% curve(E0, circle) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), convexity(E0, convex).
clause(q2514, (adjacent(F0, F1, E0), convexity(E0, convex), face(F0)), (curve(E0, circle) ; side(F1, convex) ; surface(F0, cylinder))).
% side(F1, convex) ; surface(F0, cone) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), convexity(E0, convex).
clause(q2515, (adjacent(F0, F1, E0), convexity(E0, convex), face(F0)), (side(F1, convex) ; surface(F0, cone) ; surface(F0, cylinder))).
% parallel(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), convexity(E0, convex).
clause(q2516, (adjacent(F0, F1, E0), convexity(E0, convex), face(F0)), (parallel(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% curve(E0, circle) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), convexity(E0, convex).
clause(q2517, (adjacent(F0, F1, E0), convexity(E0, convex), face(F0)), (curve(E0, circle) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% perpendicular(F0, F1) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q2518, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (perpendicular(F0, F1) ; side(F1, convex) ; surface(F0, cylinder))).
% perpendicular(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q2519, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (perpendicular(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% curve(E0, line) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q2520, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (curve(E0, line) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% parallel(F0, F1) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q2521, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (parallel(F0, F1) ; surface(F0, plane))).
% curve(E0, circle) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
clause(q2522, (adjacent(F0, F1, E0), convexity(E0, concave), face(F0)), (curve(E0, circle) ; surface(F0, plane))).
% convexity(E0, convex) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle).
clause(q2523, (adjacent(F0, F1, E0), curve(E0, circle), face(F0)), (convexity(E0, convex) ; surface(F0, cylinder) ; surface(F1, cylinder))).
% ex_adjacent_edge__side_convex(E1) :- edge(E0), convexity(E0, convex), equal_length(E0, E1).
clause(q2524, (convexity(E0, convex), edge(E0), equal_length(E0, E1)), ex_adjacent_edge__side_convex(E1)).
% ex_equal_length__curve_circle(E1) :- edge(E0), convexity(E0, convex), equal_length(E0, E1).
clause(q2525, (convexity(E0, convex), edge(E0), equal_length(E0, E1)), ex_equal_length__curve_circle(E1)).
% ex_adjacent_edge__surface_cylinder(E0) :- edge(E0), convexity(E0, concave), curve(E0, circle).
clause(q2526, (convexity(E0, concave), curve(E0, circle), edge(E0)), ex_adjacent_edge__surface_cylinder(E0)).
% convexity(E2, concave) ; curve(E1, circle) :- edge(E0), equal_length(E0, E1), equal_length(E0, E2).
clause(q2527, (edge(E0), equal_length(E0, E1), equal_length(E0, E2)), (convexity(E2, concave) ; curve(E1, circle))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F0) :- face(F0), coaxial(F0, F1).
clause(q2528, (coaxial(F0, F1), face(F0)), (smaller_radius(F0, F1) ; smaller_radius(F1, F0))).
% coaxial(F1, F2) ; smaller_radius(F0, F2) ; smaller_radius(F1, F0) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q2529, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (coaxial(F1, F2) ; smaller_radius(F0, F2) ; smaller_radius(F1, F0))).
% parallel(F1, F2) ; smaller_radius(F0, F2) ; smaller_radius(F1, F0) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q2530, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (parallel(F1, F2) ; smaller_radius(F0, F2) ; smaller_radius(F1, F0))).
% smaller_radius(F0, F1) ; smaller_radius(F1, F2) ; smaller_radius(F2, F0) :- face(F0), coaxial(F0, F1), coaxial(F0, F2).
clause(q2531, (coaxial(F0, F1), coaxial(F0, F2), face(F0)), (smaller_radius(F0, F1) ; smaller_radius(F1, F2) ; smaller_radius(F2, F0))).
% coaxial(F0, F2) ; smaller_radius(F2, F0) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q2532, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F2) ; smaller_radius(F2, F0) ; surface(F2, plane))).
% coaxial(F0, F2) ; smaller_radius(F2, F1) ; surface(F2, plane) :- face(F0), coaxial(F0, F1), parallel(F0, F2).
clause(q2533, (coaxial(F0, F1), face(F0), parallel(F0, F2)), (coaxial(F0, F2) ; smaller_radius(F2, F1) ; surface(F2, plane))).
% ex_coaxial__side_convex(F1) :- face(F0), coaxial(F0, F1), smaller_radius(F2, F0).
clause(q2534, (coaxial(F0, F1), face(F0), smaller_radius(F2, F0)), ex_coaxial__side_convex(F1)).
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
