# Claudien on the families benchmark

Body up to 4 literals and 3 variables, confidence 0.95. 2417 distinct clauses (2192 rules, 225 constraints). 209 rules hold in every family where their body occurs: truths of geometry or of the representation, or blind spots of the bias. The others are violated by some family.

## Rules that hold everywhere (simplest first, first 40)

```prolog
adjacent(F0, Fh1, Eh1) :- face(F0).
adjacent(Fh1, Fh2, E0) :- edge(E0).
face_edge(F0, Eh1) :- face(F0).
face_edge(Fh1, E0) :- edge(E0).
face_edge(F0, E0) :- face(F0), adjacent(F0, F1, E0).
face_edge(F1, Eh1) :- face(F0), parallel(F0, F1).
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
coplanar(F0, Fh1), surface(Fh1, plane) :- face(F0), coplanar(F0, F1).
parallel(F0, F1) :- face(F0), coplanar(F0, F1).
surface(F0, plane) :- face(F0), coplanar(F0, F1).
adjacent(F0, Fh1, Eh1), convexity(Eh1, convex) :- face(F0), convexity(E0, convex), face_edge(F0, E0).
adjacent(Fh1, Fh2, E0) :- face(F0), face_edge(F1, E0), parallel(F0, F1).
adjacent(Fh1, Fh2, E0), surface(Fh1, plane) :- face(F0), face_edge(F0, E0), surface(F0, plane).
face_edge(F0, Eh1), convexity(Eh1, convex) :- face(F0), adjacent(F0, F1, E0), convexity(E0, convex).
face_edge(Fh1, E0), surface(Fh1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
parallel(F1, Fh1), surface(Fh1, plane) :- face(F0), congruent(F0, F1), parallel(F0, F2).
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), curve(E0, circle), face_edge(F0, E0).
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- face(F0), face_edge(F0, E0), surface(F0, cylinder).
congruent(F0, Fh1), surface(Fh1, plane) :- face(F0), congruent(F0, F1), surface(F0, plane).
face_edge(F1, Eh1), curve(Eh1, circle) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle).
face_edge(F1, Eh1), curve(Eh1, circle) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
face_edge(Fh1, E0), surface(Fh1, cylinder) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
surface(F1, plane) :- face(F0), congruent(F0, F1), surface(F0, plane).
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- face(F0), face_edge(F0, E0), side(F0, concave).
```

## bolt

215 rules and 59 constraints valid in all 20 parts; 116 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
convexity(E0, convex) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, convex) :- face(F0), congruent(F0, F1).
    % violated in 21 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), convexity(Eh1, concave) :- face(F0), surface(F0, cylinder).
    % violated in 19 of the 20 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- edge(E0), curve(E0, circle).
    % violated in 19 of the 20 other families where the body occurs
face_edge(F0, Eh1), convexity(Eh1, concave) :- face(F0), surface(F0, cylinder).
    % violated in 19 of the 20 other families where the body occurs
face_edge(Fh1, E0), side(Fh1, convex) :- edge(E0), curve(E0, circle).
    % violated in 19 of the 20 other families where the body occurs
false :- face(F0), side(F0, concave).
    % violated in 19 of the 21 other families where the body occurs
side(F0, convex) :- face(F0), surface(F0, cylinder).
    % violated in 19 of the 20 other families where the body occurs
