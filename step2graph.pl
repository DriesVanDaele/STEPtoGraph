:- module(step2graph,
          [ step_file/2,          % +File, -step(Header, Entities)
            step_codes/2,         % +Codes/String, -step(Header, Entities)
            step_graph/2,         % +File, -graph(Nodes, Edges)
            step_graph/3,         % +File, +Options, -graph(Nodes, Edges)
            entities_graph/2,     % +Entities, -graph(Nodes, Edges)
            entities_graph/3,     % +Entities, +Options, -graph(Nodes, Edges)
            class_summary/2,      % +Entities, -Summary
            stepfile_to_json/2,   % +File, -JSONDict (Cytoscape elements)
            graph_to_json/2,      % +Graph, -JSONDict
            write_graph_csv/2,    % +Graph, +File      (source,target rows)
            write_graph_json/2,   % +Graph, +File
            convert_file/2,       % +StepFile, +OutFile (.json or CSV)
            convert_file/3,       % +StepFile, +OutFile, +Options
            convert_directory/2,  % +StepDir, +OutDir   (*.graph CSV files)
            cli/1                 % +Argv: command line entry (see step2graph_cli.pl)
          ]).

/** <module> Parse ISO 10303-21 (STEP) exchange files into entity graphs

Grammar reference: ISO 10303-21 3rd edition,
https://www.steptools.com/stds/step/IS_final_p21e3.html (clause 5-7).

The parser is split in three layers:

  1. *Lexical helpers* (ws//0, keyword//1, string_literal//1, ...): whitespace
     and /* comments */ are allowed between any two tokens, and line breaks
     are insignificant everywhere (also inside strings), so CRLF files and
     entities spread over several lines parse fine.
  2. *Grammar* (exchange_file//1): header section, one or more data sections.
     Every choice is made on the first character (no backtracking over
     already parsed entities), which keeps the parse linear and lets the lazy
     input list of phrase_from_file/2 be garbage collected on big files.
  3. *Graph construction* (entities_graph/2) and writers (CSV, JSON).

Parsed representation:

  ==
  step(Header, Entities)
  Header  = [entity(Name, Params), ...]        % FILE_DESCRIPTION, FILE_NAME, ...
  Entity  = entity(Id, Name, Params)           % simple entity instance
          | entity(Id, [entity(Name, Params), ...])  % complex entity instance
  Param   = ref(Id)            % #12
          | value_ref(Id)      % @12
          | const_entity(Name) % #NAME
          | const_value(Name)  % @NAME
          | integer(I) | real(F)
          | string(Atom)       % unescaped and decoded (\X2\ ... \X0\ etc.)
          | enum(Atom)         % .T.  .UNSPECIFIED.
          | binary(Atom)       % "0FF" (hex digits as written)
          | unset              % $
          | derived            % *
          | list(Params)       % ( ... )
          | typed(Name, Param) % LENGTH_MEASURE(2.5)
  ==

Graph representation: graph(Nodes, Edges) with node(Id, Label) and
edge(From, To, Record-AttrIndex), where AttrIndex is the 1-based position of
the attribute of entity type Record in which reference #To occurs.
*/

:- use_module(library(dcg/basics), [remainder//1]).
:- use_module(library(pure_input), [lazy_list_location//1]).
:- use_module(library(http/json), [json_write_dict/3]).
:- use_module(library(csv), [csv_write_file/2]).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(debug)).
:- use_module(library(assoc)).
:- use_module(library(option)).
:- use_module(step_classes).
:- use_module(step_features).

:- set_prolog_flag(double_quotes, codes).

%   expect(+Literal)// is called with a literal code list. Calling it as a
%   non-terminal at run time goes through phrase/3 for every token, so
%   expand each call at compile time into an inline match. The expansion
%   is only defined for this module's own code.

goal_expansion(expect(Literal, S0, S),
               (   S0 = Match
               ->  true
               ;   syntax_err(Expected, S0, S)
               )) :-
    is_list(Literal),
    ground(Literal),
    append(Literal, S, Match),
    atom_codes(Expected, Literal).


                 /*******************************
                 *            ENTRY             *
                 *******************************/

%!  step_file(+File, -Step) is det.
%
%   Parse a STEP file. Throws error(syntax_error(step(Expected, Near)), Loc)
%   with the file/line location if the file does not conform.

step_file(File, Step) :-
    phrase_from_file(exchange_file(Step), File).

%!  step_codes(+Text, -Step) is det.
%
%   Parse STEP text given as a code list, string or atom (handy for tests).

step_codes(Text, Step) :-
    text_to_string(Text, String),
    string_codes(String, Codes),
    phrase(exchange_file(Step), Codes).

step_graph(File, Graph) :-
    step_graph(File, [], Graph).

%!  step_graph(+File, +Options, -Graph) is det.
%
%   Options as for entities_graph/3.

step_graph(File, Options, Graph) :-
    step_file(File, step(_Header, Entities)),
    entities_graph(Entities, Options, Graph).

stepfile_to_json(File, JSON) :-
    step_graph(File, Graph),
    graph_to_json(Graph, JSON).


                 /*******************************
                 *            GRAMMAR           *
                 *******************************/

% EXCHANGE_FILE = "ISO-10303-21;" HEADER_SECTION [ANCHOR_SECTION]
%                 [REFERENCE_SECTION] {DATA_SECTION} "END-ISO-10303-21;"
%                 {SIGNATURE_SECTION} .
% (anchor/reference/signature sections are not supported yet)

exchange_file(step(Header, Entities)) -->
    ws, expect("ISO-10303-21"), ws, expect(";"),
    header_section(Header),
    data_sections(Entities, []),
    ws, expect("END-ISO-10303-21"), ws, expect(";"),
    remainder(_).

% HEADER_SECTION = "HEADER;" HEADER_ENTITY HEADER_ENTITY HEADER_ENTITY
%                  [HEADER_ENTITY_LIST] "ENDSEC;" .

header_section(Header) -->
    ws, expect("HEADER"), ws, expect(";"),
    header_entities(Header).

header_entities(Hs) -->
    ws,
    (   "ENDSEC"
    ->  ws, expect(";"),
        { Hs = [] }
    ;   simple_record(H)
    ->  ws, expect(";"),
        { Hs = [H|Hs1] },
        header_entities(Hs1)
    ;   syntax_err(header_entity)
    ).

% DATA_SECTION = "DATA" [ "(" PARAMETER_LIST ")" ] ";" ENTITY_INSTANCE_LIST
%                "ENDSEC;" .

data_sections(Es, Tail) -->
    ws, "DATA", !, ws,
    ( "(" -> ws, opt_parameters(_), ws, expect(")"), ws ; [] ),
    expect(";"),
    entity_instances(Es, Es1),
    data_sections(Es1, Tail).
data_sections(Es, Es) -->
    [].

entity_instances(Es, Tail) -->
    ws,
    (   "ENDSEC"
    ->  ws, expect(";"),
        { Es = Tail }
    ;   entity_instance(E)
    ->  { Es = [E|Es1] },
        entity_instances(Es1, Tail)
    ;   syntax_err(entity_instance)
    ).

% SIMPLE_ENTITY_INSTANCE  = ENTITY_INSTANCE_NAME "=" SIMPLE_RECORD ";" .
% COMPLEX_ENTITY_INSTANCE = ENTITY_INSTANCE_NAME "=" SUBSUPER_RECORD ";" .
% SUBSUPER_RECORD         = "(" SIMPLE_RECORD_LIST ")" .

entity_instance(E) -->
    "#", unsigned(Id), ws, expect("="), ws,
    instance_body(Id, E), ws, expect(";").

instance_body(Id, entity(Id, Records)) -->
    "(", !, ws,
    simple_record(R), ws,
    simple_records(Rs),
    expect(")"),
    { Records = [R|Rs] }.
instance_body(Id, entity(Id, Name, Params)) -->
    simple_record(entity(Name, Params)).

simple_records([R|Rs]) -->
    simple_record(R), !, ws,
    simple_records(Rs).
simple_records([]) -->
    [].

% SIMPLE_RECORD = KEYWORD "(" [ PARAMETER_LIST ] ")" .

simple_record(entity(Name, Params)) -->
    keyword(Name), ws, "(", ws,
    opt_parameters(Params), ws,
    expect(")").

% PARAMETER_LIST = PARAMETER { "," PARAMETER } .

opt_parameters(Ps) -->
    (   peek(0'))
    ->  { Ps = [] }
    ;   parameters(Ps)
    ).

parameters([P|Ps]) -->
    parameter(P), ws,
    (   ","
    ->  ws, parameters(Ps)
    ;   { Ps = [] }
    ).

% PARAMETER         = TYPED_PARAMETER | UNTYPED_PARAMETER | OMITTED_PARAMETER .
% TYPED_PARAMETER   = KEYWORD "(" PARAMETER ")" .
% UNTYPED_PARAMETER = "$" | INTEGER | REAL | STRING | RHS_OCCURRENCE_NAME
%                   | ENUMERATION | BINARY | LIST .
% OMITTED_PARAMETER = "*" .
%
% The first character determines the alternative.

parameter(P) -->
    peek(C),
    parameter(C, P).

parameter(0'#, P) --> !,
    "#",
    (   unsigned(N)
    ->  { P = ref(N) }
    ;   constant_name(Name), { P = const_entity(Name) }
    ).
parameter(0'@, P) --> !,
    "@",
    (   unsigned(N)
    ->  { P = value_ref(N) }
    ;   constant_name(Name), { P = const_value(Name) }
    ).
parameter(0'', string(S)) --> !, string_literal(S).
parameter(0'", binary(B)) --> !, binary(B).
parameter(0'., enum(E))   --> !, enumeration(E).
parameter(0'$, unset)     --> !, "$".
parameter(0'*, derived)   --> !, "*".
parameter(0'(, list(Ps))  --> !,
    "(", ws, opt_parameters(Ps), ws, expect(")").
parameter(C, P) -->
    { number_start(C) }, !,
    number(P).
parameter(C, typed(Name, P)) -->
    { keyword_start(C) }, !,
    keyword(Name), ws, expect("("), ws,
    parameter(P), ws, expect(")").


                 /*******************************
                 *            TOKENS            *
                 *******************************/

%   Whitespace and comments are allowed between tokens.
%
%   Character classes below are tested with plain code comparisons rather
%   than code_type/2, which is called for every input character and shows
%   up high in profiles.

ws --> [C], { ws_char(C) }, !, ws.
ws --> "/*", !, comment_rest, ws.
ws --> [].

ws_char(32).                            % space
ws_char(0'\t).
ws_char(0'\n).
ws_char(0'\r).
ws_char(0'\v).
ws_char(0'\f).

comment_rest --> "*/", !.
comment_rest --> [_], comment_rest.

peek(C), [C] --> [C].

%   KEYWORD = USER_DEFINED_KEYWORD | STANDARD_KEYWORD .
%   STANDARD_KEYWORD     = UPPER { UPPER | DIGIT } .
%   USER_DEFINED_KEYWORD = "!" UPPER { UPPER | DIGIT } .
%   (UPPER includes "_"; lower case letters are accepted for robustness)

keyword(Name) -->
    (   "!"
    ->  { Codes = [0'!|Codes1] }
    ;   { Codes = Codes1 }
    ),
    [C], { keyword_start(C) },
    name_chars(Cs),
    { Codes1 = [C|Cs],
      atom_codes(Name, Codes) }.

%   Character class tables: keyword_start/1 (ASCII letter or "_"),
%   name_char/1 (also a digit), digit_char/1, number_start/1 (digit or
%   sign) and hex_char/1. They are generated as facts at compile time, so a
%   test is a single first-argument-indexed lookup.

term_expansion(char_class_tables, Facts) :-
    findall(Fact, char_class_fact(Fact), Facts).

char_class_fact(keyword_start(C)) :- letter_or_underscore(C).
char_class_fact(name_char(C))     :- ( letter_or_underscore(C) ; decimal(C) ).
char_class_fact(digit_char(C))    :- decimal(C).
char_class_fact(number_start(C))  :- ( decimal(C) ; C = 0'- ; C = 0'+ ).
char_class_fact(hex_char(C))      :- ( decimal(C) ; between(0'A, 0'F, C) ; between(0'a, 0'f, C) ).

letter_or_underscore(C) :- ( between(0'A, 0'Z, C) ; between(0'a, 0'z, C) ; C = 0'_ ).
decimal(C) :- between(0'0, 0'9, C).

char_class_tables.

name_chars([C|Cs]) --> [C], { name_char(C) }, !, name_chars(Cs).
name_chars([])     --> [].

constant_name(Name) -->
    [C], { keyword_start(C) },
    name_chars(Cs),
    { atom_codes(Name, [C|Cs]) }.

%   digit(-D)// and digits(-Codes, ?Tail)//: digits as a difference list,
%   so numbers can be assembled without append/3.

digit(D) --> [D], { digit_char(D) }.

digits([D|Ds], T) --> [D], { digit_char(D) }, !, digits(Ds, T).
digits(T, T)      --> [].

unsigned(N) -->
    digit(D), digits(Ds, []),
    { number_codes(N, [D|Ds]) }.

%   INTEGER = [ SIGN ] DIGIT { DIGIT } .
%   REAL    = [ SIGN ] DIGIT { DIGIT } "." { DIGIT } [ "E" [ SIGN ] DIGIT { DIGIT } ] .
%
%   Note that "1." and "0.E0" are valid reals, which Prolog's number syntax
%   does not accept, hence the "0" padding.

number(P) -->
    sign(Codes, C1),
    digit(D), { C1 = [D|C2] }, digits(C2, C3),
    (   "."
    ->  { C3 = [0'.|C4] },
        (   digit(F)
        ->  { C4 = [F|C5] }, digits(C5, C6)
        ;   { C4 = [0'0|C6] }
        ),
        exponent(C6, []),
        { number_codes(R, Codes),
          P = real(R) }
    ;   { C3 = [],
          number_codes(I, Codes),
          P = integer(I) }
    ).

sign([0'-|T], T) --> "-", !.
sign(T, T)       --> "+", !.
sign(T, T)       --> [].

exponent([0'E|C1], T) -->
    ( "E" ; "e" ), !,
    sign(C1, C2),
    digit(D), { C2 = [D|C3] }, digits(C3, T).
exponent(T, T) --> [].

%   ENUMERATION = "." UPPER { UPPER | DIGIT } "." .

enumeration(E) -->
    ".", [C], { keyword_start(C) }, name_chars(Cs), expect("."),
    { atom_codes(E, [C|Cs]) }.

%   BINARY = """" ( "0" | "1" | "2" | "3" ) { HEX } """" .

binary(B) -->
    "\"", hex_digits(Hs), expect("\""),
    { atom_codes(B, Hs) }.

hex_digits([H|Hs]) --> [H], { hex_char(H) }, !, hex_digits(Hs).
hex_digits([])     --> [].

%   STRING = "'" { SPECIAL | DIGIT | SPACE | LOWER | UPPER | HIGH_CODEPOINT
%                | APOSTROPHE APOSTROPHE | REVERSE_SOLIDUS REVERSE_SOLIDUS
%                | CONTROL_DIRECTIVE } "'" .
%
%   '' is an escaped apostrophe; line breaks inside a string are not part
%   of its value (writers wrap long strings).

string_literal(S) -->
    "'", string_body(Cs),
    { decode_string(Cs, Ds),
      atom_codes(S, Ds) }.

string_body([0''|Cs]) --> "''", !, string_body(Cs).
string_body([])       --> "'", !.
string_body(Cs)       --> [C], { C == 0'\n ; C == 0'\r }, !, string_body(Cs).
string_body([C|Cs])   --> [C], string_body(Cs).

%!  decode_string(+Raw, -Decoded) is det.
%
%   Decode the control directives of clause 6.4.3: \\ \X\hh \X2\..\X0\
%   \X4\..\X0\ and \S\c. Page directives (\P?\) are dropped and \S\ is then
%   interpreted as ISO 8859-1. Malformed directives are kept verbatim.

decode_string([], []).
decode_string([0'\\, 0'\\|T], [0'\\|R]) :- !,
    decode_string(T, R).
decode_string([0'\\, 0'X, 0'\\, H1, H2|T], [C|R]) :-
    hex_value([H1, H2], C), !,
    decode_string(T, R).
decode_string([0'\\, 0'X, 0'2, 0'\\|T], R) :-
    x_run(4, T, R, R1, T1), !,
    decode_string(T1, R1).
decode_string([0'\\, 0'X, 0'4, 0'\\|T], R) :-
    x_run(8, T, R, R1, T1), !,
    decode_string(T1, R1).
decode_string([0'\\, 0'S, 0'\\, C0|T], [C|R]) :- !,
    C is C0 + 128,
    decode_string(T, R).
decode_string([0'\\, 0'P, _, 0'\\|T], R) :- !,
    decode_string(T, R).
decode_string([C|T], [C|R]) :-
    decode_string(T, R).

% x_run(+DigitsPerChar, +Codes, -Out, -OutTail, -Rest)
x_run(_, [0'\\, 0'X, 0'0, 0'\\|T], R, R, T) :- !.
x_run(N, Codes, [C|R], R1, T) :-
    length(Hex, N),
    append(Hex, Codes1, Codes),
    hex_value(Hex, C),
    x_run(N, Codes1, R, R1, T).

hex_value(Hex, Value) :-
    foldl([H, V0, V]>>(code_type(H, xdigit(W)), V is V0*16 + W), Hex, 0, Value).


                 /*******************************
                 *        ERROR REPORTING       *
                 *******************************/

expect(Literal) -->
    (   Literal
    ->  []
    ;   { atom_codes(Expected, Literal) },
        syntax_err(Expected)
    ).

syntax_err(Expected) -->
    (   lazy_list_location(Loc0)
    ->  { Loc = Loc0 }
    ;   { Loc = _ }
    ),
    lookahead(60, Near),
    { throw(error(syntax_error(step(Expected, Near)), Loc)) }.

lookahead(N, Text, S, S) :-
    take_codes(N, S, Cs),
    atom_codes(Text, Cs).

take_codes(0, _, []) :- !.
take_codes(N, [C|L], [C|Cs]) :- !,
    N1 is N - 1,
    take_codes(N1, L, Cs).
take_codes(_, _, []).

:- multifile prolog:error_message//1.

prolog:error_message(syntax_error(step(Expected, Near))) -->
    [ 'STEP syntax error: expected ~w near "~w"'-[Expected, Near] ].


                 /*******************************
                 *             GRAPH            *
                 *******************************/

%!  entities_graph(+Entities, -Graph) is det.
%
%   One node per entity instance; one edge per entity reference (#N) found
%   in its attributes. References to undefined instances get a node with
%   label '$undefined' so that the graph stays well formed.

entities_graph(Entities, Graph) :-
    entities_graph(Entities, [], Graph).

%!  entities_graph(+Entities, +Options, -Graph) is det.
%
%   Options (see step_classes.pl for the classes and their semantics):
%
%     drop(+Classes)    leave out instances of these classes
%     keep(+Classes)    leave out instances of all other classes
%     annotate(true)    nodes get attributes classes(Cs) and context(Ctx)
%     features(Profile) nodes get attribute features([f(Name, Values, Bin)..]),
%                       and the profile's fold types are left out (see
%                       step_features.pl, feature_rules.csv); none = off
%
%   Nodes with attributes are node(Id, Label, Attrs).
%
%   Edges to left-out instances are removed (they do not become
%   '$undefined' nodes). Contexts are computed on the complete file, before
%   anything is left out.

entities_graph(Entities, Options, graph(Nodes, Edges)) :-
    (   ( option(annotate(true), Options) ; option(drop(_), Options) ; option(keep(_), Options) )
    ->  entity_annotations(Entities, Ann),
        annotations_dropped(Ann, Options, Dropped)
    ;   Dropped = []
    ),
    (   option(features(Profile), Options), Profile \== none
    ->  entities_features(Entities, Profile, Folded, FeatA),
        ord_union(Dropped, Folded, Removed)
    ;   FeatA = none,
        Removed = Dropped
    ),
    pairs_keys_values(DPairs, Removed, Removed),
    list_to_assoc(DPairs, DroppedA),
    exclude(dropped_entity(DroppedA), Entities, Kept),
    maplist(entity_node, Kept, Nodes0),
    foldl(entity_edges, Kept, Edges0, []),
    exclude(edge_to_dropped(DroppedA), Edges0, Edges),
    dangling_nodes(Nodes0, Edges, Dangling),
    append(Nodes0, Dangling, Nodes1),
    (   option(annotate(true), Options)
    ->  maplist(annotate_node(Ann), Nodes1, Nodes2)
    ;   Nodes2 = Nodes1
    ),
    (   FeatA == none
    ->  Nodes = Nodes2
    ;   maplist(feature_node(FeatA), Nodes2, Nodes)
    ).

feature_node(FeatA, N0, node(Id, Label, Attrs)) :-
    (   N0 = node(Id, Label) -> A0 = [] ; N0 = node(Id, Label, A0) ),
    (   get_assoc(Id, FeatA, Fs) -> true ; Fs = [] ),
    append(A0, [features(Fs)], Attrs).

%   Note: closures over big assocs are plain predicates, not yall lambdas;
%   a lambda would copy the assoc on every call.

edge_to_dropped(DroppedA, edge(_, To, _)) :-
    get_assoc(To, DroppedA, _).

dropped_entity(DroppedA, E) :-
    arg(1, E, Id),
    get_assoc(Id, DroppedA, _).

annotate_node(Ann, node(Id, Label), node(Id, Label, [classes(Cs), context(Ctx)])) :-
    (   get_assoc(Id, Ann, annot(Cs, Ctx))
    ->  true
    ;   Cs = [], Ctx = []                       % '$undefined' placeholder
    ).

%!  class_summary(+Entities, -Summary) is det.
%
%   Summary = summary(TypeCounts, ClassCounts, ContextCounts, Unclassified):
%   Type-Count pairs (components of complex instances counted separately),
%   Class-Count and Context-Count pairs (an instance counts once for each of
%   its classes / context classes), and the unknown entity types.

class_summary(Entities, summary(TypeCounts, ClassCounts, ContextCounts, Unclassified)) :-
    findall(T, ( member(E, Entities),
                 ( E = entity(_, T, _) -> true ; E = entity(_, Rs), member(entity(T, _), Rs) ) ),
            Types),
    counts(Types, TypeCounts),
    entity_annotations(Entities, Ann),
    assoc_to_values(Ann, Annots),
    findall(C, ( member(annot(Cs, _), Annots), member(C, Cs) ), Classes),
    counts(Classes, ClassCounts),
    findall(C, ( member(annot(_, Ctx), Annots), member(C, Ctx) ), Ctxs),
    counts(Ctxs, ContextCounts),
    unclassified_types(Entities, Unclassified).

counts(Items, Counts) :-
    msort(Items, Sorted),
    clumped_pairs(Sorted, Counts).

clumped_pairs(Sorted, Counts) :-
    maplist([X, X-1]>>true, Sorted, Pairs),
    foldl(add_count, Pairs, [], Rev),
    reverse(Rev, Counts).

add_count(K-N, [K-M|T], [K-M1|T]) :- !, M1 is M + N.
add_count(P, Acc, [P|Acc]).

entity_node(entity(Id, Name, _), node(Id, Name)).
entity_node(entity(Id, Records), node(Id, Label)) :-
    maplist([entity(N, _), N]>>true, Records, Names),
    atomic_list_concat(Names, '+', Label).

entity_edges(entity(Id, Name, Params), E0, E) :-
    record_edges(Id, entity(Name, Params), E0, E).
entity_edges(entity(Id, Records), E0, E) :-
    foldl(record_edges(Id), Records, E0, E).

record_edges(Id, entity(Name, Params), E0, E) :-
    attribute_edges(Params, 1, Id, Name, E0, E).

attribute_edges([], _, _, _, E, E).
attribute_edges([P|Ps], I, Id, Name, E0, E) :-
    param_refs(P, Refs, []),
    foldl(ref_edge(Id, Name, I), Refs, E0, E1),
    I1 is I + 1,
    attribute_edges(Ps, I1, Id, Name, E1, E).

ref_edge(Id, Name, I, To, [edge(Id, To, Name-I)|T], T).

param_refs(ref(N), [N|T], T) :- !.
param_refs(list(Ps), R, T) :- !, foldl(param_refs, Ps, R, T).
param_refs(typed(_, P), R, T) :- !, param_refs(P, R, T).
param_refs(_, T, T).

dangling_nodes(Nodes, Edges, Dangling) :-
    maplist([node(Id, _), Id]>>true, Nodes, Ids),
    list_to_ord_set(Ids, Defined),
    maplist([edge(_, To, _), To]>>true, Edges, Targets0),
    list_to_ord_set(Targets0, Targets),
    ord_subtract(Targets, Defined, Missing),
    maplist([Id, node(Id, '$undefined')]>>true, Missing, Dangling),
    (   Missing == []
    ->  true
    ;   length(Missing, N),
        print_message(warning, format('~D referenced entity instances are undefined', [N]))
    ).


                 /*******************************
                 *            OUTPUT            *
                 *******************************/

%!  write_graph_csv(+Graph, +File) is det.
%
%   Two columns, source and target, no header: the format read by
%   graph_similarity.py.

write_graph_csv(graph(_, Edges), File) :-
    maplist([edge(F, T, _), row(F, T)]>>true, Edges, Rows),
    csv_write_file(File, Rows).

%!  graph_to_json(+Graph, -JSON) is det.
%
%   Cytoscape.js elements format.

graph_to_json(graph(Nodes, Edges), JSON) :-
    maplist(node_json, Nodes, NodesJ),
    foldl(edge_json, Edges, EdgesJ, 1, _),
    graph_feature_spec(Nodes, Spec),
    (   dict_pairs(Spec, _, []), \+ ( member(node(_, _, A), Nodes), memberchk(features(_), A) )
    ->  JSON = _{nodes: NodesJ, edges: EdgesJ}
    ;   JSON = _{nodes: NodesJ, edges: EdgesJ, feature_spec: Spec}
    ).

node_json(node(Id, Label), _{data: _{id: IdS, label: Label}}) :-
    format(atom(IdS), '~w', [Id]).
node_json(node(Id, Label, Attrs), _{data: Data}) :-
    format(atom(IdS), '~w', [Id]),
    foldl(node_attr_json, Attrs, _{id: IdS, label: Label}, Data).

node_attr_json(classes(Cs), D0, D) :- put_dict(classes, D0, Cs, D).
node_attr_json(context(Cs), D0, D) :- put_dict(context, D0, Cs, D).
node_attr_json(features(Fs), D0, D) :-
    foldl(feature_json, Fs, _{}, FD),
    put_dict(features, D0, FD, D).

feature_json(f(N, Vs, _), F0, F) :- put_dict(N, F0, Vs, F).

%   feature_spec: name -> {dim, bin} over all nodes (bins come from the rules)
graph_feature_spec(Nodes, Spec) :-
    findall(N-_{dim: Dim, bin: B},
            ( member(node(_, _, Attrs), Nodes), memberchk(features(Fs), Attrs),
              member(f(N, Vs, B), Fs), length(Vs, Dim) ),
            Pairs0),
    sort(1, @<, Pairs0, Pairs),
    dict_pairs(Spec, _, Pairs).

edge_json(edge(F, T, Record-Attr), _{data: _{id: Id, source: FS, target: TS,
                                             record: Record, attribute: Attr}},
          N0, N) :-
    N is N0 + 1,
    format(atom(Id), 'e~w', [N0]),
    format(atom(FS), '~w', [F]),
    format(atom(TS), '~w', [T]).

write_graph_json(Graph, File) :-
    graph_to_json(Graph, JSON),
    setup_call_cleanup(
        open(File, write, Out, [encoding(utf8)]),
        json_write_dict(Out, JSON, [width(0)]),
        close(Out)).

%!  convert_file(+StepFile, +OutFile) is det.
%
%   Write the graph of StepFile as JSON if OutFile ends in .json, else as
%   a two column CSV edge list.

convert_file(StepFile, OutFile) :-
    convert_file(StepFile, OutFile, []).

%!  convert_file(+StepFile, +OutFile, +Options) is det.
%
%   Options as for entities_graph/3; annotate(true) only affects JSON.

convert_file(StepFile, OutFile, Options) :-
    step_graph(StepFile, Options, Graph),
    (   file_name_extension(_, json, OutFile)
    ->  write_graph_json(Graph, OutFile)
    ;   write_graph_csv(Graph, OutFile)
    ).

%!  convert_directory(+StepDir, +OutDir) is det.
%
%   Convert every *.stp / *.step file in StepDir to OutDir/<base>.graph.
%   Files that fail to parse are reported and skipped.

convert_directory(StepDir, OutDir) :-
    convert_directory(StepDir, OutDir, []).

convert_directory(StepDir, OutDir, Options) :-
    make_directory_path(OutDir),
    directory_files(StepDir, Files0),
    msort(Files0, Files),
    forall(( member(File, Files),
             file_name_extension(Base, Ext, File),
             downcase_atom(Ext, LExt),
             memberchk(LExt, [stp, step]) ),
           ( directory_file_path(StepDir, File, In),
             file_name_extension(Base, graph, OutFile),
             directory_file_path(OutDir, OutFile, Out),
             catch(( convert_file(In, Out, Options),
                     print_message(informational, format('~w -> ~w', [In, Out])) ),
                   E,
                   print_message(error, E)) )).

%!  cli(+Argv) is det.
%
%   Command line usage (via step2graph_cli.pl):
%
%     swipl step2graph_cli.pl [OPTIONS] FILE.step [OUT.csv|OUT.json]
%     swipl step2graph_cli.pl [OPTIONS] STEP_DIR OUT_DIR
%     swipl step2graph_cli.pl --summary FILE.step
%     swipl step2graph_cli.pl --dropped=CLASS,... FILE.step
%
%   Options:  --drop=CLASS,...   --keep=CLASS,...   --annotate (JSON only)
%             --features=PROFILE (JSON only; profiles in feature_rules.csv:
%             fold, raw, invariant, scale_invariant; none = off)
%   Without OUT the CSV edge list is written to standard output. --summary
%   prints entity counts per type, class and context, and unknown types.
%   --dropped prints, per class, the instance ids that --drop=CLASS would
%   leave out, one line "CLASS: ID ID ..." per class.

cli(Argv) :-
    partition([A]>>sub_atom(A, 0, _, _, '--'), Argv, Flags, Args),
    maplist(cli_flag, Flags, Options0),
    exclude([O]>>(O == summary ; O = dropped(_)), Options0, Options),
    (   memberchk(summary, Options0)
    ->  cli_summary(Args)
    ;   memberchk(dropped(Classes), Options0)
    ->  cli_dropped(Args, Classes)
    ;   cli_run(Args, Options)
    ).

cli_flag(Flag, Option) :-
    (   atom_concat('--drop=', Cs, Flag)
    ->  atomic_list_concat(L, ',', Cs), Option = drop(L)
    ;   atom_concat('--keep=', Cs, Flag)
    ->  atomic_list_concat(L, ',', Cs), Option = keep(L)
    ;   Flag == '--annotate'
    ->  Option = annotate(true)
    ;   atom_concat('--features=', P, Flag)
    ->  Option = features(P)
    ;   Flag == '--summary'
    ->  Option = summary
    ;   atom_concat('--dropped=', Cs, Flag)
    ->  atomic_list_concat(L, ',', Cs), Option = dropped(L)
    ;   format(user_error, 'Unknown option ~w~n', [Flag]),
        cli_usage
    ).

cli_run([In, Out], Options) :-
    exists_directory(In), !,
    convert_directory(In, Out, Options).
cli_run([In, Out], Options) :- !,
    convert_file(In, Out, Options).
cli_run([In], Options) :- !,
    step_graph(In, Options, graph(_, Edges)),
    forall(member(edge(F, T, _), Edges), format('~w,~w~n', [F, T])).
cli_run(_, _) :-
    cli_usage.

cli_summary([In]) :- !,
    step_file(In, step(_, Entities)),
    class_summary(Entities, summary(Types, Classes, Contexts, Unknown)),
    length(Entities, N),
    format('~w: ~D instances~n~nclass,instances~n', [In, N]),
    forall(member(C-K, Classes), format('~w,~w~n', [C, K])),
    format('~ncontext,instances~n', []),
    forall(member(C-K, Contexts), format('~w,~w~n', [C, K])),
    format('~ntype,count,classes~n', []),
    forall(member(T-K, Types),
           ( ( type_classes(T, Cs) -> true ; Cs = [unclassified] ),
             atomic_list_concat(Cs, '|', CsA),
             format('~w,~w,~w~n', [T, K, CsA]) )),
    (   Unknown == []
    ->  true
    ;   format('~nunclassified types: ~w~n', [Unknown])
    ).
cli_summary(_) :-
    cli_usage.

cli_dropped([In], Classes) :- !,
    step_file(In, step(_, Entities)),
    entity_annotations(Entities, Ann),
    forall(member(C, Classes),
           ( annotations_dropped(Ann, [drop([C])], Ids),
             atomic_list_concat(Ids, ' ', IdsA),
             format('~w: ~w~n', [C, IdsA]) )).
cli_dropped(_, _) :-
    cli_usage.

cli_usage :-
    format(user_error,
           'Usage: swipl step2graph_cli.pl [--drop=C,..] [--keep=C,..] [--annotate] [--features=P] FILE.step [OUT.csv|OUT.json]~n~w~n~w~n',
           ['       swipl step2graph_cli.pl [options] STEP_DIR OUT_DIR',
            '       swipl step2graph_cli.pl --summary FILE.step   |   --dropped=C,.. FILE.step']),
    halt(1).
