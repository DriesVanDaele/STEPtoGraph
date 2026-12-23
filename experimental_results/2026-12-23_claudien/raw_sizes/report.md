# Claudien on the families benchmark

Body up to 4 literals and 3 variables, confidence 0.95. 7827 distinct clauses (7252 rules, 575 constraints). 743 rules hold in every family where their body occurs: truths of geometry or of the representation, or blind spots of the bias; 302 of them are not entailed by simpler ones (relational/entail.py). The others are violated by some family. Below, only clauses not entailed by the general rules and simpler clauses of their family.

## Rules that hold everywhere (simplest first, first 40)

```prolog
adjacent(F0, Fh1, Eh1) :- face(F0).
adjacent(Fh1, Fh2, E0) :- edge(E0).
face_edge(F0, Eh1) :- face(F0).
face_edge(Fh1, E0) :- edge(E0).
face_edge(F1, E0) :- face(F0), adjacent(F0, F1, E0).
parallel(F0, Fh1), surface(Fh1, plane) :- face(F0), parallel(F0, F1).
same_area(F0, F1) :- face(F0), congruent(F0, F1).
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), surface(F0, cylinder).
face_edge(F0, Eh1), curve(Eh1, circle) :- face(F0), surface(F0, cylinder).
parallel(F0, Fh1), surface(Fh1, plane) :- face(F0), surface(F0, cylinder).
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), same_radius(F0, F1).
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), side(F0, concave).
face_edge(F0, Eh1), curve(Eh1, circle) :- face(F0), side(F0, concave).
face_edge(F1, Eh1), curve(Eh1, circle) :- face(F0), same_radius(F0, F1).
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), side(F0, convex).
face_edge(F0, Eh1), curve(Eh1, circle) :- face(F0), side(F0, convex).
parallel(F0, Fh1), surface(Fh1, plane) :- face(F0), side(F0, convex).
perpendicular(F0, Fh1), surface(Fh1, plane) :- face(F0), perpendicular(F0, F1).
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), coaxial(F0, F1).
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), smaller_radius(F0, F1).
adjacent(F1, Fh1, Eh1), curve(Eh1, circle) :- face(F0), smaller_radius(F0, F1).
face_edge(F0, Eh1), curve(Eh1, circle) :- face(F0), smaller_radius(F0, F1).
face_edge(F1, Eh1), curve(Eh1, circle) :- face(F0), coaxial(F0, F1).
face_edge(F1, Eh1), curve(Eh1, circle) :- face(F0), smaller_radius(F0, F1).
parallel(F0, F1) :- face(F0), coaxial(F0, F1).
parallel(F0, Fh1), surface(Fh1, plane) :- face(F0), coaxial(F0, F1).
smaller_radius(F0, Fh1), surface(Fh1, cylinder) :- face(F0), smaller_radius(F0, F1).
smaller_radius(Fh1, F1), surface(Fh1, cylinder) :- face(F0), smaller_radius(F0, F1).
adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), surface(F0, cone).
coaxial(F0, Fh1), surface(Fh1, cylinder) :- face(F0), surface(F0, cone).
parallel(F0, F1) :- face(F0), coplanar(F0, F1).
surface(F0, plane) :- face(F0), coplanar(F0, F1).
adjacent(F0, Fh1, Eh1), convexity(Eh1, convex) :- face(F0), convexity(E0, convex), face_edge(F0, E0).
adjacent(Fh1, Fh2, E0), surface(Fh1, plane) :- face(F0), face_edge(F0, E0), surface(F0, plane).
congruent(F2, Fh1) :- face(F0), congruent(F0, F1), same_area(F0, F2).
parallel(F1, Fh1), surface(Fh1, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
parallel(F2, Fh1), surface(Fh1, plane) :- face(F0), parallel(F0, F1), same_area(F0, F2).
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), curve(E0, circle), face_edge(F0, E0).
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
```

## bolt

