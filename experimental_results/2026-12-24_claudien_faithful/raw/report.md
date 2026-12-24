# Claudien on the families benchmark

Body up to 4 literals and 3 variables, strict validity. 19249 distinct clauses (18644 rules, 605 constraints). 2214 rules hold in every family where their body occurs: truths of geometry or of the representation, or blind spots of the bias; 1801 of them are not entailed by simpler ones (relational/entail.py). The others are violated by some family. Below, only clauses not entailed by the general rules and simpler clauses of their family.

## Rules that hold everywhere (simplest first, first 40)

```prolog
convexity(E0, concave) ; convexity(E0, convex) ; convexity(E0, smooth) :- edge(E0).
ex_adjacent(F0) :- face(F0).
ex_adjacent_edge(E0) :- edge(E0).
ex_face_edge(F0) :- face(F0).
ex_face_edge_inv(E0) :- edge(E0).
side(F0, concave) ; side(F0, convex) ; surface(F0, plane) :- face(F0).
congruent(F0, F1) ; side(F0, convex) ; side(F1, convex) :- face(F0), same_area(F0, F1).
ex_parallel__surface_plane(F0) :- face(F0), parallel(F0, F1).
ex_same_area(F0) :- face(F0), congruent(F0, F1).
face_edge(F0, E0) :- face(F0), adjacent(F0, F1, E0).
same_area(F0, F1) :- face(F0), congruent(F0, F1).
side(F1, concave) ; side(F1, convex) ; surface(F0, plane) :- face(F0), same_area(F0, F1).
ex_adjacent__curve_circle(F0) :- face(F0), surface(F0, cylinder).
ex_face_edge__curve_circle(F0) :- face(F0), surface(F0, cylinder).
ex_parallel__surface_plane(F0) :- face(F0), surface(F0, cylinder).
side(F0, concave) ; side(F0, convex) :- face(F0), surface(F0, cylinder).
congruent(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), same_radius(F0, F1).
ex_adjacent__curve_circle(F0) :- face(F0), same_radius(F0, F1).
ex_adjacent__curve_circle(F0) :- face(F0), side(F0, concave).
ex_face_edge__curve_circle(F0) :- face(F0), same_radius(F0, F1).
ex_face_edge__curve_circle(F0) :- face(F0), side(F0, concave).
same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), same_radius(F0, F1).
side(F0, concave) ; side(F0, convex) :- face(F0), same_radius(F0, F1).
ex_adjacent__curve_circle(F0) :- face(F0), side(F0, convex).
ex_face_edge__curve_circle(F0) :- face(F0), side(F0, convex).
ex_parallel__surface_plane(F0) :- face(F0), side(F0, convex).
ex_perpendicular__surface_plane(F0) :- face(F0), perpendicular(F0, F1).
ex_adjacent__curve_circle(F0) :- face(F0), coaxial(F0, F1).
ex_adjacent__curve_circle(F0) :- face(F0), smaller_radius(F0, F1).
ex_adjacent__curve_circle(F1) :- face(F0), smaller_radius(F0, F1).
ex_face_edge__curve_circle(F0) :- face(F0), coaxial(F0, F1).
ex_face_edge__curve_circle(F0) :- face(F0), smaller_radius(F0, F1).
ex_face_edge__curve_circle(F1) :- face(F0), smaller_radius(F0, F1).
ex_parallel__surface_plane(F0) :- face(F0), coaxial(F0, F1).
ex_smaller_radius__surface_cylinder(F0) :- face(F0), smaller_radius(F0, F1).
ex_smaller_radius_inv__surface_cylinder(F1) :- face(F0), smaller_radius(F0, F1).
parallel(F0, F1) :- face(F0), coaxial(F0, F1).
same_radius(F0, F1) ; side(F0, convex) ; side(F1, convex) :- face(F0), coaxial(F0, F1).
side(F0, concave) ; side(F0, convex) :- face(F0), coaxial(F0, F1).
side(F0, concave) ; side(F0, convex) :- face(F0), smaller_radius(F0, F1).
```

## bolt

259 rules and 30 constraints valid in all 20 parts and not redundant; 157 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
side(F0, convex) ; surface(F0, plane) :- face(F0).
    % violated in 19 of the 21 other families where the body occurs
convexity(E0, convex) ; curve(E0, circle) :- edge(E0).
    % violated in 15 of the 21 other families where the body occurs
ex_perpendicular__side_convex(F0) :- face(F0), congruent(F0, F1).
    % violated in 21 of the 21 other families where the body occurs
curve(E0, line) ; side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
ex_adjacent__convexity_concave(F0) :- face(F0), surface(F0, cylinder).
    % violated in 19 of the 20 other families where the body occurs