adjacent(F1, Fh1, Eh1), curve(Eh1, line) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, line) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
perpendicular(F0, Fh1), surface(Fh1, cylinder) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
congruent(F1, Fh1), surface(Fh1, plane) :- face(F0), congruent(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0), congruent(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
curve(E0, circle) :- edge(E0), convexity(E0, concave).
    % violated in 14 of the 17 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- edge(E0), convexity(E0, concave).
    % violated in 12 of the 17 other families where the body occurs
```

## cam

95 rules and 36 constraints valid in all 20 parts; 62 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- edge(E0).
    % violated in 20 of the 21 other families where the body occurs
face_edge(Fh1, E0), surface(Fh1, cylinder) :- edge(E0).
    % violated in 20 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
adjacent(F1, Fh1, Eh1), side(Fh1, concave) :- face(F0), congruent(F0, F1).
    % violated in 20 of the 21 other families where the body occurs
adjacent(F1, Fh1, Eh1), side(Fh1, convex) :- face(F0), congruent(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
curve(E0, circle) :- edge(E0), convexity(E0, convex).
    % violated in 17 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, concave) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
congruent(F1, Fh1), surface(Fh1, plane) :- face(F0), congruent(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), perpendicular(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
parallel(F0, F1) :- face(F0), adjacent(F0, F1, E0).
    % violated in 16 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
```

## collar

432 rules and 45 constraints valid in all 20 parts; 255 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0).
    % violated in 19 of the 21 other families where the body occurs
perpendicular(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 19 of the 21 other families where the body occurs
convexity(E0, convex) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, circle) :- face(F0).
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
adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
coaxial(F0, Fh1), surface(Fh1, cylinder) :- face(F0), side(F0, concave).
    % violated in 16 of the 18 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
```

## flange

96 rules and 32 constraints valid in all 20 parts; 31 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
parallel(F0, Fh1), side(Fh1, concave) :- face(F0).
    % violated in 20 of the 21 other families where the body occurs
curve(E0, circle) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
false :- edge(E0), curve(E0, line).
    % violated in 18 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, concave) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), perpendicular(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
parallel(F0, F1) :- face(F0), adjacent(F0, F1, E0).
    % violated in 16 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
parallel(F1, Fh1), side(Fh1, convex) :- face(F0), congruent(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0), face_edge(F0, E0), face_edge(F0, E1).
    % violated in 19 of the 21 other families where the body occurs
```

## gear

194 rules and 53 constraints valid in all 20 parts; 42 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, line) :- face(F0), face_edge(F0, E0).
    % violated in 19 of the 21 other families where the body occurs
adjacent(F1, Fh1, Eh1), curve(Eh1, line) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, line) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, line) :- face(F0), face_edge(F0, E0).
    % violated in 19 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0), face_edge(F0, E0).
    % violated in 19 of the 21 other families where the body occurs
surface(F1, plane) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1).
    % violated in 18 of the 21 other families where the body occurs
adjacent(F1, Fh1, Eh1), curve(Eh1, line) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, line) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
perpendicular(F0, Fh1), surface(Fh1, cylinder) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
congruent(F1, Fh1), surface(Fh1, plane) :- face(F0), congruent(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0), congruent(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
curve(E0, line) :- face(F0), adjacent(F0, F1, E0), surface(F0, plane).
    % violated in 19 of the 21 other families where the body occurs
curve(E0, line) :- face(F0), face_edge(F0, E0), surface(F0, plane).
    % violated in 19 of the 21 other families where the body occurs
```

## hex_nut

236 rules and 52 constraints valid in all 20 parts; 76 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
convexity(E0, convex) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
congruent(F0, Fh1) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
congruent(F0, Fh1) :- face(F0), face_edge(F0, E0).
    % violated in 19 of the 21 other families where the body occurs
false :- edge(E0), convexity(E0, concave).
    % violated in 18 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
face_edge(Fh1, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
side(F0, concave) :- face(F0), surface(F0, cylinder).
    % violated in 16 of the 20 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, plane) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
adjacent(F1, Fh1, Eh1), side(Fh1, concave) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
    % violated in 19 of the 20 other families where the body occurs
congruent(F1, Fh1) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
    % violated in 18 of the 20 other families where the body occurs
adjacent(F1, Fh1, Eh1), side(Fh1, concave) :- face(F0), parallel(F0, F1), side(F0, concave).
    % violated in 17 of the 18 other families where the body occurs
curve(E0, line) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
    % violated in 17 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, line) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
    % violated in 16 of the 21 other families where the body occurs
adjacent(F1, Fh1, Eh1), curve(Eh1, line) :- face(F0), congruent(F0, F1), face_edge(F0, E0).
    % violated in 16 of the 21 other families where the body occurs
```

## hinge

554 rules and 55 constraints valid in all 20 parts; 275 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0).
    % violated in 19 of the 21 other families where the body occurs
