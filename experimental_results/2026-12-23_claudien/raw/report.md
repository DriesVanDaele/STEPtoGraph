# Claudien on the families benchmark

Body up to 4 literals and 3 variables, confidence 0.95. 2417 distinct clauses (2192 rules, 225 constraints). 209 rules hold in every family where their body occurs: truths of geometry or of the representation, or blind spots of the bias; 113 of them are not entailed by simpler ones (relational/entail.py). The others are violated by some family. Below, only clauses not entailed by the general rules and simpler clauses of their family.

## Rules that hold everywhere (simplest first, first 40)

```prolog
adjacent(F0, Fh1, Eh1) :- face(F0).
adjacent(Fh1, Fh2, E0) :- edge(E0).
face_edge(F0, Eh1) :- face(F0).
face_edge(Fh1, E0) :- edge(E0).
face_edge(F0, E0) :- face(F0), adjacent(F0, F1, E0).
parallel(F0, Fh1), surface(Fh1, plane) :- face(F0), parallel(F0, F1).
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), surface(F0, cylinder).
face_edge(F0, Eh1), curve(Eh1, circle) :- face(F0), surface(F0, cylinder).
parallel(F0, Fh1), surface(Fh1, plane) :- face(F0), surface(F0, cylinder).
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), side(F0, concave).
face_edge(F0, Eh1), curve(Eh1, circle) :- face(F0), side(F0, concave).
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), side(F0, convex).
face_edge(F0, Eh1), curve(Eh1, circle) :- face(F0), side(F0, convex).
parallel(F0, Fh1), surface(Fh1, plane) :- face(F0), side(F0, convex).
perpendicular(F0, Fh1), surface(Fh1, plane) :- face(F0), perpendicular(F0, F1).
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), coaxial(F0, F1).
face_edge(F1, Eh1), curve(Eh1, circle) :- face(F0), coaxial(F0, F1).
parallel(F0, F1) :- face(F0), coaxial(F0, F1).
parallel(F0, Fh1), surface(Fh1, plane) :- face(F0), coaxial(F0, F1).
adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), surface(F0, cone).
coaxial(F0, Fh1), surface(Fh1, cylinder) :- face(F0), surface(F0, cone).
parallel(F0, F1) :- face(F0), coplanar(F0, F1).
surface(F0, plane) :- face(F0), coplanar(F0, F1).
adjacent(F0, Fh1, Eh1), convexity(Eh1, convex) :- face(F0), convexity(E0, convex), face_edge(F0, E0).
adjacent(Fh1, Fh2, E0), surface(Fh1, plane) :- face(F0), face_edge(F0, E0), surface(F0, plane).
parallel(F1, Fh1), surface(Fh1, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), curve(E0, circle), face_edge(F0, E0).
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
surface(F1, plane) :- face(F0), congruent(F0, F1), surface(F0, plane).
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- face(F0), face_edge(F0, E0), side(F0, concave).
adjacent(F0, Fh1, Eh1), convexity(Eh1, concave) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
adjacent(F0, Fh1, Eh1), curve(Eh1, line) :- face(F0), curve(E0, line), face_edge(F0, E0).
side(F1, concave) :- face(F0), congruent(F0, F1), side(F0, concave).
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- face(F0), face_edge(F0, E0), side(F0, convex).
perpendicular(F1, F2) :- face(F0), parallel(F0, F1), perpendicular(F0, F2).
perpendicular(F1, Fh1), surface(Fh1, plane) :- face(F0), congruent(F0, F1), perpendicular(F0, F2).
surface(F1, cylinder) :- face(F0), congruent(F0, F1), surface(F0, cylinder).
perpendicular(F1, Fh1), surface(Fh1, cylinder) :- face(F0), perpendicular(F0, F1), side(F0, concave).
perpendicular(F1, F2) :- face(F0), coaxial(F0, F1), perpendicular(F0, F2).
```

## bolt