32 rules and 20 constraints valid in all 20 parts and not redundant; 29 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
convexity(E0, convex) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, convex) :- face(F0), congruent(F0, F1).
    % violated in 21 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), convexity(Eh1, concave) :- face(F0), surface(F0, cylinder).
    % violated in 19 of the 20 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- edge(E0), curve(E0, circle).
    % violated in 19 of the 20 other families where the body occurs
false :- face(F0), side(F0, concave).
    % violated in 19 of the 21 other families where the body occurs
side(F0, convex) :- face(F0), surface(F0, cylinder).
    % violated in 19 of the 20 other families where the body occurs
curve(E1, line) :- edge(E0), equal_length(E0, E1).
    % violated in 17 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0), congruent(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), smaller_radius(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
curve(E0, circle) :- edge(E0), convexity(E0, concave).
    % violated in 14 of the 17 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- edge(E0), convexity(E0, concave).
    % violated in 12 of the 17 other families where the body occurs
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- edge(E0), convexity(E0, concave).
    % violated in 12 of the 17 other families where the body occurs
congruent(F0, F2) :- face(F0), congruent(F0, F1), parallel(F0, F2).
    % violated in 21 of the 21 other families where the body occurs
false :- face(F0), congruent(F0, F1), same_radius(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
false :- edge(E0), convexity(E0, concave), curve(E0, line).
    % violated in 13 of the 21 other families where the body occurs
```

## cam

53 rules and 19 constraints valid in all 20 parts and not redundant; 35 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- edge(E0).
    % violated in 20 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
false :- face(F0), same_radius(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
curve(E0, circle) :- edge(E0), convexity(E0, convex).
    % violated in 17 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, concave) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), perpendicular(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
parallel(F0, F1) :- face(F0), adjacent(F0, F1, E0).
    % violated in 16 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0), congruent(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, plane) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
convexity(E0, convex) :- edge(E0), equal_length(E0, E1).
    % violated in 14 of the 21 other families where the body occurs
```

## collar

109 rules and 22 constraints valid in all 20 parts and not redundant; 77 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0).
    % violated in 19 of the 21 other families where the body occurs
convexity(E0, convex) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, convex) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), congruent(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
false :- edge(E0), convexity(E0, concave).
    % violated in 18 of the 21 other families where the body occurs
coaxial(F0, Fh1), surface(Fh1, cylinder) :- face(F0), surface(F0, cylinder).
    % violated in 17 of the 20 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, concave) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
coaxial(F0, Fh1), surface(Fh1, cylinder) :- face(F0), side(F0, concave).
    % violated in 16 of the 18 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, convex) :- face(F0), same_radius(F0, F1).
    % violated in 16 of the 18 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, plane) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
```

## flange

65 rules and 21 constraints valid in all 20 parts and not redundant; 26 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
parallel(F0, Fh1), side(Fh1, concave) :- face(F0).
    % violated in 20 of the 21 other families where the body occurs
equal_length(E0, Eh1), curve(Eh1, circle) :- edge(E0).
    % violated in 19 of the 21 other families where the body occurs
curve(E0, circle) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
false :- edge(E0), curve(E0, line).
    % violated in 18 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, concave) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), perpendicular(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
parallel(F1, Fh1), side(Fh1, convex) :- face(F0), congruent(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
smaller_radius(F0, Fh1), side(Fh1, concave) :- face(F0), same_radius(F0, F1).
    % violated in 15 of the 18 other families where the body occurs
convexity(E0, convex) :- edge(E0), equal_length(E0, E1).
    % violated in 14 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
congruent(F1, Fh1), side(Fh1, concave) :- face(F0), same_radius(F0, F1).
    % violated in 9 of the 18 other families where the body occurs
smaller_radius(F0, Fh1), side(Fh1, convex) :- face(F0), side(F0, concave).
    % violated in 9 of the 18 other families where the body occurs
adjacent(Fh1, Fh2, E1), side(Fh1, concave) :- edge(E0), equal_length(E0, E1), equal_length(E0, E2).
    % violated in 21 of the 21 other families where the body occurs
```

