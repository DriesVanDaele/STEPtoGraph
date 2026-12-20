/*  step_features.pl -- declarative node features for STEP entity graphs

    Two tables, loaded when this module is loaded:

      step_schema.csv    entity, supertype, attributes
                         The explicit attributes each entity type adds to
                         its supertype (ISO 10303-42/43 order), so that a
                         simple instance's attributes are those of its
                         supertype chain, root first. In a complex instance
                         each component lists only its own attributes.

      feature_rules.csv  profiles, entity, attribute, encoding, name, bin
                         One rule per row; a rule belongs to every profile
                         listed (space separated). It applies to instances
                         of `entity` or of any subtype.

    Encodings:

      fold        (no attribute) instances of exactly this type are left out
                  of the graph; their values stay reachable from the
                  instances that reference them through attribute paths
      bool        .T. -> 1, .F. -> 0, other -> 0.5
      int, real, angle
                  the number
      length      the number, converted to millimetres with the file's
                  global length unit
      length_rel  the number divided by the model size (RMS distance of the
                  3D Cartesian points from their centroid): scale invariant
      point       coordinates, in mm, padded to 3
      direction   unit vector, padded to 3
      count       number of items of a list (nested lists flattened)
      points_bbox      centre and extents (6 numbers, mm) of a list of points
      points_spread    RMS distance of a list of points from their centroid (mm)
      points_spread_rel  the same divided by the model size
      distance    two paths (separated by |) to points: their distance (mm)
      distance_rel     the same divided by the model size

    An attribute is a path of attribute names separated by dots, followed
    through references, e.g. position.location.coordinates. A rule whose
    value is missing ($, *, or an unknown attribute) gives no feature.

    The bin column tells consumers how to discretise a feature, e.g. for
    Weisfeiler-Lehman labels: abs:W (width W), log:W (width W in natural
    log), empty: not used in labels. Several bins separated by spaces, finest
    first, give several resolutions (multi-resolution WL: values that are
    close share labels at the coarser levels).
*/

:- module(step_features,
          [ feature_profiles/1,       % -Profiles
            entities_features/4       % +Entities, +Profile, -FoldIds, -FeatureAssoc
          ]).

