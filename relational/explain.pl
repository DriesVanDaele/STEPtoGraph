/*  Proofs and near misses for the relational patterns: the instances of
    relational/vocabulary.pl (the description in entities.pl with the
    hand-written patterns in patterns.pl), near misses of the feature patterns.

    swipl relational/explain.pl -- FACTS.pl ...

Per file, a line "# FILE", then

    P <tab> instance <tab> support        a derived instance (first of its kind)
    S <tab> depth <tab> goal              its proof: the goals of the pattern
                                          clause, instantiated, and one level
                                          inside helper predicates (depth 2)
    W <tab> pattern                       a feature pattern the part lacks
    F <tab> depth <tab> goal              why not: the deepest failure, from
                                          the pattern clause down to the
                                          failing check (last line)
    C <tab> goal                          goals that succeeded on that branch
                                          before it failed (the clause's own)

A meta-interpreter runs the pattern clauses. A composed instance
(vocabulary.pl) is proved through the clauses it is composed of, at the same
depth: a surface instance's proof is its entities.pl clause followed by its
face_context clause. Predicates defined in entities.pl, patterns.pl or in
the background knowledge (primitives.pl) are expanded
(their clauses are interpreted, in their own module), everything else
(library predicates, the facts, predicates that cut and meta-predicates) is
called as is. "Deepest failure": among all
failed goals, the one reached after the most successful goals on its branch,
the usual explanation of a failed query: e.g. for circular_pattern, the
angular-gap check of a group of congruent holes that is on a circle but not
equally spaced. Failures in the condition of an if-then-else and inside
negation are control flow and are not recorded.
*/

:- use_module(patterns).
:- use_module(vocabulary, []).               % proved through, qualified
:- use_module(library(lists)).
:- use_module(library(time)).
:- initialization(main, main).

feature_patterns([hole, boss, hole_end, fillet, bevel, coaxial, family,
                  circular_pattern, linear_pattern, plane_gap, shells]).

main :-
    current_prolog_flag(argv, Files),
    forall(member(F, Files), explain_file(F)).

explain_file(File) :-
    format("# ~w~n", [File]),
    patterns:load_facts(File),
    proofs,
    feature_patterns(Names),
    forall(( member(N, Names), \+ has_pattern(N) ), why_not(N)).

has_pattern(N) :-
    functor_spec(N, P),
    once(patterns:pattern(P, _)).

functor_spec(N, P) :-
    clause(patterns:pattern(P, _), _), functor(P, N, _), !.

% --------------------------------------------------------------------------
%   Proofs: the first proof of every distinct instance
% --------------------------------------------------------------------------

proofs :-
    retractall(seen(_)),
    forall(( clause(vocabulary:instance(P, S0), Body),
             solve_tree(Body, vocabulary, 1, Tree),
             msort(S0, S),
             instance_text(P, T),
             \+ seen(T) ),
           ( assertz(seen(T)),
             atomic_list_concat(S, '+', ST),
             format("P\t~w\t~w~n", [T, ST]),
             print_tree(Tree) )).

:- dynamic seen/1.

instance_text(P, T) :-
    P =.. [Name|Args],
    maplist(patterns:arg_text, Args, Ts),
    atomic_list_concat([Name|Ts], '|', T).

% solve_tree(+Goal, +Module, +Depth, -Trees): prove Goal in Module, keeping
% the instantiated goals (and, down to depth 2, the goals of the clauses they
% used)
solve_tree(true, _, _, []) :- !.
solve_tree(Mod:pattern(P, S), _, D, T) :-             % a part of a composed instance
    memberchk(Mod, [entities, patterns]), !,
    clause(Mod:pattern(P, S), Body),
    solve_tree(Body, Mod, D, T).
solve_tree(A \= B, _, _, []) :- !, A \= B.
solve_tree((A, B), M, D, T) :- !, solve_tree(A, M, D, TA), solve_tree(B, M, D, TB), append(TA, TB, T).
solve_tree((C -> X ; Y), M, D, T) :- !, ( call(M:C) -> solve_tree(X, M, D, T) ; solve_tree(Y, M, D, T) ).
solve_tree((A ; B), M, D, T) :- !, ( solve_tree(A, M, D, T) ; solve_tree(B, M, D, T) ).
solve_tree(G, M, D, [node(G, D, Sub)]) :-
    D < 3, user_pred(G, M, H), !,
    clause(H:G, Body),
    D1 is D + 1,
    solve_tree(Body, H, D1, Sub0),
    ( D1 =< 2 -> Sub = Sub0 ; Sub = [] ).
solve_tree(G, M, D, [node(G, D, [])]) :-
    call(M:G).

print_tree(Ts) :- forall(member(T, Ts), print_node(T)).
print_node(node(G, D, Sub)) :-
    goal_text(G, Text),
    format("S\t~w\t~w~n", [D, Text]),
    print_tree(Sub).

% --------------------------------------------------------------------------
%   Why not: deepest failure
% --------------------------------------------------------------------------

:- dynamic best/3.

