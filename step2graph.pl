:- module(step2graph, [stepfile_to_json/2]).

% TODO, parse other files
% INVESTIGATE:
% special names? e.g. PRODUCT(...) (Glass Blob1, Blob2, Blob3, Cap, Base)

:- use_module(library(http/json)).
:- use_module(library(dcg/basics)).
:- set_prolog_flag(double_quotes, codes).
:- use_module(library(portray_text)).
:- set_portray_text(enabled, true).
:- use_module(library(debug)).

:- multifile prolog:message//1.
:- discontiguous message//1.

prolog:message(entities(Entities)) -->
    print_entities(Entities).

process(entity(Number, Name, Arguments)) -->
    { format(user_error, '~w ~w:~t~w.~n', [Number, Name, Arguments]) }.
process(entity(Number, Entities)) -->
    { format(user_error, '~w~10|', [Number]),
      forall(member(Entity, Entities),
	     format(S, '~10|~w~n', [Entity])) }.

print_entities([]) -->
    [nl].
print_entities([Entity | Entities]) -->
    print_entity(Entity),
    print_entities(Entities).

print_entity(entity(A,B,C)) -->
    ['SIMPLE ENTITY INSTANCE ~q ~q~n'-[A, B]].
print_entity(entity(A, B)) -->
    ['COMPLEX ENTITY INSTANCE ~q~n ARGUMENTS: ~q~n'-[A, B]].

    
portray_text:is_text_code(X) :- between(32, 126, X).
% https://www.steptools.com/stds/smrl/data/modules/advanced_boundary_representation/sys/4_info_reqs.htm#entities
% An Advanced_brep_shape_representation is a type of Geometric_model in which the representation items are specializations of the Manifold_solid_brep entity.
%
% ADVANCED_BREP_SHAPE_REPRESENTATION points to MANIFOLD_SOLID_BREP (which points to CLOSED_SHELL  which points to other geometries) and AXIS2_PLACEMENT_3d

main :-
    main(Entities).%% ,
    %% forall(member(Entity, Entities),
    %% 	   process(user_output, Entity)
    %% 	  ).

%% process(S, entity(Number, Name, Arguments)) :-
%%     format(S, '~w ~w:~t~w.~n', [Number, Name, Arguments]).
%% process(S, entity(Number, Entities)) :-
%%     format(S, '~w~10|', [Number]),
%%     forall(member(Entity, Entities),
%% 	   format(S, '~10|~w~n', [Entity])).

graph(Entities, Graph) :-
    maplist(entity_to_edges, Entities, Edge_Lists),
    findall(Edge, ( member(Edges, Edge_Lists), member(Edge, Edges) ), Graph).

entities_to_graph([], []).
entities_to_graph([Entity|Entities], [Edges | Es]) :-
    entity_to_edges(Entity, Edges),
    entities_to_graph(Entities, Es).


quick_test(small, JSON) :-
    stepfile_to_json('/home/driesvd/smartem/STEP_files/example.stp', JSON).
quick_test(weird, JSON) :-
    stepfile_to_json('/home/driesvd/smartem/STEP_files/weird.stp', JSON).
quick_test(big, JSON) :-
    stepfile_to_json('/home/driesvd/smartem/STEP_files/00009976_8fd881580c344a9583659586_step_010.step', JSON).
quick_test(error, JSON) :-
    stepfile_to_json('/home/driesvd/smartem/STEP_files/error.stp', JSON).
quick_test(error2, JSON) :-
    stepfile_to_json('/home/driesvd/smartem/STEP_files/error2.stp', JSON).
	    
stepfile_to_json(STEP_Filepath, Entities) :- %, JSON) :-
    phrase_from_file(step_grammar(Entities), STEP_Filepath),
    print_message(informational, entities(Entities)).%,
    %graph(Entities, Graph),
    %graph_to_json(Graph, JSON).

% 'f360/31962_e5291336_21.stp'
all_json(STEP_Filepath) :-
    stepfile_to_json(STEP_Filepath, JSON),
    json_write(user_output, JSON).

graph_to_json(Graph, Json_Terms) :-
    findall(node_info(Node, Info), (member(edge(Node, _, Info), Graph) ;
                   member(edge(_, Node, Info), Graph)),
           Nodes),
    sort(Nodes, Node_Set),
    maplist(node_to_json, Node_Set, Node_Json),
    maplist(edge_to_json, Graph, Edge_Json),
    append(Node_Json, Edge_Json, Json_Terms).

