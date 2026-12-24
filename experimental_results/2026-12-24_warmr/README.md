# Warmr on the families benchmark (2026-12-24)

**Question.** Step 4 of the pattern-learning plan: broad generation of relational
patterns with a level-wise frequent query miner, faithful to the paper.
- What does Warmr find over the primitives?
- How much of it is redundant?
- Does it hold up as sound and complete?

The paper: L. Dehaspe and H. Toivonen, *Discovery of frequent Datalog patterns*,
Data Mining and Knowledge Discovery 3, 7–36, 1999. A copy is on H. Toivonen's Helsinki
page (cs.helsinki.fi/u/htoivone/pubs/dmkd99.pdf). The 1998 tech report CW 258 is on
Lirias.

## Method (`relational/warmr.py`)

- **The task (Definitions 1–2).** The key is `part(P)`; the user chose this on
  2026-12-24. Each part is one example, the paper's r_k, a Herbrand interpretation as in
  Claudien. frq(Q) is the number of parts in which `?- Q` has a solution. The minimum
  frequency is 10 parts, half a family.
- **The language (Wrmode).** Claudien's bias, so the two miners share one language:
  - typed variables (faces, edges);
  - constants `surface/side/convexity/curve`, at most one value per attribute and
    variable;
  - the relations `face_edge, adjacent, coaxial, parallel, ..., same_radius,
    smaller_radius, same_area, equal_length`.

  Queries are connected (one anchor `face(F0)` or `edge(E0)`). The limits are 5
  literals besides the anchor and 4 variables.
- **Disconnected queries** are left out of the search, not out of the answer. Their
  components share no variable, so a conjunction holds in exactly the intersection of
  its components' part sets, and the output gives those.
- **Generality** is θ-subsumption without object identity, as in the paper.
- **The algorithm (Algorithms 1–3).** Level-wise from the anchors. A level's candidates
  are the one-literal refinements of the previous level's frequent queries. Warmr-Gen
  (i) drops candidates more specific than an infrequent query. That only saves
  evaluations: such a candidate would be found infrequent anyway.
- **Query extensions (§3.3).** `A ⇒ B` with confidence frq(A,B)/frq(A) ≥ 0.9, A and
  A,B frequent and reduced.
- **Evaluation** is shared over 8 worker processes. Each worker holds every 8th part,
  so memory stays at that of one copy of the models. Forked workers had copied the
  models and pushed the machine into swap.

### A gap in the paper's step (ii), and the fix

Warmr-Gen (ii) drops a candidate "equivalent to some query in Q_{d+1} ∪ F". Under
θ-subsumption, that includes every non-reduced candidate, because it is equivalent to
a shorter query already found. For example, `?- parallel(F0,F1), parallel(F0,F2)` is
equivalent to `?- parallel(F0,F1)`.

But some reduced queries can only be reached through such a query. The triangle
`?- parallel(F0,F1), parallel(F0,F2), parallel(F1,F2)` is an example: every chain of
one-literal refinements to it passes through `parallel(F0,F1), parallel(F0,F2)`.

So `warmr.py` drops only alphabetic variants (same canonical form) during the search.
Non-reduced queries are refined like the others and only marked `reduced: false` in
the output. The paper states no completeness theorem; it says the step eliminates
"a potentially huge set of redundant solutions". As written, though, the step loses
frequent queries. On the verifier's sample (below), applying (ii) literally loses
exactly 7 of 1029 queries. All 7 are triangles of a symmetric relation, in 9–44 parts:

```prolog
?- parallel(F0, F1), parallel(F0, F2), parallel(F1, F2).
?- coaxial(F0, F1), coaxial(F0, F2), coaxial(F1, F2).
?- congruent(F0, F1), congruent(F0, F2), congruent(F1, F2).
?- same_area(...), same_radius(...), perpendicular(...), equal_length(...)   % the same shape
```

Cycles are the shape of rings and repeated features, so the gap matters for CAD.

## Verification (`relational/verify_warmr.py`)

