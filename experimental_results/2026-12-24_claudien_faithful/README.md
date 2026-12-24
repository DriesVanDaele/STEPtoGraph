# Claudien, faithful to the paper: soundness, completeness, θ-subsumption

**Question.** Our Claudien gained disjunctive heads and equality heads. Does it still
match the paper exactly? That means three things:
- the output is sound and complete with respect to the language bias and the data;
- generality is θ-subsumption;
- nothing outside the paper's setting is used.

(L. De Raedt and L. Dehaspe, *Clausal Discovery*, Machine Learning 26, 1997; local
copy `~/Downloads/A_1007361123060.pdf`.)

## What the paper already covers

- **Disjunctive heads.** A Dlab template allows `Min..Max: [...]` in the head. The
  paper's Example 2 has `male(X), female(X) ← gorilla(X)`.
- **Equality heads.** Section 5.1 finds functional dependencies with `=` in the head,
  e.g. `From1 = From2 <-- train(...), train(...), To1=To2, Min1=Min2`.
- **Soundness, completeness, maximal generality.** The search uses a refinement
  operator under θ-subsumption that is complete for the finite Dlab language
  (Def. 4–5). It prunes only clauses that a valid clause θ-subsumes. The output is a
  maximally general valid hypothesis (Property 6).

So disjunctive and equality heads are original Claudien, not an extension. In
particular, "we extended Claudien with embedded dependencies" would be a false claim.

## What changed in `relational/claudien.py`

1. **Existential heads became defined predicates.** Before, heads like
   `coaxial(F, Fh1), surface(Fh1, plane)` had a head variable `Fh1` that is not in the
   body and is read as existential (a tuple-generating dependency). That is outside
   clausal logic.

   Skolemising would not fix this either. In the paper, validity is truth in the
   Herbrand model M(B ∪ o), where `coaxial(a, f(a))` is false. And the Language
   Assumption excludes function symbols that the data don't contain.

   Now the background theory B has unary predicates generated from the bias before the
   search:
   ```prolog
   ex_coaxial(F) :- coaxial(F, G).
   ex_coaxial__surface_plane(F) :- coaxial(F, G), surface(G, plane).
   ```
   There are 137 of them, made by `make_defs()`: one per binary relation and argument
   place, with at most one constant on the other entity, plus `adjacent/3`. They are
   head-only. Every clause is range-restricted and is valid in M(B ∪ o), exactly as in
   the paper. B is fixed and finite, so no predicates are invented during the search.
2. **Generality is plain θ-subsumption**, types included. A disjunction's disjuncts
   must map into the other clause's head. The special rule "a head with a constant
   implies the head without it" is gone. That implication goes through B, so the
   redundancy step now handles it: B goes into the chase in both directions, and for an
   equal body the stronger head is kept first.
3. **The head language as Dlab templates.** The heads are:
   - one literal of any template;
   - a disjunction of up to 3 literals of attribute constants and relations (`OR_TEMPLATES`);
   - `X = Y`.

   The defined predicates are left out of disjunctions on purpose, as a language bias
   choice. With them, washer alone has 5,605 valid minimal disjunctions of two literals,
   and disjunctions of three ran 7 minutes and used 5.5 GB without finishing.
4. **Two completeness gaps closed (both older than this change):**
   - **Constraints below a partial body.** A body absent from some parts was not
     refined, so constraints below it were missed (a refinement absent from every
     part). Such bodies are now refined, constraints only. For constraints, presence
     per part is enough, so these bodies keep no substitutions: a depth-first search
     stops at the first solution.
   - **The substitution cap.** Bodies with more than 100,000 substitutions in one part
     were skipped (44 in gear). That is a resource cut, not part of the language.

     Without the cap, gear needed more memory than allowed. Now a body with many
     substitutions doesn't keep them; its refinements recompute them. The search is
     the same; memory is traded for time.
5. **Most-general selection uses full θ-subsumption.** Before, the head had to be
   identical. Now a clause with a subset of the disjuncts subsumes, so `a :- B`
   subsumes `a ; b :- B'`.
6. **The cross-check over all families uses the paper's test.** It asks whether Body,
   \+ Head has a solution, with a depth-first search that stops at the first violation.
   - It enumerates each combination of head-variable values once, and only checks that
     the rest of the body has some solution.
   - It plans the evaluation order per part: filters before joins.
   - Results are identical to the old full enumeration (0 of 12,000 tests differ), and
     it is 2.5× faster.

## Verification: `relational/verify_claudien.py`

The script enumerates a small language exhaustively and checks it directly on the
ground models. Its body enumeration, substitution search and θ-subsumption test are
all written independently of `claudien.py`. The languages:
- bodies of up to 3 literals with the type literal;
- 2 or 3 variables;
- every head of the bias;
- the defined predicates, evaluated from their definitions.

It checks:
- **sound:** every reported clause is valid;
- **complete:** every valid clause of the language is θ-subsumed by a reported one;
- **minimal:** no reported clause θ-subsumes another.

| family | variables | reported | valid clauses in the language | unsound | not covered | not minimal |
|---|---|---|---|---|---|---|
| washer | 2 | 186 | 1276 | 0 | 0 | 0 |
| housing | 2 | 86 | 518 | 0 | 0 | 0 |
| washer | 3 | 389 | 2963 | 0 | 0 | 0 |

The verifier catches deliberately planted errors. Each was planted in turn on washer
with 3 variables:

| planted error | what the verifier reports |
|---|---|
| disjunctions limited to 2 literals | 340 not covered |
| no equality heads | 5 not covered |
| no most-general selection | 4844 pairs of subsumed reported clauses |
| accept heads with one violation | 11 unsound |

