# Warmr on the families benchmark

Key part(P), 440 parts; queries up to 5 literals besides the anchor and 4 variables; minfreq 10 parts. 244216 frequent queries, 198903 of them reduced; 673572 query extensions with confidence >= 0.9.

| level | candidates | evaluated | frequent | reduced | pruned (i) | s |
|---|---|---|---|---|---|---|
| 0 | 2 | 2 | 2 | 2 | 0 | 0.0 |
| 1 | 26 | 26 | 22 | 22 | 58 | 0.1 |
| 2 | 205 | 202 | 175 | 161 | 2360 | 3.4 |
| 3 | 2662 | 2582 | 2448 | 2040 | 62671 | 99.3 |
| 4 | 30283 | 28566 | 27828 | 22425 | 1027697 | 1615.9 |
| 5 | 222862 | 214877 | 213741 | 174253 | 0 | 5113.5 |

## Per family: reduced queries in every part of the family, rarest elsewhere first

### bolt

8213 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- adjacent(F0, F1, E0), congruent(F0, F1), perpendicular(F0, F2), side(F2, convex).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), perpendicular(F0, F2), same_area(F0, F1), side(F2, convex).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F1), convexity(E0, convex), perpendicular(F0, F2), side(F2, convex).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F1), curve(E0, line), perpendicular(F0, F2), side(F2, convex).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F1), face_edge(F0, E0), perpendicular(F0, F2), side(F2, convex).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F1), face_edge(F0, E0), perpendicular(F1, F2), side(F2, convex).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F1), perpendicular(F0, F2), perpendicular(F1, F2), side(F2, convex).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F1), perpendicular(F0, F2), same_area(F0, F1), side(F2, convex).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F1), perpendicular(F0, F2), side(F2, convex), surface(F0, plane).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F1), perpendicular(F0, F2), side(F2, convex), surface(F1, plane).
    % in 0 of the 420 other parts
```

### cam

6776 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- congruent(F0, F1), parallel(F0, F2), side(F3, convex), smaller_radius(F2, F3), surface(F0, plane).
    % in 147 of the 420 other parts
?- congruent(F0, F1), parallel(F0, F2), side(F3, convex), smaller_radius(F2, F3), surface(F1, plane).
    % in 147 of the 420 other parts
?- parallel(F0, F1), same_area(F0, F2), side(F3, convex), smaller_radius(F1, F3), surface(F0, plane).
    % in 147 of the 420 other parts
?- parallel(F0, F1), same_area(F0, F2), side(F3, convex), smaller_radius(F1, F3), surface(F2, plane).
    % in 147 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), curve(E0, circle), side(F1, convex).
    % in 148 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), side(F1, convex), surface(F0, plane).
    % in 148 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, convex), side(F1, convex), surface(F2, plane).
    % in 148 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), curve(E0, circle), side(F1, convex), surface(F0, plane).
    % in 148 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), curve(E0, circle), side(F1, convex), surface(F2, plane).
    % in 148 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), parallel(F0, F1), side(F1, convex), surface(F0, plane).
    % in 148 of the 420 other parts
```

### collar

63442 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- adjacent(F0, F1, E0), perpendicular(F0, F1), smaller_radius(F0, F1).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), perpendicular(F0, F2), smaller_radius(F0, F1).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), perpendicular(F0, F2), smaller_radius(F1, F0).
    % in 0 of the 420 other parts
?- coaxial(F0, F1), coaxial(F2, F3), perpendicular(F0, F2).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), adjacent(F0, F2, E0), perpendicular(F0, F1), smaller_radius(F0, F2).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), adjacent(F0, F2, E0), perpendicular(F0, F1), smaller_radius(F2, F0).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F2), congruent(F0, F2), perpendicular(F0, F1).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F2), congruent(F0, F2), perpendicular(F1, F2).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F2), congruent(F0, F2), smaller_radius(F0, F1).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F2), congruent(F0, F2), smaller_radius(F2, F1).
    % in 0 of the 420 other parts