:- use_module(library(csv)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module(library(ordsets)).

:- dynamic schema_row/3, rule_row/6.

%   ------------------------------------------------------------------
%   Loading the tables
%   ------------------------------------------------------------------

:- prolog_load_context(directory, Dir),
   asserta(user:step_features_dir(Dir)).

load_tables :-
    user:step_features_dir(Dir),
    directory_file_path(Dir, 'step_schema.csv', Schema),
    directory_file_path(Dir, 'feature_rules.csv', Rules),
    retractall(schema_row(_, _, _)),
    retractall(rule_row(_, _, _, _, _, _)),
    csv_read_file(Schema, [_|SRows], [convert(false), strip(true)]),
    forall(member(row(E, S, A), SRows),
           ( split_words(A, As), assertz(schema_row(E, S, As)) )),
    csv_read_file(Rules, [_|RRows], [convert(false), strip(true)]),
    forall(member(row(Ps, E, A, Enc, N, B), RRows),
           ( split_words(Ps, PL),
             atomic_list_concat(PathAtoms, '|', A),
             exclude(==(''), PathAtoms, PathAtoms1),
             maplist([P, L]>>atomic_list_concat(L, '.', P), PathAtoms1, Paths),
             assertz(rule_row(PL, E, Paths, Enc, N, B)) )).

split_words(A, Ws) :-
    split_string(A, " ", " ", Ss),
    exclude(==(""), Ss, Ss1),
    maplist(atom_string, Ws, Ss1).

:- initialization(load_tables).

%!  feature_profiles(-Profiles) is det.

feature_profiles(Ps) :-
    findall(P, ( rule_row(PL, _, _, _, _, _), member(P, PL) ), Ps0),
    sort(Ps0, Ps).

%   ------------------------------------------------------------------
%   Schema
%   ------------------------------------------------------------------

:- table type_chain/2, simple_layout/2.

%   type_chain(+Type, -Chain): Type and its supertypes, most specific first.
type_chain(T, [T|Up]) :-
    (   schema_row(T, S, _), S \== ''
    ->  type_chain(S, Up)
    ;   Up = []
    ).

%   simple_layout(+Type, -Attrs): attribute names of a simple instance.
simple_layout(T, Attrs) :-
    type_chain(T, Chain),
    reverse(Chain, Down),
    foldl([E, A0, A]>>( schema_row(E, _, Own) -> append(A0, Own, A) ; A = A0 ), Down, [], Attrs).

instance_types(entity(_, Name, _), [Name]).
instance_types(entity(_, Rs), Ns) :- findall(N, member(entity(N, _), Rs), Ns).

instance_ancestors(E, As) :-
    instance_types(E, Ts),
    findall(A, ( member(T, Ts), type_chain(T, C), member(A, C) ), As0),
    sort(As0, As).

attr_value(EntA, Id, Attr, V) :-
    get_assoc(Id, EntA, E),
    (   E = entity(_, Name, Params)
    ->  simple_layout(Name, Attrs),
        nth1(I, Attrs, Attr), !,
        nth1(I, Params, V0)
    ;   E = entity(_, Rs),
        member(entity(N, Params), Rs),
        schema_row(N, _, Own),
        nth1(I, Own, Attr), !,
        nth1(I, Params, V0)
    ),
    unwrap(V0, V).

unwrap(typed(_, V0), V) :- !, unwrap(V0, V).
unwrap(V, V).

resolve(EntA, Id, [A], V) :- !,
    attr_value(EntA, Id, A, V).
resolve(EntA, Id, [A|As], V) :-
    attr_value(EntA, Id, A, ref(N)),
    resolve(EntA, N, As, V).

%   ------------------------------------------------------------------
%   File level quantities: length unit (mm per file unit), model size
%   ------------------------------------------------------------------

length_unit_mm(Entities, EntA, MM) :-
    (   member(entity(_, Rs), Entities),
        memberchk(entity('GLOBAL_UNIT_ASSIGNED_CONTEXT', [list(Us)]), Rs),
        member(ref(U), Us),
        get_assoc(U, EntA, entity(_, URs)),
        memberchk(entity('LENGTH_UNIT', _), URs),
        unit_mm(EntA, U, MM)
    ->  true
    ;   MM = 1.0
    ).

unit_mm(EntA, U, MM) :-
    get_assoc(U, EntA, E),
    (   E = entity(_, Rs), memberchk(entity('SI_UNIT', [P, _]), Rs)
    ->  si_prefix_mm(P, MM)
    ;   E = entity(_, Rs), memberchk(entity('CONVERSION_BASED_UNIT', [_, ref(M)]), Rs)
    ->  get_assoc(M, EntA, entity(_, _, [V0, ref(U2)])),
        unwrap(V0, V), number_of(V, F),
        unit_mm(EntA, U2, MM2),
        MM is F * MM2
    ).

si_prefix_mm(enum(P), MM) :- !, prefix_mm(P, MM).
si_prefix_mm(_, 1000.0).

prefix_mm('MILLI', 1.0).
prefix_mm('CENTI', 10.0).
prefix_mm('DECI', 100.0).
prefix_mm('MICRO', 0.001).
prefix_mm('KILO', 1.0e6).

model_size(Entities, Size) :-
    findall([X, Y, Z], ( member(entity(_, 'CARTESIAN_POINT', [_, list(Cs)]), Entities),
                         maplist(number_of, Cs, [X, Y, Z]) ),
            Pts),
    (   Pts == []
    ->  Size = 1.0
    ;   spread(Pts, S),
        ( S > 0 -> Size = S ; Size = 1.0 )
    ).

%   ------------------------------------------------------------------
%   Features
%   ------------------------------------------------------------------

%!  entities_features(+Entities, +Profile, -FoldIds, -FeatureAssoc) is det.
%
%   FoldIds: ordered ids of the instances folded away by the profile.
%   FeatureAssoc: Id -> [f(Name, Values, Bin), ...] for every instance that
%   is not folded and has at least one feature.

entities_features(Entities, Profile, FoldIds, FeatA) :-
    (   feature_profiles(Ps), memberchk(Profile, Ps)
    ->  true
    ;   feature_profiles(Ps),
        domain_error(feature_profile(Ps), Profile)
    ),
    findall(T, rule_row_p(Profile, T, _, fold, _, _), FoldTypes0),
    sort(FoldTypes0, FoldTypes),
    maplist([E, Id-E]>>arg(1, E, Id), Entities, Pairs),
    list_to_assoc(Pairs, EntA),
    length_unit_mm(Entities, EntA, MM),
    model_size(Entities, Size),
    Ctx = ctx(EntA, MM, Size),
    foldl(instance_features(Profile, FoldTypes, Ctx), Entities, []-[], Folds0-FPairs),
    sort(Folds0, FoldIds),
    list_to_assoc(FPairs, FeatA).

rule_row_p(P, E, Paths, Enc, N, B) :-
    rule_row(Ps, E, Paths, Enc, N, B),
    memberchk(P, Ps).

instance_features(Profile, FoldTypes, Ctx, E, F0-P0, F-P) :-
    arg(1, E, Id),
    instance_types(E, Ts),
    (   Ts \== [], forall(member(T, Ts), ord_memberchk(T, FoldTypes))
    ->  F = [Id|F0], P = P0
    ;   F = F0,
        instance_ancestors(E, As),
        findall(f(N, Vs, B),
                ( member(A, As),
                  rule_row_p(Profile, A, Paths, Enc, N, B),
                  Enc \== fold,
                  encode(Enc, Ctx, Id, Paths, Vs) ),
                Fs0),
        first_per_name(Fs0, Fs),
        ( Fs == [] -> P = P0 ; P = [Id-Fs|P0] )
    ).

first_per_name([], []).
first_per_name([f(N, V, B)|Fs], [f(N, V, B)|Out]) :-
    exclude(same_name(N), Fs, Rest),
    first_per_name(Rest, Out).

%   encode(+Encoding, +Ctx, +Id, +Paths, -Values): fails if not applicable.

encode(Enc, ctx(EntA, MM, Size), Id, [Path], Vs) :-
    memberchk(Enc, [bool, int, real, angle, length, length_rel, point, direction, count,
                    points_bbox, points_spread, points_spread_rel]), !,
    resolve(EntA, Id, Path, V),
    value_encode(Enc, V, EntA, MM, Size, Vs).
encode(Enc, ctx(EntA, MM, Size), Id, [P1, P2], [D]) :-
    memberchk(Enc, [distance, distance_rel]),
    resolve(EntA, Id, P1, list(C1)),
    resolve(EntA, Id, P2, list(C2)),
    maplist(number_of, C1, X1), maplist(number_of, C2, X2),
    pad3(X1, Y1), pad3(X2, Y2),
    foldl([A, B, S0, S]>>(S is S0 + (A - B) ** 2), Y1, Y2, 0, S2),
    R is sqrt(S2),
    ( Enc == distance -> D is R * MM ; D is R / Size ).

value_encode(bool, enum(T), _, _, _, [V]) :- !,
    ( T == 'T' -> V = 1 ; T == 'F' -> V = 0 ; V = 0.5 ).
value_encode(Enc, V, _, _, _, [X]) :-
    memberchk(Enc, [int, real, angle]), !,
    number_of(V, X).
value_encode(length, V, _, MM, _, [X]) :- !,
    number_of(V, X0), X is X0 * MM.
value_encode(length_rel, V, _, _, Size, [X]) :- !,
    number_of(V, X0), X is X0 / Size.
value_encode(point, list(Cs), _, MM, _, Xs) :- !,
    maplist(number_of, Cs, X0), pad3(X0, X1),
    maplist(times(MM), X1, Xs).
value_encode(direction, list(Cs), _, _, _, Xs) :- !,
    maplist(number_of, Cs, X0), pad3(X0, X1),
    foldl([A, S0, S]>>(S is S0 + A * A), X1, 0, S2),
    S2 > 0, N is sqrt(S2),
    maplist(divided(N), X1, Xs).
value_encode(count, list(L), _, _, _, [N]) :- !,
    flatten_list_value(list(L), Items), length(Items, N).
value_encode(Enc, list(L), EntA, MM, Size, Vs) :-
    flatten_list_value(list(L), Refs),
    findall(P, ( member(ref(R), Refs),
                 attr_value(EntA, R, coordinates, list(Cs)),
                 maplist(number_of, Cs, P0), pad3(P0, P) ),
            Pts),
    Pts \== [],
    (   Enc == points_bbox
    ->  bbox(Pts, Lo, Hi),
        maplist(centre(MM), Lo, Hi, Ce),
        maplist(extent(MM), Lo, Hi, Ex),
        append(Ce, Ex, Vs)
    ;   Enc == points_spread
    ->  spread(Pts, S), V is S * MM, Vs = [V]
    ;   Enc == points_spread_rel
    ->  spread(Pts, S), V is S / Size, Vs = [V]
    ).

flatten_list_value(list(L), Items) :- !,
    foldl([X, A0, A]>>( flatten_list_value(X, Xs), append(A0, Xs, A) ), L, [], Items).
flatten_list_value(X, [X]).

number_of(real(X), X) :- !.
number_of(integer(X), X) :- !.
number_of(X, X) :- number(X).

pad3([X], [X, 0, 0]) :- !.
pad3([X, Y], [X, Y, 0]) :- !.
pad3([X, Y, Z|_], [X, Y, Z]).

bbox([P|Ps], Lo, Hi) :-
    foldl([Q, L0-H0, L-H]>>( maplist([A, B, C]>>(C is min(A, B)), Q, L0, L),
                             maplist([A, B, C]>>(C is max(A, B)), Q, H0, H) ),
          Ps, P-P, Lo-Hi).

spread(Pts, S) :-
    length(Pts, N),
    foldl([P, A0, A]>>maplist([X, Y, Z]>>(Z is X + Y), P, A0, A), Pts, [0, 0, 0], Sum),
    maplist(divided(N), Sum, C),
    foldl(add_sq_dev(C), Pts, 0, Tot),
    S is sqrt(Tot / N).

%   Helpers for maplist/foldl (named predicates: lambdas with free
%   variables are unsafe once library(yall) compiles them).

same_name(N, f(N2, _, _)) :- N2 == N.
times(F, A, B) :- B is A * F.
divided(D, A, B) :- B is A / D.
centre(MM, A, B, C) :- C is (A + B) / 2 * MM.
extent(MM, A, B, C) :- C is (B - A) * MM.
add_sq_dev(C, P, S0, S) :-
    foldl([X, M, T0, T]>>(T is T0 + (X - M) ** 2), P, C, 0, D),
    S is S0 + D.