perpendicular(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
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
face_edge(F0, Eh1), convexity(Eh1, concave) :- face(F0), side(F0, convex).
    % violated in 13 of the 15 other families where the body occurs
face_edge(F1, Eh1), curve(Eh1, circle) :- face(F0), congruent(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
face_edge(F1, Eh1), curve(Eh1, circle) :- face(F0), parallel(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0), congruent(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0), parallel(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- edge(E0), convexity(E0, concave).
    % violated in 12 of the 17 other families where the body occurs
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- edge(E0), convexity(E0, concave).
    % violated in 12 of the 17 other families where the body occurs
face_edge(Fh1, E0), side(Fh1, convex) :- edge(E0), convexity(E0, concave).
    % violated in 12 of the 17 other families where the body occurs
```

## hole_plate

291 rules and 41 constraints valid in all 20 parts; 54 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
congruent(F0, Fh1) :- face(F0).
    % violated in 21 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
false :- edge(E0), convexity(E0, concave).
    % violated in 18 of the 21 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, cylinder) :- face(F0), surface(F0, cylinder).
    % violated in 15 of the 20 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, plane) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, cylinder) :- face(F0), side(F0, concave).
    % violated in 14 of the 18 other families where the body occurs
congruent(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 13 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), surface(F0, cylinder).
    % violated in 13 of the 20 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
congruent(F1, Fh1), surface(Fh1, plane) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
    % violated in 19 of the 20 other families where the body occurs
congruent(F1, Fh1), surface(Fh1, plane) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
    % violated in 14 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), adjacent(F0, F1, E0), curve(E0, circle).
    % violated in 14 of the 20 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), curve(E0, circle), face_edge(F0, E0).
    % violated in 14 of the 20 other families where the body occurs
```

## housing

56 rules and 45 constraints valid in all 20 parts; 3 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
surface(F2, plane) :- face(F0), parallel(F0, F1), perpendicular(F0, F2).
    % violated in 13 of the 15 other families where the body occurs
surface(F0, plane) :- face(F0), adjacent(F0, F1, E0), curve(E0, line).
    % violated in 9 of the 17 other families where the body occurs
surface(F0, plane) :- face(F0), curve(E0, line), face_edge(F0, E0).
    % violated in 9 of the 17 other families where the body occurs
```

## knob

301 rules and 43 constraints valid in all 20 parts; 178 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
parallel(F0, Fh1), side(Fh1, concave) :- face(F0).
    % violated in 20 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0).
    % violated in 20 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- edge(E0), convexity(E0, convex).
    % violated in 18 of the 21 other families where the body occurs
face_edge(Fh1, E0), surface(Fh1, cylinder) :- edge(E0), convexity(E0, convex).
    % violated in 18 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), convexity(E0, concave).
    % violated in 17 of the 17 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), curve(E0, line).
    % violated in 17 of the 17 other families where the body occurs
face_edge(Fh1, E0), side(Fh1, concave) :- edge(E0), convexity(E0, concave).
    % violated in 17 of the 17 other families where the body occurs
face_edge(Fh1, E0), side(Fh1, concave) :- edge(E0), curve(E0, line).
    % violated in 17 of the 17 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- edge(E0), curve(E0, line).
    % violated in 16 of the 17 other families where the body occurs
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- edge(E0), curve(E0, line).
    % violated in 16 of the 17 other families where the body occurs
face_edge(Fh1, E0), side(Fh1, convex) :- edge(E0), curve(E0, line).
    % violated in 16 of the 17 other families where the body occurs
```

## l_bracket

122 rules and 37 constraints valid in all 20 parts; 12 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
adjacent(F1, Fh1, Eh1), curve(Eh1, line) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
    % violated in 13 of the 20 other families where the body occurs
face_edge(F1, Eh1), curve(Eh1, line) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
    % violated in 13 of the 20 other families where the body occurs
adjacent(F1, Fh1, Eh1), curve(Eh1, line) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
    % violated in 10 of the 18 other families where the body occurs
face_edge(F1, Eh1), curve(Eh1, line) :- face(F0), adjacent(F0, F1, E0), side(F0, concave).
    % violated in 10 of the 18 other families where the body occurs
false :- face(F0), parallel(F0, F1), side(F1, convex), surface(F0, cylinder).
    % violated in 15 of the 21 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1), parallel(F0, F1), surface(F0, plane).
    % violated in 14 of the 20 other families where the body occurs
perpendicular(F1, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1), parallel(F0, F1), surface(F0, plane).
    % violated in 14 of the 20 other families where the body occurs
false :- face(F0), parallel(F0, F1), side(F0, concave), side(F1, convex).
    % violated in 13 of the 21 other families where the body occurs
perpendicular(F0, Fh1), surface(Fh1, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F1), surface(F0, plane).
    % violated in 13 of the 20 other families where the body occurs
perpendicular(F1, Fh1), surface(Fh1, cylinder) :- face(F0), congruent(F0, F1), parallel(F0, F1), surface(F0, plane).
    % violated in 13 of the 20 other families where the body occurs
convexity(E0, convex) :- face(F0), congruent(F0, F1), face_edge(F0, E0), perpendicular(F0, F1).
    % violated in 2 of the 2 other families where the body occurs
```

## lid

341 rules and 43 constraints valid in all 20 parts; 101 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
congruent(F0, Fh1), side(Fh1, concave) :- face(F0), surface(F0, cylinder).
    % violated in 18 of the 20 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
face_edge(Fh1, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
side(F0, concave) :- face(F0), surface(F0, cylinder).
    % violated in 16 of the 20 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, cylinder) :- face(F0), surface(F0, cylinder).
    % violated in 15 of the 20 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, cylinder) :- face(F0), side(F0, concave).
    % violated in 14 of the 18 other families where the body occurs
congruent(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 13 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), surface(F0, cylinder).
    % violated in 13 of the 20 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
adjacent(F0, Fh1, Eh1), convexity(Eh1, concave) :- face(F0), coplanar(F0, F1).
    % violated in 4 of the 5 other families where the body occurs
face_edge(F1, Eh1), convexity(Eh1, concave) :- face(F0), coplanar(F0, F1).
    % violated in 4 of the 5 other families where the body occurs
```

## pillow_block

628 rules and 79 constraints valid in all 20 parts; 249 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0).
    % violated in 19 of the 21 other families where the body occurs
perpendicular(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 19 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), convexity(Eh1, smooth) :- face(F0), side(F0, convex).
    % violated in 11 of the 15 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, line) :- face(F0), side(F0, convex).
    % violated in 11 of the 15 other families where the body occurs