```

### flange

29068 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- coaxial(F0, F1), parallel(F0, F2), side(F0, concave), smaller_radius(F0, F1), smaller_radius(F2, F0).
    % in 47 of the 420 other parts
?- coaxial(F0, F1), parallel(F0, F2), side(F0, concave), smaller_radius(F0, F3), smaller_radius(F2, F0).
    % in 47 of the 420 other parts
?- coaxial(F0, F1), parallel(F0, F2), side(F0, concave), smaller_radius(F2, F0), smaller_radius(F2, F1).
    % in 47 of the 420 other parts
?- coaxial(F0, F1), parallel(F0, F2), side(F0, concave), smaller_radius(F2, F0), smaller_radius(F3, F1).
    % in 47 of the 420 other parts
?- coaxial(F0, F1), parallel(F0, F2), side(F0, concave), smaller_radius(F2, F0), surface(F1, cylinder).
    % in 47 of the 420 other parts
?- coaxial(F0, F1), parallel(F0, F2), side(F0, concave), smaller_radius(F2, F1), smaller_radius(F3, F0).
    % in 47 of the 420 other parts
?- coaxial(F0, F1), parallel(F0, F2), side(F1, concave), smaller_radius(F1, F0), smaller_radius(F2, F1).
    % in 47 of the 420 other parts
?- coaxial(F0, F1), parallel(F0, F2), side(F1, concave), smaller_radius(F1, F3), smaller_radius(F2, F1).
    % in 47 of the 420 other parts
?- coaxial(F0, F1), parallel(F0, F2), side(F1, concave), smaller_radius(F2, F0), smaller_radius(F2, F1).
    % in 47 of the 420 other parts
?- coaxial(F0, F1), parallel(F0, F2), side(F1, concave), smaller_radius(F2, F1), smaller_radius(F3, F0).
    % in 47 of the 420 other parts
```

### gear

5995 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- congruent(F0, F1), congruent(F0, F2), congruent(F1, F2), convexity(E0, concave), face_edge(F0, E0).
    % in 54 of the 420 other parts
?- congruent(F0, F1), congruent(F0, F2), convexity(E0, concave), face_edge(F0, E0), same_area(F1, F2).
    % in 54 of the 420 other parts
?- congruent(F0, F1), congruent(F0, F2), convexity(E0, concave), face_edge(F1, E0), same_area(F1, F2).
    % in 54 of the 420 other parts
?- congruent(F0, F1), convexity(E0, concave), face_edge(F0, E0), same_area(F0, F2), same_area(F1, F2).
    % in 54 of the 420 other parts
?- congruent(F0, F1), convexity(E0, concave), face_edge(F2, E0), same_area(F0, F2), same_area(F1, F2).
    % in 54 of the 420 other parts
?- convexity(E0, concave), face_edge(F0, E0), same_area(F0, F1), same_area(F0, F2), same_area(F1, F2).
    % in 54 of the 420 other parts
?- congruent(F0, F1), congruent(F0, F2), congruent(F1, F2), perpendicular(F0, F3), side(F3, concave).
    % in 75 of the 420 other parts
?- congruent(F0, F1), congruent(F0, F2), perpendicular(F0, F3), same_area(F1, F2), side(F3, concave).
    % in 75 of the 420 other parts
?- congruent(F0, F1), congruent(F0, F2), perpendicular(F1, F3), same_area(F1, F2), side(F3, concave).
    % in 75 of the 420 other parts
?- congruent(F0, F1), perpendicular(F0, F2), same_area(F0, F3), same_area(F1, F3), side(F2, concave).
    % in 75 of the 420 other parts
