# Claudien prototype: clausal discovery per family (2026-12-23)

Step 2 of the pattern-learning plan (`../../` memory: plan-pattern-learning). This is a
first mining method for the pattern pool; it is meant to be one of several.

## Method

- `relational/ground.pl`: per part, the true atoms of every predicate of the language bias,
  computed by the background knowledge (`relational/primitives.pl`); 2 s for all 440 parts.
  Any predicate, learned ones included, joins the bias by being grounded this way.
- `relational/claudien.py`: Claudien (De Raedt and Dehaspe 1997) over these ground models.
  Each part is one interpretation. A clause `Head :- Body` is valid in a part if at least
  95% of the body's substitutions satisfy the head (Claudien asks for all; since 2026-12-24 strict, see the end). Head-only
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

## Redundancy pruning (`relational/entail.py`)

A clause is dropped if the general rules, plus the simpler clauses of its own family
already kept, entail it. Entailment is checked with a bounded chase:
- freeze the body into facts;
- apply the rules to a fixpoint (existential heads fire only on matches touching the body);
- check the head.

Each clause gets 1 s; if that runs out, the clause is kept. Clauses go simplest first.
Run on its own with `--reduce-only`. On `raw/`, 2 min 48 s:
- the general rules went from 209 to 113;
- family clauses went from about 5300 to 1300, e.g. bolt 233 → 50, gear 213 → 44,
  pillow_block 615 → 93;
- 11 clauses ran out of time for collar and 15 for pillow_block, and were kept.

`raw/` holds the first bias, mined before the size relations and the reflexivity fix
(every relation now excludes `X = X`). The pruning was applied to it afterwards.

## Second run: size comparisons (`raw_sizes/`)

The bias gains `same_radius`, `smaller_radius`, `same_area`, `equal_length` (between
distinct entities, within tolerance). `smaller_radius` is asymmetric and is tried as
head both ways. Run time: 73 min in all. Mining took 36 min (knob 12 min, gear 8 min), the
cross-check 26 min, the pruning 13 min. Peak memory was 1.3 GB.

Mining memory: a body's substitutions are now computed only when it is evaluated, and
freed once its refinements are done. A body with more than 100,000 substitutions in one
part is skipped. That happened only for gear (44 bodies at levels 3 and 4: congruent
teeth). The first attempt kept every level's substitutions in memory and was stopped
when the machine ran low on memory.

- 7827 clauses (7252 rules, 575 constraints). 743 rules are general; 302 are left after
  pruning. Family clauses kept after pruning: 1117 in all.
- Distinctive clauses kept, first run → sizes: every family gains. The bracket gives
  how many of the new ones use a size relation.

| family | first | sizes | family | first | sizes |
|---|---|---|---|---|---|
| bolt | 36 | 37 (7) | lid | 31 | 35 (6) |
| cam | 34 | 45 (11) | pillow_block | 48 | 74 (27) |
| collar | 63 | 90 (33) | pocket_plate | 36 | 44 (9) |
| flange | 31 | 40 (17) | profile | 26 | 32 (6) |
| gear | 18 | 23 (6) | pulley | 55 | 100 (55) |
| hex_nut | 24 | 29 (5) | ribbed_plate | 12 | 14 (2) |
| hinge | 61 | 78 (22) | shaft | 25 | 39 (13) |
| hole_plate | 25 | 32 (6) | tube | 31 | 40 (13) |
| housing | 13 | 18 (5) | u_channel | 35 | 39 (5) |
| knob | 56 | 73 (21) | washer | 39 | 50 (11) |
| l_bracket | 23 | 27 (4) | z_bracket | 28 | 33 (5) |

