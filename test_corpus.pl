%   Parse every STEP file in test_corpus/ and report per file:
%   OK <entities> <cpu seconds>, or the error.
%
%     swipl --stack-limit=8g test_corpus.pl [DIR ...]
%
%   (the 90 MB file in test_corpus/abc needs the larger stack)

:- use_module(step2graph).
:- initialization(main, main).

main(Argv) :-
    ( Argv == [] -> Dirs = ['test_corpus'] ; Dirs = Argv ),
    findall(F, ( member(D, Dirs), corpus_file(D, F) ), Files),
    foldl(check_file, Files, 0-0, OK-Failed),
    format('~D parsed, ~D failed~n', [OK, Failed]).

corpus_file(Dir, File) :-
    directory_member(Dir, File, [recursive(true), extensions([stp, step, 'STP', 'STEP'])]).

check_file(File, OK0-F0, OK-F) :-
    statistics(cputime, T0),
    (   catch(step_file(File, step(_, Es)), E, true)
    ->  true
    ;   E = failed
    ),
    (   var(E)
    ->  statistics(cputime, T1), T is T1 - T0, length(Es, N),
        format('~w OK ~D ~2f~n', [File, N, T]),
        OK is OK0 + 1, F = F0
    ;   message_to_codes(E, Msg),
        format('~w ERROR ~s~n', [File, Msg]),
        OK = OK0, F is F0 + 1
    ).

message_to_codes(E, Codes) :-
    message_to_codes(E, [], Codes0), !, Codes = Codes0.
message_to_codes(E, Codes) :-
    format(codes(Codes), '~q', [E]).

message_to_codes(E, _, Codes) :-
    '$messages':translate_message(E, Lines, []),
    with_output_to(codes(Codes), print_message_lines(current_output, '', Lines)).