```

### hex_nut

8453 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- adjacent(F0, F1, E0), congruent(F0, F1), perpendicular(F0, F2), side(F2, concave).
    % in 8 of the 420 other parts
?- adjacent(F0, F1, E0), perpendicular(F0, F2), same_area(F0, F1), side(F2, concave).
    % in 8 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F1), convexity(E0, convex), perpendicular(F0, F2), side(F2, concave).
    % in 8 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F1), curve(E0, line), perpendicular(F0, F2), side(F2, concave).
    % in 8 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F1), face_edge(F0, E0), perpendicular(F0, F2), side(F2, concave).
    % in 8 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F1), face_edge(F0, E0), perpendicular(F1, F2), side(F2, concave).
    % in 8 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F1), perpendicular(F0, F2), perpendicular(F1, F2), side(F2, concave).
    % in 8 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F1), perpendicular(F0, F2), same_area(F0, F1), side(F2, concave).
    % in 8 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F1), perpendicular(F0, F2), side(F2, concave), surface(F0, plane).
    % in 8 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F1), perpendicular(F0, F2), side(F2, concave), surface(F1, plane).
    % in 8 of the 420 other parts
```

### hinge

44518 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- adjacent(F0, F1, E0), coaxial(F0, F2), convexity(E0, concave), curve(E0, line).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F2), convexity(E0, concave), perpendicular(F0, F1).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F2), convexity(E0, concave), perpendicular(F1, F2).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), convexity(E0, concave), perpendicular(F0, F1), side(F0, convex).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), convexity(E0, concave), perpendicular(F0, F1), smaller_radius(F2, F0).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), convexity(E0, concave), perpendicular(F0, F1), surface(F0, cylinder).
    % in 0 of the 420 other parts
?- coaxial(F0, F1), convexity(E0, concave), curve(E0, line), face_edge(F0, E0).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), adjacent(F0, F2, E0), convexity(E0, concave), perpendicular(F0, F1), side(F2, convex).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), adjacent(F0, F2, E0), convexity(E0, concave), perpendicular(F0, F1), surface(F2, cylinder).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F2), convexity(E0, concave), curve(E0, line), face_edge(F0, E0).
    % in 0 of the 420 other parts
```

### hole_plate

16322 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- congruent(F0, F1), congruent(F2, F3), parallel(F0, F2), surface(F0, cylinder), surface(F2, plane).
    % in 127 of the 420 other parts
?- congruent(F0, F1), congruent(F2, F3), parallel(F0, F2), surface(F0, cylinder), surface(F3, plane).
    % in 127 of the 420 other parts
?- congruent(F0, F1), congruent(F2, F3), parallel(F0, F2), surface(F0, plane), surface(F3, cylinder).
    % in 127 of the 420 other parts
?- congruent(F0, F1), congruent(F2, F3), parallel(F0, F2), surface(F1, cylinder), surface(F3, plane).
    % in 127 of the 420 other parts
?- congruent(F0, F1), parallel(F0, F2), same_area(F2, F3), surface(F0, cylinder), surface(F2, plane).
    % in 127 of the 420 other parts
?- congruent(F0, F1), parallel(F0, F2), same_area(F2, F3), surface(F0, cylinder), surface(F3, plane).
    % in 127 of the 420 other parts
?- congruent(F0, F1), parallel(F0, F2), same_area(F2, F3), surface(F0, plane), surface(F2, cylinder).
    % in 127 of the 420 other parts
?- congruent(F0, F1), parallel(F0, F2), same_area(F2, F3), surface(F0, plane), surface(F3, cylinder).
    % in 127 of the 420 other parts
?- congruent(F0, F1), parallel(F0, F2), same_area(F2, F3), surface(F1, cylinder), surface(F2, plane).
    % in 127 of the 420 other parts
?- congruent(F0, F1), parallel(F0, F2), same_area(F2, F3), surface(F1, cylinder), surface(F3, plane).
    % in 127 of the 420 other parts
```

### housing

4109 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- adjacent(F0, F1, E0), convexity(E0, concave), convexity(E1, concave), equal_length(E0, E1), face_edge(F0, E1).
    % in 135 of the 420 other parts
