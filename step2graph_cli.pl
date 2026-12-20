%   Command line front end for step2graph.pl, kept separate so that loading
%   the library never starts a main goal.
%
%     swipl step2graph_cli.pl FILE.step [OUT.csv|OUT.json]
%     swipl step2graph_cli.pl STEP_DIR OUT_DIR

:- use_module(step2graph).
:- set_prolog_flag(stack_limit, 8_000_000_000).   % large (90 MB+) files
:- initialization(main, main).

main(Argv) :-
    cli(Argv).
