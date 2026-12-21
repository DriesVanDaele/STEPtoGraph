# Canonical CAD representation: draft specification

Status: draft v0.1 (2026-12-20), for discussion. Sections marked **Open** are
undecided; section 10 collects them.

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

## 4. Pipeline

```
STEP file
 ├─ S0  parse (step2graph.pl): entity graph, classes, contexts, units, semantic links
 ├─ S1  read B-rep (OpenCascade STEP reader) + map shape <-> STEP instance id
 ├─ S2  canonicalise B-rep (merge same-domain faces/edges, recognise analytic
 │      geometry, drop parameter-space curves, convert units) + history
 ├─ S3  canonical frame and scale
 ├─ S4  L1 topology and geometry attributes
 ├─ S5  L2 reference geometry and relations
 ├─ S6  L3 appearance, annotations, product data (from S0, through provenance)
 └─ S7  canonical ordering and ids, serialisation
```

### 4.1 S0/S1: two readers, one provenance

The Prolog parser sees every entity, including what OpenCascade's reader
drops or flattens (classes, presentation links, `SHAPE_ASPECT` and PMI
links, product data). OpenCascade gives evaluated geometry. The STEP
reader's transfer process records which shape came from which STEP entity;
that map is the bridge between the two.

### 4.2 S2: canonicalisation

1. **Units** to mm and radians (global unit context).
2. **Analytic recognition.** B-spline surfaces and curves that equal a
   plane, cylinder, cone, sphere, torus, line, circle or ellipse within
   tolerance are replaced by that primitive (OpenCascade canonical
   recognition).
3. **Same-domain merging.** Adjacent faces on the same surface, and
   consecutive edges on the same curve, are merged (`UnifySameDomain`).
   **Merging rule:** two faces are merged only if they also agree on
   everything in L3 (style, layer, PMI, name). A face split on purpose,
   for example to give part of it another colour or a tolerance, stays
   split.
4. **Parameter-space curves** (pcurves) are dropped: they are a
   representation detail of the kernel, recomputable from the 3D geometry.
5. **History.** Every canonical face, edge and vertex records the original
   shapes, hence the STEP ids, it replaced (R7).

Healing (fixing gaps and tolerances) is **Open**: it improves robustness but
can change the model; v0 heals only what the merge requires.

### 4.3 S3: canonical frame and scale

* **Scale:** characteristic length `L = V^(1/3)` for solids, `L = A^(1/2)`
  for sheet-only parts (V volume, A area). Stored; scale-invariant values
  are divided by L.
* **Frame:** origin at the volume (or area) centroid; axes along the
  principal axes of inertia; signs fixed by the third moments. Stored as a
  transform from the file frame.
* **Ambiguity.** For symmetric parts (equal principal moments, vanishing
  third moments) the frame is not unique. The degeneracy is recorded, and
  the representation is designed so that **no core attribute depends on the
  frame**: frame-dependent values form a separate invariance class (5.4)
  that consumers may ignore.

## 5. Data model

A typed, attributed multigraph: `nodes`, `edges`, each with a `type`,
`attrs`, `aspects` and `prov` (STEP ids); plus `meta` (schema version,
configuration, tolerances used, frame, scale, warnings).

### 5.1 Layers

| Layer | Contents |
|---|---|
| L0 | Entity graph of the file (current `step2graph` output, canonically numbered). For provenance and for information not lifted into the other layers. |
| L1 | Canonical topology and geometry. |
| L2 | Reference geometry and geometric relations, derived from L1. |
| L3 | Appearance, annotations (PMI), material, properties, names, product data. |

### 5.2 Node types

| Type | Layer | Key attributes (invariance class, 5.4) |
|---|---|---|
| `Part` | L1 | volume, area (S); L; inertia ratios, bbox aspect ratios (I); counts per type, Euler characteristic, genus per body (I); frame, degeneracy flag |
| `Body` | L1 | kind (solid, sheet, wire) (I); volume, area (S); genus (I) |
| `Shell` | L1 | closed, outer/void (I) |
| `Face` | L1 | surface type (I); intrinsic parameters: radius, semi-angle, major/minor radius (S, and /L in I); area (S), area fraction (I); number of inner loops (I); curvature statistics (S/I); orientation agrees with surface normal (I); optional sampled points and normals (F, 5.4) |
| `Loop` | L1 | outer/inner (I) |
| `Coedge` | L1 | sense relative to its edge (I) |
| `Edge` | L1 | curve type (I); intrinsic parameters (S/I); length (S), relative length (I); closed (I); convexity: concave, convex, smooth, mixed (I); dihedral angle min/mean/max (I) |
| `Vertex` | L1 | valence (I); position (F) |
| `Axis` | L2 | direction and point (F); shared by all elements on this axis |
| `Plane` | L2 | normal and offset (F); shared by all coplanar faces |
| `Centre` | L2 | point (F); shared by concentric spheres, tori, circles |
| `Direction` | L2 | unit vector (F); shared by all parallel axes and plane normals |
| `Style` | L3 | colour, transparency, kind (surface/curve) |
| `Layer` | L3 | name |
| `Annotation` | L3 | PMI kind (dimension, tolerance, datum, datum system, surface finish, note), values (S), tolerance class |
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
| `relation` | L2 | Direction–Direction, Axis–Axis, Plane–Plane | perpendicular, parallel-offset distance, angle, symmetric-about (plane) |
| `styled`, `on_layer` | L3 | Face/Edge/Body→Style/Layer | |
| `annotates` | L3 | Annotation→Face/Edge (through `SHAPE_ASPECT`) | role (toleranced feature, datum feature) |
| `material`, `property` | L3 | Body/Part→Material/Property | |
| `describes` | L3 | Product→Part | |