The verifier is an independent brute force:
- every connected query of the language, as a subset of the literals over a variable
  pool, deduplicated up to variants;
- its own evaluator, canonical form and reduction (core).

It shares only the bias tables and the ground atoms with `warmr.py`. It checks:
- **soundness:** every reported query is frequent, with the right part set;
- **completeness:** every frequent query's core is reported, with the same part set;
- **minimality:** every query marked reduced is its own core.

| sample | queries | frequent | cores = reported reduced | unsound / missing / wrong freq / not reduced |
|---|---|---|---|---|
| 44 parts (2 per family), 2 literals, 3 variables, minfreq 5 | 277 | 165 | 153 | 0 / 0 / 0 / 0 |
| 44 parts, 3 literals, 3 variables, minfreq 5 | 3845 | 1173 | 1029 | 0 / 0 / 0 / 0 |
| same, with the literal step (ii) | | 1022 | | 7 missing (the triangles above) |

The parallel evaluation gives the same counts as the serial one: 1565/1391 at 3
literals and 3 variables, and 2647/2225 at 3 literals and 4 variables.

## Full run (`raw/`)

`raw/queries.json.gz` (6.9 MB; 270 MB unpacked) holds every frequent query with its
level, frequency, reduced flag, per-family counts and part set (a hex mask over
`parts`), plus the query extensions. `raw/report.md` is a readable summary.

| level | candidates | evaluated | frequent | reduced | distinct part sets (reduced) | s |
|---|---|---|---|---|---|---|
| 0 | 2 | 2 | 2 | 2 | 1 | 0 |
| 1 | 26 | 26 | 22 | 22 | 15 | 0.1 |
| 2 | 205 | 202 | 175 | 161 | 71 | 3 |
| 3 | 2662 | 2582 | 2448 | 2040 | 421 | 99 |
| 4 | 30283 | 28566 | 27828 | 22425 | 1411 | 1616 |
| 5 | 222862 | 214877 | 213741 | 174253 | 3068 | 5114 |

Totals:
- 244216 frequent queries, 198903 of them reduced;
- 673572 query extensions with confidence ≥ 0.9, 516308 of them with confidence 1;
- 1 h 54 min, peak 1.9 GB.

Most of level 4's time went into candidate generation: about 1 million candidates
were pruned by step (i), each needing its canonical form and generalizations.

## Findings

1. **The frequency threshold hardly prunes.** At level 5, 99.5% of the evaluated
   candidates are frequent. On parts with tens to hundreds of faces, almost every small
   configuration exists somewhere in at least 10 parts. Each level is 8–11× the one
   before, so 6 literals (~2M candidates) is out of reach in Python without a
   different evaluation strategy.
2. **Massive redundancy.** The 198903 reduced queries cover only 3069 distinct part
   sets. Typical members of one class differ by a literal that is implied in these
   data, e.g. `side(F0, convex)` vs `smaller_radius(F1, F0)` on a coaxial pair. The
   closed queries (one representative per part set, the usual condensed representation
   of frequent patterns) are a 65× smaller output with the same information about the
   parts.
3. **Presence patterns separate only some families.**

   | families | best query found in all 20 parts |
   |---|---|
   | bolt, collar, hinge, knob, l_bracket, pillow_block, profile, pulley | occurs in no other part |
   | hex_nut, lid | occurs in 8 other parts |
   | ribbed_plate | occurs in 10 other parts |
   | shaft | occurs in 20 other parts |
   | u_channel | occurs in 28 other parts |
   | flange, gear, pocket_plate, z_bracket | occurs in 47–90 other parts |
   | washer, hole_plate, housing, cam, tube | occurs in 118–151 other parts |

   "Has some configuration X" is too weak to tell these families apart.
   - Claudien's universal rules ("every concave cylinder is ...") say what *all*
     entities do, so they separate such families.
   - With the key on faces instead of parts, Warmr would count how many entities match,
     which presence ignores.

   Both are natural complements to this run.