- New design rules:
  - washer, tube: `smaller_radius(F0, Fh1), side(Fh1, convex) :- face(F0), side(F0, concave).`
    The bore is smaller than an outside cylinder.
  - shaft, washer: `coaxial(F0, F1) :- face(F0), smaller_radius(F0, F1).` (13 of 14 other
    families violate it.) All radii share one axis.
  - cam, profile: `false :- face(F0), same_radius(F0, F1).` There are no two faces of equal
    radius.
  - hole_plate: `false :- face(F0), side(F0, concave), smaller_radius(F1, F0).` (10/10)
    No hole has a smaller radius face anywhere: the holes are the smallest radii.
  - collar, hinge, knob, pillow_block, u_channel, z_bracket:
    `congruent(F0, F1) :- face(F0), same_radius(F0, F1).` Equal radius means the same
    feature repeated.
  - flange: `congruent(F1, Fh1), side(Fh1, concave) :- face(F0), same_radius(F0, F1).`
    Equal radii come from the bolt-hole circle.
  - pocket_plate: `same_area(F0, Fh1), side(Fh1, concave) :- face(F0), surface(F0, cylinder).`
    Every cylinder has a congruent twin: the corner radii of the pockets.
- The housing only gains a little (13 → 18). Its defining rule, constant wall thickness,
  is a distance between parallel planes, and that is still not in the bias.
- Some general rules are truths of the benchmark only. Example:
  `side(F1, convex) :- face(F0), coaxial(F0, F1), smaller_radius(F0, F1).`
  "the larger of two coaxial cylinders is convex" would fail on a counterbore. No family
  has one, so no family violates the rule. General rules need checking on other data
  (ABC, NIST) before they serve as background truths.

## Limits seen

1. **Redundancy.** Many clauses restate one another through implications in the
   background knowledge, e.g. `adjacent(F, G, E)` implies `face_edge(F, E)`, so most rules
   come in an adjacent version and a face_edge version. The 209 general rules can be used
   as known truths to prune such clauses: Claudien's own use of discovered regularities.
   Done since: see Redundancy pruning above.
2. **Numbers.** In the first run, the housing's constant wall thickness, equal hole radii
   and counts (n holes) were not expressible. Size comparisons were added in the second
   run (see above). Distances between faces and counts are still missing.
3. **Meaning of parallel/perpendicular across face types.** They compare orientations:
   a plane's normal, a cylinder's axis. So "a cylinder parallel to a plane" stands
   upright on it, as in `parallel(F0, F1) :- face(F0), adjacent(F0, F1, E0).` (flange).
   This is now documented in `primitives.pl`. A learner handles it correctly, but a
   reader needs the note.
4. **Distinctiveness is a first filter only.** It also rewards families for being simply
   cylindrical or simply prismatic. Discrimination on held-out families and MDL come with
   the filtering phase.

## Note added 2026-12-24

The cross-check against the DTAI Claudien (`../2026-12-24_claudien_crosscheck`) found
that `claudien.py` was not deterministic across runs. When a body is symmetric in two
variables, which of two equivalent clauses survived depended on Python's string hashing
(e.g. `congruent(F0, Fh1)` vs `congruent(F1, Fh1)`). The runs above predate the fix.
Their counts and content are right; a rerun may pick the other variable in such pairs.

## Decision 2026-12-24: strict validity only

The runs above used a confidence of 0.95: a rule counted as valid in a part when at
least 95% of the body's substitutions satisfied the head. The README called this
tolerance for "measurement noise". That was wrong: the geometry is exact, and numeric
tolerance is handled inside the primitives. Measured on six families (washer, shaft,
flange, hole_plate, housing, l_bracket):
- 32 of 2024 rules relied on the tolerance;
- their exceptions were systematic: the same count in the same subset of parts, i.e.
  design variants, plus one coincidence.

So the tolerance hid information. It also broke the soundness of several steps:
- passing a valid head on to refinements (a refinement can select the exceptions);
- most-general selection (an approximate rule can displace an exact one);
- the redundancy chase (approximate rules used as axioms).

`claudien.py` is now strictly valid only, as Claudien is, and the `--conf` option has
been removed. Claudien is one of several sources for the rule pool. Rules with
exceptions (near-misses, "rule except for variant X", Closed-World Specialisation
style `H :- B, not ab(X)`) are left to other miners, as possible future work. The
families runs will be redone strictly; `raw/` and `raw_sizes/` are the 0.95 runs.

The strict rerun, with disjunctive and `=` heads and defined existential heads, is in
`../2026-12-24_claudien_faithful` (19249 clauses; the design rules above survive).
