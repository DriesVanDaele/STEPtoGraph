:- module(step_classes,
          [ type_classes/2,          % ?Type, -Classes
            class_names/1,           % -Classes (all class names in the table)
            instance_classes/2,      % +Entity, -Classes
            entity_contexts/2,       % +Entities, -Assoc Id -> Context classes
            entity_annotations/2,    % +Entities, -Assoc Id -> annot(Classes, Context)
            dropped_ids/3,           % +Entities, +Options, -OrdSetOfIds
            annotations_dropped/3,   % +Annotations, +Options, -OrdSetOfIds
            unclassified_types/2     % +Entities, -Types
          ]).

/** <module> Classes of STEP entities, and filtering by class

The table entity_classes.csv (next to this file) assigns every entity type
a set of classes, e.g. CIRCLE -> [curve_geometry], DRAUGHTING_MODEL ->
[views, presentation, representation]. Complex instances get the union of
the classes of their components; unknown types get [unclassified].

The type alone does not tell what an instance is used for: a CARTESIAN_POINT
can be a vertex of the solid, the position of a camera or the anchor of an
annotation. So every instance also gets a *context*:

  * an instance with a non-geometric class (topology, presentation, product,
    ...) is its own context: its classes minus the geometric ones;
  * a geometric primitive (classes positioning, curve_geometry,
    surface_geometry) inherits the union of the contexts of the instances
    that reference it, transitively. A point under a vertex gets context
    [topology], a placement under a camera [views], one used by both gets
    both;
  * references from "assignment" entities (column propagates = no, e.g.
    STYLED_ITEM pointing at the solid it colours) do not pass a context on:
    they annotate their target rather than use it;
  * geometry that nothing passes a context to keeps its own classes.

Filtering (dropped_ids/3) with drop(Classes) removes an instance if one of
its classes is in Classes, or if its whole (non-empty) context is. So
drop([presentation]) removes the styling entities and geometry used only
for styling, but keeps geometry shared with the shape. keep(Classes) is
drop(all other classes).
*/

