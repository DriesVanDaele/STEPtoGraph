/*  FROZEN 2026-12-23: the hand-written pattern vocabulary as it stood before
    the background knowledge was made explicit (relational/primitives.pl).
    Reference for rediscovery and for performance comparisons with learned
    patterns; never edit it. Runnable side by side with relational/patterns.pl:

    swipl relational/patterns_handwritten.pl FACTS.pl ...

    relational/patterns.pl gives the same output on every benchmark at the
    freeze (experimental_results/2026-12-23_primitives).
*/

/*  Relational pattern vocabulary over the canonical representation.

    swipl relational/patterns_handwritten.pl FACTS.pl ...   one block per file

Input: the Prolog facts written by canon/extract.py (node/2, attr/3, edge/3,
meta/2). Output, per file: a line "# FILE", then one line per pattern
instance, "name|arg|arg...|@node+node...". Numbers are pose and scale
invariant (lengths divided by the part's scale L, angles in radians, area
fractions). The last field is the instance's support: the faces and edges it
was derived from, so every instance can be traced back to the model (spec
R13; used by the viewer, ignored by the kernel).

Every pattern instance is emitted exactly once (spec R12): instances are
collected with setof over their defining faces, never by counting proofs.
The vocabulary is hand written and deliberately small; patterns are
definitions in the similarity layer, not part of the representation.

    surface(Type, Side, AreaFraction,      every face, with its local context:
            Convex, Concave, Smooth,       its edges by convexity, and how many
            Curved)                        of them border a curved (non-plane)
                                           face. The context tells apart faces
                                           whose area share alone is ambiguous
                                           (a flange's top and bottom); the
                                           feature kernels drop it (see
                                           relational.kernel.CONTEXT_ARGS)
    adjacency(KindA, KindB, Convexity)     every edge between two faces
    hole(R) / boss(R)                      concave / convex cylinder without
                                           tangent edges
    hole_end(blind|through, R)             a blind hole has a concave edge to a
                                           floor perpendicular to its axis
    fillet(Side, R)                        curved face with >= 2 tangent edges
    bevel(Angle)                           plane with >= 2 convex edges whose
                                           dihedral angle is not a right angle
                                           (chamfers, and the faces next to them)
    coaxial(Kinds)                         >= 2 faces on one shared axis
    family(Kind, N, R)                     >= 2 congruent holes or bosses on
                                           parallel axes
    circular_pattern(Kind, N, Ring)        >= 3 congruent faces, centroids on a
                                           circle, equally spaced: a whole
                                           congruence group, else every ring
                                           within one (members at one height
                                           along a direction of the part; a
                                           cube has three rings of 4, a bar
                                           one)
    linear_pattern(Kind, N, Spacing)       >= 3 congruent faces, centroids on a
                                           line, equally spaced
    plane_gap(Gap)                         consecutive parallel planes
    shells(inner) / body(Kind)             void shells, bodies
*/

:- module(patterns_handwritten, [main/0, patterns_of/2, pattern/2]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).

:- dynamic f_node/2, f_attr/3, f_edge/3, f_meta/2.

:- initialization(main, main).

main :-
    current_prolog_flag(argv, Files),
    forall(member(F, Files), emit_file(F)).

emit_file(File) :-
    format("# ~w~n", [File]),
    patterns_of(File, Ps),
    forall(member(P, Ps), emit(P)).

emit(P-Support) :-
    P =.. [Name|Args],
    maplist(arg_text, Args, Ts),
    atomic_list_concat(Support, '+', S),
    atom_concat('@', S, SupportText),
    append([Name|Ts], [SupportText], Fields),
    atomic_list_concat(Fields, '|', Line),
    format("~w~n", [Line]).

arg_text(X, T) :- float(X), !, format(atom(T), "~6f", [X]).
arg_text(X, T) :- is_list(X), !, atomic_list_concat(X, '+', T).
arg_text(X, X).

