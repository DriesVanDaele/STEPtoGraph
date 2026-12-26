/*  Instances of mined patterns, with the measurements of relational/measures.pl.

    swipl relational/attach_measures.pl -- PATTERNS.pl [--theta] [--instances] FACTS.pl ...
    swipl relational/attach_measures.pl -- PATTERNS.pl --count=LIMIT FACTS.pl ...
    swipl relational/attach_measures.pl -- PATTERNS.pl --roles FACTS.pl ...
    swipl relational/attach_measures.pl -- PATTERNS.pl --schema

PATTERNS.pl holds terms pattern(Id, Body), Body a conjunction (or list) of
literals of the mining language (relational/claudien.py's bias), variables
as in the miners' output, e.g.

    pattern(w2184, (adjacent(F0, F1, E0), side(F0, concave), side(F1, convex))).

(relational/export_patterns.py writes such files from a selection.) A
variable's type, face or edge, follows from the argument positions it takes.

Output, as relational/patterns.pl's (read by relational.kernel.parse_instances,
like the hand-written patterns): per file a line "# FILE", then per pattern
one line per distinct value list,

    Id|value|value...|*N|@node+node...

N the number of instances with exactly these values (the field is left out
when N = 1) and the support the union of their entities. A pattern that
chains an equivalence relation over k variables has about c^k instances in
a class of c equal entities (three equal-area gear teeth faces: 103k in one
gear), mostly with identical values; written one by one they would swamp the
output, while every consumer only needs the value lists and their counts
(deeplog_sim's orbits merge identical instances anyway). --instances writes
every instance on a line of its own, its support its own entities.

The values are the concatenation over the body's literals (in the order
written) of what measures:measure/2 gives, each quantity once (a quantity is
a counterpart's name and the variables of its literal: coaxial(F0, F1) and
smaller_radius(F1, F0) share radius_ratio of {F0, F1}; the first literal
keeps it). --schema prints instead, per pattern, the names of its values and
its symmetries.

--count=LIMIT writes instead, per file, a line "size|Faces|Edges" and per
pattern "Id|N", the number of instances (as below, without values), or
"Id|>" when counting takes more than LIMIT inferences (deterministic, unlike
a time limit): how many instances a pattern has, and how that grows with the
part (relational/filter_growth.py).

--limit=N (with --roles or --clauses): a pattern whose roles on a part take
more than N inferences gets the line "Id|>" there instead.

--role-stats (with --roles or --clauses): instead of each value's mean, its
minimum, median and maximum over the instances (three fields per value):
the distribution of the values, summarised, where the mean averages e.g. a
face's separations to its several parallel partners into one number.

--roles writes instead, per pattern and entity, "Id:rK|N|mean...|@entity":
the face or edge plays role K in N of the pattern's instances, and each of
the pattern's values (as above) averages to mean over those instances, read
with the entity at the role's variable. A role is a variable,
up to the automorphisms (variables an automorphism swaps are one role, named
by the first of them in the order the variables first occur, counted from
1): in parallel(F0, F1) both faces play role r1, in adjacent(F0, F1, E0),
side(F0, concave), side(F1, convex) F0 plays r1, F1 r2 and E0 r3. Entities
with no instance are left out (N = 0). This describes the faces and edges by
the patterns they take part in, as the hand-written face context
(relational/patterns.pl, face_context) describes faces by the edges they
have (relational/deeplog_sim.py --roles).

What an instance is:

  - a substitution of the body's variables by entities of the part that makes
    every literal true, with distinct variables bound to distinct entities
    (object identity). A substitution that binds two variables to one entity
    is an instance of the more specific pattern that merges them, and would
    otherwise be counted under both. --theta drops the distinctness test
    (theta-subsumption, the semantics WARMR's frequencies are counted under);
  - counted once per symmetry orbit. A variable permutation that maps the body
    onto itself (with symmetric relations' arguments unordered, measures:
    symmetric/2), an automorphism, turns a substitution into another one of
    the same entities in the same roles: parallel(F0, F1) holds of (a, b) and
    of (b, a), the triangle parallel(F0, F1), parallel(F1, F2),
    parallel(F0, F2) of six orderings of three faces. Of an orbit, the member
    with the least value list (standard order, then the entities) is emitted,
    so the values do not depend on the order in which variables were named or
    entities found.

Literals are called in an order chosen per pattern: literals with constants
first, then the one sharing most bound variables. As in relational/ground.pl
(the grounding the miners counted on), a literal's first face or edge
argument is bound before the call, by enumerating the entities of its type
if no earlier literal bound it (primitives need not work with it unbound:
side/2 commits to its first answer), and every variable a literal binds is
checked for its type right after it. Relations hold between distinct
entities, as in the miners' grounding (relational/claudien.py: congruent/2
is reflexive in the primitives, not in the language).
*/