:- use_module(library(csv)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(library(pairs)).

:- dynamic type_row/3.                 % Type, Classes, Propagates

geometric_class(positioning).
geometric_class(curve_geometry).
geometric_class(surface_geometry).

load_entity_classes(File) :-
    retractall(type_row(_, _, _)),
    csv_read_file(File, [_Header|Rows], [convert(false), strip(true)]),
    forall(member(Row, Rows), assert_row(Row)).

assert_row(row(Type, ClassesAtom, _Source, Propagates)) :-
    split_string(ClassesAtom, "|", " ", Parts0),
    exclude(==(""), Parts0, Parts),
    maplist(atom_string, Classes0, Parts),
    sort(Classes0, Classes),
    assertz(type_row(Type, Classes, Propagates)).

:- prolog_load_context(directory, Dir),
   directory_file_path(Dir, 'entity_classes.csv', File),
   load_entity_classes(File).

%!  type_classes(?Type, -Classes) is nondet.

type_classes(Type, Classes) :-
    type_row(Type, Classes, _).

class_names(Classes) :-
    findall(C, (type_row(_, Cs, _), member(C, Cs)), Cs0),
    sort([unclassified|Cs0], Classes).

instance_types(entity(_, Name, _), [Name]).
instance_types(entity(_, Records), Names) :-
    maplist([entity(N, _), N]>>true, Records, Names).

%!  instance_classes(+Entity, -Classes) is det.

instance_classes(Entity, Classes) :-
    instance_types(Entity, Types),
    foldl(add_type_classes, Types, [], Classes).

add_type_classes(Type, C0, C) :-
    (   type_row(Type, Cs, _)
    ->  ord_union(C0, Cs, C)
    ;   ord_union(C0, [unclassified], C)
    ).

propagates(Entity) :-
    instance_types(Entity, Types),
    \+ ( member(T, Types), type_row(T, _, no) ).

unclassified_types(Entities, Types) :-
    findall(T, ( member(E, Entities), instance_types(E, Ts),
                 member(T, Ts), \+ type_row(T, _, _) ), Ts0),
    sort(Ts0, Types).

instance_refs(entity(_, _, Params), Refs) :-
    foldl(param_refs, Params, Refs0, []), sort(Refs0, Refs).
instance_refs(entity(_, Records), Refs) :-
    foldl([entity(_, Ps), R0, R]>>foldl(param_refs, Ps, R0, R), Records, Refs0, []),
    sort(Refs0, Refs).

param_refs(ref(N), [N|T], T) :- !.
param_refs(list(Ps), R, T) :- !, foldl(param_refs, Ps, R, T).
param_refs(typed(_, P), R, T) :- !, param_refs(P, R, T).
param_refs(_, T, T).

entity_id(entity(Id, _, _), Id).
entity_id(entity(Id, _), Id).

%!  entity_contexts(+Entities, -Contexts) is det.
%
%   Contexts maps every instance id to its context (an ordset of classes),
%   computed by propagating contexts from their owners down to geometry
%   until a fixpoint is reached (reference cycles are fine).

entity_contexts(Entities, Contexts) :-
    foldl(init_instance, Entities, Info, []),          % Id-info(Classes, Own, Refs, Prop)
    list_to_assoc(Info, InfoA),
    findall(Id-Own, member(Id-info(_, Own, _, _), Info), Ctx0),
    list_to_assoc(Ctx0, CtxA0),
    findall(Id, ( member(Id-info(_, Own, _, yes), Info), Own \== [] ), Queue),
    propagate(Queue, InfoA, CtxA0, CtxA),
    assoc_to_list(CtxA, Pairs),
    maplist(final_context(InfoA), Pairs, Final),
    list_to_assoc(Final, Contexts).

init_instance(E, [Id-info(Classes, Own, Refs, Prop)|T], T) :-
    entity_id(E, Id),
    instance_classes(E, Classes),
    exclude(geometric_class, Classes, Own),
    instance_refs(E, Refs),
    ( propagates(E) -> Prop = yes ; Prop = no ).

propagate([], _, Ctx, Ctx).
propagate([Id|Queue], InfoA, Ctx0, Ctx) :-
    get_assoc(Id, InfoA, info(_, _, Refs, _)),
    get_assoc(Id, Ctx0, Mine),
    foldl(push_context(InfoA, Mine), Refs, Ctx0-Queue, Ctx1-Queue1),
    propagate(Queue1, InfoA, Ctx1, Ctx).

push_context(InfoA, Mine, Ref, Ctx0-Q0, Ctx-Q) :-
    (   get_assoc(Ref, InfoA, info(_, [], _, Prop)),       % geometric child
        get_assoc(Ref, Ctx0, Old),
        ord_union(Old, Mine, New),
        New \== Old
    ->  put_assoc(Ref, Ctx0, New, Ctx),
        ( Prop == yes -> Q = [Ref|Q0] ; Q = Q0 )
    ;   Ctx = Ctx0, Q = Q0
    ).

final_context(InfoA, Id-Ctx0, Id-Ctx) :-
    (   Ctx0 == []
    ->  get_assoc(Id, InfoA, info(Classes, _, _, _)), Ctx = Classes
    ;   Ctx = Ctx0
    ).

%!  entity_annotations(+Entities, -Annotations) is det.
%
%   Annotations maps every instance id to annot(Classes, Context).

entity_annotations(Entities, Annotations) :-
    entity_contexts(Entities, Contexts),
    maplist(annotation(Contexts), Entities, Pairs),   % not a lambda: it would copy Contexts per call
    list_to_assoc(Pairs, Annotations).

annotation(Contexts, E, Id-annot(Cs, Ctx)) :-
    entity_id(E, Id),
    instance_classes(E, Cs),
    get_assoc(Id, Contexts, Ctx).

%!  dropped_ids(+Entities, +Options, -Dropped) is det.
%
%   Options: drop(Classes) and/or keep(Classes). Dropped is the ordset of
%   instance ids to remove.

dropped_ids(Entities, Options, Dropped) :-
    drop_set(Options, DropSet),
    (   DropSet == []
    ->  Dropped = []
    ;   entity_annotations(Entities, Ann),
        annotations_dropped(Ann, Options, Dropped)
    ).

%!  annotations_dropped(+Annotations, +Options, -Dropped) is det.
%
%   As dropped_ids/3, from annotations computed by entity_annotations/2.

annotations_dropped(Ann, Options, Dropped) :-
    drop_set(Options, DropSet),
    assoc_to_list(Ann, Pairs),
    include(is_dropped(DropSet), Pairs, DPairs),
    pairs_keys(DPairs, Dropped).

drop_set(Options, DropSet) :-
    ( memberchk(drop(D0), Options) -> sort(D0, D) ; D = [] ),
    (   memberchk(keep(K0), Options)
    ->  sort(K0, K), class_names(All), ord_subtract(All, K, NotKept)
    ;   NotKept = []
    ),
    ord_union(D, NotKept, DropSet).

is_dropped(DropSet, _-annot(Classes, Context)) :-
    (   ord_intersect(Classes, DropSet)
    ->  true
    ;   Context \== [], ord_subset(Context, DropSet)
    ).