face_edge(F0, Eh1), convexity(Eh1, smooth) :- face(F0), side(F0, convex).
    % violated in 11 of the 15 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, line) :- face(F0), side(F0, convex).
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
adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), coplanar(F0, F1).
    % violated in 4 of the 5 other families where the body occurs
face_edge(F1, Eh1), convexity(Eh1, concave) :- face(F0), coplanar(F0, F1).
    % violated in 4 of the 5 other families where the body occurs
```

## pocket_plate

372 rules and 57 constraints valid in all 20 parts; 77 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
congruent(F0, Fh1), surface(Fh1, cylinder) :- face(F0), surface(F0, cylinder).
    % violated in 15 of the 20 other families where the body occurs
congruent(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 13 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), surface(F0, cylinder).
    % violated in 13 of the 20 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), convexity(E0, convex), curve(E0, circle).
    % violated in 15 of the 20 other families where the body occurs
face_edge(Fh1, E0), side(Fh1, concave) :- edge(E0), convexity(E0, convex), curve(E0, circle).
    % violated in 15 of the 20 other families where the body occurs
perpendicular(F0, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1), surface(F0, plane).
    % violated in 14 of the 20 other families where the body occurs
perpendicular(F1, Fh1), side(Fh1, concave) :- face(F0), congruent(F0, F1), surface(F0, plane).
    % violated in 14 of the 20 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, cylinder) :- face(F0), parallel(F0, F1), side(F0, concave).
    % violated in 13 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
    % violated in 13 of the 20 other families where the body occurs
perpendicular(F0, Fh1), surface(Fh1, cylinder) :- face(F0), congruent(F0, F1), surface(F0, plane).
    % violated in 13 of the 20 other families where the body occurs
perpendicular(F1, Fh1), surface(Fh1, cylinder) :- face(F0), congruent(F0, F1), surface(F0, plane).
    % violated in 13 of the 20 other families where the body occurs
adjacent(F1, Fh1, Eh1), side(Fh1, concave) :- face(F0), adjacent(F0, F1, E0), surface(F0, cylinder).
    % violated in 11 of the 20 other families where the body occurs
adjacent(F1, Fh1, Eh1), surface(Fh1, plane) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
    % violated in 11 of the 20 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), parallel(F0, F1), side(F0, concave).
    % violated in 11 of the 18 other families where the body occurs
parallel(F1, Fh1), side(Fh1, concave) :- face(F0), parallel(F0, F1), surface(F0, cylinder).
    % violated in 11 of the 20 other families where the body occurs
```