?- convexity(E0, concave), convexity(E1, concave), equal_length(E0, E1), face_edge(F0, E0), face_edge(F0, E1).
    % in 135 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, concave), perpendicular(F0, F1).
    % in 148 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, concave), perpendicular(F1, F2).
    % in 148 of the 420 other parts
?- adjacent(F0, F1, E0), convexity(E0, concave), perpendicular(F0, F1), same_area(F0, F2).
    % in 148 of the 420 other parts
?- adjacent(F0, F1, E0), convexity(E0, concave), perpendicular(F0, F2), same_area(F1, F2).
    % in 148 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, concave), curve(E0, line), perpendicular(F0, F1).
    % in 148 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, concave), curve(E0, line), perpendicular(F1, F2).
    % in 148 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, concave), face_edge(F0, E0), perpendicular(F0, F1).
    % in 148 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), convexity(E0, concave), face_edge(F0, E0), perpendicular(F1, F2).
    % in 148 of the 420 other parts
```

### knob

69864 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- adjacent(F0, F1, E0), coaxial(F0, F2), curve(E0, line), smaller_radius(F1, F0).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F2), curve(E0, line), smaller_radius(F1, F2).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), curve(E0, line), smaller_radius(F0, F1).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), curve(E0, line), smaller_radius(F1, F0).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), curve(E0, line), smaller_radius(F1, F2).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), curve(E0, line), smaller_radius(F2, F1).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), parallel(F0, F1), smaller_radius(F0, F1).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), parallel(F0, F1), smaller_radius(F2, F1).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), parallel(F1, F2), smaller_radius(F0, F1).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), congruent(F0, F2), parallel(F1, F2), smaller_radius(F2, F1).
    % in 0 of the 420 other parts
```

### l_bracket

7587 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- congruent(F0, F1), parallel(F0, F2), perpendicular(F0, F1), side(F2, concave).
    % in 0 of the 420 other parts
?- congruent(F0, F1), parallel(F0, F2), perpendicular(F0, F1), surface(F2, cylinder).
    % in 0 of the 420 other parts
?- congruent(F0, F1), parallel(F0, F2), perpendicular(F1, F2), side(F2, concave).
    % in 0 of the 420 other parts
?- congruent(F0, F1), parallel(F0, F2), perpendicular(F1, F2), surface(F2, cylinder).
    % in 0 of the 420 other parts
?- parallel(F0, F1), perpendicular(F0, F2), same_area(F0, F2), side(F1, concave).
    % in 0 of the 420 other parts
?- parallel(F0, F1), perpendicular(F0, F2), same_area(F0, F2), surface(F1, cylinder).
    % in 0 of the 420 other parts
?- parallel(F0, F1), perpendicular(F0, F2), same_area(F1, F2), side(F0, concave).
    % in 0 of the 420 other parts
?- parallel(F0, F1), perpendicular(F0, F2), same_area(F1, F2), surface(F0, cylinder).
    % in 0 of the 420 other parts
?- congruent(F0, F1), congruent(F0, F2), parallel(F1, F3), perpendicular(F0, F2), side(F3, concave).
    % in 0 of the 420 other parts
?- congruent(F0, F1), congruent(F0, F2), parallel(F1, F3), perpendicular(F0, F2), surface(F3, cylinder).
    % in 0 of the 420 other parts
```

### lid

21367 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- coplanar(F0, F1), curve(E0, circle), equal_length(E0, E1), face_edge(F0, E0), face_edge(F0, E1).
    % in 8 of the 420 other parts
?- adjacent(F0, F1, E0), coplanar(F0, F2), curve(E0, circle).
    % in 28 of the 420 other parts
?- adjacent(F0, F1, E0), coplanar(F0, F2), parallel(F0, F1).
    % in 28 of the 420 other parts
?- adjacent(F0, F1, E0), coplanar(F0, F2), parallel(F1, F2).
    % in 28 of the 420 other parts
?- adjacent(F0, F1, E0), coplanar(F0, F2), side(F1, concave).
    % in 28 of the 420 other parts
?- adjacent(F0, F1, E0), coplanar(F0, F2), surface(F1, cylinder).
    % in 28 of the 420 other parts
?- coplanar(F0, F1), curve(E0, circle), face_edge(F0, E0).
    % in 28 of the 420 other parts
?- adjacent(F0, F1, E0), convexity(E0, convex), coplanar(F0, F2), curve(E0, circle).
    % in 28 of the 420 other parts
?- adjacent(F0, F1, E0), convexity(E0, convex), coplanar(F0, F2), parallel(F0, F1).
    % in 28 of the 420 other parts
?- adjacent(F0, F1, E0), convexity(E0, convex), coplanar(F0, F2), parallel(F1, F2).
    % in 28 of the 420 other parts
```

