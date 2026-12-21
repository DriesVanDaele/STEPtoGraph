# Canonical CAD representation: draft specification

Status: v1.0 (2026-12-21). All open questions of the drafts are decided;
section 10 lists the decisions and the checks still to run on data.
History: v0.1 first draft; v0.2 requirements of a logic-based consumer
(R11–R13, 5.6, 6.2); v0.3–v0.11 decisions on the open questions; v1.0
consistency pass.

## 1. Purpose

A representation of a CAD model, built from a STEP file alone, that

* removes the choices an *exporter* made (instance ids and order, how faces
  are split, whether a cylinder is written as a B-spline, units, pose),
* keeps the choices the *designer* made (shape, dimensions, how surfaces
  meet, relations between them, appearance, annotations, product data),
* and keeps more than the boundary representation: where B-rep learners
  (UV-Net, BRepNet) see faces and edges only, this representation links
  them to the relations, appearance, annotations and product context that a
  STEP file can carry.

It is the input of a *set* of similarity scores (topology, geometry,
dimensions, relations, appearance, annotations, metadata), combined by a
prior weighting or by weights learned from data. How those scores are
computed is not part of this specification; the representation must make
each of them possible.

## 2. Scope

* **v0: one part.** A part is one product definition with one shape
  representation, possibly with several bodies (solids, sheets, wires).
* **Later: assemblies.** Section 8 reserves the types; v0 must not make
  choices that prevent them.
* **Not included: feature recognition** (holes, fillets, pockets). The
  representation must be generated from the file with no user input and no
  rule set whose coverage depends on the kind of part. Methods may learn
  feature-like patterns from it.
* **Not included: similarity scores and their weighting.**

## 3. Requirements

| | Requirement |
|---|---|
| R1 | **Automatic and deterministic.** Only input: the STEP file (plus a versioned configuration of tolerances). The same file always gives the same output. |
| R2 | **Exporter invariant.** Files that describe the same design differently (renumbered, reordered, split faces, B-spline stand-ins, other units, other pose or scale) give the same representation, up to declared tolerances. |
| R3 | **Faithful.** Designer choices are kept, including those that look like exporter choices but carry meaning (see 4.2, merging rule). |
| R4 | **Pose and scale factored out by default, but recoverable.** Every value is stored with its invariance class (5.4); the canonical frame and scale are stored, so raw values can be reconstructed. |
| R5 | **Aspects.** Every element and attribute is tagged with the similarity aspect(s) it informs (5.5), so a score can extract its sub-representation. |
| R6 | **Layered and switchable.** Layers (5.1) can be left out, like the entity classes of `entity_classes.csv`, to measure their effect. |
| R7 | **Provenance.** Every element lists the STEP instance ids it comes from, so a match can be explained by pointing at faces, tolerances or names in the original file. |
| R8 | **Exact values.** Numbers are stored as numbers, in mm and radians; discretisation (e.g. WL bins) and encoding are a consumer's choice. |
| R9 | **Declarative derivation.** Each layer is produced by inspectable rules or tables, as the classes and features are now, with versioned parameters. |
| R10 | **Assembly ready.** Part subgraphs can be shared by several occurrences without change (section 8). |
| R11 | **Queryable as logic.** The representation is also written as Prolog facts (6.2), so relational patterns can be queried on it directly, without a translation step. |
| R12 | **One element, one fact.** Every element and every relation instance is stored exactly once, under a fixed storage convention (5.6). Duplicates would inflate any count of matches or derivations: the score would measure how the file is written, not the part. |
| R13 | **Ambiguity is marked, not hidden.** Where the canonicaliser had to decide near a threshold (degenerate frame, nearly coaxial axes, a merge close to its tolerance), the element is tagged, so a consumer can decide how far to trust it. |

## 4. Pipeline

```
STEP file
 ├─ S0  parse (step2graph.pl): entity graph, classes, contexts, units, semantic links
 ├─ S1  read B-rep (OpenCascade STEP reader) + map shape <-> STEP instance id
 ├─ S2  canonicalise B-rep (heal, convert units, recognise analytic geometry,
 │      merge same-domain faces/edges, drop parameter-space curves) + history
 ├─ S3  scale and provisional canonical frame
 ├─ S4  L1 topology and geometry attributes
 ├─ S5  L2 reference geometry, relations, symmetry; final frame
 ├─ S6  L3 appearance, annotations, product data (from S0, through provenance)
 └─ S7  canonical ordering and ids, serialisation
```