## profile

236 rules and 52 constraints valid in all 20 parts; 91 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, plane) :- face(F0), face_edge(F0, E0).
    % violated in 21 of the 21 other families where the body occurs
congruent(F1, Fh1), surface(Fh1, plane) :- face(F0), adjacent(F0, F1, E0).
    % violated in 21 of the 21 other families where the body occurs
congruent(F1, Fh1), surface(Fh1, plane) :- face(F0), parallel(F0, F1).
    % violated in 21 of the 21 other families where the body occurs
adjacent(F1, Fh1, Eh1), curve(Eh1, line) :- face(F0), parallel(F0, F1).
    % violated in 20 of the 21 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, line) :- face(F0), parallel(F0, F1).
    % violated in 20 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0), parallel(F0, F1).
    % violated in 20 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, line) :- face(F0), face_edge(F0, E0).
    % violated in 19 of the 21 other families where the body occurs
adjacent(F1, Fh1, Eh1), curve(Eh1, line) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, line) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, line) :- face(F0), face_edge(F0, E0).
    % violated in 19 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0), face_edge(F0, E0).
    % violated in 19 of the 21 other families where the body occurs
surface(F1, plane) :- face(F0), adjacent(F0, F1, E0).
    % violated in 19 of the 21 other families where the body occurs
adjacent(F1, Fh1, Eh1), curve(Eh1, line) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, line) :- face(F0), congruent(F0, F1).
    % violated in 17 of the 21 other families where the body occurs
```

## pulley

300 rules and 39 constraints valid in all 20 parts; 193 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
parallel(F0, Fh1), surface(Fh1, cone) :- face(F0).
    % violated in 21 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0).
    % violated in 20 of the 21 other families where the body occurs
curve(E0, circle) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- edge(E0), convexity(E0, convex).
    % violated in 18 of the 21 other families where the body occurs
face_edge(Fh1, E0), surface(Fh1, cylinder) :- edge(E0), convexity(E0, convex).
    % violated in 18 of the 21 other families where the body occurs
false :- edge(E0), curve(E0, line).
    % violated in 18 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), surface(Fh1, cone) :- edge(E0), convexity(E0, concave).
    % violated in 17 of the 17 other families where the body occurs
face_edge(Fh1, E0), surface(Fh1, cone) :- edge(E0), convexity(E0, concave).
    % violated in 17 of the 17 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, concave) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), perpendicular(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
parallel(F0, F1) :- face(F0), adjacent(F0, F1, E0).
    % violated in 16 of the 21 other families where the body occurs
```

