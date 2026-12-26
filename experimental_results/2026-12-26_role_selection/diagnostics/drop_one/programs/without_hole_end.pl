/*  Drop-one ablation source: the hand-written patterns of relational/patterns.pl without
    face_context and without hole_end (used with --sources entities,<this file>).  */
:- module(without_hole_end, [main/0, pattern/2]).
:- use_module('../../../../../relational/emit', []).
:- use_module('../../../../../relational/patterns', []).
:- initialization(main, main).
main :- emit:emit_files(without_hole_end:pattern).
pattern(P, Support) :-
    patterns:pattern(P, Support),
    P \= face_context(_, _, _, _, _),
    functor(P, N, _), N \== hole_end.