why_not(N) :-
    retractall(best(_, _, _)),
    functor_spec(N, P),
    format("W\t~w~n", [N]),
    ( catch(call_with_time_limit(20, \+ ( clause(patterns:pattern(P, _), Body),
                                          solve_f(Body, patterns, 0, _, [], [], _) )), _, true) -> true ; true ),
    (   best(_, Chain, Done)
    ->  reverse(Chain, Top),
        forall(nth1(K, Top, G), ( goal_text(G, Tx), format("F\t~w\t~w~n", [K, Tx]) )),
        reverse(Done, Done1),
        forall(member(G, Done1), ( goal_text(G, Tx), format("C\t~w~n", [Tx]) ))
    ;   true
    ).

% solve_f(+Goal, +Module, +Progress0, -Progress, +Chain, +Done0, -Done):
% Goal runs in Module; Progress counts successful goals on the branch, Chain
% the enclosing goals, Done the clause-level goals that succeeded so far (for
% the report)
solve_f(true, _, P, P, _, D, D) :- !.
solve_f((A, B), M, P0, P, Ch, D0, D) :- !,
    solve_f(A, M, P0, P1, Ch, D0, D1), solve_f(B, M, P1, P, Ch, D1, D).
solve_f((C -> X ; Y), M, P0, P, Ch, D0, D) :- !,
    ( call(M:C) -> solve_f(X, M, P0, P, Ch, D0, D) ; solve_f(Y, M, P0, P, Ch, D0, D) ).
solve_f((A ; B), M, P0, P, Ch, D0, D) :- !,
    ( solve_f(A, M, P0, P, Ch, D0, D) ; solve_f(B, M, P0, P, Ch, D0, D) ).
solve_f(\+ G, M, P0, P, _, D, D) :- !, \+ call(M:G), P is P0 + 1.
solve_f(forall(C, A), M, P0, P, Ch, D0, D) :- !,
    % fails exactly when some C has A failing: interpret A for that C
    (   call(M:C), \+ call(M:A)
    ->  copy_term(forall(C, A), Shown),
        ( solve_f(A, M, P0, _, [forall(C, A)|Ch], D0, _) -> true ; true ),
        record(P0, [Shown|Ch], D0), fail
    ;   P is P0 + 1, D = [forall(C, A)|D0]
    ).
solve_f(G, M, P0, P, Ch, D0, D) :-
    user_pred(G, M, H), !,
    (   clause(H:G, Body),
        solve_f(Body, H, P0, P1, [G|Ch], D0, _)
    *-> P is P1 + 1, done(Ch, G, D0, D)
    ;   record(P0, [G|Ch], D0), fail
    ).
solve_f(G, M, P0, P, Ch, D0, D) :-
    (   call(M:G)
    *-> P is P0 + 1, done(Ch, G, D0, D)
    ;   record(P0, [G|Ch], D0), fail
    ).

done([], G, D0, [G|D0]) :- !.          % a goal of the pattern clause itself
done(_, _, D, D).

record(P, Chain, Done) :-
    (   best(Q, _, _), Q >= P -> true
    ;   retractall(best(_, _, _)),
        copy_term(Chain-Done, C-D),
        assertz(best(P, C, D))
    ).

% user_pred(+G, +M, -H): G, called in module M, is defined in H, one of the
% interpreted modules (the patterns and the background knowledge)
user_pred(G, M, H) :-
    callable(G),
    ( predicate_property(M:G, imported_from(H0)) -> H = H0 ; H = M ),
    memberchk(H, [entities, patterns, primitives]),
    \+ predicate_property(H:G, dynamic),
    \+ predicate_property(H:G, built_in),
    \+ predicate_property(H:G, meta_predicate(_)),
    predicate_property(H:G, number_of_clauses(_)),
    \+ has_cut(H, G).

% predicates whose clauses cut are called, not interpreted (no cut semantics here)
has_cut(M, G) :-
    functor(G, N, A), functor(H, N, A),
    clause(M:H, B), sub_term(X, B), X == !, !.

% --------------------------------------------------------------------------
%   Printing: floats to 4 significant digits, long lists shortened
% --------------------------------------------------------------------------

goal_text(G, T) :-
    copy_term(G, G1),
    numbervars(G1, 0, _),
    shorten(G1, G2),
    with_output_to(string(T), print(G2)).

shorten(X, X) :- var(X), !.
shorten(X, Y) :- float(X), !, Y is float(X).
shorten(X, Y) :- is_list(X), length(X, N), N > 6, !,
    length(H, 4), append(H, _, X), maplist(shorten, H, H1),
    format(atom(More), "... (~w)", [N]), append(H1, [More], Y).
shorten(X, X) :- atomic(X), !.
shorten('$VAR'(N), '$VAR'(N)) :- !.
shorten(X, Y) :- X =.. [F|As], maplist(shorten, As, Bs), Y =.. [F|Bs].

:- multifile user:portray/1.
user:portray(X) :- float(X), format("~4g", [X]).
user:portray(X) :- atom(X), sub_atom(X, 0, _, _, '... ('), write(X).