:- use_module(primitives).
:- use_module(measures).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- initialization(main, main).

main :-
    current_prolog_flag(argv, [PatFile|Args]),
    partition([A]>>sub_atom(A, 0, _, _, '--'), Args, Opts, Parts),
    (   member(O, Opts), atom_concat('--limit=', L, O) -> atom_number(L, Limit)
    ;   Limit = inf ),
    nb_setval(role_limit, Limit),
    ( memberchk('--role-stats', Opts) -> nb_setval(role_stats, true) ; nb_setval(role_stats, false) ),
    ( memberchk('--role-values', Opts) -> nb_setval(role_values, true) ; nb_setval(role_values, false) ),
    (   memberchk('--clauses', Opts)
    ->  read_clauses(PatFile, Cls),
        forall(member(F, Parts), clause_roles_part(F, Cls))
    ;   main_patterns(PatFile, Opts, Parts) ).

main_patterns(PatFile, Opts, Parts) :-
    read_patterns(PatFile, Pats),
    ( memberchk('--theta', Opts) -> OI = false ; OI = true ),
    (   memberchk('--schema', Opts)
    ->  forall(member(P, Pats), schema(P))
    ;   member(O, Opts), atom_concat('--count=', L, O)
    ->  atom_number(L, Limit),
        forall(member(F, Parts), count_part(F, Pats, OI, Limit))
    ;   memberchk('--roles', Opts)
    ->  forall(member(F, Parts), roles_part(F, Pats, OI))
    ;   ( memberchk('--instances', Opts) -> Group = false ; Group = true ),
        forall(member(F, Parts), emit_part(F, Pats, OI, Group)) ).

% --------------------------------------------------------------------------
%   Patterns: p(Id, Lits, Vars, Types, Order, Automorphisms, VarNames, Masks)
% --------------------------------------------------------------------------

read_patterns(File, Pats) :-
    setup_call_cleanup(open(File, read, In), read_all(In, Pats), close(In)).

read_all(In, Pats) :-
    read_term(In, T, [variable_names(Names)]),
    (   T == end_of_file -> Pats = []
    ;   T = pattern(Id, Body)
    ->  prepare(Id, Body, Names, P), Pats = [P|Rest], read_all(In, Rest)
    ;   throw(error(domain_error(pattern_term, T), _)) ).

prepare(Id, Body, Names, p(Id, Lits, Vs, Types, Order, Auts, Names, Masks)) :-
    body_list(Body, Lits),
    term_variables(Lits, Vs),
    maplist(var_type(Id, Lits), Vs, Types),
    order(Lits, Vs-Types, [], Order),
    automorphisms(Lits, Vs, Types, Auts),
    masks(Lits, [], Masks).

%   per literal, per counterpart value: keep it unless an earlier literal
%   carries the same quantity (name and variables)
masks([], _, []).
masks([L|Ls], Seen, [M|Ms]) :-
    functor(L, P, _), lcounterpart(P, Ns),
    term_variables(L, V0), sort(V0, V),
    foldl(keep(V), Ns, M, Seen, Seen1),
    masks(Ls, Seen1, Ms).

keep(V, N, Keep, Seen, Seen1) :-
    (   member(N-V1, Seen), V1 == V -> Keep = false, Seen1 = Seen
    ;   Keep = true, Seen1 = [N-V|Seen] ).