## gear

33 rules and 20 constraints valid in all 20 parts and not redundant; 13 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, convex) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0), face_edge(F0, E0).
    % violated in 19 of the 21 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1).
    % violated in 18 of the 21 other families where the body occurs
curve(E1, line) :- edge(E0), equal_length(E0, E1).
    % violated in 17 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0), congruent(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, concave) :- edge(E0), convexity(E0, concave).
    % violated in 9 of the 17 other families where the body occurs
convexity(E1, convex) :- face(F0), face_edge(F0, E0), face_edge(F0, E1).
    % violated in 17 of the 21 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, plane) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
    % violated in 15 of the 17 other families where the body occurs
convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0), perpendicular(F0, F1).
    % violated in 12 of the 15 other families where the body occurs
curve(E0, circle) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
    % violated in 10 of the 20 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, plane) :- face(F0), convexity(E0, concave), equal_length(E0, E1), face_edge(F0, E1).
    % violated in 14 of the 15 other families where the body occurs
false :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave), perpendicular(F0, F1).
    % violated in 11 of the 21 other families where the body occurs
```

## hex_nut

28 rules and 18 constraints valid in all 20 parts and not redundant; 21 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
convexity(E0, convex) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, convex) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
congruent(F0, Fh1) :- face(F0), face_edge(F0, E0).
    % violated in 19 of the 21 other families where the body occurs
false :- edge(E0), convexity(E0, concave).
    % violated in 18 of the 21 other families where the body occurs
curve(E1, line) :- edge(E0), equal_length(E0, E1).
    % violated in 17 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
side(F0, concave) :- face(F0), surface(F0, cylinder).
    % violated in 16 of the 20 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, plane) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
false :- face(F0), smaller_radius(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
adjacent(F1, Fh1, Eh1), side(Fh1, concave) :- face(F0), parallel(F0, F1), side(F0, concave).
    % violated in 17 of the 18 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1), congruent(F0, F2).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), congruent(F0, F1), surface(F0, cylinder).
    % violated in 15 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0), congruent(F0, F1), congruent(F0, F2).
    % violated in 15 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0), curve(E0, line), face_edge(F0, E0).
    % violated in 9 of the 17 other families where the body occurs
```

## hinge

107 rules and 23 constraints valid in all 20 parts and not redundant; 64 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0).
    % violated in 19 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, convex) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, smooth) :- edge(E0), convexity(E0, concave).
    % violated in 16 of the 17 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, convex) :- face(F0), same_radius(F0, F1).
    % violated in 16 of the 18 other families where the body occurs