patterns_of(File, Ps) :-
    load_facts(File),
    findall(P-S, ( pattern(P, S0), msort(S0, S) ), Ps0),
    msort(Ps0, Ps).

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
%   Basic relations
% --------------------------------------------------------------------------

scale(L) :- f_meta(scale_L, L), !.
scale(1.0).

tol(T) :- scale(L), T is 1.0e-4 * L.                % geometric checks in patterns

near(X, Y) :- tol(T), abs(X - Y) =< T.

rel(X, R) :- scale(L), R0 is X / L, R is round(R0 * 1.0e6) / 1.0e6.

face(F) :- f_node(F, face).
face_attr(F, K, V) :- f_attr(F, K, V).
side(F, S) :- ( f_attr(F, side, S) -> true ; S = none ).
kind(F, K) :- face_attr(F, surface, T), side(F, S), atomic_list_concat([T, S], '-', K).

edge_faces(E, A, B) :-
    f_node(E, edge),
    findall(F, f_edge(bounds, E, F), [A, B]).
face_edge(F, E) :- f_edge(bounds, E, F).
convexity(E, C) :- f_attr(E, convexity, C).

axis_of(F, A) :- f_edge(on, F, A), f_node(A, axis).
direction_of_axis(A, D) :- f_edge(on, A, D), f_node(D, direction).

tangent_edges(F, N) :- aggregate_all(count, (face_edge(F, E), convexity(E, smooth)), N).

total_area(Tot) :- aggregate_all(sum(A), (face(F), face_attr(F, area, A)), Tot).

% --------------------------------------------------------------------------
%   Patterns
% --------------------------------------------------------------------------

pattern(surface(T, S, Frac, Cx, Cc, Sm, Cu), [F]) :-
    total_area(Tot), Tot > 0,
    face(F), face_attr(F, surface, T), side(F, S), face_attr(F, area, A),
    Frac is round(A / Tot * 1.0e6) / 1.0e6,
    edge_count(F, convex, Cx), edge_count(F, concave, Cc), edge_count(F, smooth, Sm),
    aggregate_all(count, ( face_edge(F, E), f_edge(bounds, E, G), G \== F,
                           \+ face_attr(G, surface, plane) ), Cu).

edge_count(F, C, N) :- aggregate_all(count, (face_edge(F, E), convexity(E, C)), N).

pattern(adjacency(K1, K2, C), [E, A, B]) :-
    edge_faces(E, A, B), convexity(E, C),
    kind(A, KA), kind(B, KB), msort([KA, KB], [K1, K2]).

pattern(hole(R), [F]) :- hole(F), face_attr(F, radius, R0), rel(R0, R).
pattern(boss(R), [F]) :- boss(F), face_attr(F, radius, R0), rel(R0, R).

pattern(hole_end(End, R), [F|Floor]) :-
    hole(F), face_attr(F, radius, R0), rel(R0, R),
    ( blind(F, G) -> End = blind, Floor = [G] ; End = through, Floor = [] ).

pattern(fillet(S, R), [F]) :-
    face(F), face_attr(F, surface, T), memberchk(T, [cylinder, torus, sphere]),
    tangent_edges(F, N), N >= 2, side(F, S),
    ( face_attr(F, radius, R0) -> true ; face_attr(F, minor_radius, R0) ),
    rel(R0, R).

pattern(bevel(Angle), [F]) :-
    face(F), face_attr(F, surface, plane),
    findall(D, ( face_edge(F, E), convexity(E, convex), f_attr(E, dihedral, D),
                 D > 0.05, D < pi / 2 - 0.05 ), Ds),
    length(Ds, N), N >= 2,
    max_list(Ds, D0), Angle is round(D0 * 1000) / 1000.

pattern(coaxial(Kinds), Fs) :-
    f_node(A, axis),
    findall(F, ( f_edge(on, F, A), face(F) ), Fs),
    maplist(kind, Fs, Ks),
    length(Ks, N), N >= 2,
    msort(Ks, Kinds).