%   the type literals face(V), edge(V) of Claudien's clauses: no value
lbias(face, [face]) :- !.
lbias(edge, [edge]) :- !.
lbias(P, Ts) :- bias(P, Ts).
lcounterpart(P, []) :- memberchk(P, [face, edge]), !.
lcounterpart(P, Ns) :- counterpart(P, Ns).
lmeasure(L, []) :- functor(L, P, 1), memberchk(P, [face, edge]), !.
lmeasure(L, Vs) :- measure(L, Vs).

body_list(B, B) :- is_list(B), !.
body_list((A, B), [A|Bs]) :- !, body_list(B, Bs).
body_list(true, []) :- !.
body_list(A, [A]).

%   a variable's type: the entity type of the argument positions it takes
var_type(Id, Lits, V, T) :-
    findall(T0, ( member(L, Lits), L =.. [P|Args], lbias(P, Ts),
                  nth1(K, Args, X), X == V, nth1(K, Ts, T0) ), Ts0),
    sort(Ts0, Set),
    (   Set = [T], memberchk(T, [face, edge]) -> true
    ;   throw(error(type_error(entity_variable, Id-Set), _)) ).

%   call order: constants first, then most variables already bound; goals
%   typed(Type, V) bind a literal's first entity argument before it and check
%   the other variables it binds after it
order([], _, _, []) :- !.
order(Ls, VT, Bound, Goals) :-
    map_list_to_pairs(score(Bound), Ls, Scored),
    keysort(Scored, [_-Best|_]),
    exclude(==(Best), Ls, Ls1),
    Best =.. [P|Args], lbias(P, Ts),
    (   nth1(K, Ts, T), memberchk(T, [face, edge]), !, nth1(K, Args, X),
        \+ bound_in(Bound, X)
    ->  Pre = [typed(T, X)], Bound0 = [X|Bound]
    ;   Pre = [], Bound0 = Bound ),
    term_variables(Best, Vs),
    exclude(bound_in(Bound0), Vs, New),
    maplist(type_goal(VT), New, Post),
    append(Bound0, New, Bound1),
    order(Ls1, VT, Bound1, Rest),
    (   include(var, Args, EArgs), EArgs = [_, _|_]
    ->  Distinct = [distinct_args(EArgs)]
    ;   Distinct = [] ),
    append([Pre, [Best], Distinct, Post, Rest], Goals).

distinct_args(Xs) :- sort(Xs, S), same_length(S, Xs).

type_goal(Vs-Types, V, typed(T, V)) :-
    nth1(K, Vs, X), X == V, !, nth1(K, Types, T).

score(Bound, L, s(NC, NB, NU)) :-
    L =.. [_|Args],
    include(atomic, Args, Cs), length(Cs, C), NC is -C,
    term_variables(L, Vs),
    partition(bound_in(Bound), Vs, B, U),
    length(B, NB0), NB is -NB0, length(U, NU).

bound_in(Bound, V) :- member(X, Bound), X == V, !.

%   automorphisms: index permutations P (variable K becomes variable P[K])
%   that keep types and map the body onto itself
automorphisms(Lits, Vs, Types, Auts) :-
    length(Vs, N), numlist(1, N, Is),
    skeleton(Lits, Vs, Is, Sk0),
    findall(P, ( permutation(Is, P),
                 maplist([K, T]>>(nth1(K, Types, T)), P, Types),
                 skeleton(Lits, Vs, P, Sk), Sk == Sk0 ), Auts).

skeleton(Lits, Vs, Is, Sk) :-
    copy_term(Vs-Lits, Is-L1),
    maplist(normal_literal, L1, L2),
    msort(L2, Sk).

normal_literal(L, N) :-
    L =.. [P|As], symmetric(P, Perm), !,
    args_permuted(Perm, As, Bs),
    msort([As, Bs], [Cs|_]), N =.. [P|Cs].
normal_literal(L, L).

%   the arguments As permuted by Perm (no copying: the variables stay shared)
args_permuted([], _, []).
args_permuted([K|Ks], As, [X|Xs]) :- nth1(K, As, X), args_permuted(Ks, As, Xs).

% --------------------------------------------------------------------------
%   Instances
% --------------------------------------------------------------------------