4. **Query extensions with key = part are existential implications.** For example,
   "every part with a coaxial pair also has a convex cylinder somewhere". Three in four
   have confidence 1. They are weaker than Claudien's clauses, which hold for every
   substitution, and mostly follow from the representation.

## Closed queries and generators (`warmr.py`, `raw/closed.json`)

The reduced queries with the same part set form a class.
- A query is **closed** when no strictly more specific query of L has the same part
  set.
- It is a **generator** when no strictly more general query of L has the same part set.

Both are found without pairwise tests, which would have meant 421 million
θ-subsumption tests. Under θ-subsumption, a strict specialization within L is reached
by merging variables, then adding literals, and every query on the way stays within
L's limits. By monotonicity, all of them have the end point's part set.

So q is closed iff no chain of *immediate* specializations (a literal added, two
variables merged) leads to a frequent, non-equivalent query with q's part set. The
chain may pass through queries equivalent to q. Generators are the dual case:
- a literal dropped;
- a variable split in two, possibly keeping a copy of a literal, since a merge can
  collapse two literals into one.

The search's output holds every frequent query, so these are look-ups.

**Check against pairwise θ-subsumption within every class** (the verifier's matcher,
44-part sample):

| sample | classes | closed | generators | disagreements |
|---|---|---|---|---|
| 3 literals, 3 variables | 186 | 742 | 389 | 0 / 0 |
| 3 literals, 4 variables | 228 | 1175 | 589 | 0 / 0 |
| 4 literals, 4 variables | 558 | 8854 | 3191 | 0 / 0 |

The two fixes the check forced, both now in the code:
- splits must be able to duplicate a literal;
- the search must continue through equivalent intermediate queries.

**Full run:** 3069 classes, 104695 closed queries, 27938 generators (9 per class),
7 min (`--closed-from raw/queries.json.gz`).

## Selection: ranking by held-out discrimination and MDL (`relational/rank_patterns.py`, `selection/`)

Features are the 3069 classes and the label is the family. The protocol is 5-fold
stratified over parts (4 test parts per family per fold): scores are computed on the
training parts and evaluated on the test parts. This step is ours, not the paper's.
- **Information gain** of "the class holds" about the family.
- **MDL gain:** family labels coded with Krichevsky–Trofimov codes, without any pattern
  versus split by the pattern, plus L(Q). L(Q) is the bits to write the class's
  shortest query in the bias's grammar: literal count; per literal its predicate; per
  argument an earlier variable of its type, a new one, or a constant. A pattern scores
  only if it pays for its own length.
- **Greedy MDL set:** patterns are added one at a time while they lower the total code.
  The total is the labels coded per cell of the partition the chosen patterns induce,
  plus the patterns' code lengths. MDL decides the size.

**Held-out 1-NN accuracy (Jaccard over the chosen classes):**

| k | 1 | 5 | 10 | 20 | 50 | 100 | 200 | 500 | all 3069 |
|---|---|---|---|---|---|---|---|---|---|
| top-k by IG | 0.091 | 0.364 | 0.464 | 0.573 | 0.695 | 0.830 | 0.900 | 0.961 | 0.961 |
| top-k by MDL gain | 0.091 | 0.245 | 0.436 | 0.530 | 0.732 | 0.836 | 0.955 | 0.964 | 0.961 |
| random k | 0.090 | 0.320 | 0.521 | 0.706 | 0.819 | 0.887 | 0.935 | 0.961 | 0.961 |
| **greedy MDL set (6–7 patterns per fold)** | | | | | | | | | **0.814** (random sets of that size: 0.423) |

1. **Ranking patterns one at a time is worse than random for k ≤ 100.** The top
   classes all split the families roughly in half (IG close to 1 bit), and they split
   them the same way: near-copies of each other. The scores themselves are stable from
   training to test parts (Spearman 0.97); the problem is redundancy, not overfitting.
