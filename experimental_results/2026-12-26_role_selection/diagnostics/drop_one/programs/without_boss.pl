/*  Drop-one ablation source: the hand-written patterns of relational/patterns.pl without
    face_context and without boss (used with --sources entities,<this file>).  */
:- module(without_boss, [main/0, pattern/2]).
:- use_module('../../../../../relational/emit', []).
:- use_module('../../../../../relational/patterns', []).
:- initialization(main, main).
main :- emit:emit_files(without_boss:pattern).
pattern(P, Support) :-
    patterns:pattern(P, Support),
    P \= face_context(_, _, _, _, _),
    functor(P, N, _), N \== boss.
