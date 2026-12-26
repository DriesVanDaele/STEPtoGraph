/*  Ablation source: only plane_gap of relational/patterns.pl (used with --sources entities,<this file>).  */
:- module(only_plane_gap, [main/0, pattern/2]).
:- use_module('../../../../../relational/emit', []).
:- use_module('../../../../../relational/patterns', []).
:- initialization(main, main).
main :- emit:emit_files(only_plane_gap:pattern).
pattern(plane_gap(G), Support) :- patterns:pattern(plane_gap(G), Support).