### 4.1 S0/S1: two readers, one provenance

The Prolog parser sees every entity, including what OpenCascade's reader
drops or flattens (classes, presentation links, `SHAPE_ASPECT` and PMI
links, product data). OpenCascade gives evaluated geometry. The STEP
reader's transfer process records which shape came from which STEP entity;
that map is the bridge between the two. Files with tessellated geometry
only take the path of 5.8.

### 4.2 S2: canonicalisation

0. **Healing** (levels and policy below).
1. **Units** to mm and radians (global unit context).
2. **Analytic recognition.** B-spline surfaces and curves that equal a
   plane, cylinder, cone, sphere, torus, line, circle or ellipse within
   ε (5.3) are replaced by that primitive (OpenCascade canonical
   recognition).
3. **Same-domain merging.** Adjacent faces on the same surface, and
   consecutive edges on the same curve, are merged (`UnifySameDomain`).
   **Merging rule:** two faces are merged only if they also agree on
   everything in L3 (style, layer, PMI, name). A face split on purpose,
   for example to give part of it another colour or a tolerance, stays
   split.
   **Distinct surfaces are never merged** (decided 2026-12-21). Freeform
   surfaces split into several B-spline patches by an exporter stay
   separate faces; they are grouped non-destructively in L2 instead
   (`SmoothRegion`, 5.2). Merging across tangent (G1) edges would be wrong
   in any case: every fillet and blend meets its neighbours tangentially.
4. **Parameter-space curves** (pcurves) are dropped: they are a
   representation detail of the kernel, recomputable from the 3D geometry.
5. **History.** Every canonical face, edge and vertex records the original
   shapes, hence the STEP ids, it replaced (R7).

**Healing** (decided 2026-12-21). Healing repairs defects in the B-rep, so
that the later stages get a valid, closed, consistently oriented solid. It
runs first (step 0), in levels:

| Level | What | Changes topology? |
|---|---|---|
| 0 | Check only (`BRepCheck_Analyzer`): record defects | no |
| 1 | Repair the representation: face and loop orientations, missing or inconsistent pcurves, tolerance updates | no |
| 2 | Close gaps: sew open shells, close slits between edges and faces | joins edges and faces |
| 3 | Simplify: remove tiny edges and sliver faces | removes elements |

* **Default: level 2.** All levels are supported and selected in the
  configuration (R1, R9). Level 3 is never applied by default.
* **Tolerance from the file.** Gaps are closed up to the modelling
  precision the file itself declares (`UNCERTAINTY_MEASURE_WITH_UNIT` in
  its geometric context), never further. A configured fallback applies when
  the file declares none; `meta` records which was used.
* **The reader's own repair is configured, not implicit.** OpenCascade's
  STEP reader runs a repair sequence during transfer by default; the
  pipeline sets that sequence explicitly to match the chosen level, so no
  repair happens outside this policy.
* **Every change is recorded.** Each repair is logged with its level, kind
  (e.g. `reoriented`, `sewn`, `gap_closed(Size)`, `edge_removed(Length)`),
  the elements before and after, and their STEP ids. Touched elements carry
  a `healed` attribute pointing at the log entry, and an R13 ambiguity tag
  where the repair came close to the tolerance. The log goes in `meta`, so
  an inspection tool can highlight every repaired face or edge.
* **Defects found are kept as data** (level 0 runs always): the number and
  kind of defects is information about the file's origin, available to a
  metadata score.

### 4.3 S3: canonical frame and scale

