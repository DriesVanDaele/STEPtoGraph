/*  Output of pattern instances, shared by the programs that produce them
    (relational/entities.pl, patterns.pl, vocabulary.pl).

    emit_files(Producer)    for every fact file on the command line: a line
                            "# FILE", then one line per instance,
                            "name|arg|arg...|@node+node...", sorted
    instances_of(Producer, File, Ps)
                            the instances P-Support of one file, sorted

Producer is a module-qualified predicate name, M:N, with N/2 giving an
instance and its support (the faces and edges it was derived from, R13);
every instance is emitted once (R12). Numbers: floats with 6 decimals.
*/

:- module(emit, [emit_files/1, instances_of/3, arg_text/2]).
:- use_module(primitives).

:- meta_predicate emit_files(:), instances_of(:, +, -).

emit_files(Producer) :-
    current_prolog_flag(argv, Files),
    forall(member(F, Files), emit_file(Producer, F)).

emit_file(Producer, File) :-
    format("# ~w~n", [File]),
    instances_of(Producer, File, Ps),
    forall(member(P, Ps), emit(P)).

instances_of(M:N, File, Ps) :-
    load_facts(File),
    findall(P-S, ( call(M:N, P, S0), msort(S0, S) ), Ps0),
    msort(Ps0, Ps).

emit(P-Support) :-
    P =.. [Name|Args],
    maplist(arg_text, Args, Ts),
    atomic_list_concat(Support, '+', S),
    atom_concat('@', S, SupportText),
    append([Name|Ts], [SupportText], Fields),
    atomic_list_concat(Fields, '|', Line),
    format("~w~n", [Line]).

arg_text(X, T) :- float(X), !, format(atom(T), "~6f", [X]).
arg_text(X, T) :- is_list(X), !, atomic_list_concat(X, '+', T).
arg_text(X, X).