pattern(family(Kind, N, R), G) :-
    member(Kind, [hole, boss]),
    setof(F, cylinder_feature(Kind, F), Fs),
    families(Fs, Groups),
    member(G, Groups), length(G, N), N >= 2,
    G = [F1|_], face_attr(F1, radius, R0), rel(R0, R).

pattern(circular_pattern(Kind, N, Ring), R) :-
    congruent_group(G, Kind),
    rings(G, Rings),
    member(R-Rad, Rings), length(R, N), rel(Rad, Ring).

pattern(linear_pattern(Kind, N, Spacing), Run) :-
    congruent_group(G, Kind), length(G, N0), N0 >= 3,
    maplist(centroid_pair, G, Ps),
    line_runs(Ps, Runs),
    member(Run-(N-S), Runs), rel(S, Spacing).

pattern(plane_gap(Gap), Fs) :-
    f_node(D, direction),
    setof(O, P^F^( f_edge(on, P, D), f_node(P, plane), f_edge(on, F, P), face(F),
                   f_attr(P, offset, O) ), Os),
    nextto(O1, O2, Os),
    G0 is O2 - O1, rel(G0, Gap),
    findall(F, ( member(O, [O1, O2]), f_edge(on, P, D), f_node(P, plane),
                 f_attr(P, offset, O), f_edge(on, F, P), face(F) ), Fs).

pattern(shells(inner), Fs) :-
    f_node(S, shell), f_attr(S, outer, false),
    findall(F, f_edge(contains, S, F), Fs).
pattern(body(K), Fs) :-
    f_node(B, body), f_attr(B, kind, K),
    findall(F, ( f_edge(contains, B, S), f_edge(contains, S, F) ), Fs).

% --------------------------------------------------------------------------
%   Pattern helpers
% --------------------------------------------------------------------------

hole(F) :- cylinder_feature(hole, F).
boss(F) :- cylinder_feature(boss, F).

cylinder_feature(Kind, F) :-
    face(F), face_attr(F, surface, cylinder), tangent_edges(F, 0),
    side(F, S),
    ( S == concave -> Kind = hole ; S == convex -> Kind = boss ).

%   blind: a concave edge to a plane whose normal is parallel to the axis
blind(F, G) :-
    axis_of(F, A), direction_of_axis(A, D), f_attr(D, vector, v(X, Y, Z)),
    face_edge(F, E), convexity(E, concave), edge_faces(E, F1, F2),
    ( F1 == F -> G = F2 ; G = F1 ),
    face_attr(G, surface, plane), face_attr(G, normal, v(A1, B1, C1)),
    abs(X * A1 + Y * B1 + Z * C1) > 0.999, !.

%   families of cylinder features: same radius, parallel axes
families([], []).
families([F|Fs], [[F|Same]|Gs]) :-
    partition(same_family(F), Fs, Same, Rest),
    families(Rest, Gs).

same_family(F, G) :-
    face_attr(F, radius, R1), face_attr(G, radius, R2), near(R1, R2),
    axis_of(F, A1), axis_of(G, A2),
    direction_of_axis(A1, D), direction_of_axis(A2, D).

%   congruent faces: same kind, area and (if any) radius; groups of >= 3
congruent_group(G, Kind) :-
    setof(F, face(F), Fs),
    congruence_classes(Fs, Gs),
    member(G, Gs), length(G, N), N >= 3,
    G = [F1|_], kind(F1, Kind).

congruence_classes([], []).
congruence_classes([F|Fs], [[F|Same]|Gs]) :-
    partition(congruent(F), Fs, Same, Rest),
    congruence_classes(Rest, Gs).

congruent(F, G) :-
    kind(F, K), kind(G, K),
    face_attr(F, area, A1), face_attr(G, area, A2),
    abs(A1 - A2) =< 1.0e-4 * max(A1, A2),
    ( face_attr(F, radius, R1) -> face_attr(G, radius, R2), near(R1, R2) ; true ).

%   rings of a congruence group: the whole group if it lies on a circle, else
%   each set of >= 3 members at one height along a direction of the part that
%   does (each set once)
rings(G, [G-R]) :-
    maplist(centroid, G, Ps), on_circle(Ps, R), !.
