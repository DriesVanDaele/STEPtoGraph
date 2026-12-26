/*  Background knowledge: the elementary predicates over the canonical
    representation (canon/, written as node/2, attr/3, edge/3 and meta/2 facts).

Every pattern (relational/entities.pl, patterns.pl), hand written or learned, is a
definition over these predicates; nothing else reads the facts. They are
meant to be general and elementary: direct readings of what the
representation contains, and the basic geometric and topological relations
over it. None of them knows a design feature (hole, fillet, ...): features are
patterns. The exports below are the vocabulary a learner may use.

Facts are loaded per file with load_facts/1 and kept as f_node/2, f_attr/3,
f_edge/3, f_meta/2. Lengths are in mm, angles in radians; scale/1 and rel/2
make lengths relative to the part's scale L (radius of gyration), tol/1 is
the geometric tolerance 1e-4 L.

    Entities        face/1 edge/1 vertex/1 shell/1 body/1
                    axis/1 direction/1 plane/1 centre/1   (reference elements:
                    what faces and edges share, canon/reference.py)
    Faces           surface/2 (plane cylinder cone sphere torus bspline other)
                    side/2 (convex concave none: of a curved face)
                    kind/2 (Surface-Side) area/2 centroid/2 normal/2 offset/2
                    radius/2 minor_radius/2 major_radius/2 semi_angle/2
    Edges           curve/2 (line circle ellipse other) convexity/2 (convex
                    concave smooth free unknown) dihedral/2 edge_length/2
                    radius/2 (of a circle)
    Points          point/2 (of a vertex, axis or centre) vector/2 (of a
                    direction)
    Topology        face_edge/2 edge_faces/3 adjacent/3 edge_vertex/2
                    degree/2 shell_face/2 body_shell/2 outer/1 inner/1
                    body_kind/2
    Reference       axis_of/2 plane_of/2 centre_of/2 direction_of/2
                    orientation/2
    Relations       coaxial/2 coplanar/2 concentric/2 parallel/2
                    perpendicular/2 congruent/2
    Order           between/3 (Hilbert's betweenness, for parallel planes),
                    consecutive/2 (neighbours in that order)
    Sizes           same_radius/2 smaller_radius/2 same_area/2 smaller_area/2
                    equal_length/2 shorter/2 (scale free: equal within the
                    tolerance, or smaller beyond it)
    Counts          edge_count/3 total_area/1
    Grouping        classes/3 (the classes of an equivalence relation)
    Point sets      mean/2 height/3 on_circle/4 evenly_spaced/3
                    regular_polygon/2 on_line/4 param/4 gaps/2 equal_gaps/3
    Numbers         scale/1 tol/1 near/2 rel/2 sub/3 addv/3 dot/3 cross/3
                    norm/2 scale_v/3 dist/3 parallel_vectors/2

Not (yet) in the representation, so not here: loops of a face, edge
orientation within a loop, PMI, colours and layers (canon/content.py keeps
those apart).
*/

:- module(primitives, [
    load_facts/1,
    face/1, edge/1, vertex/1, shell/1, body/1, axis/1, direction/1, plane/1, centre/1,
    surface/2, side/2, kind/2, area/2, centroid/2, normal/2, offset/2,
    radius/2, minor_radius/2, major_radius/2, semi_angle/2,
    curve/2, convexity/2, dihedral/2, edge_length/2,
    point/2, vector/2,
    face_edge/2, edge_faces/3, adjacent/3, edge_vertex/2, degree/2,
    shell_face/2, body_shell/2, outer/1, inner/1, body_kind/2,
    axis_of/2, plane_of/2, centre_of/2, direction_of/2, orientation/2,
    coaxial/2, coplanar/2, concentric/2, parallel/2, perpendicular/2, congruent/2,
    between/3, consecutive/2,
    same_radius/2, smaller_radius/2, same_area/2, smaller_area/2, equal_length/2, shorter/2,
    edge_count/3, total_area/1,
    classes/3,
    mean/2, height/3, on_circle/4, evenly_spaced/3, regular_polygon/2,
    on_line/4, param/4, gaps/2, equal_gaps/3,
    scale/1, tol/1, near/2, rel/2,
    sub/3, addv/3, dot/3, cross/3, norm/2, scale_v/3, dist/3, parallel_vectors/2
]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).

:- dynamic f_node/2, f_attr/3, f_edge/3, f_meta/2.