* **Scale** (decided 2026-12-21): characteristic length L = **radius of
  gyration**, the RMS distance of the material from its centroid,
  `L = sqrt((I1 + I2 + I3) / (2V))` with I1–I3 the principal moments of
  inertia and V the volume. It needs no frame, moves only in proportion to
  the volume of a feature added or removed, and follows a part's extent
  rather than its thickness (a 100×100×2 mm plate gets L ≈ 41 mm, against
  27 mm for `V^(1/3)`). It is weighted by volume for solids, by area for
  sheets and by length for wires, using the highest-dimensional body kind
  in the part. Scale-invariant (I-class) values are divided by L.
  Alternatives are stored as `Part` attributes so a consumer can
  renormalise S-class values with another measure: `V^(1/3)` (V volume),
  `A^(1/2)` (A total surface area), oriented bounding-box diagonal,
  maximum diameter. Where a value has a natural local reference (hole
  radius against plate thickness, hole radius against bolt-circle radius),
  consumers should prefer that ratio over division by L.
* **Frame:** origin at the volume (or area) centroid; axes along the
  principal axes of inertia; signs fixed by the third moments. Stored as a
  transform from the file frame. S3 computes it provisionally; S5 finalises
  it after symmetry detection.
* **Ambiguity.** For symmetric parts (equal principal moments, vanishing
  third moments) the inertia frame is not unique. The representation is
  designed so that **no core attribute depends on the frame**:
  frame-dependent values form a separate invariance class (5.4) that
  consumers may ignore.
* **Symmetry** (S5). When the inertia is degenerate and the part has
  symmetry elements (5.3), the frame is aligned to them. The remaining ambiguity is then harmless: every frame the
  symmetry allows gives the same part. The degeneracy flag is kept only for
  *accidental* degeneracy (equal moments without a matching symmetry).

## 5. Data model

A typed, attributed multigraph: `nodes`, `edges`, each with a `type`,
`attrs`, `aspects` and `prov` (STEP ids); plus `meta` (schema version,
configuration, tolerances used, frame, scale, warnings).

### 5.1 Layers

| Layer | Contents |
|---|---|
| L0 | **Residual** entity graph: the STEP instances that no L1–L3 element accounts for (by provenance), canonically numbered and linked to the canonical elements they refer to or are referred from. Aspect `file`. |
| L1 | Canonical topology and geometry. |
| L2 | Reference geometry and geometric relations, derived from L1. |
| L3 | Appearance, annotations (PMI), material, properties, names, product data. |

**L0 is residual** (decided 2026-12-21). The full entity graph is two
orders of magnitude larger than L1–L3, mostly redundant with them, and
exporter dependent by definition (it violates R2); provenance already links
every canonical element to its STEP ids. So only the residual is stored,
which keeps exactly the information not lifted. `meta` holds a **coverage
report**: the fraction of instances covered by provenance and residual
counts per entity class, which also shows what the representation fails to
capture. The full entity graph (current `step2graph` JSON) is optional,
referenced from `meta`, not embedded. Aspect `file` is off by default for
scores, so exporter artefacts enter a score only deliberately.

### 5.2 Node types