rings(G, Rings) :-
    findall(Key-R, ( f_node(D, direction), f_attr(D, vector, V),
                     member(F, G), height(V, F, H),
                     include(at_height(V, H), G, Layer), length(Layer, N), N >= 3,
                     maplist(centroid, Layer, Ps), on_circle(Ps, R), msort(Layer, Key) ), KRs),
    sort(1, @<, KRs, Rings).

height(V, F, H) :- centroid(F, P), dot(P, V, H).
at_height(V, H, F) :- height(V, F, H1), tol(T), abs(H1 - H) =< 10 * T.

centroid(F, P) :- face_attr(F, centroid, P).
centroid_pair(F, F-P) :- centroid(F, P).

%   all points equidistant from their mean, in one plane, equally spaced
on_circle(Ps, R) :-
    mean(Ps, C),
    maplist(dist(C), Ps, [R|Rs]), R > 0,
    tol(T), T2 is 10 * T,
    forall(member(X, Rs), abs(X - R) =< T2),
    plane_normal(C, Ps, Nrm),
    forall(member(P, Ps), ( sub(P, C, V), dot(V, Nrm, H), abs(H) =< T2 )),
    angles(C, Nrm, Ps, As), msort(As, Sorted),
    length(Ps, N), Step is 2 * pi / N,
    last(Sorted, Last), Sorted = [First|_],
    Wrap is First + 2 * pi - Last,
    gaps(Sorted, Gaps),
    forall(member(G, [Wrap|Gaps]), abs(G - Step) =< 0.01).

%   maximal runs of >= 3 collinear, equally spaced points (each run once);
%   points come as Face-Point pairs, runs as Faces-(N-Spacing)
line_runs(FPs, Runs) :-
    findall(Key-(N-S), line_run(FPs, Key, N, S), KRs),
    sort(1, @<, KRs, Runs).                 % one run per set of faces

line_run(FPs, Key, N, S) :-
    nth1(I, FPs, _-P), nth1(J, FPs, _-Q), I < J,
    sub(Q, P, V0), norm(V0, Len), Len > 0, scale_v(V0, 1 / Len, U),
    tol(T), T2 is 10 * T,
    include(on_line(P, U, T2), FPs, On), length(On, N), N >= 3,
    maplist(param(P, U), On, Ts0), msort(Ts0, Ts),
    gaps(Ts, [S|Gs]), S > T2,
    forall(member(G, Gs), abs(G - S) =< T2),
    pairs_keys(On, Fs), msort(Fs, Key).

on_line(P, U, T, _-Q) :- sub(Q, P, V), cross(V, U, W), norm(W, D), D =< T.
param(P, U, _-Q, T) :- sub(Q, P, V), dot(V, U, T).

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

gaps([_], []).
gaps([A, B|T], [G|Gs]) :- G is B - A, gaps([B|T], Gs).

mean(Ps, v(X, Y, Z)) :-
    length(Ps, N),
    foldl(addv, Ps, v(0, 0, 0), v(SX, SY, SZ)),
    X is SX / N, Y is SY / N, Z is SZ / N.
addv(v(A, B, C), v(X0, Y0, Z0), v(X, Y, Z)) :- X is X0 + A, Y is Y0 + B, Z is Z0 + C.
sub(v(A, B, C), v(X, Y, Z), v(I, J, K)) :- I is A - X, J is B - Y, K is C - Z.
dot(v(A, B, C), v(X, Y, Z), S) :- S is A * X + B * Y + C * Z.
cross(v(A, B, C), v(X, Y, Z), v(I, J, K)) :- I is B * Z - C * Y, J is C * X - A * Z, K is A * Y - B * X.
norm(V, N) :- dot(V, V, S), N is sqrt(S).
scale_v(v(A, B, C), S, v(X, Y, Z)) :- X is S * A, Y is S * B, Z is S * C.
dist(P, Q, D) :- sub(P, Q, V), norm(V, D).
