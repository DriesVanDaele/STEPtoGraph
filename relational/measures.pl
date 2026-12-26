/*  Measurements of mined literals: the continuous counterpart of each
    predicate of the mining language (relational/claudien.py's bias).

    swipl relational/measures.pl -- PART.pl ...     every grounding's values

A mined pattern is symbolic. Each of its literals is either a threshold on a
continuous quantity (convexity(E, convex): the turn at E is positive), which
then leaves that quantity's size open, or it fixes a quantity outright
(same_radius: the ratio is 1), or it is topology or a type that no scalar
underlies. The measurement a literal contributes is what its truth leaves
free:

    literal                   threshold on / fixes           counterpart (free)
    surface(F, T)             a type, no scalar               -
    curve(E, C)               a type, no scalar               -
    side(F, S)                sign of F's curvature           radius(F) / L
    convexity(E, C)           sign of the turn at E           dihedral(E) (convex,
                                                              concave; smooth fixes it)
    face_edge(F, E)           topology                        -
    adjacent(F, G, E)         topology                        -
    coaxial(F, G)             same axis                       separation along it / L,
                                                              radius ratio
    parallel(F, G)            same direction                  separation along it / L
    perpendicular(F, G)       the angle                       -
    coplanar(F, G)            same plane                      -
    concentric(F, G)          same centre                     radius ratio
    congruent(F, G)           kind, area, radius              -
    same_radius(F, G)         radius ratio = 1                -
    same_area(F, G)           area ratio = 1                  -
    equal_length(E, D)        length ratio = 1                -
    smaller_radius(F, G)      radius ratio > 1                r(G) / r(F)
    not in the bias:
    smaller_area(F, G)        area ratio > 1                  A(G) / A(F)
    shorter(E, D)             length ratio > 1                len(D) / len(E)

A pattern's measurements are the concatenation over its literals (the
substitution binds the variables), so they follow from the query, not from
a choice per pattern. A quantity is named by the counterpart's name and the
entities it is about, and a pattern carries it once: coaxial(F0, F1) and
smaller_radius(F1, F0) both leave the radius ratio of F0 and F1 open, and
coaxial's separation along the axis is parallel's along the shared direction.
Rules for the values:

  - dimensionless: ratios of the bound entities' own sizes, or lengths over
    the part's scale L (rel/2), angles in radians;
  - positive, as deeplog_sim's numeric() takes logs: a symmetric relation's
    ratio is max/min, its separation an absolute value, so its value does not
    depend on the order of its arguments;
  - defined for every grounding where possible: the separation of parallel/2
    is taken along the shared direction for any pair of faces (the gap of
    two planes, the axial offset of two cylinders); where a quantity is
    undefined (side of a cone or B-spline: no constant curvature; the radius
    ratio of a coaxial pair without radii) the value is the atom none.

Radius of a face here: radius/2 (cylinder, sphere, cone at its reference),
for a torus its minor radius as curvature (side/2) and its major radius as
distance from the axis (coaxial/2, concentric/2).
*/

:- module(measures, [counterpart/2, measure/2, bias/2, symmetric/2]).
:- use_module(primitives).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- initialization(main, main).

%   counterpart(Pred, Names): the names of the values Pred's literals carry
%   ([] for a literal that leaves no quantity free)
counterpart(surface, []).
counterpart(curve, []).
counterpart(side, [curvature_radius]).
counterpart(convexity, [dihedral]).
counterpart(face_edge, []).
counterpart(adjacent, []).
counterpart(between, []).
counterpart(consecutive, [separation]).                  % order only: the gaps are parallel/2's
counterpart(coaxial, [separation, radius_ratio]).
counterpart(parallel, [separation]).
counterpart(perpendicular, []).
counterpart(coplanar, []).
counterpart(concentric, [radius_ratio]).
counterpart(congruent, []).
counterpart(same_radius, []).
counterpart(same_area, []).
counterpart(equal_length, []).
counterpart(smaller_radius, [radius_ratio]).
counterpart(smaller_area, [area_ratio]).
counterpart(shorter, [length_ratio]).

%   measure(+Literal, -Values): Literal ground and true in the loaded part
measure(side(F, _), [V]) :- !, curvature_radius(F, V).
measure(convexity(E, C), [V]) :- !,
    ( memberchk(C, [convex, concave]), dihedral(E, V) -> true ; V = none ).
measure(coaxial(F, G), [S, R]) :- !,
    ( axis_of(F, A), axis_of(G, A), direction_of(A, D) -> separation(F, G, D, S) ; S = none ),
    sym_ratio(axial_radius, F, G, R).