2. **The set-based MDL selection fixes that.** It keeps 6–7 patterns that together
   reach 81% held-out accuracy over 22 families, and stops by itself. On all parts, 7
   patterns compress the family labels from 2023 to 948 bits:

   ```prolog
   ?- adjacent(F0, F1, E0), curve(E0, circle), curve(E1, line), face_edge(F0, E1), side(F1, concave).
   ?- coaxial(F0, F1), equal_length(E0, E1), face_edge(F0, E0), face_edge(F0, E1), smaller_radius(F1, F0).
   ?- convexity(E0, concave), face_edge(F0, E0), same_area(F0, F1).
   ?- curve(E0, circle), equal_length(E0, E1), equal_length(E0, E2), equal_length(E1, E2).
   ?- coplanar(F0, F1).
   ?- congruent(F0, F1), parallel(F0, F2), side(F2, concave), surface(F0, plane).
   ?- adjacent(F0, F1, E0), side(F0, concave), side(F1, convex).
   ```

   The fourth query is a triangle (three circular edges of equal length), the shape the
   literal step (ii) would have lost.
3. **All 3069 classes together reach 96.1% held-out accuracy.** After about 500 classes
   the curve is flat.
4. **Per family**, the best one-vs-rest class (MDL on the training parts, with the
   direction also taken from the training parts). Results are held out:
   - **exact or nearly exact:** bolt, collar, l_bracket, pillow_block, pulley (20/20, 0
     false positives); hinge, knob (1); profile (4); hex_nut, lid (8);
   - **by an absence**, the Warmr counterpart of Claudien's constraints:
     - washer, tube, flange: `not ?- curve(E0, line)`, no straight edge;
     - housing, ribbed_plate: `not ?- curve(E0, circle)`, no circular edge;
     - hole_plate: `not ?- convexity(E0, concave)`;
     - z_bracket: `not ?- side(F0, convex)`.

     These single absences still admit 12–167 false positives;
   - **weak:** pocket_plate (8/20, via `surface(F0, torus)`), shaft (15/20, 32 false
     positives), gear (54 false positives), u_channel (28, shared with pillow_block).

Caveat: the classes and the frequency threshold were computed on all 440 parts. No
labels were used in that, but test parts did shape which classes exist.

## What this means for the plan

Warmr gives the broad generation step a complete, verified enumeration of frequent
patterns up to 5 literals. Condensed to 3069 classes and selected as a set by MDL, it
yields a handful of interpretable patterns that already separate most families.

Still open, and the subject of the planned brainstorm on refining and filtering the
pool:
- set-based selection beyond greedy MDL;
- using the patterns in the similarity measure;
- combining Warmr with Claudien;
- a run with the key on faces (counts per part);
- instance growth as a selection criterion (12-24). A pattern that chains an
  equivalence relation (`same_area`, `equal_length`, `congruent`, `coplanar`,
  `parallel`) over k variables has about c^k instances in a class of c equal
  entities: `w1602` (three equal-area faces next to a concave edge) has 103k
  instances in one gear, and `w196` (three circular edges of equal length) more
  than 427k in the largest NIST part (460 faces; enumeration still running
  after 5 min). How fast a pattern's instance count grows with part size is a
  property of every pattern, measurable from `relational/attach_measures.pl`'s
  counts, so it can penalise such patterns during filtering (in the spirit of
  an MDL cost for the instances) without a decision about any one pattern.

Not done: a run at 6 literals; the viewer view of queries on parts (highlighting the
faces of a match).

## Files

- `relational/warmr.py`: the miner. `python -m relational.warmr --max-lits 5
  --max-vars 4 --minfreq 10 --out DIR`.
- `relational/verify_warmr.py`: the verifier. `--literal-ii` runs the paper's step (ii)
  literally.
- `raw/`: the full run (`run.log`, `report.md`, `queries.json.gz`, `closed.json`,
  `closed.log`).
- `relational/rank_patterns.py`: the ranking. `python -m relational.rank_patterns --run
  raw`.
- `selection/`: `ranking.json` (every class with its scores on all parts) and
  `report.md`.