## ribbed_plate

34 rules and 27 constraints valid in all 20 parts; 17 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), curve(Eh1, line) :- face(F0).
    % violated in 21 of the 21 other families where the body occurs
curve(E0, line) :- edge(E0).
    % violated in 21 of the 21 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, line) :- face(F0).
    % violated in 21 of the 21 other families where the body occurs
surface(F0, plane) :- face(F0).
    % violated in 21 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
false :- edge(E0), curve(E0, circle).
    % violated in 21 of the 21 other families where the body occurs
false :- face(F0), surface(F0, cylinder).
    % violated in 21 of the 21 other families where the body occurs
perpendicular(F0, F1) :- face(F0), adjacent(F0, F1, E0).
    % violated in 21 of the 21 other families where the body occurs
false :- face(F0), side(F0, concave).
    % violated in 19 of the 21 other families where the body occurs
congruent(F1, Fh1), surface(Fh1, plane) :- face(F0), congruent(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
false :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
    % violated in 21 of the 21 other families where the body occurs
congruent(F2, Fh1), surface(Fh1, plane) :- face(F0), coplanar(F0, F1), perpendicular(F0, F2).
    % violated in 3 of the 5 other families where the body occurs
false :- face(F0), face_edge(F0, E0), face_edge(F1, E0), parallel(F0, F1).
    % violated in 21 of the 21 other families where the body occurs
```

## shaft

138 rules and 27 constraints valid in all 20 parts; 51 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- edge(E0), convexity(E0, convex).
    % violated in 21 of the 21 other families where the body occurs
face_edge(Fh1, E0), side(Fh1, convex) :- edge(E0), convexity(E0, convex).
    % violated in 21 of the 21 other families where the body occurs
coaxial(F0, Fh1), side(Fh1, convex) :- face(F0), surface(F0, cylinder).
    % violated in 20 of the 20 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, convex) :- edge(E0), curve(E0, circle).
    % violated in 19 of the 20 other families where the body occurs
face_edge(Fh1, E0), side(Fh1, convex) :- edge(E0), curve(E0, circle).
    % violated in 19 of the 20 other families where the body occurs
false :- face(F0), side(F0, concave).
    % violated in 19 of the 21 other families where the body occurs
parallel(F1, Fh1), side(Fh1, convex) :- face(F0), parallel(F0, F1).
    % violated in 19 of the 21 other families where the body occurs
side(F0, convex) :- face(F0), surface(F0, cylinder).
    % violated in 19 of the 20 other families where the body occurs
coaxial(F0, Fh1), surface(Fh1, cylinder) :- face(F0), surface(F0, cylinder).
    % violated in 17 of the 20 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0), surface(F0, cylinder).
    % violated in 17 of the 20 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0), parallel(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
coaxial(F0, Fh1), side(Fh1, convex) :- face(F0), side(F0, convex).
    % violated in 13 of the 15 other families where the body occurs
face_edge(F1, Eh1), curve(Eh1, circle) :- face(F0), parallel(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0), parallel(F0, F1).
    % violated in 13 of the 21 other families where the body occurs
```

## tube

80 rules and 31 constraints valid in all 20 parts; 32 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(Fh1, Fh2, E0), surface(Fh1, cylinder) :- edge(E0).
    % violated in 20 of the 21 other families where the body occurs
face_edge(Fh1, E0), surface(Fh1, cylinder) :- edge(E0).
    % violated in 20 of the 21 other families where the body occurs
curve(E0, circle) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), surface(Fh1, cylinder) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
false :- edge(E0), curve(E0, line).
    % violated in 18 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, concave) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
