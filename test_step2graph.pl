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
:- use_module(step_features).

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

%   ------------------------------------------------------------------
%   step_features: declarative node features (feature_rules.csv)
%   ------------------------------------------------------------------

%   A circle and an edge in a file whose length unit is the metre (as in
%   Onshape exports), and a B-spline curve given as a complex instance.
features_sample(Es) :-
    data("#1=CARTESIAN_POINT('',(0.,0.,0.));
#2=DIRECTION('',(0.,0.,2.));
#3=DIRECTION('',(1.,0.,0.));
#4=AXIS2_PLACEMENT_3D('',#1,#2,#3);
#5=CIRCLE('',#4,0.002);
#6=CARTESIAN_POINT('',(0.003,0.004,0.));
#7=VERTEX_POINT('',#1);
#8=VERTEX_POINT('',#6);
#9=EDGE_CURVE('',#7,#8,#5,.F.);
#10=(BOUNDED_CURVE()B_SPLINE_CURVE(2,(#1,#6,#1),.UNSPECIFIED.,.F.,.F.)B_SPLINE_CURVE_WITH_KNOTS((3,3),(0.,1.),.UNSPECIFIED.)CURVE()GEOMETRIC_REPRESENTATION_ITEM()REPRESENTATION_ITEM(''));
#11=(GEOMETRIC_REPRESENTATION_CONTEXT(3)GLOBAL_UNIT_ASSIGNED_CONTEXT((#12))REPRESENTATION_CONTEXT('',''));
#12=(CONVERSION_BASED_UNIT('METRE',#13)LENGTH_UNIT()NAMED_UNIT(*));
#13=LENGTH_MEASURE_WITH_UNIT(LENGTH_MEASURE(1.),#14);
#14=(LENGTH_UNIT()NAMED_UNIT(*)SI_UNIT($,.METRE.));", T),
    step_codes(T, step(_, Es)).

feature(Es, Profile, Id, Name, Vs) :-
    entities_features(Es, Profile, _, A),
    get_assoc(Id, A, Fs),
    memberchk(f(Name, Vs, _), Fs).

close_to(Xs, Ys) :- maplist([X, Y]>>(abs(X - Y) < 1.0e-9), Xs, Ys).

:- begin_tests(step_features).

test(fold_positioning, F == [1, 2, 3, 4, 6]) :-
    features_sample(Es), entities_features(Es, invariant, F, _).

test(radius_in_mm_from_metre_file, true(close_to(R, [2.0]))) :-
    features_sample(Es), feature(Es, invariant, 5, radius, R).

test(chord_through_vertex_paths, true(close_to(C, [5.0]))) :-
    features_sample(Es), feature(Es, invariant, 9, chord, C).

test(bool_flag, S == [0]) :-
    features_sample(Es), feature(Es, invariant, 9, same_sense, S).

test(raw_position_through_folded_placement, true(close_to(PA, [0, 0, 0, 0, 0, 1]))) :-
    features_sample(Es),
    feature(Es, raw, 5, point, P), feature(Es, raw, 5, axis, A),
    append(P, A, PA).

test(complex_instance_attributes, [D, N] == [[2], [3]]) :-
    features_sample(Es),
    feature(Es, invariant, 10, degree, D), feature(Es, invariant, 10, n_ctrl, N).

test(invariant_has_no_positions, fail) :-
    features_sample(Es), feature(Es, invariant, 5, point, _).

test(graph_without_folded_nodes, Labels == ['CIRCLE', 'VERTEX_POINT', 'VERTEX_POINT', 'EDGE_CURVE']) :-
    features_sample(Es),
    entities_graph(Es, [features(invariant)], graph(Ns, _)),
    findall(L, ( member(node(_, L, _), Ns),
                 memberchk(L, ['CIRCLE', 'VERTEX_POINT', 'EDGE_CURVE', 'CARTESIAN_POINT',
                               'DIRECTION', 'AXIS2_PLACEMENT_3D', '$undefined']) ), Labels).

test(unknown_profile, error(domain_error(_, nope))) :-
    features_sample(Es), entities_features(Es, nope, _, _).

:- end_tests(step_features).