33 rules and 17 constraints valid in all 20 parts and not redundant; 28 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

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
adjacent(F1, Fh1, Eh1), curve(Eh1, line) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0), congruent(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
curve(E0, circle) :- edge(E0), convexity(E0, concave).
    % violated in 14 of the 17 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- edge(E0), convexity(E0, concave).
    % violated in 12 of the 17 other families where the body occurs
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- edge(E0), convexity(E0, concave).
    % violated in 12 of the 17 other families where the body occurs
congruent(F0, F2) :- face(F0), congruent(F0, F1), parallel(F0, F2).
    % violated in 21 of the 21 other families where the body occurs
curve(E0, line) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
    % violated in 17 of the 21 other families where the body occurs
false :- edge(E0), convexity(E0, concave), curve(E0, line).
    % violated in 13 of the 21 other families where the body occurs
curve(E0, circle) :- face(F0), face_edge(F0, E0), side(F0, convex).
    % violated in 9 of the 15 other families where the body occurs
```

## cam

37 rules and 16 constraints valid in all 20 parts and not redundant; 26 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- edge(E0).
    % violated in 20 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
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
parallel(F0, Fh1), side(Fh1, convex) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
```

## collar

71 rules and 22 constraints valid in all 20 parts and not redundant; 50 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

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
adjacent(F1, Fh1, Eh1), side(Fh1, convex) :- face(F0), congruent(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
false :- edge(E0), convexity(E0, concave).
    % violated in 18 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
coaxial(F0, Fh1), surface(Fh1, cylinder) :- face(F0), surface(F0, cylinder).
    % violated in 17 of the 20 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, concave) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
coaxial(F0, Fh1), surface(Fh1, cylinder) :- face(F0), side(F0, concave).
    % violated in 16 of the 18 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, plane) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, concave) :- face(F0), side(F0, convex).
    % violated in 14 of the 15 other families where the body occurs
```

## flange

29 rules and 19 constraints valid in all 20 parts and not redundant; 18 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
parallel(F0, Fh1), side(Fh1, concave) :- face(F0).
    % violated in 20 of the 21 other families where the body occurs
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
parallel(F0, F1) :- face(F0), adjacent(F0, F1, E0).
    % violated in 16 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
parallel(F1, Fh1), side(Fh1, convex) :- face(F0), congruent(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0), face_edge(F0, E0), face_edge(F0, E1).
    % violated in 19 of the 21 other families where the body occurs
convexity(E0, convex) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
    % violated in 12 of the 21 other families where the body occurs
parallel(F1, Fh1), side(Fh1, convex) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
adjacent(F1, Fh1, Eh1), side(Fh1, concave) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
    % violated in 11 of the 20 other families where the body occurs
false :- face(F0), congruent(F0, F1), convexity(E0, concave), face_edge(F0, E0).
    % violated in 12 of the 21 other families where the body occurs
```

## gear

28 rules and 16 constraints valid in all 20 parts and not redundant; 9 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0), face_edge(F0, E0).
    % violated in 19 of the 21 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1).
    % violated in 18 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0), congruent(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
convexity(E0, convex) :- face(F0), face_edge(F0, E0), face_edge(F0, E1).
    % violated in 17 of the 21 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, plane) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
    % violated in 15 of the 17 other families where the body occurs
convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0), perpendicular(F0, F1).
    % violated in 12 of the 15 other families where the body occurs
curve(E0, circle) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
    % violated in 10 of the 20 other families where the body occurs
false :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave), perpendicular(F0, F1).
    % violated in 11 of the 21 other families where the body occurs
