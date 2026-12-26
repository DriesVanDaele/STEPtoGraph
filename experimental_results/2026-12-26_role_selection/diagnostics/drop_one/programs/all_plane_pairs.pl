/*  Ablation source: plane_gap of relational/patterns.pl without "consecutive": every pair of
    distinct parallel plane carriers of the part, with their distance relative to the part
    size (plane_pair(Gap)). Used with --sources entities,<this file>.  */
:- module(all_plane_pairs, [main/0, pattern/2]).
:- use_module('../../../../../relational/emit', []).
:- use_module('../../../../../relational/primitives').
:- use_module(library(lists)).
:- initialization(main, main).
main :- emit:emit_files(all_plane_pairs:pattern).
pattern(plane_pair(Gap), Fs) :-
    direction(D),
    setof(O, P^F^( direction_of(P, D), plane(P), plane_of(F, P), face(F),
                   offset(P, O) ), Os),
    append(_, [O1|Rest], Os), member(O2, Rest),
    G0 is O2 - O1, rel(G0, Gap),
    findall(F, ( member(O, [O1, O2]), direction_of(P, D), plane(P),
                 offset(P, O), plane_of(F, P), face(F) ), Fs).