| Type | Layer | Key attributes (invariance class, 5.4) |
|---|---|---|
| `Part` | L1 | volume, area (S); L = radius of gyration, plus alternative scales `V^(1/3)`, `A^(1/2)`, oriented-box diagonal, maximum diameter (S); inertia ratios, bbox aspect ratios (I); counts per type, Euler characteristic, genus per body (I); frame, degeneracy flag (accidental degeneracy only); symmetry group type (C_n, D_n, mirror only, none) and chiral yes/no (I) |
| `Body` | L1 | kind (solid, sheet, wire, point) (I); volume (solids only), area (S); genus (I); geometry exact or tessellated |
| `Shell` | L1 | closed, outer/void (I) |
| `Face` | L1 | surface type (I); intrinsic parameters: radius, semi-angle, major/minor radius (S, and /L in I); area (S), area fraction (I); face moments: eigenvalues of the face's second-moment tensor (S, and /L² in I); number of inner loops (I); area-weighted principal-curvature statistics (S); shape-index histogram (I); curvedness × L statistics (I); normal spread (I); orientation agrees with surface normal (I); optional samples in the sidecar (5.7) |
| `Loop` | L1 | outer/inner (I) |
| `Coedge` | L1 | sense relative to its edge (I) |
| `Edge` | L1 | curve type (I); intrinsic parameters (S/I); length (S), relative length (I); curvature statistics (S, and ×L in I); closed (I); convexity: concave, convex, smooth, mixed, `free` (boundary of a sheet: one face) (I); continuity across the edge: C0 (crease), G1 (tangent), G2 (curvature continuous) (I); dihedral angle min/mean/max (I); `non_manifold` tag where more than two faces meet |
| `Vertex` | L1 | valence (I); position (F) |
| `Axis` | L2 | direction and point (F); shared by all elements on this axis. Role `rotation` for a symmetry axis: order n (I), coverage (I) |
| `Plane` | L2 | normal and offset (F); shared by all coplanar faces. Role `mirror` for a symmetry plane: coverage (I) |
| `Centre` | L2 | point (F); shared by concentric spheres, tori, circles |
| `Direction` | L2 | unit vector (F); shared by all parallel axes and plane normals |
| `SmoothRegion` | L2 | a maximal set of faces joined by G2 edges whose L3 attributes agree; area (S), area fraction (I), number of faces (I). A kernel's split of one freeform surface becomes one region; a constant-radius fillet (G1 only) does not join its neighbours. Consumers choose face level (faithful) or region level (exporter invariant). Over-groups deliberate G2 boundaries (Class-A styling), but the faces remain available |
| `Style` | L3 | colour, transparency, kind (surface/curve) |
| `Layer` | L3 | name |
| `Annotation` | L3 | form: semantic or graphic; PMI kind (dimension, geometric tolerance, datum, datum system, surface finish, note) (I); nominal values and tolerances (S); tolerance type (I); ISO 286 IT grade (I); text (graphic) |
| `Material` | L3 | name, density |
| `Property` | L3 | name, value, unit (mass, volume, ...) |
| `Product` | L3 | id, name, description, version (strings; aspect metadata) |

### 5.3 Edge types

