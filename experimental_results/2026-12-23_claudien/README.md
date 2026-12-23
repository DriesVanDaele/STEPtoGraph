# Claudien prototype: clausal discovery per family (2026-12-23)

Step 2 of the pattern-learning plan (`../../` memory: plan-pattern-learning). This is a
first mining method for the pattern pool; it is meant to be one of several.

## Method

- `relational/ground.pl`: per part, the true atoms of every predicate of the language bias,
  computed by the background knowledge (`relational/primitives.pl`); 2 s for all 440 parts.
  Any predicate, learned ones included, joins the bias by being grounded this way.
- `relational/claudien.py`: Claudien (De Raedt and Dehaspe 1997) over these ground models.
  Each part is one interpretation. A clause `Head :- Body` is valid in a part if at least
  95% of the body's substitutions satisfy the head (Claudien asks for all). Head-only
  variables (Fh1, Eh1) are existential.
  - Per family (20 parts): level-wise search from `face(F0)` and `edge(E0)`, adding one
    literal of the bias at a time. Bodies have up to 4 literals and 3 variables.
  - A body absent from some part is not refined. A body absent from every part (while its
    parents occur) gives a constraint `false :- Body`.
  - A valid head is not retried on refinements of its body.
  - At the end, only most-general clauses are kept (theta-subsumption, types included).
  - Cross-check: every family's clauses are evaluated on all 440 parts. A clause is
    *general* if no family violates it (a geometric or representational truth, or a blind
    spot). It is *distinctive* for its family if at least half the other families where
    its body occurs violate it.
- Bias:
  - constants: surface, side, convexity, curve;
  - relations: face_edge, adjacent, coaxial, parallel, perpendicular, coplanar,
    concentric, congruent, between distinct faces;
  - no numbers yet.

Run: `python -m relational.claudien --out experimental_results/2026-12-23_claudien/raw`.
It takes about 10 minutes of mining (gear and knob take the longest: many faces and
congruent pairs) plus 3.5 minutes of cross-check. Output: `raw/clauses.json` (every clause
with its status per family), `raw/report.md` (readable), `raw/run.log`.

## Results

- 2417 distinct clauses: 2192 rules and 225 constraints.
  - 209 rules are general. Examples: `parallel(F0, F1) :- coaxial(F0, F1)`; every
    cylinder has a circular edge; a cone is always next to and coaxial with a cylinder
    (the last is true of this benchmark, not of geometry).
  - 1265 clauses are distinctive for some family.
  - 1110 clauses are valid in more than one family.
- Design rules of the generator (`simbench/families/templates.py`) that come back:

| family | rule found | what it is |
|---|---|---|
| cam | `false :- face(F0), coaxial(F0, F1).` (15 of 21 others violate it) | the bore is eccentric |
| washer | `coaxial(F0, Fh1), side(Fh1, convex) :- face(F0), side(F0, concave).` (17/18) | the bore is concentric with the outside |
| collar | `coaxial(F0, F1) :- face(F0), congruent(F0, F1), surface(F0, cylinder).` (14/14) | the slit splits the ring into coaxial congruent pieces |
| hinge, pillow_block | `coaxial(F0, Fh1), side(Fh1, concave) :- face(F0), side(F0, convex).` | the knuckle / boss carries the pin hole / bore |
| ribbed_plate | `surface(F0, plane) :- face(F0).`, `perpendicular(F0, F1) :- face(F0), adjacent(F0, F1, E0).` (21/21) | all planes, all corners square |
| housing, ... | `false :- edge(E0), convexity(E0, smooth).` | no fillets |

## Limits seen

1. **Redundancy.** Many clauses restate one another through implications in the
   background knowledge, e.g. `adjacent(F, G, E)` implies `face_edge(F, E)`, so most rules
   come in an adjacent version and a face_edge version. The 209 general rules can be used
   as known truths to prune such clauses: Claudien's own use of discovered regularities.
   That is the next filtering step.
2. **Numbers.** Rules like the housing's constant wall thickness, equal hole radii and
   counts (n holes) are not expressible yet: only 3 clauses are distinctive for the
   housing. Comparisons of relative lengths are the next bias extension.
3. **Meaning of parallel/perpendicular across face types.** They compare orientations:
   a plane's normal, a cylinder's axis. So "a cylinder parallel to a plane" stands
   upright on it, as in `parallel(F0, F1) :- face(F0), adjacent(F0, F1, E0).` (flange).
   This is now documented in `primitives.pl`. A learner handles it correctly, but a
   reader needs the note.
4. **Distinctiveness is a first filter only.** It also rewards families for being simply
   cylindrical or simply prismatic. Discrimination on held-out families and MDL come with
   the filtering phase.