```

## hex_nut

26 rules and 16 constraints valid in all 20 parts and not redundant; 17 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
convexity(E0, convex) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
congruent(F0, Fh1) :- face(F0), face_edge(F0, E0).
    % violated in 19 of the 21 other families where the body occurs
false :- edge(E0), convexity(E0, concave).
    % violated in 18 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
side(F0, concave) :- face(F0), surface(F0, cylinder).
    % violated in 16 of the 20 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, plane) :- face(F0), surface(F0, plane).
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
congruent(F0, F1) :- face(F0), parallel(F0, F1), surface(F0, plane), surface(F1, plane).
    % violated in 16 of the 21 other families where the body occurs
parallel(F1, F2) :- face(F2), congruent(F0, F1), parallel(F0, F2), surface(F2, cylinder).
    % violated in 15 of the 19 other families where the body occurs
false :- face(F0), perpendicular(F0, F1), perpendicular(F0, F2), perpendicular(F1, F2).
    % violated in 12 of the 21 other families where the body occurs
```

## hinge

82 rules and 21 constraints valid in all 20 parts and not redundant; 45 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0).
    % violated in 19 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1).
    % violated in 14 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), convexity(Eh1, concave) :- face(F0), side(F0, convex).
    % violated in 13 of the 15 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), congruent(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), parallel(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0), parallel(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- edge(E0), convexity(E0, concave).
    % violated in 12 of the 17 other families where the body occurs
adjacent(F0, Fh1, Eh1), convexity(Eh1, smooth) :- face(F0), side(F0, convex).
    % violated in 11 of the 15 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
surface(F0, cylinder) :- face(F0), coaxial(F0, F1).
    % violated in 8 of the 14 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, concave) :- face(F0), parallel(F0, F1), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, concave) :- face(F0), congruent(F0, F1), surface(F0, plane).
    % violated in 14 of the 20 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), parallel(F0, F1), surface(F0, plane).
    % violated in 14 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0), congruent(F0, F1), surface(F0, plane).
    % violated in 14 of the 20 other families where the body occurs
```

## hole_plate

35 rules and 17 constraints valid in all 20 parts and not redundant; 15 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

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
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), curve(E0, circle), face_edge(F0, E0).
    % violated in 14 of the 20 other families where the body occurs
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
convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane), surface(F1, plane).
    % violated in 11 of the 15 other families where the body occurs
congruent(F0, F1) :- face(F0), parallel(F0, F1), side(F0, concave), side(F1, concave).
    % violated in 10 of the 16 other families where the body occurs
```

## housing

10 rules and 20 constraints valid in all 20 parts and not redundant; 2 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
surface(F2, plane) :- face(F0), parallel(F0, F1), perpendicular(F0, F2).
    % violated in 13 of the 15 other families where the body occurs
surface(F0, plane) :- face(F0), curve(E0, line), face_edge(F0, E0).
    % violated in 9 of the 17 other families where the body occurs
```

## knob

73 rules and 26 constraints valid in all 20 parts and not redundant; 45 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
parallel(F0, Fh1), side(Fh1, concave) :- face(F0).
    % violated in 20 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0).
    % violated in 20 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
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
coaxial(F0, Fh1), side(Fh1, convex) :- face(F0), coaxial(F0, F1).
    % violated in 11 of the 14 other families where the body occurs
```

## l_bracket

24 rules and 30 constraints valid in all 20 parts and not redundant; 7 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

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

36 rules and 16 constraints valid in all 20 parts and not redundant; 22 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
side(F0, concave) :- face(F0), surface(F0, cylinder).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
congruent(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 13 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
adjacent(F0, Fh1, Eh1), convexity(Eh1, concave) :- face(F0), coplanar(F0, F1).
    % violated in 4 of the 5 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, line) :- face(F0), face_edge(F0, E0), face_edge(F0, E1).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), curve(E0, circle), face_edge(F0, E0).
    % violated in 14 of the 20 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1), surface(F0, plane).
    % violated in 14 of the 20 other families where the body occurs
convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
    % violated in 11 of the 20 other families where the body occurs
perpendicular(F0, F1) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
    % violated in 10 of the 17 other families where the body occurs
surface(F0, plane) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
    % violated in 10 of the 17 other families where the body occurs