% TODO currently assuming A and B are atoms...
edge_to_json(edge(A,B, _), Term) :-
    term_to_atom(edge(A,B), Edge_ID),
    Term = json([data=json([id=Edge_ID, source=A, target=B]), directed= @(true), group='edges']).

% TODO currently assuming Info is an atom
node_to_json(node_info(Node, Info), Term) :-
    memberchk(info(Label), Info),
    Term = json([data=json([id=Node, label=Label]), group='nodes', removed= @(false), selected= @(false), selectable= @(true), locked= @(false), grabbable= @(true)]).

% TODO: SIMPLE ENTITY INSTANCE verify works
entity_to_edges(entity(Number, Name, Arguments), Edges) :-
    findall(edge(Number, Target, [info(Name)]),
	    sub_term(entity_instance_name(Target), Arguments),
	    Edges).
% TODO: COMPLEX ENTITY INSTANCE | verify works
entity_to_edges(entity(Number, Entities), Edges) :-
    findall(Name,
	    sub_term(entity(Name, _), Entities),
	    Names),
    findall(edge(Number, Target, [info(Names)]),
	    sub_term(entity_instance_name(Target), Entities),
	    Edges).

main(File, Info) :-
    phrase_from_file(step_grammar(Info), File).

% previously referenced files:
% temp.step,00000050_80d90bfdd2e74e709956122a_step_000.step,excavator_bucket.step,
% STEP_files/00000000_290a9120f9f249a7a05cfe9c_step_000.step
main(Info) :-
    File = 'f360/31962_e5291336_21.stp',
    main(File, Info).

% Currently assuming the dot (.) doesn't appear in filenames aside from serving as a suffix separator
main_final(STEP_Filepath, Graph) :-
    STEP_File_Directory = 'STEP_files',
    directory_files(STEP_File_Directory, STEP_Files),
    member(STEP_File, STEP_Files),
    directory_file_path(STEP_File_Directory, STEP_File, STEP_Filepath),
    exists_file(STEP_Filepath),
    phrase_from_file(step_grammar(Entities), STEP_Filepath),
    graph(Entities, Graph),
    split_string(STEP_File, '.', '', [File_Name_Base, _Suffix]),
    atomic_list_concat([File_Name_Base, '.graph'], Graph_File),
    directory_file_path('Graph_files', Graph_File, Graph_Filepath),
    csv_write_file(Graph_Filepath, Graph).

main_alt(STEP_Filepath, Info) :-
    STEP_File_Directory = 'STEP_files',
    directory_files(STEP_File_Directory, STEP_Files),
    member(STEP_File, STEP_Files), directory_file_path(STEP_File_Directory, STEP_File, STEP_Filepath), exists_file(STEP_Filepath),
    phrase_from_file(step_grammar(Info), STEP_Filepath).

step_grammar(Entities) -->
    string(_Header),
    "DATA;\n", !, 
    entities(Entities),
    "ENDSEC;\n",
    "END-ISO-10303-21;\n".

entities([Entity]) --> entity(Entity).
entities([Entity | Entities]) -->
    entity(Entity),
    entities(Entities).

% only found this afterwards: https://www.steptools.com/stds/step/IS_final_p21e3.html#clause-5-5
% have been instroducing fixes + terminology changes ever since.
%
% COMPLEX ENTITY INSTANCE
entity(entity(Number, Entities)) -->
    "#",
    number(Number),
    blanks,
    "=",
    blanks,
    "(",
    blanks,!,% {writeln(huhhhh)},
    simple_record_list(Entities),
    blanks,
    ");\n",!.%, {writeln(entity(Number))}.
% SIMPLE ENTITY INSTANCE
entity(entity(Number, Name, Arguments)) -->
    "#",
    number(Number),
    blanks,
    "=",
    blanks,
    simple_record(Name, Arguments),
    ";\n",!.%, {writeln(enttiy(Number))}.

simple_record_list([entity(Name, Arguments)]) -->
    simple_record(Name, Arguments).
simple_record_list([entity(Name, Arguments) | Entities]) -->
    simple_record(Name, Arguments),
    blanks,% {writeln(entity_with(Name))},
    simple_record_list(Entities).

% TODO, crashes in example.stp on #28 seemingly when parsing (-3.14159265358979,
% -1.5707963267949,0.,1.5707963267949,3.14159265358979)
simple_record(Name_Atom, Arguments) -->
    keyword(Name),
    "(",
    blanks,!,
    optional_parameter_list(Arguments),
    blanks,
    ")", !,  {atom_codes(Name_Atom, Name)}.

