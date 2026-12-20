%   Aggregate entity counts per type, class and context over STEP files.
%
%     swipl --stack-limit=8g docs/corpus_class_counts.pl -- OUT.csv FILE...
%
%   Writes rows kind,name,count (kind = type | class | context | files | instances).

:- use_module('../step2graph').
:- initialization(main, main).

main([Out|Files]) :-
    foldl(add_file, Files, []-[]-[]-0-0, Ts-Cs-Xs-N-I),
    setup_call_cleanup(open(Out, write, S),
        ( format(S, "kind,name,count~nfiles,all,~w~ninstances,all,~w~n", [N, I]),
          forall(member(K-V, Ts), format(S, "type,~w,~w~n", [K, V])),
          forall(member(K-V, Cs), format(S, "class,~w,~w~n", [K, V])),
          forall(member(K-V, Xs), format(S, "context,~w,~w~n", [K, V])) ),
        close(S)).

add_file(File, T0-C0-X0-N0-I0, T-C-X-N-I) :-
    step_file(File, step(_, Es)),
    length(Es, Len), I is I0 + Len,
    class_summary(Es, summary(Ts, Cs, Xs, _)),
    merge(Ts, T0, T), merge(Cs, C0, C), merge(Xs, X0, X),
    N is N0 + 1,
    format(user_error, "~w~n", [File]).

merge(New, Old, Merged) :-
    append(New, Old, All),
    msort(All, Sorted),
    sum_runs(Sorted, Merged).

sum_runs([], []).
sum_runs([K-A, K-B|T], R) :- !, S is A + B, sum_runs([K-S|T], R).
sum_runs([P|T], [P|R]) :- sum_runs(T, R).