```

## pillow_block

75 rules and 18 constraints valid in all 20 parts and not redundant; 36 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0).
    % violated in 19 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), convexity(Eh1, smooth) :- face(F0), side(F0, convex).
    % violated in 11 of the 15 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
surface(F0, cylinder) :- face(F0), coaxial(F0, F1).
    % violated in 8 of the 14 other families where the body occurs
adjacent(F1, Fh1, Eh1), side(Fh1, concave) :- face(F0), coplanar(F0, F1).
    % violated in 5 of the 5 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, convex) :- face(F0), coplanar(F0, F1).
    % violated in 5 of the 5 other families where the body occurs
adjacent(F0, Fh1, Eh1), convexity(Eh1, concave) :- face(F0), coplanar(F0, F1).
    % violated in 4 of the 5 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), coplanar(F0, F1).
    % violated in 4 of the 5 other families where the body occurs
congruent(F0, F1) :- face(F0), coplanar(F0, F1).
    % violated in 3 of the 5 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, convex) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
    % violated in 17 of the 17 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, line) :- face(F0), face_edge(F0, E0), face_edge(F0, E1).
    % violated in 15 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
    % violated in 15 of the 17 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, plane) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
    % violated in 15 of the 17 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, convex) :- face(F0), congruent(F0, F1), side(F0, concave).
    % violated in 14 of the 16 other families where the body occurs
```

## pocket_plate

57 rules and 28 constraints valid in all 20 parts and not redundant; 23 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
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
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
    % violated in 13 of the 20 other families where the body occurs
adjacent(F1, Fh1, Eh1), side(Fh1, concave) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
    % violated in 11 of the 20 other families where the body occurs
adjacent(F1, Fh1, Eh1), surface(Fh1, plane) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
    % violated in 11 of the 20 other families where the body occurs
parallel(F1, Fh1), side(Fh1, concave) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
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

29 rules and 14 constraints valid in all 20 parts and not redundant; 18 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0), face_edge(F0, E0).
    % violated in 19 of the 21 other families where the body occurs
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
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0), coplanar(F0, F1).
    % violated in 4 of the 5 other families where the body occurs
congruent(F0, F1) :- face(F0), coplanar(F0, F1).
    % violated in 3 of the 5 other families where the body occurs
adjacent(F1, Fh1, Eh1), side(Fh1, concave) :- face(F0), parallel(F0, F1), side(F0, concave).
    % violated in 17 of the 18 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1), congruent(F0, F2).
    % violated in 16 of the 21 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
    % violated in 14 of the 17 other families where the body occurs
perpendicular(F0, F1) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
    % violated in 10 of the 17 other families where the body occurs
```

## pulley

58 rules and 14 constraints valid in all 20 parts and not redundant; 44 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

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
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), side(F0, convex).
    % violated in 14 of the 15 other families where the body occurs
```

## ribbed_plate

11 rules and 10 constraints valid in all 20 parts and not redundant; 6 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
curve(E0, line) :- edge(E0).
    % violated in 21 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0).
    % violated in 21 of the 21 other families where the body occurs
false :- edge(E0), curve(E0, circle).
    % violated in 21 of the 21 other families where the body occurs
perpendicular(F0, F1) :- face(F0), adjacent(F0, F1, E0).
    % violated in 21 of the 21 other families where the body occurs
congruent(F2, Fh1), surface(Fh1, plane) :- face(F0), coplanar(F0, F1), perpendicular(F0, F2).
    % violated in 3 of the 5 other families where the body occurs
convexity(E1, convex) :- face(F0), convexity(E0, convex), face_edge(F0, E0), face_edge(F0, E1).
    % violated in 14 of the 21 other families where the body occurs
