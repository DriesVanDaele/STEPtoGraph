/*  The hand-written relational patterns over the canonical representation.

    swipl relational/patterns.pl FACTS.pl ...       one block of patterns per file

Input: the Prolog facts written by canon/extract.py (node/2, attr/3, edge/3,
meta/2). Output (relational/emit.pl), per file: a line "# FILE", then one
line per pattern instance, "name|arg|arg...|@node+node...". Numbers are pose
and scale invariant (lengths divided by the part's scale L, angles in
radians, area fractions). The last field is the instance's support: the
faces and edges it was derived from, so every instance can be traced back to
the model (spec R13; used by the viewer, ignored by the kernel).

Every pattern instance is emitted exactly once (spec R12): instances are
collected with setof over their defining faces, never by counting proofs.
The vocabulary is hand written and deliberately small; patterns are
definitions in the similarity layer, not part of the representation. They are
written over the background knowledge in relational/primitives.pl and nothing
else (the facts are read there). The set as it stood when the background
knowledge was made explicit is frozen in relational/patterns_handwritten.pl,
the reference for learned patterns.

Since 2026-12-25 the plain description of faces and edges (surface,
adjacency) is in relational/entities.pl, and the hand-written context that
used to be part of every surface instance is a pattern of its own here
(face_context). relational/vocabulary.pl composes the two into the frozen
vocabulary (the context back on each face's surface instance); that
composition is what relational.kernel.derive gives by default.

    face_context(Side, Convex, Concave,    every face's local context: its edges
                 Smooth, Curved)           by convexity, and how many of them
                                           border a curved (non-plane) face;
                                           added by hand to tell apart faces
                                           whose area share alone is ambiguous
                                           (a flange's top and bottom). Side
                                           is the face's own, so that the
                                           matcher can count edges relative to
                                           it (deeplog_sim --soft-sides)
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

:- module(patterns, [main/0, patterns_of/2, pattern/2]).
:- use_module(primitives).
:- use_module(emit).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(pairs)).

:- initialization(main, main).

main :- emit_files(patterns:pattern).

patterns_of(File, Ps) :- instances_of(patterns:pattern, File, Ps).

% --------------------------------------------------------------------------
%   Patterns
% --------------------------------------------------------------------------

:- discontiguous pattern/2.

pattern(face_context(S, Cx, Cc, Sm, Cu), [F]) :-
    face(F), side(F, S),
    edge_count(F, convex, Cx), edge_count(F, concave, Cc), edge_count(F, smooth, Sm),
    aggregate_all(count, ( adjacent(F, G, _), \+ surface(G, plane) ), Cu).

pattern(hole(R), [F]) :- hole(F), radius(F, R0), rel(R0, R).
pattern(boss(R), [F]) :- boss(F), radius(F, R0), rel(R0, R).

pattern(hole_end(End, R), [F|Floor]) :-
    hole(F), radius(F, R0), rel(R0, R),
    ( blind(F, G) -> End = blind, Floor = [G] ; End = through, Floor = [] ).

pattern(fillet(S, R), [F]) :-
    face(F), surface(F, T), memberchk(T, [cylinder, torus, sphere]),
    edge_count(F, smooth, N), N >= 2, side(F, S),
    ( radius(F, R0) -> true ; minor_radius(F, R0) ),
    rel(R0, R).

pattern(bevel(Angle), [F]) :-
    face(F), surface(F, plane),
    findall(D, ( face_edge(F, E), convexity(E, convex), dihedral(E, D),
                 D > 0.05, D < pi / 2 - 0.05 ), Ds),
    length(Ds, N), N >= 2,
    max_list(Ds, D0), Angle is round(D0 * 1000) / 1000.

pattern(coaxial(Kinds), Fs) :-
    axis(A),
    findall(F, ( axis_of(F, A), face(F) ), Fs),
    maplist(kind, Fs, Ks),
    length(Ks, N), N >= 2,
    msort(Ks, Kinds).

pattern(family(Kind, N, R), G) :-
    member(Kind, [hole, boss]),
    setof(F, cylinder_feature(Kind, F), Fs),
    classes(same_family, Fs, Groups),
    member(G, Groups), length(G, N), N >= 2,
    G = [F1|_], radius(F1, R0), rel(R0, R).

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
    direction(D),
    setof(O, P^F^( direction_of(P, D), plane(P), plane_of(F, P), face(F),
                   offset(P, O) ), Os),
    nextto(O1, O2, Os),
    G0 is O2 - O1, rel(G0, Gap),
    findall(F, ( member(O, [O1, O2]), direction_of(P, D), plane(P),
                 offset(P, O), plane_of(F, P), face(F) ), Fs).

pattern(shells(inner), Fs) :-
    shell(S), inner(S),
    findall(F, shell_face(S, F), Fs).
pattern(body(K), Fs) :-
    body_kind(B, K),
    findall(F, ( body_shell(B, S), shell_face(S, F) ), Fs).

% --------------------------------------------------------------------------
%   Pattern helpers: definitions shared by patterns, over the primitives
% --------------------------------------------------------------------------

hole(F) :- cylinder_feature(hole, F).
boss(F) :- cylinder_feature(boss, F).

%   a cylinder without tangent edges: concave a hole, convex a boss
cylinder_feature(Kind, F) :-
    face(F), surface(F, cylinder), edge_count(F, smooth, 0),
    side(F, S),
    ( S == concave -> Kind = hole ; S == convex -> Kind = boss ).

%   blind: a concave edge to a plane whose normal is parallel to the axis
blind(F, G) :-
    axis_of(F, A), direction_of(A, D), vector(D, V),
    adjacent(F, G, E), convexity(E, concave),
    surface(G, plane), normal(G, N),
    parallel_vectors(V, N), !.

%   families of cylinder features: same radius, parallel axes
same_family(F, G) :-
    radius(F, R1), radius(G, R2), near(R1, R2),
    parallel(F, G).

%   congruent faces in groups of >= 3
congruent_group(G, Kind) :-
    setof(F, face(F), Fs),
    classes(congruent, Fs, Gs),
    member(G, Gs), length(G, N), N >= 3,
    G = [F1|_], kind(F1, Kind).

%   rings of a congruence group: the whole group if its centroids form a
%   regular polygon, else each set of >= 3 members at one height along a
%   direction of the part that does (each set once)
rings(G, [G-R]) :-
    maplist(centroid, G, Ps), regular_polygon(Ps, R), !.
rings(G, Rings) :-
    findall(Key-R, ( direction(D), vector(D, V),
                     member(F, G), height(V, F, H),
                     include(at_height(V, H), G, Layer), length(Layer, N), N >= 3,
                     maplist(centroid, Layer, Ps), regular_polygon(Ps, R), msort(Layer, Key) ), KRs),
    sort(1, @<, KRs, Rings).

at_height(V, H, F) :- height(V, F, H1), tol(T), abs(H1 - H) =< 10 * T.

centroid_pair(F, F-P) :- centroid(F, P).

%   maximal runs of >= 3 collinear, equally spaced centroids (each run once);
%   points come as Face-Point pairs, runs as Faces-(N-Spacing)
line_runs(FPs, Runs) :-
    findall(Key-(N-S), line_run(FPs, Key, N, S), KRs),
    sort(1, @<, KRs, Runs).                 % one run per set of faces

line_run(FPs, Key, N, S) :-
    nth1(I, FPs, _-P), nth1(J, FPs, _-Q), I < J,
    sub(Q, P, V0), norm(V0, Len), Len > 0, scale_v(V0, 1 / Len, U),
    tol(T), T2 is 10 * T,
    include(pair_on_line(P, U, T2), FPs, On), length(On, N), N >= 3,
    maplist(pair_param(P, U), On, Ts0), msort(Ts0, Ts),
    equal_gaps(Ts, T2, S),
    pairs_keys(On, Fs), msort(Fs, Key).

pair_on_line(P, U, T, _-Q) :- on_line(P, U, T, Q).
pair_param(P, U, _-Q, T) :- param(P, U, Q, T).
