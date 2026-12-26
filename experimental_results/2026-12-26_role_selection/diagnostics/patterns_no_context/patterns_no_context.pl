/*  Diagnostic source: the hand-written patterns of relational/patterns.pl without
    face_context (hole, boss, hole_end, fillet, bevel, coaxial, family, circular and linear
    patterns, plane_gap, shells, body). Used with the entities source
    (deeplog_sim --sources entities,<this file>) to separate the hand-written patterns'
    contribution from the face context's.
*/
:- module(patterns_no_context, [main/0, pattern/2]).
:- use_module('../../../../relational/emit', []).
:- use_module('../../../../relational/patterns', []).

:- initialization(main, main).

main :- emit:emit_files(patterns_no_context:pattern).

pattern(P, Support) :-
    patterns:pattern(P, Support),
    P \= face_context(_, _, _, _, _).