false :- face(F0), perpendicular(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
parallel(F0, F1) :- face(F0), adjacent(F0, F1, E0).
    % violated in 16 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), side(Fh1, convex) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), surface(F0, plane).
    % violated in 15 of the 21 other families where the body occurs
parallel(F1, Fh1), side(Fh1, convex) :- face(F0), congruent(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
```

## u_channel

342 rules and 58 constraints valid in all 20 parts; 89 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
congruent(F0, Fh1), side(Fh1, concave) :- face(F0), surface(F0, cylinder).
    % violated in 18 of the 20 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
face_edge(Fh1, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
side(F0, concave) :- face(F0), surface(F0, cylinder).
    % violated in 16 of the 20 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, cylinder) :- face(F0), surface(F0, cylinder).
    % violated in 15 of the 20 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, cylinder) :- face(F0), side(F0, concave).
    % violated in 14 of the 18 other families where the body occurs
congruent(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 13 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), surface(F0, cylinder).
    % violated in 13 of the 20 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
congruent(F0, F1) :- face(F0), coplanar(F0, F1).
    % violated in 3 of the 5 other families where the body occurs
congruent(F1, Fh1), surface(Fh1, plane) :- face(F0), coplanar(F0, F1).
    % violated in 3 of the 5 other families where the body occurs
```

## washer

102 rules and 33 constraints valid in all 20 parts; 55 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
convexity(E0, convex) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
curve(E0, circle) :- edge(E0).
    % violated in 18 of the 21 other families where the body occurs
adjacent(F0, Fh1, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
face_edge(F0, Eh1), curve(Eh1, circle) :- face(F0).
    % violated in 15 of the 21 other families where the body occurs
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
adjacent(F0, Fh1, Eh1), surface(Fh1, cylinder) :- face(F0), surface(F0, plane).
    % violated in 16 of the 21 other families where the body occurs
coaxial(F0, Fh1), surface(Fh1, cylinder) :- face(F0), side(F0, concave).
    % violated in 16 of the 18 other families where the body occurs
false :- face(F0), perpendicular(F0, F1).
    % violated in 16 of the 21 other families where the body occurs
```

## z_bracket

377 rules and 42 constraints valid in all 20 parts; 119 of them are distinctive (violated by at least half the other families where their body occurs). Simplest first:

```prolog
adjacent(F0, Fh1, Eh1), surface(Fh1, plane) :- face(F0).
    % violated in 11 of the 21 other families where the body occurs
congruent(F0, Fh1), side(Fh1, concave) :- face(F0), surface(F0, cylinder).
    % violated in 18 of the 20 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
face_edge(Fh1, E0), side(Fh1, concave) :- edge(E0), curve(E0, circle).
    % violated in 16 of the 20 other families where the body occurs
false :- face(F0), side(F0, convex).
    % violated in 16 of the 21 other families where the body occurs
side(F0, concave) :- face(F0), surface(F0, cylinder).
    % violated in 16 of the 20 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, cylinder) :- face(F0), surface(F0, cylinder).
    % violated in 15 of the 20 other families where the body occurs
false :- face(F0), coaxial(F0, F1).
    % violated in 15 of the 21 other families where the body occurs
congruent(F0, Fh1), surface(Fh1, cylinder) :- face(F0), side(F0, concave).
    % violated in 14 of the 18 other families where the body occurs
congruent(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 13 of the 18 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), surface(F0, cylinder).
    % violated in 13 of the 20 other families where the body occurs
parallel(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, concave).
    % violated in 12 of the 18 other families where the body occurs
convexity(E0, convex) :- edge(E0), curve(E0, circle).
    % violated in 10 of the 20 other families where the body occurs
surface(F0, plane) :- face(F0), face_edge(F0, E0), face_edge(F0, E1).
    % violated in 17 of the 21 other families where the body occurs
adjacent(Fh1, Fh2, E0), side(Fh1, concave) :- face(F0), adjacent(F0, F1, E0), parallel(F0, F1).
    % violated in 16 of the 20 other families where the body occurs
```