Run it with `PYTHONPATH=$PWD python -m relational.verify_claudien --families washer,housing [--max-vars 3]`.

The 3-variable check on housing (before the defined predicates) also passed: 187
reported clauses, 1420 valid clauses in the language, about 16 minutes of brute force.

## Cross-check with the DTAI Claudien

See `../2026-12-24_claudien_crosscheck/README.md`, section "Rerun". Every disjunctive
clause of theirs is now found. Every remaining difference is a deliberate language
choice:
- no reflexive literals;
- no heads with three arguments;
- constant attributes treated as functional.

## What is ours, not the paper's

- **Rules need their body in every part** of the family. `vacuous=True` gives the
  paper's semantics, where a clause is true in a part that lacks its body.
- **The families benchmark around the search:** each family's clauses are evaluated on
  all families, then split into general truths and design rules.
- **The redundancy step** (`relational/entail.py`): a bounded chase with B and the kept
  rules. It is sound (it only removes entailed clauses) and incomplete.
- **The search order:** body first, with all heads of a body evaluated together. It
  searches the same space and gives the same output as the paper's clause-by-clause
  refinement, and the verifier checks that.
- **Speed:** 100–1000× faster than the DTAI implementation.

## Full run on the families benchmark

`raw/`: `clauses.json` (55 MB, every clause with its per-family status), `report.md`,
`run.log`. Body up to 4 literals and 3 variables, disjunctions up to 3 literals
(`OR_TEMPLATES`), EGDs, defined existential heads, strict validity.

**Cost.** 3.9 h in all, peak 3.9 GB:
- Mining took 66 min. Gear alone took 43 min (congruent teeth: its bodies have many
  substitutions, and since there is no cap any more, they are recomputed on demand).
  Knob took 11 min; every other family took under 2 min.
- The cross-check took 61 min (19249 clauses × 440 parts).
- Redundancy took 105 min. 48 general and 999 family tests ran out of their 1 s budget;
  those clauses are kept, so the pruning stays sound but is incomplete.

**Counts.** 19249 distinct clauses (the 0.95 run with size comparisons had 7827):

| head | all | general | general, kept | family, kept (summed) | of which distinctive |
|---|---|---|---|---|---|
| atom (incl. defined) | 7867 | 774 | 361 | 1707 | 921 |
| disjunction | 10715 | 1438 | 1438 | 14523 | 5240 |
| EGD (`=`) | 62 | 2 | 2 | 144 | 96 |
| constraint | 605 | 182 | – | 459 | 96 |

"Distinctive" means violated in at least half of the other families where the body
occurs. Disjunctions are 56% of the clauses. The chase removes few of them: an `or` head
is entailed only by a clause whose head is a subset of it.

Per family, kept / distinctive (rules + constraints):

| family | kept | dist. | family | kept | dist. |
|---|---|---|---|---|---|
| bolt | 289 | 157 | lid | 274 | 100 |
| cam | 272 | 141 | pillow_block | 1109 | 503 |
| collar | 1441 | 766 | pocket_plate | 1502 | 377 |
| flange | 1064 | 154 | profile | 241 | 129 |
| gear | 337 | 46 | pulley | 3069 | 914 |
| hex_nut | 421 | 257 | ribbed_plate | 37 | 11 |
| hinge | 1355 | 654 | shaft | 381 | 123 |
| hole_plate | 702 | 214 | tube | 548 | 195 |
| housing | 203 | 43 | u_channel | 377 | 186 |
| knob | 1782 | 819 | washer | 722 | 365 |
| l_bracket | 623 | 73 | z_bracket | 264 | 126 |

**The design rules of the 0.95 run survive strictly.** For example:
- `coaxial(F0, F1) :- face(F0), smaller_radius(F0, F1).` holds in shaft and washer and is
  violated by 13 families.
- `congruent(F0, F1) :- face(F0), same_radius(F0, F1).` holds in 7 families.
- `false :- face(F0), same_radius(F0, F1).` holds in cam and profile.
- "The bore is smaller than an outside cylinder" is now
  `ex_smaller_radius__side_convex(F0) :- face(F0), side(F0, concave).` (9 families). It
  is a defined head in B instead of a head with a free variable.

**New with disjunctions.** These are rules a Horn head cannot state:
- housing: `surface(F0, plane) ; surface(F1, plane) :- face(F0), adjacent(F0, F1, E0).`
  No two cylinders touch.
- cam: `surface(F0, cylinder) ; surface(F1, cylinder) :- face(F0), adjacent(F0, F1, E0).`
  Every edge touches the cam's cylinder.
- hex_nut: `side(F0, concave) ; surface(F0, plane) :- face(F0).` The only curved face is
  the bore.
- Among the general rules: `side(F0, concave) ; side(F0, convex) ; surface(F0, plane) :- face(F0).`
  This is a sanity check on the representation (a face is a plane or a cylinder).

**New with EGDs.** These are uniqueness statements. For example:
- `F1 = F2 :- face(F0), congruent(F0, F1), congruent(F0, F2).` holds in cam, collar,
  pillow_block, washer and z_bracket. A face is congruent to at most one other face.
- `E1 = E2 :- edge(E0), curve(E0, circle), equal_length(E0, E1), equal_length(E0, E2).`
  holds in bolt, collar, hex_nut and profile. A circular edge has at most one other
  edge of the same length.

**Caveats.**
- Volume: about 17000 kept family clauses, most of them disjunctions. Many are weak
  (three-literal heads that hold because of the families' face vocabulary). For use as
  features, they need ranking (e.g. distinctiveness, head length), not more pruning.
- As in the 0.95 run, some general rules are truths of this benchmark only. They need
  checking on other data before they serve as background truths.