parallel(F1, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1).
    % violated in 14 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), convexity(Eh1, concave) :- face(F0), side(F0, convex).
    % violated in 13 of the 15 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), congruent(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), parallel(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0), congruent(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0), parallel(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- edge(E0), convexity(E0, concave).
    % violated in 12 of the 17 other families where the body occurs
adjacent(F0, Fh1, Eh1), convexity(Eh1, smooth) :- face(F0), side(F0, convex).
    % violated in 11 of the 15 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
congruent(F0, F1) :- face(F0), same_radius(F0, F1).
    % violated in 9 of the 18 other families where the body occurs
```

## hole_plate

45 rules and 21 constraints valid in all 20 parts and not redundant; 19 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
congruent(F0, Fh1) :- face(F0).
    % violated in 21 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
false :- edge(E0), convexity(E0, concave).
    % violated in 18 of the 21 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), surface(F0, cylinder).
    % violated in 13 of the 20 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
congruent(F0, F1) :- face(F0), same_radius(F0, F1).
    % violated in 9 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), curve(E0, circle), face_edge(F0, E0).
    % violated in 14 of the 20 other families where the body occurs
convexity(E1, convex) :- edge(E0), convexity(E0, convex), equal_length(E0, E1).
    % violated in 13 of the 21 other families where the body occurs
convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
    % violated in 11 of the 20 other families where the body occurs
surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
    % violated in 11 of the 20 other families where the body occurs
congruent(F0, F1) :- face(F0), parallel(F0, F1), surface(F0, plane), surface(F1, plane).
    % violated in 16 of the 21 other families where the body occurs
convexity(E0, convex) :- face(F0), face_edge(F0, E0), parallel(F0, F1), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), parallel(F0, F1), parallel(F0, F2), parallel(F1, F2).
    % violated in 11 of the 21 other families where the body occurs
```

## housing

16 rules and 27 constraints valid in all 20 parts and not redundant; 3 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
equal_length(E0, Eh1), convexity(Eh1, concave) :- edge(E0), convexity(E0, concave).
    % violated in 9 of the 17 other families where the body occurs
surface(F2, plane) :- face(F0), parallel(F0, F1), perpendicular(F0, F2).
    % violated in 13 of the 15 other families where the body occurs
surface(F0, plane) :- face(F0), curve(E0, line), face_edge(F0, E0).
    % violated in 9 of the 17 other families where the body occurs
```

## knob

101 rules and 29 constraints valid in all 20 parts and not redundant; 61 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
parallel(F0, Fh1), side(Fh1, concave) :- face(F0).
    % violated in 20 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0).
    % violated in 20 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, line) :- face(F0), same_radius(F0, F1).
    % violated in 18 of the 18 other families where the body occurs
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- edge(E0), convexity(E0, convex).
    % violated in 18 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), convexity(E0, concave).
    % violated in 17 of the 17 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), curve(E0, line).
    % violated in 17 of the 17 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- edge(E0), curve(E0, line).
    % violated in 16 of the 17 other families where the body occurs
false :- face(F0), perpendicular(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
parallel(F0, F1) :- face(F0), adjacent(F0, F1, E0).
    % violated in 16 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, concave) :- face(F0), side(F0, convex).
    % violated in 14 of the 15 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, line).
    % violated in 14 of the 17 other families where the body occurs
coaxial(F0, Fh1), side(Fh1, convex) :- face(F0), side(F0, convex).
    % violated in 13 of the 15 other families where the body occurs
```

## l_bracket

28 rules and 38 constraints valid in all 20 parts and not redundant; 7 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
adjacent(F1, Fh1, Eh1), curve(Eh1, line) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
    % violated in 13 of the 20 other families where the body occurs
adjacent(F1, Fh1, Eh1), curve(Eh1, line) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
    % violated in 10 of the 18 other families where the body occurs
false :- face(F0), parallel(F0, F1), side(F1, convex), surface(F0, cylinder).
    % violated in 15 of the 21 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1), parallel(F0, F1), surface(F0, plane).
    % violated in 14 of the 20 other families where the body occurs
false :- face(F0), parallel(F0, F1), side(F0, concave), side(F1, convex).
    % violated in 13 of the 21 other families where the body occurs
convexity(E0, convex) :- face(F0), congruent(F0, F1), face_edge(F0, E0), perpendicular(F0, F1).
    % violated in 2 of the 2 other families where the body occurs
```

## lid

44 rules and 19 constraints valid in all 20 parts and not redundant; 25 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, convex) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
side(F0, concave) :- face(F0), surface(F0, cylinder).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
false :- face(F0), smaller_radius(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
congruent(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 13 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, concave) :- edge(E0), convexity(E0, concave).
    % violated in 9 of the 17 other families where the body occurs
adjacent(F1, Fh1, Eh1), convexity(Eh1, concave) :- face(F0), coplanar(F0, F1).
    % violated in 4 of the 5 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, line) :- face(F0), face_edge(F0, E0), face_edge(F0, E1).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), curve(E0, circle), face_edge(F0, E0).
    % violated in 14 of the 20 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1), surface(F0, plane).
    % violated in 14 of the 20 other families where the body occurs
```

## pillow_block