```

## shaft

24 rules and 16 constraints valid in all 20 parts and not redundant; 13 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- edge(E0), convexity(E0, convex).
    % violated in 21 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- edge(E0), curve(E0, circle).
    % violated in 19 of the 20 other families where the body occurs
false :- face(F0), side(F0, concave).
    % violated in 19 of the 21 other families where the body occurs
side(F0, convex) :- face(F0), surface(F0, cylinder).
    % violated in 19 of the 20 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), parallel(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
coaxial(F0, Fh1), side(Fh1, convex) :- face(F0), side(F0, convex).
    % violated in 13 of the 15 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0), parallel(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
side(F1, convex) :- face(F0), coaxial(F0, F1).
    % violated in 13 of the 14 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0), curve(E0, circle), face_edge(F0, E0).
    % violated in 17 of the 20 other families where the body occurs
side(F1, convex) :- face(F0), adjacent(F0, F1, E0), convexity(E0, convex), surface(F0, plane).
    % violated in 21 of the 21 other families where the body occurs
side(F1, convex) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle), surface(F0, plane).
    % violated in 19 of the 20 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), convexity(E0, concave), face_edge(F0, E0), surface(F0, plane).
    % violated in 9 of the 15 other families where the body occurs
```

## tube

34 rules and 17 constraints valid in all 20 parts and not redundant; 18 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- edge(E0).
    % violated in 20 of the 21 other families where the body occurs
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
parallel(F0, F1) :- face(F0), adjacent(F0, F1, E0).
    % violated in 16 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
parallel(F1, Fh1), side(Fh1, convex) :- face(F0), congruent(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1).
    % violated in 14 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
surface(F0, cylinder) :- face(F0), coaxial(F0, F1).
    % violated in 8 of the 14 other families where the body occurs
surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
    % violated in 19 of the 21 other families where the body occurs
convexity(E0, convex) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
    % violated in 12 of the 21 other families where the body occurs
surface(F1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
    % violated in 11 of the 20 other families where the body occurs
```

## u_channel

42 rules and 15 constraints valid in all 20 parts and not redundant; 25 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
side(F0, concave) :- face(F0), surface(F0, cylinder).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
congruent(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 13 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
congruent(F0, F1) :- face(F0), coplanar(F0, F1).
    % violated in 3 of the 5 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), coplanar(F0, F1).
    % violated in 3 of the 5 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), curve(E0, circle), face_edge(F0, E0).
    % violated in 14 of the 20 other families where the body occurs
convexity(E0, convex) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
    % violated in 12 of the 21 other families where the body occurs
convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
    % violated in 11 of the 20 other families where the body occurs
perpendicular(F0, F1) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
    % violated in 10 of the 17 other families where the body occurs
surface(F0, plane) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
    % violated in 10 of the 17 other families where the body occurs
```

## washer

37 rules and 16 constraints valid in all 20 parts and not redundant; 29 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
convexity(E0, convex) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
curve(E0, circle) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
adjacent(F1, Fh1, Eh1), side(Fh1, concave) :- face(F0), congruent(F0, F1).
    % violated in 20 of the 21 other families where the body occurs
false :- edge(E0), convexity(E0, concave).
    % violated in 18 of the 21 other families where the body occurs
false :- edge(E0), curve(E0, line).
    % violated in 18 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), congruent(F0, F1).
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
coaxial(F1, Fh1), surface(Fh1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
    % violated in 21 of the 21 other families where the body occurs
```

## z_bracket

34 rules and 15 constraints valid in all 20 parts and not redundant; 19 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
side(F0, concave) :- face(F0), surface(F0, cylinder).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
congruent(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 13 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
surface(F0, plane) :- face(F0), face_edge(F0, E0), face_edge(F0, E1).
    % violated in 17 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), curve(E0, circle), face_edge(F0, E0).
    % violated in 14 of the 20 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1), surface(F0, plane).
    % violated in 14 of the 20 other families where the body occurs
convexity(E0, convex) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
    % violated in 11 of the 20 other families where the body occurs
perpendicular(F0, F1) :- face(F0), adjacent(F0, F1, E0), convexity(E0, concave).
    % violated in 10 of the 17 other families where the body occurs
surface(F0, plane) :- face(F0), convexity(E0, concave), face_edge(F0, E0).
    % violated in 10 of the 17 other families where the body occurs
surface(F0, plane) :- face(F0), curve(E0, line), face_edge(F0, E0).
    % violated in 9 of the 17 other families where the body occurs
```