parameter_list([A|As]) -->
    parameter(A),% {writeln(param(A))},
    ",",
    blanks,
    parameter_list(As).
parameter_list([A]) -->
    parameter(A).

parameter(typed(A)) -->
    typed_parameter(A).
parameter(untyped(A)) -->
    untyped_parameter(A).
%%% NOTE: currently 'omitted parameter' is integrated in untyped
%parameter(omitted_parameter(A)) -->
%    omitted_parameter(A).

% (added cuts because I think I should?! maybe try to omit them later
% TYPED_PARAMETER    = KEYWORD "(" PARAMETER ")" .
typed_parameter(keyword_parameter(A, B)) -->
    keyword(A),
    "(",
    blanks,
    parameter(B),
    blanks,
    ")", !.

% OMITTED_PARAMETER  = "*" .


%% parameter_list([compound(A)|As]) -->
%%     compound_argument(A),% {writeln(c(A))},
%%     ",", blanks,
%%     parameter_list(As).
%% parameter_list([regular(A)|As]) -->
%%     argument(A),% {writeln(r(A))},
%%     ",", blanks,
%%     parameter_list(As).
%% parameter_list([compound(A)]) -->
%%     compound_argument(A).
%% parameter_list([regular(A)]) -->
%%     argument(A).
%% parameter_list([]) --> [].



%% parameter_list([compound(A)|As]) -->
%%     compound_argument(A),% {writeln(c(A))},
%%     ",", blanks,
%%     parameter_list(As).
%% parameter_list([regular(A)|As]) -->
%%     argument(A),% {writeln(r(A))},
%%     ",", blanks,
%%     parameter_list(As).
%% parameter_list([compound(A)]) -->
%%     compound_argument(A).
%% parameter_list([regular(A)]) -->
%%     argument(A).
%% parameter_list([]) --> [].

compound_argument(As) -->
    "(",blanks,
    parameter_list(As),
    blanks,")".

%argument(A) -->
%    anything(A).

% An argument can be
% - a quoted string (1)
% - an entity code
% - a number
% - an enumeration value: .e.g. [.T. .F. .BOTH. .NOW_KNOWN.]
% - a wildcard: *
% - a compound argument (already handled, comma separated arguments between parentheses)
%% argument(string(A)) -->
%%     quoted_string(A).
%% argument(entity_instance_name(A)) -->
%%     entity_instance_name(A).
%% argument(enumeration_value(A)) -->
%%     enumeration_value(A). % if I don't place a cut here, infinite loop?
%% argument(number(A)) -->
%%     number(A).
%% argument(number(A)) --> % special case particularly because this seems to be a valid way for 0 and 1 (float?) to be represented in the siemens nx step file (not accepted by number//1)
%%     integer(A), ".".
%% argument(wildcard) -->
%%     "*".
%% argument(dollar) -->
%%     "$".
%% argument(entity(Name, Args)) -->
%%     simple_record(Name, Args).

quoted_string(String_Atom) -->
    "'",
    anything(String), { atom_codes(String_Atom, String) },
    "'".

entity_instance_name(Code) -->
    "#",
    number(Code).

value_instance_name(Code) -->
    "@",
    number(Code).

constant_entity_name(Value) -->
    "#",
    [C],
    {code_type(C, upper)},
    constant_suffix(Cs),
    {atom_codes(Value, [C|Cs])}.

constant_value_name(Value) -->
    "@",
    [C],
    {code_type(C, upper)},
    constant_suffix(Cs),
    {atom_codes(Value, [C|Cs])}.

constant_suffix([]) --> [].
constant_suffix([C|Cs]) -->
    [C],
    {code_type(C, upper) ; code_type(C, digit) ; C == 95},
    constant_suffix_suffix(Cs).



% NOTE: currently omitting BINARY because its defined seems a bit different to me, and I
% haven't seen it occur in any files
% BINARY            = """" ( "0" | "1" | "2" | "3" ) { HEX } """" .
%
% UNTYPED_PARAMETER  = "$" | INTEGER | REAL | STRING | RHS_OCCURENCE_NAME
%                     | ENUMERATION | BINARY | LIST .
untyped_parameter(Arg) -->
    peek(C),
    { arg_type(C, Type) }, !,
    argument_typed(Type, Arg).

% this should encode both the steptools INTEGER and REAL defintion
%  INTEGER           = [ SIGN ] DIGIT { DIGIT } .
%  REAL              = [ SIGN ] DIGIT { DIGIT } "." { DIGIT }
%                    [ "E" [ SIGN ] DIGIT { DIGIT } ] .
%% number_arg(number(A)) --> sign(Sign), number(A0), {A is Sign * A0}.           % standard
%% number_arg(number(A)) --> sign(Sign), integer(A0), ".", {A is Sign * A0}.    % NX-specific trailing dot
%
% CHECK, not sure it's right to treat numbers as atoms...
number_arg(number(A)) --> integer(A).
number_arg(number(A)) --> integer(A0), ".", digits(As), "E", integer(A2), {atom_chars(A1, As), atomic_list_concat([A0, '.', A1, 'E', A2], A)}.
number_arg(number(A)) --> integer(A0), ".", digits(As), {atom_chars(A1, As), atomic_list_concat([A0, '.', A1], A)}.

sign(-1) --> "+".
sign(1) --> "-".
sign(1) --> [].

peek(C), [C] --> [C].            % standard DCG peek: inspect without consuming

% RHS_OCCURRENCE_NAME       = ( ENTITY_INSTANCE_NAME | VALUE_INSTANCE_NAME |
%                               CONSTANT_ENTITY_NAME | CONSTANT_VALUE_NAME) .
% Currently including OMITTED PARAMETER '*' HERE, separate from UNTYPED later...
arg_type(0'$, dollar).

%currently bruteforcing it a bit, TODO: properly implement real and integer
arg_type(C,   number)  :- code_type(C, digit) ; C == 43 ; C == 45.
arg_type(0'', string).           % 0'' = code for single-quote
arg_type(0'#, rhs_occurrence_name).
arg_type(0'@, rhs_occurrence_name).
arg_type(0'., enumeration).
arg_type(0'*, wildcard).
arg_type(0'(, list).
%arg_type(C,   name_or_entity) :- code_type(C, upper).

argument_typed(string,         string(A))           --> quoted_string(A).
argument_typed(enumeration,    enumeration_value(A)) --> enumeration_value(A).
argument_typed(number,         number(A))            --> number_arg(A).
argument_typed(wildcard,       wildcard)             --> "*".
argument_typed(dollar,         dollar)               --> "$".
argument_typed(rhs_occurrence_name, rhs_occurrence_name(A)) --> rhs_occurrence_name(A).
argument_typed(list,           list(A))              --> list(A).

rhs_occurrence_name(entity_instance_name(A)) -->
    entity_instance_name(A).
rhs_occurrence_name(A) -->
    value_instance_name(A).
rhs_occurrence_name(A) -->
    constant_entity_name(A).
rhs_occurrence_name(A) -->
    constant_value_name(A).

list(As) -->
    "(",
    blanks,
    optional_parameter_list(As),
    blanks,
    ")".

optional_parameter_list(As) -->
    parameter_list(As).
optional_parameter_list([]) -->
    [].





% An enumeration value shall be encoded as a sequence of latin capital letters or digits beginning with a latin capital letter delimited by full stops.
enumeration_value(Value) -->
    ".",% {writeln(trying1)},
    [C],% {writeln(trying2)},
    {code_type(C, upper)},%{writeln(trying3)},
    enumeration_suffix(Cs),%{writeln(trying4)},
    ".",%{writeln(trying5)},
    {atom_codes(Value, [C|Cs])}.% writeln(enumeration_value)}.

% Theoretically the underscore should not be allowed, as it is not a number
% or a latin capital letter... but it's being used in the files...
% so I'm adding it.
enumeration_suffix([]) --> [].
enumeration_suffix([C|Cs]) -->
    [C],
    {code_type(C, upper) ; code_type(C, digit) ; C == 95},% {writeln(C)},
    enumeration_suffix(Cs).



% Keywords are sequences of graphic characters indicating an entity or a defined type in the exchange structure. Keywords shall consist of capital letters, digits, low lines, and possibly an exclamation mark "!". The exclamation mark shall occur at most once, and only as the first character in a keyword.
%
% refine later on according to the above definition, for now csym. NOTE! <- empty string not allowed
keyword([]) --> [].
keyword([C|Cs]) --> [C],
		 {code_type(C, csym)}, % formerly csym...
                 keyword(Cs).

% only used for quoted string
anything([]) --> [].
anything([C|Cs]) --> [C], {\+ member(C, [39])}, % removed 10, only 39 now
                     anything(Cs).