% --------------------------------------------------------------------------
%   Loading
% --------------------------------------------------------------------------

load_facts(File) :-
    retractall(f_node(_, _)), retractall(f_attr(_, _, _)),
    retractall(f_edge(_, _, _)), retractall(f_meta(_, _)),
    setup_call_cleanup(open(File, read, In), read_all(In), close(In)).

read_all(In) :-
    read_term(In, T, []),
    (   T == end_of_file -> true
    ;   store(T), read_all(In) ).

store(node(A, B))    :- !, assertz(f_node(A, B)).
store(attr(A, B, C)) :- !, assertz(f_attr(A, B, C)).
store(edge(A, B, C)) :- !, assertz(f_edge(A, B, C)).
store(meta(A, B))    :- !, assertz(f_meta(A, B)).
store(_).

% --------------------------------------------------------------------------
%   Entities
% --------------------------------------------------------------------------

face(F)      :- f_node(F, face).
edge(E)      :- f_node(E, edge).
vertex(V)    :- f_node(V, vertex).
shell(S)     :- f_node(S, shell).
body(B)      :- f_node(B, body).
axis(A)      :- f_node(A, axis).
direction(D) :- f_node(D, direction).
plane(P)     :- f_node(P, plane).
centre(C)    :- f_node(C, centre).

% --------------------------------------------------------------------------
%   Attributes
% --------------------------------------------------------------------------

surface(F, T)      :- f_attr(F, surface, T).
side(F, S)         :- ( f_attr(F, side, S) -> true ; S = none ).
kind(F, K)         :- surface(F, T), side(F, S), atomic_list_concat([T, S], '-', K).
area(F, A)         :- f_attr(F, area, A).
centroid(F, P)     :- f_attr(F, centroid, P).
normal(F, N)       :- f_attr(F, normal, N).            % of a planar face
offset(X, O)       :- f_attr(X, offset, O).            % of a planar face or a plane
radius(X, R)       :- f_attr(X, radius, R).            % cylinder, cone, sphere; circle
minor_radius(F, R) :- f_attr(F, minor_radius, R).      % torus
major_radius(F, R) :- f_attr(F, major_radius, R).
semi_angle(F, A)   :- f_attr(F, semi_angle, A).        % cone

curve(E, C)        :- f_attr(E, curve, C).
convexity(E, C)    :- f_attr(E, convexity, C).
dihedral(E, D)     :- f_attr(E, dihedral, D).
edge_length(E, L)  :- f_attr(E, length, L).

point(X, P)        :- f_attr(X, point, P).             % vertex, axis, centre
vector(D, V)       :- f_attr(D, vector, V).            % unit, up to sign

% --------------------------------------------------------------------------
%   Topology
% --------------------------------------------------------------------------

face_edge(F, E) :- f_edge(bounds, E, F).

%   the two faces of an edge (fails for edges with another number of faces)
edge_faces(E, A, B) :-
    edge(E),
    findall(F, f_edge(bounds, E, F), [A, B]).

%   faces F and G meet at edge E
adjacent(F, G, E) :- face_edge(F, E), f_edge(bounds, E, G), G \== F.

edge_vertex(E, V) :- f_edge(uses, E, V).
degree(V, N)      :- vertex(V), aggregate_all(count, edge_vertex(_, V), N).

shell_face(S, F)  :- shell(S), f_edge(contains, S, F).
body_shell(B, S)  :- body(B), f_edge(contains, B, S).
outer(S)          :- f_attr(S, outer, true).
inner(S)          :- f_attr(S, outer, false).
body_kind(B, K)   :- body(B), f_attr(B, kind, K).      % solid, sheet

% --------------------------------------------------------------------------
%   Reference elements: shared within the tolerance at extraction
% --------------------------------------------------------------------------

axis_of(X, A)      :- f_edge(on, X, A), axis(A).       % face or edge on axis A
plane_of(F, P)     :- f_edge(on, F, P), plane(P).
centre_of(X, C)    :- f_edge(on, X, C), centre(C).
direction_of(R, D) :- f_edge(on, R, D), direction(D).  % of an axis or a plane

%   the direction of an element: its own, or that of its axis or plane. For a
%   face that is a plane's normal but a cylinder's (cone's, torus') axis, so a
%   cylinder is parallel/2 to a plane it stands upright on, perpendicular/2 to
%   one it lies along
orientation(X, D) :- direction_of(X, D).
orientation(X, D) :- axis_of(X, A), direction_of(A, D).
orientation(X, D) :- plane_of(X, P), direction_of(P, D).