121 rules and 19 constraints valid in all 20 parts and not redundant; 64 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0).
    % violated in 19 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, convex) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, smooth) :- edge(E0), convexity(E0, concave).
    % violated in 16 of the 17 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, convex) :- face(F0), same_radius(F0, F1).
    % violated in 16 of the 18 other families where the body occurs
smaller_radius(F0, Fh1), side(Fh1, concave) :- face(F0), same_radius(F0, F1).
    % violated in 15 of the 18 other families where the body occurs
smaller_radius(Fh1, F0), surface(Fh1, cylinder) :- face(F0), coaxial(F0, F1).
    % violated in 13 of the 14 other families where the body occurs
adjacent(F0, Fh1, Eh1), convexity(Eh1, smooth) :- face(F0), side(F0, convex).
    % violated in 11 of the 15 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
congruent(F0, F1) :- face(F0), same_radius(F0, F1).
    % violated in 9 of the 18 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, concave) :- edge(E0), convexity(E0, concave).
    % violated in 9 of the 17 other families where the body occurs
smaller_radius(F0, Fh1), side(Fh1, convex) :- face(F0), side(F0, concave).
    % violated in 9 of the 18 other families where the body occurs
surface(F1, cylinder) :- face(F0), coaxial(F0, F1).
    % violated in 8 of the 14 other families where the body occurs
side(F0, concave) :- face(F0), smaller_radius(F0, F1).
    % violated in 7 of the 14 other families where the body occurs
adjacent(F1, Fh1, Eh1), side(Fh1, concave) :- face(F0), coplanar(F0, F1).
    % violated in 5 of the 5 other families where the body occurs
```

## pocket_plate

80 rules and 38 constraints valid in all 20 parts and not redundant; 24 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
same_area(F0, Fh1), side(Fh1, concave) :- face(F0), surface(F0, cylinder).
    % violated in 17 of the 20 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, cylinder) :- face(F0), surface(F0, cylinder).
    % violated in 15 of the 20 other families where the body occurs
congruent(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 13 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), surface(F0, cylinder).
    % violated in 13 of the 20 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), convexity(E0, convex), curve(E0, circle).
    % violated in 15 of the 20 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1), surface(F0, plane).
    % violated in 14 of the 20 other families where the body occurs
parallel(F1, Fh1), side(Fh1, concave) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
    % violated in 13 of the 20 other families where the body occurs
adjacent(F1, Fh1, Eh1), side(Fh1, concave) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
    % violated in 11 of the 20 other families where the body occurs
adjacent(F1, Fh1, Eh1), surface(Fh1, plane) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
    % violated in 11 of the 20 other families where the body occurs
congruent(F1, Fh1) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle), surface(F0, plane).
    % violated in 15 of the 20 other families where the body occurs
false :- face(F0), convexity(E0, convex), face_edge(F0, E0), side(F0, convex).
    % violated in 15 of the 21 other families where the body occurs
side(F0, concave) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1), surface(F0, cylinder).
    % violated in 15 of the 20 other families where the body occurs
side(F0, concave) :- face(F0), convexity(E0, convex), face_edge(F0, E0), surface(F0, cylinder).
    % violated in 15 of the 20 other families where the body occurs
adjacent(F2, Fh1, Eh1), curve(Eh1, line) :- face(F0), congruent(F0, F1), parallel(F0, F2), surface(F0, plane).
    % violated in 14 of the 20 other families where the body occurs
congruent(F2, Fh1) :- face(F0), congruent(F0, F1), parallel(F0, F2), surface(F0, plane).
    % violated in 14 of the 20 other families where the body occurs
```

## profile

35 rules and 16 constraints valid in all 20 parts and not redundant; 24 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, convex) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
false :- face(F0), same_radius(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0), face_edge(F0, E0).
    % violated in 19 of the 21 other families where the body occurs
curve(E1, line) :- edge(E0), equal_length(E0, E1).
    % violated in 17 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