**Relations by shared nodes.** Coaxiality, coplanarity, concentricity and
parallelism are expressed by linking elements to one shared `Axis`,
`Plane`, `Centre` or `Direction` node, not by pairwise edges. That is
linear in the number of faces instead of quadratic, and the shared nodes
are themselves meaningful: the axis of a bolt circle, a symmetry plane, the
main directions of a prismatic part. Explicit `relation` edges exist only
between the (few) reference nodes.

### 5.4 Invariance classes

| Class | Meaning | Examples |
|---|---|---|
| I | pose and scale invariant | types, counts, angles, convexity, ratios, values divided by L |
| S | pose invariant, in mm | radii, lengths, areas, distances |
| F | in the canonical frame | positions, directions, sample points |
| R | in the file frame (reconstructed from F and the stored transform) | not stored |

Default consumers use I and S; F only where the frame is not degenerate.

### 5.5 Aspects

Each element and attribute carries one or more aspect tags, the hook for
the set of similarity scores:

| Aspect | Informed by |
|---|---|
| `topology` | L1 structure, types, convexity |
| `geometry` | surface and curve types, curvature, samples |
| `dimensions` | S-class values |
| `relations` | L2 |
| `appearance` | Style, Layer |
| `annotations` | Annotation, Material, Property |
| `metadata` | Product, names |

## 6. Serialisation

JSON, one document per part: `{meta, nodes, edges}`, with nodes and edges in
canonical order (S7) and ids derived from that order. Large numeric arrays
(sampled points) go in a `.npz` file next to it, referenced by node id.
The schema is versioned; `meta` records the configuration and tolerances.

## 7. Canonical ordering (S7)

Determinism (R1) needs ids that do not depend on the file's numbering. v0:
colour refinement (WL) on L1 with invariant attributes as initial labels,
ties broken by F-class coordinates when the frame is unique, and by a
stable fallback otherwise. This is not a full graph canonisation; **Open**
whether that matters in practice.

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
* **Determinism:** two runs give byte-identical output.
* **Provenance:** every canonical element maps to existing STEP ids; every
  face of the original is covered.
* **Merging rule:** a part with one face split for a colour stays split.

## 10. Open questions

1. **Healing:** how much (if any) beyond what merging needs?
2. **Merging:** also merge tangent-continuous B-spline patches that form one
   smooth surface? (Exporters often split freeform surfaces arbitrarily;
   but their join may also be a design boundary.)
3. **Scale:** is `V^(1/3)` robust enough? Alternatives: RMS radius of the
   surface, bounding box diagonal. Small features hardly affect V; a thin
   plate's L is small relative to its extent.
4. **Symmetric parts:** besides flagging the degenerate frame, should the
   symmetry itself (planes, axes, order) be detected and stored in L2? It
   is intent, and detection is general (no part-specific rules).
5. **Geometry detail:** intrinsic parameters and curvature statistics only,
   or always sampled points and normals per face? Freeform faces need
   samples; analytic faces do not. Size trade-off.
6. **Relation tolerances:** relative to L, absolute, or both? They decide
   which faces count as coaxial or coplanar.
7. **PMI variety:** semantic PMI (machine-readable values) vs graphic PMI
   (only lines and text) differ by exporter; v0 links both but only
   semantic PMI gives values. Needs real AP242 files to settle.
8. **Other inputs:** sheet and wire bodies, non-manifold parts, files with
   only tessellated geometry (AP242), files with several unrelated solids.
9. **Canonical ordering:** is WL plus frame tie-breaking sufficient, or is
   full canonisation (e.g. nauty) needed?
10. **L0:** keep the entity graph in the representation, or only as
    provenance? Keeping it lets methods use what L1–L3 do not lift.