### pillow_block

53529 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- coaxial(F0, F1), coplanar(F2, F3), perpendicular(F0, F2).
    % in 0 of the 420 other parts
?- coplanar(F0, F1), perpendicular(F0, F2), side(F2, convex).
    % in 0 of the 420 other parts
?- coplanar(F0, F1), perpendicular(F0, F2), smaller_radius(F2, F3).
    % in 0 of the 420 other parts
?- coplanar(F0, F1), perpendicular(F0, F2), smaller_radius(F3, F2).
    % in 0 of the 420 other parts
?- coaxial(F0, F1), congruent(F2, F3), coplanar(F2, F3), perpendicular(F0, F2).
    % in 0 of the 420 other parts
?- coaxial(F0, F1), coplanar(F2, F3), parallel(F0, F1), perpendicular(F0, F2).
    % in 0 of the 420 other parts
?- coaxial(F0, F1), coplanar(F2, F3), parallel(F2, F3), perpendicular(F0, F2).
    % in 0 of the 420 other parts
?- coaxial(F0, F1), coplanar(F2, F3), perpendicular(F0, F2), perpendicular(F0, F3).
    % in 0 of the 420 other parts
?- coaxial(F0, F1), coplanar(F2, F3), perpendicular(F0, F2), perpendicular(F1, F2).
    % in 0 of the 420 other parts
?- coaxial(F0, F1), coplanar(F2, F3), perpendicular(F0, F2), perpendicular(F1, F3).
    % in 0 of the 420 other parts
```

### pocket_plate

18829 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- congruent(F0, F1), congruent(F0, F2), perpendicular(F0, F3), same_radius(F1, F2).
    % in 88 of the 420 other parts
?- congruent(F0, F1), congruent(F0, F2), perpendicular(F1, F3), same_radius(F1, F2).
    % in 88 of the 420 other parts
?- congruent(F0, F1), perpendicular(F0, F2), same_area(F0, F3), same_radius(F1, F3).
    % in 88 of the 420 other parts
?- congruent(F0, F1), perpendicular(F0, F2), same_area(F1, F3), same_radius(F0, F3).
    % in 88 of the 420 other parts
?- congruent(F0, F1), perpendicular(F2, F3), same_area(F0, F2), same_radius(F1, F2).
    % in 88 of the 420 other parts
?- perpendicular(F0, F1), same_area(F0, F2), same_area(F0, F3), same_radius(F2, F3).
    % in 88 of the 420 other parts
?- perpendicular(F0, F1), same_area(F0, F2), same_area(F2, F3), same_radius(F0, F3).
    % in 88 of the 420 other parts
?- congruent(F0, F1), congruent(F0, F2), congruent(F1, F2), perpendicular(F0, F3), same_radius(F0, F1).
    % in 88 of the 420 other parts
?- congruent(F0, F1), congruent(F0, F2), congruent(F1, F2), perpendicular(F0, F3), same_radius(F1, F2).
    % in 88 of the 420 other parts
?- congruent(F0, F1), congruent(F0, F2), congruent(F1, F2), perpendicular(F0, F3), side(F0, concave).
    % in 88 of the 420 other parts
```

### profile

