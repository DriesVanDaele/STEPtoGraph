%   Run with:  swipl -g run_tests -t halt test_step2graph.pl

:- use_module(step2graph).
:- use_module(library(plunit)).

data(Data, Text) :-
    atomic_list_concat(['ISO-10303-21;\nHEADER;\nENDSEC;\nDATA;\n', Data,
                        '\nENDSEC;\nEND-ISO-10303-21;\n'], Text).

params(Data, Params) :-
    data(Data, Text),
    step_codes(Text, step(_, [entity(_, _, Params)])).

:- begin_tests(step2graph).

test(simple_types, Ps == [ ref(2), integer(-3), real(1.0), real(-0.0025),
                           real(1.0e-7), enum('T'), unset, derived ]) :-
    params("#1=A(#2,-3,1.,-2.5E-3,1.E-07,.T.,$,*);", Ps).

test(strings, Ps == [string('it\'s'), string(''), string('a\\b'), string('é')]) :-
    params("#1=A('it''s','','a\\\\b','\\X2\\00E9\\X0\\');", Ps).

test(single_element_list, Ps == [list([ref(67)]), list([])]) :-
    params("#1=A(( #67 ),());", Ps).

test(typed_and_binary, Ps == [typed('LENGTH_MEASURE', real(2.5)), binary('0FF')]) :-
    params("#1=A(LENGTH_MEASURE(2.5),\"0FF\");", Ps).

test(complex_instance, E == [entity(16, [entity('A', [integer(3)]),
                                         entity('B', [list([ref(5)])])])]) :-
    data("#16 = ( A(3) B((#5)) );", T),
    step_codes(T, step(_, E)).

test(crlf_comments_multiline, E == [entity(1, 'A', [string(ab), ref(2)])]) :-
    data("/* c */ #1 =\r\n  A( 'a\r\nb' , /* x */\r\n #2 ) ;", T),
    step_codes(T, step(_, E)).

test(header, H == [entity('FILE_SCHEMA', [list([string('AP214')])])]) :-
    step_codes("ISO-10303-21;HEADER;FILE_SCHEMA(('AP214'));ENDSEC;DATA;ENDSEC;END-ISO-10303-21;",
               step(H, [])).

test(graph, G == graph([node(1, 'A'), node(2, 'B+C')],
                       [edge(1, 2, 'A'-1), edge(1, 2, 'A'-2), edge(2, 1, 'C'-1)])) :-
    data("#1=A(#2,(#2));#2=(B()C(#1));", T),
    step_codes(T, step(_, E)),
    entities_graph(E, G).

test(syntax_error, error(syntax_error(step(')', _)))) :-
    data("#1=A(#2;", T),
    step_codes(T, _).

:- end_tests(step2graph).