coaxial(X, Y)    :- axis_of(X, A), axis_of(Y, A), X \== Y.
coplanar(X, Y)   :- plane_of(X, P), plane_of(Y, P), X \== Y.
concentric(X, Y) :- centre_of(X, C), centre_of(Y, C), X \== Y.
parallel(X, Y)   :- orientation(X, D), orientation(Y, D), X \== Y.

perpendicular(X, Y) :-
    orientation(X, D1), orientation(Y, D2), D1 \== D2,
    vector(D1, U), vector(D2, V), dot(U, V, S), abs(S) =< 1.0e-4.

%   between(X, Y, Z): Y's plane lies strictly between X's and Z's, the three
%   planes distinct and parallel. Hilbert's order of points on a line, lifted
%   to planes: a line along their common normal meets them in three points
%   in that order. Planes with one normal are offsets along it (offset/2), so
%   the order is the order of the offsets. Symmetric in X and Z.
between(X, Y, Z) :-
    plane_of(X, P), direction_of(P, D), offset(P, OX),
    direction_of(Q, D), plane(Q), Q \== P, offset(Q, OY),
    direction_of(R, D), plane(R), R \== P, R \== Q, offset(R, OZ),
    ( OX < OY, OY < OZ ; OX > OY, OY > OZ ),
    plane_of(Y, Q), plane_of(Z, R).

%   consecutive(X, Y): X's and Y's planes are distinct and parallel and no plane
%   of the part lies between them: neighbours in the order of between/3, as
%   adjacent/3 makes faces neighbours along an edge. Symmetric.
consecutive(X, Y) :-
    plane_of(X, P), direction_of(P, D), offset(P, OX),
    direction_of(Q, D), plane(Q), Q \== P, offset(Q, OY),
    \+ ( direction_of(R, D), plane(R), R \== P, R \== Q, offset(R, O),
          ( OX < O, O < OY ; OY < O, O < OX ), plane_of(_, R) ),
    plane_of(Y, Q).

%   same kind, area (relative 1e-4) and, if any, radius
congruent(F, G) :-
    kind(F, K), kind(G, K),
    area(F, A1), area(G, A2),
    abs(A1 - A2) =< 1.0e-4 * max(A1, A2),
    ( radius(F, R1) -> radius(G, R2), near(R1, R2) ; true ).

% --------------------------------------------------------------------------
%   Sizes: comparisons, so that rules need no numbers of their own
% --------------------------------------------------------------------------

same_radius(X, Y)    :- radius(X, R1), radius(Y, R2), X \== Y, near(R1, R2).
smaller_radius(X, Y) :- radius(X, R1), radius(Y, R2), tol(T), R1 < R2 - T.
same_area(F, G)      :- area(F, A1), area(G, A2), F \== G, abs(A1 - A2) =< 1.0e-4 * max(A1, A2).
smaller_area(F, G)   :- area(F, A1), area(G, A2), A1 < A2 - 1.0e-4 * max(A1, A2).
equal_length(E, D)    :- edge_length(E, L1), edge_length(D, L2), E \== D, near(L1, L2).
shorter(E, D)        :- edge_length(E, L1), edge_length(D, L2), tol(T), L1 < L2 - T.

% --------------------------------------------------------------------------
%   Counts
% --------------------------------------------------------------------------

edge_count(F, C, N) :- aggregate_all(count, (face_edge(F, E), convexity(E, C)), N).

total_area(Tot) :- aggregate_all(sum(A), (face(F), area(F, A)), Tot).

% --------------------------------------------------------------------------
%   Grouping
% --------------------------------------------------------------------------

%   classes(Same, Xs, Classes): Xs partitioned by the relation Same, each
%   class the first remaining element with all that are Same to it, in order
:- meta_predicate classes(2, +, -).

classes(_, [], []).
classes(Same, [X|Xs], [[X|Like]|Cs]) :-
    partition(call(Same, X), Xs, Like, Rest),
    classes(Same, Rest, Cs).

% --------------------------------------------------------------------------
%   Point sets
% --------------------------------------------------------------------------

mean(Ps, v(X, Y, Z)) :-
    length(Ps, N),
    foldl(addv, Ps, v(0, 0, 0), v(SX, SY, SZ)),
    X is SX / N, Y is SY / N, Z is SZ / N.