13535 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- congruent(F0, F1), congruent(F2, F3), coplanar(F0, F1), coplanar(F2, F3), perpendicular(F0, F2).
    % in 0 of the 420 other parts
?- congruent(F0, F1), coplanar(F0, F1), coplanar(F2, F3), perpendicular(F0, F2), same_area(F2, F3).
    % in 0 of the 420 other parts
?- coplanar(F0, F1), coplanar(F2, F3), perpendicular(F0, F2), same_area(F0, F1), same_area(F2, F3).
    % in 0 of the 420 other parts
?- coplanar(F0, F1), coplanar(F2, F3), perpendicular(F0, F2).
    % in 4 of the 420 other parts
?- congruent(F0, F1), coplanar(F0, F1), coplanar(F2, F3), perpendicular(F0, F2).
    % in 4 of the 420 other parts
?- coplanar(F0, F1), coplanar(F2, F3), parallel(F0, F1), perpendicular(F0, F2).
    % in 4 of the 420 other parts
?- coplanar(F0, F1), coplanar(F2, F3), perpendicular(F0, F2), perpendicular(F0, F3).
    % in 4 of the 420 other parts
?- coplanar(F0, F1), coplanar(F2, F3), perpendicular(F0, F2), perpendicular(F1, F3).
    % in 4 of the 420 other parts
?- coplanar(F0, F1), coplanar(F2, F3), perpendicular(F0, F2), same_area(F0, F1).
    % in 4 of the 420 other parts
?- coplanar(F0, F1), coplanar(F2, F3), perpendicular(F0, F2), surface(F0, plane).
    % in 4 of the 420 other parts
```

### pulley

84555 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- same_area(F0, F1), smaller_radius(F0, F1).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F1), convexity(E0, concave).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F1), same_area(F0, F1).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F1), smaller_radius(F0, F1).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F2), same_area(F0, F1).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), convexity(E0, concave), surface(F0, cone).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), curve(E0, circle), same_area(F0, F1).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), curve(E0, circle), smaller_radius(F0, F1).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), same_area(F0, F1), side(F0, convex).
    % in 0 of the 420 other parts
?- adjacent(F0, F1, E0), same_area(F0, F1), smaller_radius(F0, F1).
    % in 0 of the 420 other parts
```

### ribbed_plate

8688 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- congruent(F0, F1), coplanar(F0, F2), coplanar(F1, F2).
    % in 10 of the 420 other parts
?- coplanar(F0, F1), coplanar(F0, F2), coplanar(F1, F2).
    % in 10 of the 420 other parts
?- coplanar(F0, F1), coplanar(F0, F2), parallel(F1, F2).
    % in 10 of the 420 other parts
?- coplanar(F0, F1), coplanar(F0, F2), same_area(F1, F2).
    % in 10 of the 420 other parts
?- congruent(F0, F1), coplanar(F0, F1), coplanar(F0, F2), coplanar(F1, F2).
    % in 10 of the 420 other parts
?- congruent(F0, F1), coplanar(F0, F1), coplanar(F0, F2), parallel(F1, F2).
    % in 10 of the 420 other parts
?- congruent(F0, F1), coplanar(F0, F2), coplanar(F0, F3), coplanar(F2, F3).
    % in 10 of the 420 other parts
?- congruent(F0, F1), coplanar(F0, F2), coplanar(F0, F3), parallel(F2, F3).
    % in 10 of the 420 other parts
?- congruent(F0, F1), coplanar(F0, F2), coplanar(F1, F2), face_edge(F0, E0).
    % in 10 of the 420 other parts
?- congruent(F0, F1), coplanar(F0, F2), coplanar(F1, F2), face_edge(F2, E0).
    % in 10 of the 420 other parts
