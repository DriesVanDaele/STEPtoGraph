% Every geometric relation of the miners' language (claudien.REL without the topology
% face_edge/adjacent, which the description already holds), plus Hilbert's order between/3
% and its neighbour relation consecutive/2, each as a one-literal pattern: no mining, no
% selection, no hand-written combination.
pattern(coaxial, (coaxial(F0, F1))).
pattern(parallel, (parallel(F0, F1))).
pattern(perpendicular, (perpendicular(F0, F1))).
pattern(coplanar, (coplanar(F0, F1))).
pattern(concentric, (concentric(F0, F1))).
pattern(congruent, (congruent(F0, F1))).
pattern(same_radius, (same_radius(F0, F1))).
pattern(smaller_radius, (smaller_radius(F0, F1))).
pattern(same_area, (same_area(F0, F1))).
% equal_length dropped: over the inference limit on 12 parts (roles_no_eqlen.txt)
pattern(equal_length, (equal_length(E0, E1))).
pattern(between, (between(F0, F1, F2))).
pattern(consecutive, (consecutive(F0, F1))).