ex_adjacent_edge__side_convex(E0) :- edge(E0), curve(E0, circle).
    % violated in 19 of the 20 other families where the body occurs
false :- face(F0), side(F0, concave).
    % violated in 19 of the 21 other families where the body occurs
side(F0, convex) :- face(F0), surface(F0, cylinder).
    % violated in 19 of the 20 other families where the body occurs
ex_adjacent__curve_line(F0) :- face(F0), congruent(F0, F1).
    % violated in 18 of the 21 other families where the body occurs
ex_adjacent__curve_line(F0) :- face(F0), same_area(F0, F1).
    % violated in 18 of the 21 other families where the body occurs
ex_congruent__surface_plane(F0) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
ex_congruent__surface_plane(F0) :- face(F0), same_area(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
coaxial(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
ex_equal_length__curve_circle(E0) :- edge(E0), convexity(E0, concave).
    % violated in 15 of the 17 other families where the body occurs
false :- face(F0), smaller_radius(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
```

## cam

255 rules and 17 constraints valid in all 20 parts and not redundant; 141 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
ex_adjacent_edge__surface_cylinder(E0) :- edge(E0).
    % violated in 20 of the 21 other families where the body occurs
convexity(E0, concave) ; curve(E0, circle) :- edge(E0).
    % violated in 17 of the 21 other families where the body occurs
ex_adjacent__curve_circle(F0) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
ex_parallel__surface_cylinder(F0) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
ex_adjacent__side_concave(F0) :- face(F0), congruent(F0, F1).
    % violated in 20 of the 21 other families where the body occurs
ex_adjacent__side_concave(F0) :- face(F0), same_area(F0, F1).
    % violated in 20 of the 21 other families where the body occurs
surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 20 of the 21 other families where the body occurs
congruent(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
ex_adjacent__side_convex(F0) :- face(F0), congruent(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
ex_adjacent__side_convex(F0) :- face(F0), same_area(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
false :- face(F0), same_radius(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
side(F1, concave) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
convexity(E0, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 18 of the 21 other families where the body occurs
convexity(E0, convex) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0).
    % violated in 18 of the 21 other families where the body occurs
```

## collar

1420 rules and 21 constraints valid in all 20 parts and not redundant; 766 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
convexity(E0, convex) :- edge(E0).
    % violated in 19 of the 21 other families where the body occurs
ex_perpendicular__side_concave(F0) :- face(F0).
    % violated in 19 of the 21 other families where the body occurs
ex_adjacent__curve_circle(F0) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
ex_parallel__surface_cylinder(F0) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
ex_adjacent__surface_plane(F0) :- face(F0).
    % violated in 12 of the 21 other families where the body occurs
ex_equal_length__convexity_convex(E0) :- edge(E0).
    % violated in 12 of the 21 other families where the body occurs
congruent(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
ex_adjacent__side_convex(F0) :- face(F0), congruent(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
ex_adjacent__side_convex(F0) :- face(F0), same_area(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
false :- edge(E0), convexity(E0, concave).
    % violated in 18 of the 21 other families where the body occurs
ex_coaxial__surface_cylinder(F0) :- face(F0), surface(F0, cylinder).
    % violated in 17 of the 20 other families where the body occurs
ex_adjacent__side_concave(F0) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
ex_adjacent__side_convex(F0) :- face(F0), same_radius(F0, F1).
    % violated in 16 of the 18 other families where the body occurs
ex_adjacent__surface_cylinder(F0) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
```

## flange

1042 rules and 22 constraints valid in all 20 parts and not redundant; 154 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
ex_parallel__side_concave(F0) :- face(F0).
    % violated in 20 of the 21 other families where the body occurs
ex_equal_length__curve_circle(E0) :- edge(E0).
    % violated in 19 of the 21 other families where the body occurs
ex_adjacent__curve_circle(F0) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
ex_parallel__surface_cylinder(F0) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
false :- edge(E0), curve(E0, line).
    % violated in 18 of the 21 other families where the body occurs
ex_adjacent__side_concave(F0) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
ex_adjacent__surface_cylinder(F0) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
ex_parallel__side_convex(F0) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), perpendicular(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
parallel(F0, F1) :- face(F0), adjacent(F0, F1, E0).
    % violated in 16 of the 21 other families where the body occurs
ex_adjacent__side_convex(F0) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
ex_parallel__side_convex(F0) :- face(F0), congruent(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
ex_parallel__side_convex(F0) :- face(F0), same_area(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
ex_smaller_radius__side_concave(F0) :- face(F0), same_radius(F0, F1).
    % violated in 15 of the 18 other families where the body occurs
convexity(E0, convex) ; convexity(E1, convex) :- edge(E0), equal_length(E0, E1).
    % violated in 14 of the 21 other families where the body occurs
```

## gear

298 rules and 39 constraints valid in all 20 parts and not redundant; 46 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
ex_adjacent_edge__surface_plane(E0) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
surface(F0, plane) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0).
    % violated in 11 of the 21 other families where the body occurs
parallel(F0, F1) ; surface(F1, cylinder) ; surface(F0, plane) :- face(F0), face_edge(F0, E0), face_edge(F1, E0).
    % violated in 14 of the 21 other families where the body occurs
same_radius(F0, F1) ; side(F2, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
    % violated in 14 of the 21 other families where the body occurs
same_radius(F0, F2) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
    % violated in 14 of the 21 other families where the body occurs
side(F0, concave) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
    % violated in 14 of the 21 other families where the body occurs
side(F0, concave) ; side(F2, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
    % violated in 14 of the 21 other families where the body occurs
side(F1, concave) ; side(F2, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
    % violated in 14 of the 21 other families where the body occurs
side(F1, concave) ; side(F2, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
    % violated in 14 of the 21 other families where the body occurs
side(F1, concave) ; surface(F0, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
    % violated in 14 of the 21 other families where the body occurs
side(F1, concave) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
    % violated in 14 of the 21 other families where the body occurs
side(F2, concave) ; surface(F0, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
    % violated in 14 of the 21 other families where the body occurs
side(F2, concave) ; surface(F1, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
    % violated in 14 of the 21 other families where the body occurs
smaller_radius(F0, F1) ; side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
    % violated in 14 of the 21 other families where the body occurs
smaller_radius(F0, F2) ; side(F2, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
    % violated in 14 of the 21 other families where the body occurs
```

## hex_nut

399 rules and 22 constraints valid in all 20 parts and not redundant; 257 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
convexity(E0, convex) :- edge(E0).
    % violated in 19 of the 21 other families where the body occurs
side(F0, concave) ; surface(F0, plane) :- face(F0).
    % violated in 16 of the 21 other families where the body occurs
ex_equal_length__convexity_convex(E0) :- edge(E0).
    % violated in 12 of the 21 other families where the body occurs
congruent(F0, F1) ; side(F0, concave) ; side(F1, concave) :- face(F0), parallel(F0, F1).
    % violated in 21 of the 21 other families where the body occurs
same_area(F0, F1) ; side(F0, concave) ; side(F1, concave) :- face(F0), parallel(F0, F1).
    % violated in 21 of the 21 other families where the body occurs
false :- edge(E0), convexity(E0, concave).
    % violated in 18 of the 21 other families where the body occurs
curve(E0, line) ; side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0).
    % violated in 16 of the 21 other families where the body occurs
ex_adjacent_edge__side_concave(E0) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
side(F0, concave) :- face(F0), surface(F0, cylinder).
    % violated in 16 of the 20 other families where the body occurs
coaxial(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
ex_congruent__surface_plane(F0) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
false :- face(F0), smaller_radius(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
same_radius(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
surface(F1, cone) ; surface(F0, plane) :- face(F0), congruent(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
```

## hinge

1336 rules and 19 constraints valid in all 20 parts and not redundant; 654 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
ex_perpendicular__side_concave(F0) :- face(F0).
    % violated in 19 of the 21 other families where the body occurs
ex_adjacent__surface_plane(F0) :- face(F0).
    % violated in 12 of the 21 other families where the body occurs
ex_equal_length__convexity_convex(E0) :- edge(E0).
    % violated in 12 of the 21 other families where the body occurs
ex_adjacent_edge__surface_plane(E0) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
ex_equal_length__convexity_smooth(E0) :- edge(E0), convexity(E0, concave).
    % violated in 16 of the 17 other families where the body occurs
ex_perpendicular__side_convex(F0) :- face(F0), same_radius(F0, F1).
    % violated in 16 of the 18 other families where the body occurs
ex_parallel__side_concave(F0) :- face(F0), congruent(F0, F1).
    % violated in 14 of the 21 other families where the body occurs
ex_parallel__side_concave(F0) :- face(F0), same_area(F0, F1).
    % violated in 14 of the 21 other families where the body occurs
convexity(E0, convex) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 13 of the 21 other families where the body occurs
ex_adjacent__convexity_concave(F0) :- face(F0), side(F0, convex).
    % violated in 13 of the 15 other families where the body occurs
ex_adjacent__curve_circle(F0) :- face(F0), congruent(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
ex_adjacent__curve_circle(F0) :- face(F0), parallel(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
ex_adjacent__curve_circle(F0) :- face(F0), same_area(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
ex_parallel__surface_cylinder(F0) :- face(F0), parallel(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
convexity(E0, convex) ; side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0).
    % violated in 12 of the 21 other families where the body occurs
```

## hole_plate

677 rules and 25 constraints valid in all 20 parts and not redundant; 214 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
ex_congruent(F0) :- face(F0).
    % violated in 21 of the 21 other families where the body occurs
convexity(E0, convex) ; convexity(E0, smooth) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
ex_adjacent__surface_plane(F0) :- face(F0).
    % violated in 12 of the 21 other families where the body occurs
ex_adjacent_edge__surface_plane(E0) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
congruent(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), parallel(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
false :- edge(E0), convexity(E0, concave).
    % violated in 18 of the 21 other families where the body occurs
convexity(E1, convex) ; convexity(E0, smooth) :- edge(E0), equal_length(E0, E1).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
ex_congruent__surface_cylinder(F0) :- face(F0), side(F0, concave).
    % violated in 14 of the 18 other families where the body occurs
convexity(E0, convex) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 13 of the 21 other families where the body occurs
ex_parallel__side_concave(F0) :- face(F0), surface(F0, cylinder).
    % violated in 13 of the 20 other families where the body occurs
convexity(E0, convex) ; side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0).
    % violated in 12 of the 21 other families where the body occurs
convexity(E0, convex) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 12 of the 21 other families where the body occurs
ex_parallel__side_concave(F0) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
```

## housing

143 rules and 60 constraints valid in all 20 parts and not redundant; 43 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
ex_adjacent_edge__surface_plane(E0) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
surface(F0, plane) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0).
    % violated in 11 of the 21 other families where the body occurs
ex_equal_length__convexity_concave(E0) :- edge(E0), convexity(E0, concave).
    % violated in 10 of the 17 other families where the body occurs
coplanar(F0, F1) ; curve(E0, line) ; surface(F0, cylinder) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
    % violated in 16 of the 21 other families where the body occurs
coplanar(F0, F1) ; curve(E0, line) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
coplanar(F0, F1) ; curve(E0, line) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
    % violated in 16 of the 21 other families where the body occurs
coplanar(F0, F1) ; curve(E0, line) ; surface(F1, cylinder) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
coplanar(F0, F1) ; same_radius(F0, F1) ; curve(E0, line) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
    % violated in 16 of the 21 other families where the body occurs
coplanar(F0, F1) ; same_radius(F0, F1) ; curve(E0, line) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
coplanar(F0, F1) ; same_radius(F0, F1) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
    % violated in 16 of the 21 other families where the body occurs
coplanar(F0, F1) ; surface(F0, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
    % violated in 16 of the 21 other families where the body occurs
coplanar(F0, F1) ; surface(F1, cylinder) ; surface(F2, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
    % violated in 16 of the 21 other families where the body occurs
coplanar(F0, F2) ; same_radius(F0, F2) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
    % violated in 16 of the 21 other families where the body occurs
coplanar(F0, F2) ; surface(F0, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
    % violated in 16 of the 21 other families where the body occurs
coplanar(F0, F2) ; surface(F2, cylinder) ; surface(F1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
    % violated in 16 of the 21 other families where the body occurs
```

## knob

1753 rules and 29 constraints valid in all 20 parts and not redundant; 819 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
ex_parallel__side_concave(F0) :- face(F0).
    % violated in 20 of the 21 other families where the body occurs
ex_parallel__side_convex(F0) :- face(F0).
    % violated in 20 of the 21 other families where the body occurs
ex_adjacent__curve_circle(F0) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
ex_parallel__surface_cylinder(F0) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
side(F1, concave) ; side(F0, convex) :- face(F0), congruent(F0, F1).
    % violated in 21 of the 21 other families where the body occurs
side(F1, concave) ; side(F0, convex) :- face(F0), same_area(F0, F1).
    % violated in 21 of the 21 other families where the body occurs
side(F1, convex) ; surface(F0, cylinder) :- face(F0), congruent(F0, F1).
    % violated in 21 of the 21 other families where the body occurs
side(F1, convex) ; surface(F0, cylinder) :- face(F0), same_area(F0, F1).
    % violated in 21 of the 21 other families where the body occurs
surface(F1, cylinder) ; surface(F0, torus) :- face(F0), congruent(F0, F1).
    % violated in 21 of the 21 other families where the body occurs
surface(F1, cylinder) ; surface(F0, torus) :- face(F0), same_area(F0, F1).
    % violated in 21 of the 21 other families where the body occurs
convexity(E0, smooth) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
ex_adjacent__curve_line(F0) :- face(F0), same_radius(F0, F1).
    % violated in 18 of the 18 other families where the body occurs
ex_adjacent_edge__surface_cylinder(E0) :- edge(E0), convexity(E0, convex).
    % violated in 18 of the 21 other families where the body occurs
curve(E0, circle) ; side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0).
    % violated in 17 of the 21 other families where the body occurs
ex_adjacent__surface_cylinder(F0) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
```

## l_bracket

550 rules and 73 constraints valid in all 20 parts and not redundant; 73 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
ex_adjacent__surface_plane(F0) :- face(F0).
    % violated in 12 of the 21 other families where the body occurs
side(F0, concave) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
side(F0, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
    % violated in 15 of the 20 other families where the body occurs
side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
    % violated in 15 of the 20 other families where the body occurs
ex_adjacent__curve_line(F1) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
    % violated in 13 of the 20 other families where the body occurs
false :- face(F0), coaxial(F0, F1), side(F0, convex).
    % violated in 13 of the 21 other families where the body occurs
side(F1, concave) ; surface(F1, plane) :- face(F0), parallel(F0, F1), side(F0, concave).
    % violated in 13 of the 18 other families where the body occurs
false :- face(F0), coaxial(F0, F1), smaller_radius(F0, F2).
    % violated in 12 of the 21 other families where the body occurs
convexity(E0, convex) ; side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
    % violated in 10 of the 20 other families where the body occurs
convexity(E0, convex) ; side(F0, concave) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
    % violated in 10 of the 20 other families where the body occurs
ex_adjacent__curve_line(F1) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
    % violated in 10 of the 18 other families where the body occurs
perpendicular(F0, F1) ; side(F2, concave) ; surface(F2, plane) :- face(F0), congruent(F0, F1), perpendicular(F0, F2).
    % violated in 8 of the 15 other families where the body occurs
perpendicular(F0, F2) ; side(F1, concave) ; surface(F1, plane) :- face(F0), perpendicular(F0, F1), same_area(F0, F2).
    % violated in 8 of the 15 other families where the body occurs
adjacent(F0, F1, E0) ; curve(E0, line) ; side(F0, concave) :- face(F0), face_edge(F1, E0), parallel(F0, F1), surface(F0, cylinder).
    % violated in 15 of the 20 other families where the body occurs
adjacent(F0, F1, E0) ; side(F1, concave) ; surface(F1, plane) :- face(F0), curve(E0, circle), face_edge(F0, E0), parallel(F0, F1).
    % violated in 15 of the 20 other families where the body occurs
```

## lid

255 rules and 19 constraints valid in all 20 parts and not redundant; 100 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
side(F0, concave) ; surface(F0, plane) :- face(F0).
    % violated in 16 of the 21 other families where the body occurs
ex_adjacent__surface_plane(F0) :- face(F0).
    % violated in 12 of the 21 other families where the body occurs
ex_equal_length__convexity_convex(E0) :- edge(E0).
    % violated in 12 of the 21 other families where the body occurs
ex_adjacent_edge__surface_plane(E0) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
ex_congruent__side_concave(F0) :- face(F0), surface(F0, cylinder).
    % violated in 18 of the 20 other families where the body occurs
curve(E0, line) ; side(F1, concave) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 17 of the 21 other families where the body occurs
perpendicular(F0, F1) ; side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0).
    % violated in 17 of the 21 other families where the body occurs
perpendicular(F0, F1) ; side(F1, concave) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 17 of the 21 other families where the body occurs
curve(E0, line) ; side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0).
    % violated in 16 of the 21 other families where the body occurs
ex_adjacent_edge__side_concave(E0) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
false :- face(F0), smaller_radius(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
same_radius(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
convexity(E0, convex) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
    % violated in 14 of the 21 other families where the body occurs
```

## pillow_block

1092 rules and 17 constraints valid in all 20 parts and not redundant; 503 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
ex_perpendicular__side_concave(F0) :- face(F0).
    % violated in 19 of the 21 other families where the body occurs
ex_adjacent__surface_plane(F0) :- face(F0).
    % violated in 12 of the 21 other families where the body occurs
ex_equal_length__convexity_convex(E0) :- edge(E0).
    % violated in 12 of the 21 other families where the body occurs
ex_adjacent_edge__surface_plane(E0) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
ex_equal_length__convexity_smooth(E0) :- edge(E0), convexity(E0, concave).
    % violated in 16 of the 17 other families where the body occurs
ex_perpendicular__side_convex(F0) :- face(F0), same_radius(F0, F1).
    % violated in 16 of the 18 other families where the body occurs
ex_smaller_radius__side_concave(F0) :- face(F0), same_radius(F0, F1).
    % violated in 15 of the 18 other families where the body occurs
ex_smaller_radius_inv__side_concave(F0) :- face(F0), coaxial(F0, F1).
    % violated in 13 of the 14 other families where the body occurs
convexity(E0, convex) ; convexity(E0, smooth) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
    % violated in 11 of the 21 other families where the body occurs
convexity(E0, convex) ; convexity(E0, smooth) ; surface(F0, plane) :- face(F0), face_edge(F0, E0).
    % violated in 11 of the 21 other families where the body occurs
ex_adjacent__convexity_smooth(F0) :- face(F0), side(F0, convex).
    % violated in 11 of the 15 other families where the body occurs
ex_adjacent__curve_line(F0) :- face(F0), side(F0, convex).
    % violated in 11 of the 15 other families where the body occurs
perpendicular(F0, F1) ; convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0).
    % violated in 11 of the 21 other families where the body occurs
surface(F0, plane) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0).
    % violated in 11 of the 21 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
```

## pocket_plate

1416 rules and 86 constraints valid in all 20 parts and not redundant; 377 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
ex_same_area__side_concave(F0) :- face(F0), surface(F0, cylinder).
    % violated in 17 of the 20 other families where the body occurs
convexity(E0, smooth) ; side(F0, concave) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
    % violated in 15 of the 21 other families where the body occurs
convexity(E0, smooth) ; side(F0, concave) ; surface(F0, plane) :- face(F0), face_edge(F0, E0).
    % violated in 15 of the 21 other families where the body occurs
ex_congruent__surface_cylinder(F0) :- face(F0), surface(F0, cylinder).
    % violated in 15 of the 20 other families where the body occurs
ex_congruent__side_concave(F0) :- face(F0), side(F0, concave).
    % violated in 13 of the 18 other families where the body occurs
ex_parallel__side_concave(F0) :- face(F0), surface(F0, cylinder).
    % violated in 13 of the 20 other families where the body occurs
convexity(E0, convex) ; convexity(E0, smooth) ; surface(F0, plane) :- face(F0), adjacent(F0, F1, E0).
    % violated in 11 of the 21 other families where the body occurs
convexity(E0, smooth) ; curve(E0, line) ; side(F0, concave) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
    % violated in 16 of the 21 other families where the body occurs
convexity(E0, smooth) ; curve(E0, line) ; side(F0, concave) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
convexity(E0, smooth) ; curve(E0, line) ; side(F1, concave) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
    % violated in 16 of the 21 other families where the body occurs
convexity(E0, smooth) ; curve(E0, line) ; side(F1, concave) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
convexity(E0, smooth) ; curve(E0, line) ; surface(F0, cylinder) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
    % violated in 16 of the 21 other families where the body occurs
convexity(E0, smooth) ; curve(E0, line) ; surface(F0, cylinder) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
convexity(E0, smooth) ; curve(E0, line) ; surface(F1, cylinder) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
    % violated in 16 of the 21 other families where the body occurs
convexity(E0, smooth) ; curve(E0, line) ; surface(F1, cylinder) :- face(F0), face_edge(F0, E0), same_area(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
```

## profile

224 rules and 17 constraints valid in all 20 parts and not redundant; 129 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
side(F0, concave) ; surface(F0, plane) :- face(F0).
    % violated in 16 of the 21 other families where the body occurs
ex_adjacent__surface_plane(F0) :- face(F0).
    % violated in 12 of the 21 other families where the body occurs
ex_equal_length__convexity_convex(E0) :- edge(E0).
    % violated in 12 of the 21 other families where the body occurs
ex_adjacent_edge__surface_plane(E0) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1).
    % violated in 20 of the 21 other families where the body occurs
false :- face(F0), same_radius(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
ex_adjacent__curve_line(F0) :- face(F0), congruent(F0, F1).
    % violated in 18 of the 21 other families where the body occurs
ex_adjacent__curve_line(F0) :- face(F0), same_area(F0, F1).
    % violated in 18 of the 21 other families where the body occurs
curve(E0, line) ; side(F1, concave) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 17 of the 21 other families where the body occurs
ex_congruent__surface_plane(F0) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
ex_congruent__surface_plane(F0) :- face(F0), same_area(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
perpendicular(F0, F1) ; side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0).
    % violated in 17 of the 21 other families where the body occurs
perpendicular(F0, F1) ; side(F1, concave) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 17 of the 21 other families where the body occurs
curve(E0, line) ; side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0).
    % violated in 16 of the 21 other families where the body occurs
ex_adjacent_edge__side_concave(E0) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
```

## pulley

3054 rules and 15 constraints valid in all 20 parts and not redundant; 914 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
ex_parallel__surface_cone(F0) :- face(F0).
    % violated in 21 of the 21 other families where the body occurs
ex_parallel__side_convex(F0) :- face(F0).
    % violated in 20 of the 21 other families where the body occurs
curve(E0, circle) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
ex_adjacent__curve_circle(F0) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
ex_parallel__surface_cylinder(F0) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
coaxial(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
convexity(E0, concave) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
ex_adjacent_edge__surface_cylinder(E0) :- edge(E0), equal_length(E0, E1).
    % violated in 19 of the 21 other families where the body occurs
same_area(F0, F1) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
side(F0, convex) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
side(F1, concave) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
surface(F0, cone) ; surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
coaxial(F0, F1) ; convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0).
    % violated in 18 of the 21 other families where the body occurs
convexity(E0, convex) ; surface(F0, cone) :- face(F0), adjacent(F0, F1, E0).
    % violated in 18 of the 21 other families where the body occurs
convexity(E0, convex) ; surface(F0, cone) :- face(F0), face_edge(F0, E0).
    % violated in 18 of the 21 other families where the body occurs
```

## ribbed_plate

27 rules and 10 constraints valid in all 20 parts and not redundant; 11 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
ex_adjacent__curve_line(F0) :- face(F0).
    % violated in 21 of the 21 other families where the body occurs
ex_equal_length__curve_line(E0) :- edge(E0).
    % violated in 21 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0).
    % violated in 21 of the 21 other families where the body occurs
ex_adjacent__surface_plane(F0) :- face(F0).
    % violated in 12 of the 21 other families where the body occurs
ex_equal_length__convexity_convex(E0) :- edge(E0).
    % violated in 12 of the 21 other families where the body occurs
ex_adjacent_edge__surface_plane(E0) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
false :- edge(E0), curve(E0, circle).
    % violated in 21 of the 21 other families where the body occurs
perpendicular(F0, F1) :- face(F0), adjacent(F0, F1, E0).
    % violated in 21 of the 21 other families where the body occurs
ex_equal_length__convexity_concave(E0) :- edge(E0), convexity(E0, concave).
    % violated in 10 of the 17 other families where the body occurs
ex_congruent__surface_plane(F2) :- face(F0), coplanar(F0, F1), perpendicular(F0, F2).
    % violated in 3 of the 5 other families where the body occurs
ex_equal_length__convexity_concave(E2) :- edge(E0), convexity(E0, concave), equal_length(E0, E1), equal_length(E1, E2).
    % violated in 8 of the 15 other families where the body occurs
```

## shaft

334 rules and 47 constraints valid in all 20 parts and not redundant; 123 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
side(F0, convex) ; surface(F0, plane) :- face(F0).
    % violated in 19 of the 21 other families where the body occurs
convexity(E0, concave) ; side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0).
    % violated in 21 of the 21 other families where the body occurs
ex_adjacent_edge__side_convex(E0) :- edge(E0), convexity(E0, convex).
    % violated in 21 of the 21 other families where the body occurs
ex_coaxial__side_convex(F0) :- face(F0), surface(F0, cylinder).
    % violated in 20 of the 20 other families where the body occurs
perpendicular(F0, F1) ; side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0).
    % violated in 20 of the 21 other families where the body occurs
curve(E0, line) ; side(F0, convex) ; side(F1, convex) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
ex_adjacent_edge__side_convex(E0) :- edge(E0), curve(E0, circle).
    % violated in 19 of the 20 other families where the body occurs
ex_parallel__side_convex(F0) :- face(F0), parallel(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
false :- face(F0), side(F0, concave).
    % violated in 19 of the 21 other families where the body occurs
side(F0, convex) :- face(F0), surface(F0, cylinder).
    % violated in 19 of the 20 other families where the body occurs
ex_coaxial__surface_cylinder(F0) :- face(F0), surface(F0, cylinder).
    % violated in 17 of the 20 other families where the body occurs
convexity(E1, concave) ; curve(E0, circle) :- edge(E0), equal_length(E0, E1).
    % violated in 16 of the 21 other families where the body occurs
coaxial(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
ex_adjacent__side_convex(F0) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
coaxial(F0, F1) :- face(F0), smaller_radius(F0, F1).
    % violated in 13 of the 14 other families where the body occurs
```

## tube

526 rules and 22 constraints valid in all 20 parts and not redundant; 195 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
ex_adjacent_edge__surface_cylinder(E0) :- edge(E0).
    % violated in 20 of the 21 other families where the body occurs
ex_equal_length__curve_circle(E0) :- edge(E0).
    % violated in 19 of the 21 other families where the body occurs
ex_adjacent__curve_circle(F0) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
ex_parallel__surface_cylinder(F0) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
ex_adjacent_edge__surface_plane(E0) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 20 of the 21 other families where the body occurs
side(F1, concave) ; side(F1, convex) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
false :- edge(E0), curve(E0, line).
    % violated in 18 of the 21 other families where the body occurs
ex_adjacent__side_concave(F0) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
ex_adjacent__surface_cylinder(F0) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
ex_parallel__side_convex(F0) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), perpendicular(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
parallel(F0, F1) :- face(F0), adjacent(F0, F1, E0).
    % violated in 16 of the 21 other families where the body occurs
ex_adjacent__side_convex(F0) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
ex_parallel__side_concave(F0) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
```

## u_channel

362 rules and 15 constraints valid in all 20 parts and not redundant; 186 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
side(F0, concave) ; surface(F0, plane) :- face(F0).
    % violated in 16 of the 21 other families where the body occurs
ex_adjacent__surface_plane(F0) :- face(F0).
    % violated in 12 of the 21 other families where the body occurs
ex_equal_length__convexity_convex(E0) :- edge(E0).
    % violated in 12 of the 21 other families where the body occurs
ex_adjacent_edge__surface_plane(E0) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
congruent(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1).
    % violated in 18 of the 21 other families where the body occurs
ex_congruent__side_concave(F0) :- face(F0), surface(F0, cylinder).
    % violated in 18 of the 20 other families where the body occurs
same_area(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1).
    % violated in 18 of the 21 other families where the body occurs
curve(E0, line) ; side(F1, concave) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 17 of the 21 other families where the body occurs
perpendicular(F0, F1) ; side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0).
    % violated in 17 of the 21 other families where the body occurs
perpendicular(F0, F1) ; side(F1, concave) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 17 of the 21 other families where the body occurs
curve(E0, line) ; side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0).
    % violated in 16 of the 21 other families where the body occurs
ex_adjacent_edge__side_concave(E0) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
false :- face(F0), smaller_radius(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
```

## washer

704 rules and 18 constraints valid in all 20 parts and not redundant; 365 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
convexity(E0, convex) :- edge(E0).
    % violated in 19 of the 21 other families where the body occurs
ex_equal_length__curve_circle(E0) :- edge(E0).
    % violated in 19 of the 21 other families where the body occurs
ex_adjacent__curve_circle(F0) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
ex_parallel__surface_cylinder(F0) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
ex_equal_length__convexity_convex(E0) :- edge(E0).
    % violated in 12 of the 21 other families where the body occurs
ex_adjacent__side_concave(F0) :- face(F0), congruent(F0, F1).
    % violated in 20 of the 21 other families where the body occurs
ex_adjacent__side_concave(F0) :- face(F0), same_area(F0, F1).
    % violated in 20 of the 21 other families where the body occurs
false :- edge(E0), convexity(E0, concave).
    % violated in 18 of the 21 other families where the body occurs
false :- edge(E0), curve(E0, line).
    % violated in 18 of the 21 other families where the body occurs
ex_adjacent__surface_cylinder(F0) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
ex_adjacent__surface_cylinder(F0) :- face(F0), same_area(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
ex_coaxial__side_convex(F0) :- face(F0), side(F0, concave).
    % violated in 17 of the 18 other families where the body occurs
ex_coaxial__surface_cylinder(F0) :- face(F0), surface(F0, cylinder).
    % violated in 17 of the 20 other families where the body occurs
ex_adjacent__side_concave(F0) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
ex_adjacent__surface_cylinder(F0) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
```

## z_bracket

248 rules and 16 constraints valid in all 20 parts and not redundant; 126 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
side(F0, concave) ; surface(F0, plane) :- face(F0).
    % violated in 16 of the 21 other families where the body occurs
ex_adjacent__surface_plane(F0) :- face(F0).
    % violated in 12 of the 21 other families where the body occurs
ex_equal_length__convexity_convex(E0) :- edge(E0).
    % violated in 12 of the 21 other families where the body occurs
ex_adjacent_edge__surface_plane(E0) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
congruent(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1).
    % violated in 18 of the 21 other families where the body occurs
ex_congruent__side_concave(F0) :- face(F0), surface(F0, cylinder).
    % violated in 18 of the 20 other families where the body occurs
same_area(F0, F1) ; surface(F0, plane) ; surface(F1, plane) :- face(F0), parallel(F0, F1).
    % violated in 18 of the 21 other families where the body occurs
curve(E0, line) ; side(F1, concave) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 17 of the 21 other families where the body occurs
perpendicular(F0, F1) ; side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0).
    % violated in 17 of the 21 other families where the body occurs
perpendicular(F0, F1) ; side(F1, concave) ; surface(F0, cylinder) :- face(F0), adjacent(F0, F1, E0).
    % violated in 17 of the 21 other families where the body occurs
curve(E0, line) ; side(F0, concave) ; side(F1, concave) :- face(F0), adjacent(F0, F1, E0).
    % violated in 16 of the 21 other families where the body occurs
ex_adjacent_edge__side_concave(E0) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
false :- face(F0), smaller_radius(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
```
