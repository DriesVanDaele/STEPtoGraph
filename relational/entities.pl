/*  The plain description of a part's faces and edges, as instances for the
    matcher: one per face and one per edge.

    swipl relational/entities.pl FACTS.pl ...       one block per file

    surface(Type, Side, AreaFraction)       every face: surface type, side
                                            (convex, concave, none) and its
                                            share of the part's area
    adjacency(KindA, KindB, Convexity)      every edge between two faces: the
                                            two faces' kinds (type-side,
                                            sorted) and the edge's convexity

These are not patterns: they restate the canonical representation's nodes
and edges (written over relational/primitives.pl like everything else), so
that the matcher always has something to align, also on a part where no
pattern holds. They are the matcher's counterpart of node and edge labels.
Patterns, hand-written (relational/patterns.pl) or mined (Warmr, with
measurements from relational/attach_measures.pl), come on top.
relational/vocabulary.pl composes this description with the hand-written
patterns into the vocabulary as it was frozen (patterns_handwritten.pl).
Output format: relational/emit.pl.
*/

:- module(entities, [main/0, pattern/2]).
:- use_module(primitives).
:- use_module(emit).

:- initialization(main, main).

main :- emit_files(entities:pattern).

pattern(surface(T, S, Frac), [F]) :-
    total_area(Tot), Tot > 0,
    face(F), surface(F, T), side(F, S), area(F, A),
    Frac is round(A / Tot * 1.0e6) / 1.0e6.

pattern(adjacency(K1, K2, C), [E, A, B]) :-
    edge_faces(E, A, B), convexity(E, C),
    kind(A, KA), kind(B, KB), msort([KA, KB], [K1, K2]).