```

### shaft

7732 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- coaxial(F0, F1), side(F0, convex), smaller_radius(F0, F1), surface(F0, cylinder).
    % in 20 of the 420 other parts
?- coaxial(F0, F1), side(F0, convex), smaller_radius(F0, F2), surface(F0, cylinder).
    % in 20 of the 420 other parts
?- coaxial(F0, F1), side(F2, convex), smaller_radius(F2, F0), surface(F2, cylinder).
    % in 20 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F2), side(F0, convex), smaller_radius(F0, F2), surface(F0, cylinder).
    % in 20 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F2), side(F0, convex), smaller_radius(F0, F2), surface(F1, plane).
    % in 20 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F2), side(F2, convex), smaller_radius(F2, F0), surface(F2, cylinder).
    % in 20 of the 420 other parts
?- adjacent(F0, F1, E0), convexity(E0, concave), side(F0, convex), smaller_radius(F0, F2), surface(F1, plane).
    % in 20 of the 420 other parts
?- coaxial(F0, F1), coaxial(F2, F3), side(F0, convex), smaller_radius(F0, F2), surface(F0, cylinder).
    % in 20 of the 420 other parts
?- coaxial(F0, F1), face_edge(F0, E0), side(F0, convex), smaller_radius(F0, F1), surface(F0, cylinder).
    % in 20 of the 420 other parts
?- coaxial(F0, F1), face_edge(F0, E0), side(F0, convex), smaller_radius(F0, F2), surface(F0, cylinder).
    % in 20 of the 420 other parts
```

### tube

9188 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- coaxial(F0, F1), congruent(F2, F3), parallel(F0, F2), side(F0, concave), smaller_radius(F0, F1).
    % in 151 of the 420 other parts
?- coaxial(F0, F1), congruent(F2, F3), parallel(F0, F2), side(F1, concave), smaller_radius(F1, F0).
    % in 151 of the 420 other parts
?- coaxial(F0, F1), parallel(F0, F2), same_area(F2, F3), side(F0, concave), smaller_radius(F0, F1).
    % in 151 of the 420 other parts
?- coaxial(F0, F1), parallel(F0, F2), same_area(F2, F3), side(F1, concave), smaller_radius(F1, F0).
    % in 151 of the 420 other parts
?- coaxial(F0, F1), side(F0, concave), smaller_radius(F0, F1).
    % in 155 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F2), side(F0, concave), smaller_radius(F0, F2).
    % in 155 of the 420 other parts
?- adjacent(F0, F1, E0), coaxial(F0, F2), side(F2, concave), smaller_radius(F2, F0).
    % in 155 of the 420 other parts
?- coaxial(F0, F1), coaxial(F0, F2), side(F1, concave), smaller_radius(F2, F0).
    % in 155 of the 420 other parts
?- coaxial(F0, F1), coaxial(F2, F3), side(F0, concave), smaller_radius(F0, F2).
    % in 155 of the 420 other parts
?- coaxial(F0, F1), coaxial(F2, F3), side(F0, concave), smaller_radius(F2, F1).
    % in 155 of the 420 other parts
```

### u_channel

20607 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- congruent(F0, F1), coplanar(F0, F1), parallel(F0, F2), same_radius(F2, F3).
    % in 28 of the 420 other parts
?- congruent(F0, F1), coplanar(F0, F1), parallel(F0, F2), side(F2, concave).
    % in 28 of the 420 other parts
?- congruent(F0, F1), coplanar(F0, F1), parallel(F0, F2), surface(F2, cylinder).
    % in 28 of the 420 other parts
?- congruent(F0, F1), coplanar(F0, F2), parallel(F0, F3), side(F3, concave).
    % in 28 of the 420 other parts
?- congruent(F0, F1), coplanar(F0, F2), parallel(F0, F3), surface(F3, cylinder).
    % in 28 of the 420 other parts
?- congruent(F0, F1), coplanar(F0, F2), parallel(F1, F3), side(F3, concave).
    % in 28 of the 420 other parts
?- congruent(F0, F1), coplanar(F0, F2), parallel(F1, F3), surface(F3, cylinder).
    % in 28 of the 420 other parts
?- congruent(F0, F1), coplanar(F0, F2), parallel(F2, F3), side(F3, concave).
    % in 28 of the 420 other parts
?- congruent(F0, F1), coplanar(F0, F2), parallel(F2, F3), surface(F3, cylinder).
    % in 28 of the 420 other parts
?- coplanar(F0, F1), parallel(F0, F2), same_area(F0, F1), same_radius(F2, F3).
    % in 28 of the 420 other parts
```

