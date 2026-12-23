/*  Ground models of a language bias, for relational/claudien.py.

    swipl relational/ground.pl -- BIAS.pl PART.pl ...

BIAS.pl holds terms bias(Pred, Types), Types a list of face, edge or const
per argument, or a fixed value (any other atom or number, bound before the
call), e.g. bias(surface, [face, const]), bias(adjacent, [face, face, edge]),
bias(edge_count, [face, smooth, const]). Pred is any predicate of the background knowledge
(relational/primitives.pl). Per part: a line "# PART", then one line per
true atom of each bias predicate, its arguments separated by tabs, faces and
edges as the part's node ids:

    Pred <tab> arg <tab> arg ...

The first face or edge argument is enumerated by its type, the predicate is
called with it bound (so predicates need not work with all arguments
unbound), and the other face and edge arguments are checked for their type.
Duplicates may occur.
*/

:- use_module(primitives).
:- use_module(library(lists)).
:- initialization(main, main).

main :-
    current_prolog_flag(argv, [BiasFile|Parts]),
    setup_call_cleanup(open(BiasFile, read, In), read_terms(In, Bias), close(In)),
    forall(member(P, Parts), ground_part(P, Bias)).

read_terms(In, Ts) :-
    read_term(In, T, []),
    (   T == end_of_file -> Ts = []
    ;   Ts = [T|Rest], read_terms(In, Rest) ).

ground_part(Part, Bias) :-
    load_facts(Part),
    format("# ~w~n", [Part]),
    forall(member(bias(P, Types), Bias), ground(P, Types)).

ground(P, Types) :-
    length(Types, N), functor(G, P, N), G =.. [_|Args],
    fix(Types, Args),
    forall(( first_typed(Types, Args), call(primitives:G), typed(Types, Args) ),
           ( atomic_list_concat([P|Args], '\t', Line), format("~w~n", [Line]) )).

first_typed([T|Ts], [A|As]) :-
    (   entity_type(T) -> is_type(T, A)
    ;   first_typed(Ts, As) ).

fix([], []).
fix([T|Ts], [A|As]) :-
    ( memberchk(T, [face, edge, const]) -> true ; A = T ),
    fix(Ts, As).

entity_type(face).
entity_type(edge).

is_type(face, X) :- face(X).
is_type(edge, X) :- edge(X).

typed([], []).
typed([T|Ts], [A|As]) :-
    ( entity_type(T) -> atom(A), is_type(T, A) ; atomic(A) ),
    typed(Ts, As).