emit_part(File, Pats, OI, Group) :-
    load_facts(File),
    format("# ~w~n", [File]),
    forall(member(P, Pats), emit_pattern(P, OI, Group)).

emit_pattern(p(Id, Lits, Vs, Types, Order, Auts, _, Masks), OI, Group) :-
    (   setof(Vals-Sub,
              S^( solution(Vs, Order, Types, OI, S),
                  representative(Lits, Vs, Masks, Auts, S, Vals-Sub) ),
              Insts)
    ->  (   Group == true
        ->  findall(Ts-Sub, ( member(Vals-Sub, Insts), maplist(value_text, Vals, Ts) ), TS0),
            msort(TS0, TS),
            group_pairs_by_key(TS, Groups),
            forall(member(Ts-Subs, Groups),
                   ( length(Subs, N), append(Subs, All), emit(Id, Ts, N, All) ))
        ;   forall(member(Vals-Sub, Insts),
                   ( maplist(value_text, Vals, Ts), emit(Id, Ts, 1, Sub) )) )
    ;   true ).

% --------------------------------------------------------------------------
%   Counts (--count) and face roles (--roles)
% --------------------------------------------------------------------------

count_part(File, Pats, OI, Limit) :-
    load_facts(File),
    format("# ~w~n", [File]),
    aggregate_all(count, face(_), NF), aggregate_all(count, edge(_), NE),
    format("size|~d|~d~n", [NF, NE]),
    forall(member(P, Pats), count_pattern(P, OI, Limit)).

count_pattern(p(Id, _, Vs, Types, Order, Auts, _, _), OI, Limit) :-
    call_with_inference_limit(canonical_set(Vs, Order, Types, OI, Auts, Set), Limit, R),
    (   R == inference_limit_exceeded -> format("~w|>~n", [Id])
    ;   length(Set, N), format("~w|~d~n", [Id, N]) ).

%   the instances as canonical substitutions: the least of each orbit
canonical_set(Vs, Order, Types, OI, Auts, Set) :-
    (   setof(C, S^( solution(Vs, Order, Types, OI, S), canonical(Auts, S, C) ), Set)
    ->  true
    ;   Set = [] ).

canonical(Auts, S, C) :-
    findall(S1, ( member(P, Auts), permuted(P, S, S1) ), Ss),
    min_member(C, Ss).

roles_part(File, Pats, OI) :-
    load_facts(File),
    format("# ~w~n", [File]),
    forall(member(P, Pats), limited(P, roles_pattern(P, OI))).

%   --limit=N (--roles, --clauses): a pattern or clause whose roles on the part take
%   more than N inferences is written "Id|>" instead (deterministic, as --count)
limited(Item, Goal) :-
    nb_getval(role_limit, Limit),
    (   Limit == inf -> call(Goal)
    ;   call_with_inference_limit(with_output_to(string(Out), Goal), Limit, R),
        (   R == inference_limit_exceeded -> arg(1, Item, Id), format("~w|>~n", [Id])
        ;   write(Out) ) ).

%   role of variable K: the least index in its orbit under the automorphisms.
%   Per role and entity, besides the count, the mean of each of the pattern's
%   values over the instances in which the entity plays the role, each
%   instance read with the entity at the role's own variable (the mean over
%   the automorphisms that put it there, so the variables' names do not
%   matter); "none" for a value no such instance defines.
roles_pattern(p(Id, Lits, Vs, Types, Order, Auts, _, Masks), OI) :-
    canonical_set(Vs, Order, Types, OI, Auts, Set),
    length(Vs, N), numlist(1, N, Ks),
    findall(K-R, ( member(K, Ks),
                   aggregate_all(min(J), ( member(P, Auts), nth1(J, P, K) ), R) ), KRs),
    findall(R-F, ( member(S, Set), member(K-R, KRs), nth1(K, S, F) ), RFs0),
    msort(RFs0, RFs),
    clumped(RFs, Counts),
    pairs_values(KRs, Rs0), sort(Rs0, Rs),
    findall((R-F)-Vals, ( member(S, Set), member(P, Auts), permuted(P, S, S1),
                          values(Lits, Vs, Masks, S1, Vals),
                          member(R, Rs), nth1(R, S1, F) ), RV0),
    keysort(RV0, RV),
    group_pairs_by_key(RV, Groups),
    forall(member((R-F)-C, Counts),
           ( memberchk((R-F)-Valss, Groups), summary_columns(Valss, Means),
             maplist(mean_text, Means, Ts),
             atomic_list_concat([Id, ':r', R], Role),
             atom_concat('@', F, At),
             append([[Role, C], Ts, [At]], Fields),
             atomic_list_concat(Fields, '|', Line),
             format("~w~n", [Line]) )).