side(F0, concave) :- face(F0), surface(F0, cylinder).
    % violated in 16 of the 20 other families where the body occurs
surface(F0, plane) :- face(F0), congruent(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, plane) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
false :- face(F0), smaller_radius(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, concave) :- edge(E0), convexity(E0, concave).
    % violated in 9 of the 17 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0), coplanar(F0, F1).
    % violated in 4 of the 5 other families where the body occurs
```

## pulley

137 rules and 14 constraints valid in all 20 parts and not redundant; 92 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
parallel(F0, Fh1), surface(Fh1, cone) :- face(F0).
    % violated in 21 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0).
    % violated in 20 of the 21 other families where the body occurs
curve(E0, circle) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- edge(E0), convexity(E0, convex).
    % violated in 18 of the 21 other families where the body occurs
false :- edge(E0), curve(E0, line).
    % violated in 18 of the 21 other families where the body occurs
smaller_radius(F0, Fh1), surface(Fh1, cone) :- face(F0), side(F0, concave).
    % violated in 18 of the 18 other families where the body occurs
adjacent(Fh1, Fh2, E0), surface(Fh1, cone) :- edge(E0), convexity(E0, concave).
    % violated in 17 of the 17 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, concave) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), perpendicular(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
parallel(F0, F1) :- face(F0), adjacent(F0, F1, E0).
    % violated in 16 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, cone) :- face(F0), side(F0, convex).
    % violated in 15 of the 15 other families where the body occurs
coaxial(F0, Fh1), surface(Fh1, cone) :- face(F0), side(F0, convex).
    % violated in 15 of the 15 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, plane) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
```

## ribbed_plate

14 rules and 10 constraints valid in all 20 parts and not redundant; 8 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
curve(E0, line) :- edge(E0).
    % violated in 21 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0).
    % violated in 21 of the 21 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, convex) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
false :- edge(E0), curve(E0, circle).
    % violated in 21 of the 21 other families where the body occurs
perpendicular(F0, F1) :- face(F0), adjacent(F0, F1, E0).
    % violated in 21 of the 21 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, concave) :- edge(E0), convexity(E0, concave).
    % violated in 9 of the 17 other families where the body occurs
congruent(F2, Fh1), surface(Fh1, plane) :- face(F0), coplanar(F0, F1), perpendicular(F0, F2).
    % violated in 3 of the 5 other families where the body occurs
convexity(E1, convex) :- face(F0), convexity(E0, convex), face_edge(F0, E0), face_edge(F0, E1).
    % violated in 14 of the 21 other families where the body occurs
```

## shaft

40 rules and 23 constraints valid in all 20 parts and not redundant; 25 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- edge(E0), convexity(E0, convex).
    % violated in 21 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- edge(E0), curve(E0, circle).
    % violated in 19 of the 20 other families where the body occurs
false :- face(F0), side(F0, concave).
    % violated in 19 of the 21 other families where the body occurs
parallel(F1, Fh1), side(Fh1, convex) :- face(F0), parallel(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
side(F0, convex) :- face(F0), surface(F0, cylinder).
    % violated in 19 of the 20 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), parallel(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
coaxial(F0, F1) :- face(F0), smaller_radius(F0, F1).
    % violated in 13 of the 14 other families where the body occurs
coaxial(F0, Fh1), side(Fh1, convex) :- face(F0), side(F0, convex).
    % violated in 13 of the 15 other families where the body occurs
parallel(F1, Fh1), surface(Fh1, cylinder) :- face(F0), parallel(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
side(F1, convex) :- face(F0), coaxial(F0, F1).
    % violated in 13 of the 14 other families where the body occurs
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- edge(E0), convexity(E0, convex), equal_length(E0, E1).
    % violated in 17 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E1), surface(Fh1, cylinder) :- edge(E0), convexity(E0, convex), equal_length(E0, E1).
    % violated in 17 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0), curve(E0, circle), face_edge(F0, E0).
    % violated in 17 of the 20 other families where the body occurs
curve(E0, circle) :- edge(E0), convexity(E0, convex), equal_length(E0, E1).
    % violated in 16 of the 21 other families where the body occurs
```

