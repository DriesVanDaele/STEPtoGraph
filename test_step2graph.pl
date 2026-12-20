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

:- use_module(step_classes).

%   A vertex, a camera and a styled item, all using geometry:
%   #3 is used by the vertex (topology), #5 by the camera (views),
%   #6 by both; #8 is only referenced by the STYLED_ITEM.
classes_sample(Es) :-
    data("#1=VERTEX_POINT('',#3);
#2=CAMERA_MODEL_D3('',#5,#9);
#3=CARTESIAN_POINT('',(0.,0.,0.));
#4=VERTEX_POINT('',#6);
#5=AXIS2_PLACEMENT_3D('',#6,$,$);
#6=CARTESIAN_POINT('',(1.,0.,0.));
#7=STYLED_ITEM('',(#10),#1);
#8=LINE('',#3,$);
#11=STYLED_ITEM('',(#10),#8);
#9=VIEW_VOLUME(.PARALLEL.,#3,1.,1.,.F.,1.,.F.,.T.,$);
#10=PRESENTATION_STYLE_ASSIGNMENT(());
#12=(LENGTH_UNIT()NAMED_UNIT(*)SI_UNIT(.MILLI.,.METRE.));
#13=FOO_BAR();", T),
    step_codes(T, step(_, Es)).

ctx(Es, Id, Ctx) :-
    entity_contexts(Es, A),
    get_assoc(Id, A, Ctx).

:- begin_tests(step_classes).

test(complex_union, Cs == [units]) :-
    classes_sample(Es), member(E, Es), arg(1, E, 12), !,
    instance_classes(E, Cs).

test(unknown_type, Cs == [unclassified]) :-
    classes_sample(Es), member(E, Es), arg(1, E, 13), !,
    instance_classes(E, Cs).

test(context_from_vertex_camera_and_view_volume, [C3, C5, C6] == [[topology, views], [views], [topology, views]]) :-
    classes_sample(Es),
    ctx(Es, 3, C3), ctx(Es, 5, C5), ctx(Es, 6, C6).

test(styled_item_does_not_pass_context, C8 == [curve_geometry]) :-
    classes_sample(Es),
    ctx(Es, 8, C8).

test(drop_presentation, D == [7, 10, 11]) :-
    classes_sample(Es),
    dropped_ids(Es, [drop([presentation])], D).

test(drop_views_keeps_shared_geometry, D == [2, 5, 9]) :-
    classes_sample(Es),
    dropped_ids(Es, [drop([views])], D).

test(keep, D == [2, 5, 7, 9, 10, 11, 12, 13]) :-
    classes_sample(Es),
    dropped_ids(Es, [keep([topology, positioning, curve_geometry])], D).

test(filtered_graph_has_no_dangling_nodes, Undefined == []) :-
    classes_sample(Es),
    entities_graph(Es, [drop([presentation, views])], graph(Nodes, Edges)),
    include([node(_, L)]>>(L == '$undefined'), Nodes, Undefined0),
    findall(T, ( member(edge(_, T, _), Edges), \+ memberchk(node(T, _), Nodes) ), Missing),
    append(Undefined0, Missing, Undefined).

:- end_tests(step_classes).