mean_columns([[]|_], []) :- !.
mean_columns(Rows, [M|Ms]) :-
    maplist([[X|Xs], X, Xs]>>true, Rows, Col, Rest),
    include(number, Col, Nums),
    ( Nums == [] -> M = none ; sum_list(Nums, Sum), length(Nums, L), M is Sum / L ),
    mean_columns(Rest, Ms).

%   per value: its mean, or with --role-stats its minimum, median and maximum, or
%   with --role-values all its values, one per instance, joined by ';' (the
%   instances in the standard order of their value rows: sorted on the first value;
%   column k of every field belongs to the same instance)
summary_columns(Rows, Out) :-
    (   nb_getval(role_values, true)
    ->  msort(Rows, Sorted), list_columns(Sorted, Out)
    ;   nb_getval(role_stats, true)
    ->  stat_columns(Rows, Out)
    ;   mean_columns(Rows, Out) ).

list_columns([[]|_], []) :- !.
list_columns(Rows, [values(L)|Ls]) :-
    maplist([[X|Xs], X, Xs]>>true, Rows, Col, Rest),
    maplist(mean_text, Col, Ts),
    atomic_list_concat(Ts, ';', L),
    list_columns(Rest, Ls).

stat_columns([[]|_], []) :- !.
stat_columns(Rows, Out) :-
    maplist([[X|Xs], X, Xs]>>true, Rows, Col, Rest),
    include(number, Col, Nums0), msort(Nums0, Nums),
    (   Nums == [] -> Out = [none, none, none|Ms]
    ;   Nums = [Min|_], last(Nums, Max), median(Nums, Med), Out = [Min, Med, Max|Ms] ),
    stat_columns(Rest, Ms).

median(Sorted, M) :-
    length(Sorted, L), H is L // 2,
    (   L mod 2 =:= 1 -> nth0(H, Sorted, M)
    ;   H1 is H - 1, nth0(H1, Sorted, A), nth0(H, Sorted, B), M is (A + B) / 2 ).

mean_text(none, none) :- !.
mean_text(values(L), L) :- !.
mean_text(X, T) :- value_text(X, T).