### washer

10483 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- coaxial(F0, F1), congruent(F2, F3), parallel(F0, F2), side(F0, convex), surface(F2, plane).
    % in 118 of the 420 other parts
?- coaxial(F0, F1), congruent(F2, F3), parallel(F0, F2), side(F0, convex), surface(F3, plane).
    % in 118 of the 420 other parts
?- coaxial(F0, F1), congruent(F2, F3), parallel(F0, F2), side(F1, convex), surface(F2, plane).
    % in 118 of the 420 other parts
?- coaxial(F0, F1), congruent(F2, F3), parallel(F0, F2), side(F1, convex), surface(F3, plane).
    % in 118 of the 420 other parts
?- coaxial(F0, F1), congruent(F2, F3), parallel(F0, F2), smaller_radius(F0, F1), surface(F2, plane).
    % in 118 of the 420 other parts
?- coaxial(F0, F1), congruent(F2, F3), parallel(F0, F2), smaller_radius(F0, F1), surface(F3, plane).
    % in 118 of the 420 other parts
?- coaxial(F0, F1), congruent(F2, F3), parallel(F0, F2), smaller_radius(F1, F0), surface(F2, plane).
    % in 118 of the 420 other parts
?- coaxial(F0, F1), congruent(F2, F3), parallel(F0, F2), smaller_radius(F1, F0), surface(F3, plane).
    % in 118 of the 420 other parts
?- coaxial(F0, F1), parallel(F0, F2), same_area(F2, F3), side(F0, convex), surface(F2, plane).
    % in 118 of the 420 other parts
?- coaxial(F0, F1), parallel(F0, F2), same_area(F2, F3), side(F0, convex), surface(F3, plane).
    % in 118 of the 420 other parts
```

### z_bracket

16610 reduced queries hold in all 20 parts. The 10 rarest elsewhere:

```prolog
?- adjacent(F0, F1, E0), convexity(E1, concave), curve(E1, line), face_edge(F0, E1), side(F1, concave).
    % in 90 of the 420 other parts
?- convexity(E0, concave), face_edge(F0, E0), perpendicular(F0, F1), same_radius(F1, F2), surface(F0, plane).
    % in 99 of the 420 other parts
?- adjacent(F0, F1, E0), convexity(E0, concave), curve(E1, circle), face_edge(F0, E1), perpendicular(F0, F1).
    % in 108 of the 420 other parts
?- adjacent(F0, F1, E0), convexity(E0, concave), parallel(F0, F2), perpendicular(F0, F1), side(F2, concave).
    % in 110 of the 420 other parts
?- adjacent(F0, F1, E0), convexity(E0, concave), parallel(F0, F2), perpendicular(F1, F2), side(F2, concave).
    % in 110 of the 420 other parts
?- convexity(E0, concave), curve(E0, line), face_edge(F0, E0), parallel(F0, F1), same_radius(F1, F2).
    % in 113 of the 420 other parts
?- convexity(E0, concave), face_edge(F0, E0), parallel(F1, F2), perpendicular(F0, F1), same_radius(F1, F2).
    % in 114 of the 420 other parts
?- adjacent(F0, F1, E0), convexity(E0, convex), convexity(E1, concave), face_edge(F0, E1), side(F1, concave).
    % in 115 of the 420 other parts
?- adjacent(F0, F1, E0), convexity(E0, concave), curve(E0, line), curve(E1, circle), face_edge(F0, E1).
    % in 116 of the 420 other parts
?- adjacent(F0, F1, E0), convexity(E1, concave), curve(E0, circle), curve(E1, line), face_edge(F0, E1).
    % in 116 of the 420 other parts
```