%   height of a face's centroid along the vector V
height(V, F, H) :- centroid(F, P), dot(P, V, H).

%   on_circle(Ps, C, N, R): the points are at distance R > 0 from their mean C
%   and in one plane through it, with normal N (both within 10 tol)
on_circle(Ps, C, N, R) :-
    mean(Ps, C),
    maplist(dist(C), Ps, [R|Rs]), R > 0,
    tol(T), T2 is 10 * T,
    forall(member(X, Rs), abs(X - R) =< T2),
    plane_normal(C, Ps, N),
    forall(member(P, Ps), ( sub(P, C, V), dot(V, N, H), abs(H) =< T2 )).

%   evenly_spaced(C, N, Ps): seen around C in the plane with normal N,
%   consecutive points are 2 pi / n apart (within 0.01 rad)
evenly_spaced(C, N, Ps) :-
    angles(C, N, Ps, As), msort(As, Sorted),
    length(Ps, K), Step is 2 * pi / K,
    last(Sorted, Last), Sorted = [First|_],
    Wrap is First + 2 * pi - Last,
    gaps(Sorted, Gaps),
    forall(member(G, [Wrap|Gaps]), abs(G - Step) =< 0.01).

%   the points are the corners of a regular polygon with circumradius R
regular_polygon(Ps, R) :- on_circle(Ps, C, N, R), evenly_spaced(C, N, Ps).

plane_normal(C, Ps, N) :-                     % normal of the plane through the points
    member(P, Ps), sub(P, C, A), norm(A, LA), LA > 0,
    member(Q, Ps), sub(Q, C, B), cross(A, B, X), norm(X, LX), LX > 1.0e-6 * LA * LA,
    !, scale_v(X, 1 / LX, N).

angles(C, N, [P1|Ps], As) :-
    sub(P1, C, E1a), norm(E1a, L1), scale_v(E1a, 1 / L1, E1), cross(N, E1, E2),
    maplist(angle_in(C, E1, E2), [P1|Ps], As).
angle_in(C, E1, E2, P, A) :-
    sub(P, C, V), dot(V, E1, X), dot(V, E2, Y), A0 is atan2(Y, X),
    ( A0 < 0 -> A is A0 + 2 * pi ; A = A0 ).

%   on_line(P, U, T, Q): Q is within T of the line through P with unit direction U
on_line(P, U, T, Q) :- sub(Q, P, V), cross(V, U, W), norm(W, D), D =< T.

%   param(P, U, Q, T): the position of Q along that line
param(P, U, Q, T) :- sub(Q, P, V), dot(V, U, T).

%   gaps between consecutive numbers
gaps([_], []).
gaps([A, B|T], [G|Gs]) :- G is B - A, gaps([B|T], Gs).

%   equal_gaps(Xs, T, S): sorted numbers with one gap S > T between consecutive
%   ones (within T)
equal_gaps(Xs, T, S) :-
    gaps(Xs, [S|Gs]), S > T,
    forall(member(G, Gs), abs(G - S) =< T).

% --------------------------------------------------------------------------
%   Numbers
% --------------------------------------------------------------------------

scale(L) :- f_meta(scale_L, L), !.
scale(1.0).

tol(T) :- scale(L), T is 1.0e-4 * L.

near(X, Y) :- tol(T), abs(X - Y) =< T.

%   a length relative to the scale L, rounded to 1e-6
rel(X, R) :- scale(L), R0 is X / L, R is round(R0 * 1.0e6) / 1.0e6.

addv(v(A, B, C), v(X0, Y0, Z0), v(X, Y, Z)) :- X is X0 + A, Y is Y0 + B, Z is Z0 + C.
sub(v(A, B, C), v(X, Y, Z), v(I, J, K)) :- I is A - X, J is B - Y, K is C - Z.
dot(v(A, B, C), v(X, Y, Z), S) :- S is A * X + B * Y + C * Z.
cross(v(A, B, C), v(X, Y, Z), v(I, J, K)) :- I is B * Z - C * Y, J is C * X - A * Z, K is A * Y - B * X.
norm(V, N) :- dot(V, V, S), N is sqrt(S).
scale_v(v(A, B, C), S, v(X, Y, Z)) :- X is S * A, Y is S * B, Z is S * C.
dist(P, Q, D) :- sub(P, Q, V), norm(V, D).

%   unit vectors parallel up to sign, within about 2.6 degrees
parallel_vectors(U, V) :- dot(U, V, S), abs(S) > 0.999.