% --------------------------------------------------------------------------
%   Claudien's clauses (--clauses): body roles, satisfied or violated
% --------------------------------------------------------------------------
%
%   CLAUSES.pl holds clause(Id, Body, Head) and def(Name, V, Definition)
%   terms (relational/claudien_features.py --program writes them). Body is
%   a conjunction of the language's literals and the type literals face(V),
%   edge(V); Head is false (a constraint), a literal, a disjunction of
%   literals, X = Y, or a defined atom Name(V), true of V when its
%   Definition (V's other variables existential) has a solution. Evaluated
%   as claudien.py does: theta-subsumption (distinct variables may share an
%   entity), relations between distinct entities. A role is a variable up to
%   the automorphisms of the whole clause (body and head: a head can break a
%   symmetry of the body). Per clause, role and entity, two lines
%
%       Id:rK:sat|N|mean...|@entity      Id:rK:viol|N|mean...|@entity
%
%   N the body solutions (one per orbit) in which the entity plays role K
%   and the head holds, or fails, and the means of the body's values over
%   them (as --roles; lines with N = 0 left out).

read_clauses(File, Cls) :-
    setup_call_cleanup(open(File, read, In), read_clause_terms(In, Ts), close(In)),
    findall(N-d(V, G), ( member(def(N, V, B), Ts), def_goals(N, V, B, G) ), Defs),
    findall(C, ( member(clause(Id, B, H, Names), Ts), prepare_clause(Id, B, H, Names, Defs, C) ), Cls).

read_clause_terms(In, Ts) :-
    read_term(In, T, [variable_names(Names)]),
    (   T == end_of_file -> Ts = []
    ;   T = clause(Id, B, H) -> Ts = [clause(Id, B, H, Names)|Rest], read_clause_terms(In, Rest)
    ;   T = def(_, _, _) -> Ts = [T|Rest], read_clause_terms(In, Rest)
    ;   throw(error(domain_error(clause_term, T), _)) ).

def_goals(N, V, B, Goals) :-
    body_list(B, Lits),
    term_variables(Lits, Vs),
    maplist(var_type(N, Lits), Vs, Types),
    order(Lits, Vs-Types, [V], Goals).

prepare_clause(Id, Body, Head, _Names, Defs, cl(Id, Lits, Vs, Types, Order, Auts, Masks, Head, Defs)) :-
    body_list(Body, Lits),
    term_variables(Lits, Vs),
    term_variables(Head, HVs),
    forall(member(X, HVs), ( member(Y, Vs), X == Y -> true
                           ; throw(error(domain_error(range_restricted, Id), _)) )),
    maplist(var_type(Id, Lits), Vs, Types),
    order(Lits, Vs-Types, [], Order),
    automorphisms(Lits, Vs, Types, A0),
    head_skeleton(Head, Vs, Vs, H0),
    include([P]>>( length(Vs, N), numlist(1, N, Is), copy_term(Vs-Head, Is-H1), permuted_head(P, H1, H2),
                   head_norm(H2, H3), H3 == H0 ), A0, Auts),
    masks(Lits, [], Masks).

%   the head with variable K replaced by index P[K], normalised
head_skeleton(Head, Vs, _, Sk) :-
    length(Vs, N), numlist(1, N, Is),
    copy_term(Vs-Head, Is-H1),
    head_norm(H1, Sk).

permuted_head(P, H, H2) :- mapargs_deep(P, H, H2).

mapargs_deep(P, X, Y) :- integer(X), !, nth1(X, P, Y).
mapargs_deep(_, X, X) :- atomic(X), !.
mapargs_deep(P, X, Y) :- X =.. [F|As], maplist(mapargs_deep(P), As, Bs), Y =.. [F|Bs].

head_norm(false, false) :- !.
head_norm((A ; B), or(L)) :- !, disjuncts((A ; B), Ds), maplist(normal_literal, Ds, Ns), msort(Ns, L).
head_norm(X = Y, eq(L)) :- !, msort([X, Y], L).
head_norm(L, N) :- normal_literal(L, N).

disjuncts((A ; B), Ds) :- !, disjuncts(A, Da), disjuncts(B, Db), append(Da, Db, Ds).
disjuncts(A, [A]).

head_holds(false, _) :- !, fail.
head_holds((A ; B), Defs) :- !, ( head_holds(A, Defs) -> true ; head_holds(B, Defs) ).
head_holds(X = Y, _) :- !, X == Y.
head_holds(L, Defs) :-
    L =.. [N, V], memberchk(N-d(V0, G0), Defs), !,
    copy_term(V0-G0, V-G), once(maplist(call, G)).
head_holds(L, _) :-
    L =.. [_, A, B|_], atom(A), atom(B), \+ atomic_entity_const(B), !,
    A \== B, once(primitives:L).
head_holds(L, _) :- once(primitives:L).

%   the second argument is a constant of the language (surface(F, plane)), not an entity
atomic_entity_const(B) :- \+ face(B), \+ edge(B).

clause_roles_part(File, Cls) :-
    load_facts(File),
    format("# ~w~n", [File]),
    forall(member(C, Cls), limited(C, clause_roles(C))).

clause_roles(cl(Id, Lits, Vs, Types, Order, Auts, Masks, Head, Defs)) :-
    canonical_set(Vs, Order, Types, false, Auts, Set),
    length(Vs, N), numlist(1, N, Ks),
    findall(K-R, ( member(K, Ks),
                   aggregate_all(min(J), ( member(P, Auts), nth1(J, P, K) ), R) ), KRs),
    findall(S-St, ( member(S, Set), copy_term(Vs-Head, S-H),
                    ( head_holds(H, Defs) -> St = sat ; St = viol ) ), Tagged),
    findall(R-St-F, ( member(S-St, Tagged), member(K-R, KRs), nth1(K, S, F) ), RFs0),
    msort(RFs0, RFs),
    clumped(RFs, Counts),
    pairs_values(KRs, Rs0), sort(Rs0, Rs),
    findall((R-St-F)-Vals, ( member(S-St, Tagged), member(P, Auts), permuted(P, S, S1),
                             values(Lits, Vs, Masks, S1, Vals),
                             member(R, Rs), nth1(R, S1, F) ), RV0),
    keysort(RV0, RV),
    group_pairs_by_key(RV, Groups),
    forall(member((R-St-F)-C, Counts),
           ( memberchk((R-St-F)-Valss, Groups), summary_columns(Valss, Means),
             maplist(mean_text, Means, Ts),
             atomic_list_concat([Id, ':r', R, ':', St], Role),
             atom_concat('@', F, At),
             append([[Role, C], Ts, [At]], Fields),
             atomic_list_concat(Fields, '|', Line),
             format("~w~n", [Line]) )).

solution(Vs, Order, _Types, OI, S) :-
    copy_term(Vs-Order, S-Goals),
    maplist(call, Goals),
    (   OI == true -> sort(S, Set), same_length(Set, S) ; true ).

typed(face, X) :- face(X).
typed(edge, X) :- edge(X).

%   of the orbit of S under the automorphisms, the member with the least
%   values (then entities), with its values
representative(Lits, Vs, Masks, Auts, S, Best) :-
    findall(Vals-S1, ( member(P, Auts), permuted(P, S, S1),
                       values(Lits, Vs, Masks, S1, Vals) ), Cands),
    min_member(Best, Cands).

%   variable K's entity goes to variable P[K]
permuted(P, S, S1) :-
    pairs_keys_values(Pairs, P, S),
    keysort(Pairs, Sorted),
    pairs_values(Sorted, S1).

values(Lits, Vs, Masks, S, Vals) :-
    copy_term(Vs-Lits, S-Ground),
    maplist(lmeasure, Ground, Vss),
    maplist(kept, Masks, Vss, Kss),
    append(Kss, Vals).

kept([], [], []).
kept([true|Ms], [V|Vs], [V|Ks]) :- kept(Ms, Vs, Ks).
kept([false|Ms], [_|Vs], Ks) :- kept(Ms, Vs, Ks).

emit(Id, Ts, N, Sub) :-
    sort(Sub, Support),
    atomic_list_concat(Support, '+', S),
    atom_concat('@', S, SupportText),
    ( N > 1 -> format(atom(Count), "*~d", [N]), Extra = [Count] ; Extra = [] ),
    append([[Id|Ts], Extra, [SupportText]], Fields),
    atomic_list_concat(Fields, '|', Line),
    format("~w~n", [Line]).

value_text(X, T) :- float(X), !, format(atom(T), "~6f", [X]).
value_text(X, T) :- integer(X), !, Y is float(X), format(atom(T), "~6f", [Y]).
value_text(X, X).

% --------------------------------------------------------------------------
%   Schema
% --------------------------------------------------------------------------

schema(p(Id, Lits, Vs, _, _, Auts, Names, Masks)) :-
    maplist([N=V]>>(V = '$VAR'(N)), Names),     % print with the file's names
    findall(Col, ( nth1(I, Lits, L), nth1(I, Masks, M), functor(L, P, _),
                   lcounterpart(P, Ns), nth1(J, Ns, N), nth1(J, M, true),
                   format(atom(Col), "~W.~w", [L, [numbervars(true)], N]) ),
            Cols),
    length(Auts, NA), length(Vs, NV),
    format(atom(B), "~W", [Lits, [numbervars(true)]]),
    atomic_list_concat(Cols, ', ', ColText),
    format("~w\t~w\tvariables ~w, automorphisms ~w\tvalues: ~w~n",
           [Id, B, NV, NA, ColText]).