| Type | Layer | Between | Attributes |
|---|---|---|---|
| `contains` | L1 | Part→Body→Shell→Face→Loop→Coedge | order where meaningful |
| `uses` | L1 | Coedge→Edge, Edge→Vertex (start, end) | role |
| `next`, `mate` | L1 | Coedge→Coedge | (BRepNet's coedge structure) |
| `adjacent` | L1 | Face–Face, shortcut through a shared Edge | convexity, dihedral angle, shared length (I/S) |
| `on` | L2 | Face/Edge→Axis, Face→Plane, Face/Edge→Centre, Axis/Plane→Direction | distance or angle where useful (S/I) |
| `in_region` | L2 | Face→SmoothRegion | |
| `breaks` | L2 | Face→symmetry Plane/Axis | the face has no image under this partial symmetry |
| `contact`, `overlap` | L2 | Body–Body | overlap volume fraction (I) |
| `congruent_to` | L2 | Body–Body | rigid motion (F); bodies equal up to that motion |
| `relation` | L2 | Direction–Direction, Axis–Axis, Plane–Plane | perpendicular, parallel-offset distance, angle, symmetric-about (plane) |
| `styled`, `on_layer` | L3 | Face/Edge/Body→Style/Layer | |
| `annotates` | L3 | Annotation→Face/Edge (through `SHAPE_ASPECT`) | role (toleranced feature, datum feature) |
| `datum_ref` | L3 | Annotation (datum system)→Annotation (datum) | order: primary, secondary, tertiary |
| `presents` | L3 | graphic Annotation→semantic Annotation | |
| `material`, `property` | L3 | Body/Part→Material/Property | |
| `describes` | L3 | Product→Part | |

**Relations by shared nodes.** Coaxiality, coplanarity, concentricity and
parallelism are expressed by linking elements to one shared `Axis`,
`Plane`, `Centre` or `Direction` node, not by pairwise edges. That is
linear in the number of faces instead of quadratic, and the shared nodes
are themselves meaningful: the axis of a bolt circle, a symmetry plane, the
main directions of a prismatic part. Explicit `relation` edges exist only
between the (few) reference nodes.

**Relation tolerances** (decided 2026-12-21). Shared nodes capture
*intended exact* relations. In the file these differ only by numerical
noise (typically 10⁻⁶–10⁻³ mm), far below real design differences
(typically ≥ 0.01 mm); the tolerance sits in that gap. Tolerances relative
to L are wrong here (2 mm on a 2 m part would merge holes 1 mm apart), and
not needed for scale invariance: exact relations stay exact under scaling.

* **One positional tolerance ε (mm)**: the file's declared precision
  (`UNCERTAINTY_MEASURE_WITH_UNIT`), the same source as healing (4.2), with
  a configured fallback.
* **Angular tolerances derive from ε**: two elements count as parallel if
  their angle is below ε/ℓ, ℓ the shorter of their extents.
* **ε must lie in the gap**: if it exceeds a fraction (default 1/10) of the
  shortest edge, it is reduced to that, and `meta` records it.
* **Near misses are marked (R13)**: every decision records its margin
  (distance / ε); margins between 1 and 100 get `near_tolerance`. `meta`
  records the observed gap per file.
* **No chaining**: clusters are formed in canonical order with diameter at
  most ε; a wider cluster is split and tagged.
* **Approximate relations** ("nearly coaxial") are not stored; consumers
  derive them from the raw member values (5.4) with their own tolerances.

**Symmetry elements** (decided 2026-12-21). Mirror planes and rotation
axes are detected geometrically, with no part-specific rules (section 2):
candidates come from the inertia axes through the centroid and from L2
(shared axes through the centroid, planes halfway between matching faces);
a candidate is kept if applying the motion to the L2 reference data maps
faces onto faces of the same type and dimensions, within tolerance.

* Only **generators** are stored: one axis of order 40 for a 40-tooth gear,
  not 40 rotations.
* **Partial symmetry** is stored with its **coverage**, the fraction of the
  surface area mapped onto itself, if it reaches a configurable threshold
  (default 0.8). Faces that break the symmetry are linked to the element
  (`breaks` edges), so a match can be explained as "mirror-symmetric except
  these two holes".
* A part with a mirror plane, an inversion or a rotation-reflection is its
  own mirror image (`chiral = no`). For chiral parts, the oriented coedge
  structure (`next` follows each loop in its orientation about the outward
  normal) distinguishes a part from its mirror image, and canonisation
  (section 7) keeps that distinction. No separate handedness attribute.
* Repeated features covering little of the part (a bolt circle in an
  asymmetric plate) fall below the threshold; they belong to the relational
  pattern layer, not to the representation.

### 5.4 Invariance classes

| Class | Meaning | Examples |
|---|---|---|
| I | pose and scale invariant | types, counts, angles, convexity, ratios, values divided by L |
| S | pose invariant, in mm | radii, lengths, areas, distances |
| F | in the canonical frame | positions, directions, sample points |
| R | in the file frame (reconstructed from F and the stored transform) | not stored |

Default consumers use I and S; F only where the frame is not degenerate.

**Raw values next to shared nodes.** A shared reference node (`Axis`,
`Plane`, `Centre`, `Direction`) fixes one tolerance: the one used to decide
which elements share it. The members keep their own exact values (each
face's own axis, normal and offset, F class), so a consumer can apply a
different tolerance, for example a pattern that needs a stricter or looser
angle check.

### 5.5 Aspects

Each element and attribute carries one or more aspect tags, the hook for
the set of similarity scores:

| Aspect | Informed by |
|---|---|
| `topology` | L1 structure, types, convexity |
| `geometry` | surface and curve types, curvature, samples |
| `dimensions` | S-class values |
| `relations` | L2, including symmetry |
| `appearance` | Style, Layer |
| `annotations` | Annotation, Material, Property |
| `metadata` | Product, names, healing defects, PMI status |
| `construction` | wire and point bodies (5.8) |
| `file` | residual L0 (5.1); off by default |

### 5.6 Storage conventions (R12)

* **Ids** are derived from the canonical order (section 7), never from
  STEP instance ids (those appear only in `prov`). Two exports of the same
  part therefore give the same ids and the same facts.
* **Symmetric relations** (`adjacent`, `mate`, `contact`, `overlap`,
  `congruent_to`, and `relation` kinds such as parallel or perpendicular)
  are stored once, as an unordered pair with the smaller id first (for
  `congruent_to`, the motion maps the first onto the second). **Directed
  relations** (`contains`, `uses`, `next`, `on`, `in_region`, `breaks`,
  `annotates`, `datum_ref`, `presents`) are stored once, in their own
  direction.
* **No derived duplicates.** A relation that follows from shared nodes (two
  faces on one `Axis` are coaxial) is not stored again as a pairwise edge.
* **Ambiguity tags** (R13) are attributes of the element: `ambiguous` with
  the reason (`frame_degenerate`, `near_tolerance(Kind, Margin)`,
  `healed(LogEntry)`, `approximate` for tessellated geometry).

### 5.7 Geometry detail (decided 2026-12-21)

**Core descriptors depend on neither parametrisation nor pose.** Raw UV
grids depend on the parametrisation the exporter chose (a cylinder's grid
starts at its arbitrary seam; reparametrising or inserting knots changes
the grid but not the surface; a split face gets two grids), and B-spline
control nets change under knot insertion. Neither is in the core; control
nets stay reachable through L0. Instead every face and edge carries the
descriptors of 5.2: face moments, area-weighted curvature statistics, the
shape-index histogram (Koenderink: −1 cup … 0 saddle … +1 cap,
scale-free), curvedness, normal spread. They are integrals over the
surface, hence deterministic, exact for analytic faces and informative for
freeform ones. The core never depends on samples (R8).

**Optional samples** go in the `.npz` sidecar, selected in the
configuration:

* **Area-uniform samples** (point, normal, principal curvatures): per-face
  budget proportional to area with a minimum; random seed derived from the
  canonical face id, so output is deterministic. Parametrisation
  independent; positions are F class.
* **Region samples:** each `SmoothRegion` is also sampled as a whole, so a
  freeform surface split by the exporter gives the same sample
  distribution as the unsplit surface.
* **UV grids** (UV-Net style: points, normals, trimming mask), off by
  default; only for running UV-Net as a baseline on this representation.
  Marked as parametrisation dependent.

### 5.8 Other inputs (decided 2026-12-21)

Three rules cover every input kind: represent what is there, with its kind;
leave out what is not there (absent, never a default such as 0); record the
input's nature in `meta`. A score then decides whether two parts are
comparable on an aspect.

* **Sheet bodies.** Healing level 2 first tries to sew them into solids.
  What stays open is a `Body` of kind `sheet`: L area-weighted (4.3),
  volume attributes absent, boundary edges with one face get convexity
  `free` instead of a dihedral angle.
* **Wire bodies and points** (sketch curves, centre lines, reference
  points): `Body` of kind `wire` or `point`, tagged with the aspect
  `construction`, so a score can include or ignore them.
* **Several solids in one part.** Each is a `Body`; part attributes
  aggregate; L2 shared nodes relate them as usual. Bodies touching or
  overlapping are linked by `contact` or `overlap` (with overlap volume
  fraction). Bodies equal up to a rigid motion (detected by comparing
  their canonical subgraphs) are linked by `congruent_to` with the motion:
  the same idea as part reuse in assemblies (section 8).
* **Non-manifold geometry.** `mate` exists only for manifold edges;
  non-manifold edges and vertices are tagged `non_manifold`, and their
  coedges are reachable through the `Edge` node. Never silently dropped.
* **Tessellated-only geometry** (AP242). No surface reconstruction (it is
  heuristic). Faces come from the file's triangulated faces (AP242 often
  stores one per original face: `ftc_08` has 273 triangulated faces against
  270 B-rep faces), adjacency from shared mesh edges; mesh-based
  descriptors (area, face moments, approximate curvature and shape index)
  are computed; surface type `unknown`; values tagged approximate (R13);
  `meta` records `geometry: tessellated`.
* **B-rep plus tessellation** in one file: the B-rep is authoritative; the
  tessellation is presentation.

### 5.9 Annotations (PMI) (decided 2026-12-21; low priority)

* **Semantic PMI** becomes `Annotation` nodes, one per characteristic,
  with `annotates` edges to the canonical faces (through `SHAPE_ASPECT`)
  and datum systems as ordered `datum_ref` edges. The IT grade makes
  precision comparable between parts of different sizes.
* **Graphic PMI** is kept uninterpreted: an `Annotation` of form
  `graphic`, linked to faces where the file links it, with any text string
  the file contains. Parsing that text is heuristic and stays out of the
  core. When graphic and semantic PMI are linked (`presents`), the semantic
  form is authoritative and the graphic one counts as presentation
  (aspect `appearance`).
* **Absence is not information.** `meta` records the PMI status (`none`,
  `graphic`, `semantic`, `both`); missing PMI usually means the exporter
  wrote none, not that the part has no tolerances.
* Test data: section 9.

## 6. Serialisation

### 6.1 JSON

JSON, one document per part: `{meta, nodes, edges}`, with nodes and edges in
canonical order (S7) and ids derived from that order. Large numeric arrays
(sampled points) go in a `.npz` file next to it, referenced by node id.
The schema is versioned; `meta` records the configuration and tolerances.

### 6.2 Prolog facts (R11)

The same content, one fact per node, attribute and edge, in canonical order;
generated from the JSON so the two cannot disagree. Sketch:

```prolog
meta(schema, '1.0').  meta(epsilon_mm, 1.0e-3).  meta(scale_L, 41.3).
node(f7, face).        attr(f7, surface, cylinder).   attr(f7, sense, reversed).
attr(f7, radius, 2.07).          % S class, mm
attr(f7, radius_rel, 0.05).      % I class, /L
node(a3, axis).        edge(on, f7, a3).   edge(on, a3, d1).
node(d1, direction).   attr(d1, vector, v(0,0,1)).    % F class
edge(adjacent, f7, f9, [convexity(concave), dihedral(1.5708)]).
prov(f7, [1043, 1051]).          % STEP instance ids
aspect(f7, [topology, geometry]).
```

Samples stay in the `.npz` file and are not written as facts. Aspect and
layer filters (R5, R6) apply to the facts as well, so a score can load only
its sub-representation.

The meta record also carries the canonicaliser version and every tolerance
used: scores are only comparable between parts canonicalised with the same
settings.

## 7. Canonical ordering (S7)

Decided 2026-12-21. A canonical order makes exporter invariance checkable
by diff (R1, R2), makes order-based decisions deterministic (5.3, 5.6),
gives exact duplicate detection, and finds congruent bodies (5.8). WL with
frame tie-breaking is not enough: both fail on symmetric parts (WL cannot
separate symmetric faces, and there the frame is ambiguous).

* **Full canonisation** of L1+L2 with a graph canonisation tool (bliss
  through `python-igraph`, or nauty through `pynauty`): refinement, then
  individualisation of tied nodes and search for a canonical result.
* **Colours** are discrete: node type, discrete attributes (surface type,
  convexity, kind) and **value classes**: real values clustered within ε
  (as for relations, 5.3), classes numbered in sorted value order. No
  fixed bins, so a colour never depends on noise near a bin edge. Edge
  types are encoded by subdividing each edge with a coloured node.
* **L3 and L0** are ordered afterwards, by their links to the ordered
  L1/L2 nodes, then by their own attributes and strings.
* **Canonical hash** in `meta`: equal hash means identical representation
  (not necessarily the same physical part; only as exporter invariant as
  the canonicalisation before it). Used for duplicate detection.
* **Automorphism group** (a by-product) stored as generators: every
  geometric symmetry (5.3) must appear among them (a consistency check);
  automorphisms without a geometric counterpart mark parts that are
  combinatorially but not geometrically symmetric.

## 8. Assemblies (reserved)

* `Assembly` and `Occurrence` nodes; an occurrence instantiates a `Part`
  with a placement (F-class transform). Several occurrences share one Part
  subgraph (reuse is information: R10).
* L2 relations across parts (coaxial bolt holes, contacting planes) through
  shared reference nodes in the assembly frame.
* Product structure comes from the entity graph (class `assembly`).

## 9. Validation

* **Exporter invariance:** the variants of `simbench` (renumbered, without
  presentation) and of the synthetic `representation` group (moved, scaled,
  B-spline, split faces) must give identical L1–L2, up to tolerance.
* **Freeform splits:** a synthetic lofted freeform face, exported once
  whole and once split at an interior knot, must give the same
  `SmoothRegion` structure (faces differ, regions agree). To be added to
  the synthetic `representation` group.
* **Determinism:** two runs give byte-identical output.
* **Provenance:** every canonical element maps to existing STEP ids; every
  face of the original is covered. The coverage report (5.1) lists what
  stays residual.
* **Canonical form:** exporter variants of one part get the same canonical
  hash; every detected geometric symmetry appears among the automorphisms
  (section 7).
* **Merging rule:** a part with one face split for a colour stays split.
* **Storage conventions:** no element or relation instance occurs twice
  (R12); the facts of 6.2 and the JSON agree.
* **Supports the intended patterns.** On the canonical output of the
  synthetic models, simple relational queries must succeed: the holes of
  `hole_pattern` share one `Direction` and lie on one circle around an
  `Axis` (`circle6`), or on one line (`line6`); the `gear` teeth repeat
  around one `Axis`. These are tests of the representation, not features
  stored in it (section 2).
* **PMI** (NIST MBE PMI test models, `data/nist_pmi/`, usable without
  restrictions, acknowledgement requested): 11 test parts (CTC 1–5,
  FTC 6–11; STC 6–10 are simplified-PMI versions of FTC 6–10) as
  geometry only (AP203), with graphic PMI (AP203) and with semantic PMI
  (AP242 editions 1–3), from different CAD systems. Checks: every semantic
  PMI target exists after canonicalisation; L1–L2 agree between the
  geometry-only and PMI versions of a part (exporter invariance on real
  CAD output; e.g. `ftc_08` has 270 faces in one export and 247 in
  another); a coaxiality tolerance coincides with a shared `Axis`.
  `ftc_08` also exists with tessellated geometry only (5.8).
* **Handedness kept.** `bracket/base` and `bracket/mirrored` agree on every
  I- and S-class value (a mirror preserves distances and angles), yet they
  are different parts. Their canonical forms must differ, through the
  oriented coedge structure (5.3). A consumer that ignores orientation
  will confuse them; the representation must not.

## 10. Decisions and checks to run

All decided on 2026-12-21.

| # | Question | Decision | Where |
|---|---|---|---|
| 1 | Healing | levels 0–3, default 2; tolerance from the file's declared precision; reader repair configured explicitly; every change logged and highlighted | 4.2 |
| 2 | Merging freeform patches | distinct surfaces never merged; per-edge continuity C0/G1/G2; `SmoothRegion` over G2 edges | 4.2, 5.2 |
| 3 | Scale | radius of gyration; alternatives stored; local ratios preferred | 4.3 |
| 4 | Symmetry | generators in L2 with coverage; partial symmetry ≥ 0.8 with breaking faces; chirality derived; frame aligned to symmetry | 4.3, 5.3 |
| 5 | Geometry detail | parametrisation- and pose-free descriptors in the core; area-uniform and region samples optional; UV grids only for baselines | 5.7 |
| 6 | Relation tolerances | one absolute ε from the file; angles from ε/ℓ; ε kept below the smallest feature; near misses tagged; no chaining | 5.3 |
| 7 | PMI (low priority) | semantic PMI as annotation nodes; graphic PMI uninterpreted; PMI status in `meta` | 5.9 |
| 8 | Other inputs | represent what is there with its kind; never fill defaults; record the input's nature | 5.8 |
| 9 | Canonical ordering | full canonisation (bliss/nauty) with value-class colours; canonical hash; automorphisms | 7 |
| 10 | L0 | residual only, with coverage report; full graph optional by reference; aspect `file` off by default | 5.1 |
| 11 | Handedness | oriented coedge structure, kept by canonisation; no separate attribute | 5.3, 7 |

**Checks to run once the pipeline exists:**

* Scale: across the synthetic edit families (`spike_count`, `box_family`,
  `edge_finish`, `bumps`), the radius of gyration should move least of
  the candidate measures for small edits.
* Tolerances: log-scale histograms of pairwise axis distances and angles
  (bank, synthetic, NIST) should show a clear gap between noise and design
  values.
* Healing: count defects per kind (level 0) on bank, synthetic and NIST
  files, with and without the reader's built-in repair.
* Class table: add the ~40 AP242 entity types of the NIST files that
  `entity_classes.csv` lacks (mostly PMI and annotation types).

**Left to scoring, not to the representation:** whether a mirror image
counts as similar; approximate relations ("nearly coaxial"); how to compare
parts whose input kinds differ (sheet vs solid); the weighting of aspects.