measure(consecutive(F, G), [S]) :- !,
    ( orientation(F, D), orientation(G, D) -> separation(F, G, D, S) ; S = none ).
measure(parallel(F, G), [S]) :- !,
    ( orientation(F, D), orientation(G, D) -> separation(F, G, D, S) ; S = none ).
measure(concentric(F, G), [R]) :- !, sym_ratio(axial_radius, F, G, R).
measure(smaller_radius(F, G), [R]) :- !, ratio(radius, F, G, R).
measure(smaller_area(F, G), [R]) :- !, ratio(area, F, G, R).
measure(shorter(E, D), [R]) :- !, ratio(edge_length, E, D, R).
measure(Lit, []) :- functor(Lit, P, _), counterpart(P, []).

curvature_radius(F, V) :-
    (   surface(F, T), memberchk(T, [cylinder, sphere]), radius(F, R) -> rel(R, V)
    ;   surface(F, torus), minor_radius(F, R) -> rel(R, V)
    ;   V = none ).

axial_radius(F, R) :-
    (   surface(F, torus) -> major_radius(F, R)
    ;   radius(F, R) ).

%   |centroid(G) - centroid(F)| projected on direction D, over L
separation(F, G, D, S) :-
    (   centroid(F, P), centroid(G, Q), vector(D, U)
    ->  sub(Q, P, V), dot(V, U, X), X1 is abs(X), rel(X1, S)
    ;   S = none ).

ratio(Get, X, Y, R) :-
    (   call(Get, X, A), call(Get, Y, B), A > 0 -> R is B / A ; R = none ).

sym_ratio(Get, X, Y, R) :-
    (   call(Get, X, A), call(Get, Y, B), A > 0, B > 0
    ->  R is max(A, B) / min(A, B)
    ;   R = none ).

% --------------------------------------------------------------------------
%   Check: every grounding of the bias predicates in each part, with values
% --------------------------------------------------------------------------

bias(surface, [face, const]).
bias(side, [face, const]).
bias(convexity, [edge, const]).
bias(curve, [edge, const]).
bias(face_edge, [face, edge]).
bias(adjacent, [face, face, edge]).
bias(between, [face, face, face]).
bias(consecutive, [face, face]).
bias(coaxial, [face, face]).
bias(parallel, [face, face]).
bias(perpendicular, [face, face]).
bias(coplanar, [face, face]).
bias(concentric, [face, face]).
bias(congruent, [face, face]).
bias(same_radius, [face, face]).
bias(smaller_radius, [face, face]).
bias(same_area, [face, face]).
bias(equal_length, [edge, edge]).
bias(smaller_area, [face, face]).
bias(shorter, [edge, edge]).

%   symmetric(Pred, Perm): Pred's literals are unchanged when their arguments
%   are permuted by Perm (an involution: the new K-th argument is the old
%   nth1(K, Perm)-th): the two
%   arguments of a symmetric binary relation, adjacent/3's two faces,
%   between/3's outer planes
symmetric(coaxial, [2, 1]).
symmetric(parallel, [2, 1]).
symmetric(perpendicular, [2, 1]).
symmetric(coplanar, [2, 1]).
symmetric(concentric, [2, 1]).
symmetric(congruent, [2, 1]).
symmetric(same_radius, [2, 1]).
symmetric(same_area, [2, 1]).
symmetric(equal_length, [2, 1]).
symmetric(adjacent, [2, 1, 3]).
symmetric(between, [3, 2, 1]).
symmetric(consecutive, [2, 1]).

main :-
    current_prolog_flag(argv, Parts),
    forall(member(P, Parts),
           ( load_facts(P), format("# ~w~n", [P]),
             forall(bias(Pred, Types), ground_measure(Pred, Types)) )).

ground_measure(Pred, Types) :-
    length(Types, N), functor(G, Pred, N), G =.. [_|Args],
    forall(( first_entity(Types, Args), call(primitives:G), entities(Types, Args) ),
           ( measure(G, Vs), format("~w\t~w~n", [G, Vs]) )).

first_entity([T|Ts], [A|As]) :-
    (   T == face -> face(A)
    ;   T == edge -> edge(A)
    ;   first_entity(Ts, As) ).

entities([], []).
entities([T|Ts], [A|As]) :-
    (   T == face -> atom(A), face(A)
    ;   T == edge -> atom(A), edge(A)
    ;   atomic(A) ),
    entities(Ts, As).
