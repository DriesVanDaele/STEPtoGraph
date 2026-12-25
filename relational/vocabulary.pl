/*  The matcher's vocabulary as frozen: the plain description of faces and
    edges (relational/entities.pl) with the hand-written patterns
    (relational/patterns.pl), the hand-written face context put back on each
    face's surface instance.

    swipl relational/vocabulary.pl FACTS.pl ...     one block per file

    surface(Type, Side, AreaFraction, Convex, Concave, Smooth, Curved)
                        entities' surface/3 + patterns' face_context of the
                        same face
    everything else     as entities.pl and patterns.pl give it

This is the output relational/patterns.pl gave until 2026-12-25 and
relational/patterns_handwritten.pl still gives, instance for instance and
support for support (experimental_results/2026-12-25_entities_split), and
what relational.kernel.derive returns by default, so that every similarity,
model and explanation computed before is unchanged. The other compositions
(the description alone, description + mined patterns, the context as its own
instance) are chosen in relational.kernel.derive(programs=...).
Output format: relational/emit.pl.
*/

:- module(vocabulary, [main/0, instance/2, instances_of/2]).
:- use_module(emit, []).
:- use_module(entities, []).
:- use_module(patterns, []).

:- initialization(main, main).

main :- emit:emit_files(vocabulary:instance).

instances_of(File, Ps) :- emit:instances_of(vocabulary:instance, File, Ps).

instance(surface(T, S, Frac, Cx, Cc, Sm, Cu), [F]) :-
    entities:pattern(surface(T, S, Frac), [F]),
    patterns:pattern(face_context(S, Cx, Cc, Sm, Cu), [F]).
instance(P, Support) :-
    entities:pattern(P, Support),
    P \= surface(_, _, _).
instance(P, Support) :-
    patterns:pattern(P, Support),
    P \= face_context(_, _, _, _, _).