## tube

55 rules and 23 constraints valid in all 20 parts and not redundant; 24 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- edge(E0).
    % violated in 20 of the 21 other families where the body occurs
equal_length(E0, Eh1), curve(Eh1, circle) :- edge(E0).
    % violated in 19 of the 21 other families where the body occurs
curve(E0, circle) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
false :- edge(E0), curve(E0, line).
    % violated in 18 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, concave) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), perpendicular(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
parallel(F1, Fh1), side(Fh1, convex) :- face(F0), congruent(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
convexity(E1, convex) :- edge(E0), equal_length(E0, E1).
    % violated in 14 of the 21 other families where the body occurs
parallel(F1, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1).
    % violated in 14 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
smaller_radius(F0, Fh1), side(Fh1, convex) :- face(F0), side(F0, concave).
    % violated in 9 of the 18 other families where the body occurs
surface(F1, cylinder) :- face(F0), coaxial(F0, F1).
    % violated in 8 of the 14 other families where the body occurs
surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
    % violated in 19 of the 21 other families where the body occurs
```

## u_channel

49 rules and 16 constraints valid in all 20 parts and not redundant; 29 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, convex) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
side(F0, concave) :- face(F0), surface(F0, cylinder).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
false :- face(F0), smaller_radius(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
congruent(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 13 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
congruent(F0, F1) :- face(F0), same_radius(F0, F1).
    % violated in 9 of the 18 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, concave) :- edge(E0), convexity(E0, concave).
    % violated in 9 of the 17 other families where the body occurs
congruent(F0, F1) :- face(F0), coplanar(F0, F1).
    % violated in 3 of the 5 other families where the body occurs
parallel(F1, Fh1), side(Fh1, concave) :- face(F0), coplanar(F0, F1).
    % violated in 3 of the 5 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), curve(E0, circle), face_edge(F0, E0).
    % violated in 14 of the 20 other families where the body occurs
```

## washer

50 rules and 19 constraints valid in all 20 parts and not redundant; 39 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
convexity(E0, convex) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
curve(E0, circle) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, convex) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
adjacent(F1, Fh1, Eh1), side(Fh1, concave) :- face(F0), congruent(F0, F1).
    % violated in 20 of the 21 other families where the body occurs
false :- edge(E0), convexity(E0, concave).
    % violated in 18 of the 21 other families where the body occurs
false :- edge(E0), curve(E0, line).
    % violated in 18 of the 21 other families where the body occurs
adjacent(F1, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
coaxial(F0, Fh1), side(Fh1, convex) :- face(F0), side(F0, concave).
    % violated in 17 of the 18 other families where the body occurs
coaxial(F0, Fh1), surface(Fh1, cylinder) :- face(F0), surface(F0, cylinder).
    % violated in 17 of the 20 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, concave) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), perpendicular(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, plane) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
parallel(F1, Fh1), side(Fh1, convex) :- face(F0), congruent(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
```

## z_bracket

44 rules and 16 constraints valid in all 20 parts and not redundant; 24 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, convex) :- edge(E0).
    % violated in 11 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
side(F0, concave) :- face(F0), surface(F0, cylinder).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
false :- face(F0), smaller_radius(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
congruent(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 13 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
congruent(F0, F1) :- face(F0), same_radius(F0, F1).
    % violated in 9 of the 18 other families where the body occurs
equal_length(E0, Eh1), convexity(Eh1, concave) :- edge(E0), convexity(E0, concave).
    % violated in 9 of the 17 other families where the body occurs
surface(F0, plane) :- face(F0), face_edge(F0, E0), face_edge(F0, E1).
    % violated in 17 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), curve(E0, circle), face_edge(F0, E0).
    % violated in 14 of the 20 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1), surface(F0, plane).
    % violated in 14 of the 20 other families where the body occurs
```
