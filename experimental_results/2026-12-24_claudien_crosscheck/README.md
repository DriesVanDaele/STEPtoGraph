# Cross-check of our Claudien against the DTAI implementation (2026-12-24)

`relational/claudien.py` is our own reimplementation of Claudien (De Raedt and Dehaspe
1997). Here it is compared, on the same problems, with the partial Claudien of the DTAI
group, `bitbucket.org/antondries/claudien`:
- commit 03194d8, Anton Dries, 2015–2018, Apache 2.0;
- built on ProbLog, about 1,600 lines of Python;
- comes with four toy problems: family, grandmother, n-queens and Bongard.

## Set-up

- **Their code:**
  - it was written for Python 2.7. Two `filter(...)` calls needed `list(...)` to run
    on Python 3.14 (`raw/theirs_py3.patch`); nothing else was changed;
  - it ran with ProbLog 2.3.0 from pip, in the `~/.venvs/popper` venv;
  - the clone itself is not kept in this repository.
- **Our code:** `scripts/crosscheck.py` reads their problem format and grounds each
  example with SWI-Prolog (background + facts). It then maps their modes onto
  `claudien.set_language`:
  - unary predicates become flags;
  - `p(+, c)` becomes a constant;
  - other predicates become relations;
  - a 0-ary predicate becomes a flag on every entity;
  - `\+` modes may occur in bodies, positive modes in heads.

  It runs `claudien.discover` the way Claudien itself works: confidence 1, a body absent
  from an example makes the clause vacuously true there, and distinct variables bind
  distinct objects (object identity, as theirs does).
- **Comparison:** clauses are compared by theta-subsumption under object identity.
  Each of their clauses is classed as found identically (same), implied by a more
  general clause of ours (implied), or not found (missing).
- **Run:**
  `PYTHONPATH=$PWD python experimental_results/2026-12-24_claudien_crosscheck/scripts/crosscheck.py PROBLEM.pl THEIRS.txt [--max-body N --max-vars N] --out raw/P.json`
- **Outputs:** `raw/<problem>.txt` (readable), `raw/<problem>.json`,
  `raw/<problem>.theirs*.txt` (their output).

## Results

| problem | theirs | same | implied | missing (why) | time, memory: theirs / ours |
|---|---|---|---|---|---|
| family (3 examples) | 4 | 3 | 0 | 1: disjunctive head | seconds / 0.1 s |
| grandmother (1) | 12 | 0 | 9 | 3: reflexive literal `parent(X, X)` | seconds / 0.7 s |
| n-queens (2), theirs stopped at length 5 | 72 | 4 | 10 | 46 reflexive, 8 longer than our limit, 4 ternary heads | > 15 min and 1.1 GB, interrupted (unlimited: 8.5 GB after 12 min, stopped) / 2 s, 30 MB |
| Bongard (392), theirs at length 4 | 32 | 21 | 0 | 4 disjunctive heads, 1 reflexive, 4 two values of a constant, 2 a variable in a constant position | 6 min, 1.1 GB / 3 s, 36 MB |

- **Every clause of theirs we miss comes from a language choice; none is an error.**
  Our language leaves out:
  - **disjunctive heads**, e.g. `is_mother(X) ; is_father(X) :- is_parent(X)`. This is
    the only real gap on the toy problems;
  - **heads with three or more arguments**, e.g. `gap_r(B, A, G) :- gap_r(A, B, G)`.
    Our heads are 2-place relations, plus `adjacent`;
  - **reflexive literals** `p(X, X)` (on purpose: in the CAD data they are noise);
  - **a constant position bound to a variable** (`config(X, Y)`), and **two values of
    one constant attribute** on the same entity. We treat constant attributes as
    functional, so the constraints theirs finds about them are known in advance.
- **The intended answers come back:**
  - **family:** both parent rules, and "no one is both mother and father";
  - **grandmother:** the definition `grandmother(X, Z) :- female(X), parent(X, Y), parent(Y, Z)`.
    Their run cannot reach it: their refinement never puts a literal on the first head
    variable in a body (their own TODO says "Fix initial refinement operator"). Their
    enumeration mode confirms this. They only reach it as an odd disjunction
    `grandmother(A1, A2) ; grandmother(A2, A4) :- ...`. All their other clauses are
    implied by our constraints;
  - **n-queens:** all three constraints the problem file names (rows, columns,
    diagonals), the diagonal in both orientations;
  - **Bongard:** the class rules (e.g. `pos :- in(X, Y), triangle(X), triangle(Y)`) and
    the structural constraints (nothing is in two things, nesting is one level deep,
    shapes exclude each other).
- **What we have that theirs cannot express:**
  - **existential heads**, e.g. `in(Oh1, O1), triangle(Oh1) :- config(O0, up), in(O0, O1)`;
  - **constraints that stand alone.** Their core fixes the head, so in grandmother
    every clause must conclude `grandmother`. We report "nobody has two fathers"
    directly.
- **Their n-queens data has a typo:** the second example's queens are `q(r(1), r(6))`,
  with columns written as rows. So only the first example constrains columns and
  diagonals. Both systems see the same data.
- **Speed:** ours is two to three orders of magnitude faster, because it works on
  precomputed ground models instead of querying ProbLog for each clause. Theirs keeps
  only the violating substitutions, the leaner idea; we take it up next.

## Fixes this check caused in our code

1. **Output changed between runs** (`claudien.py`). When two clauses were equivalent up
   to a symmetry, which one survived depended on Python's per-process string hashing.
   Candidates are now visited in sorted order. Three families were checked: the output
   is identical across runs, and equal to before up to that choice (e.g.
   `congruent(F0, Fh1)` vs `congruent(F1, Fh1)` for a body symmetric in F0 and F1).
   The 2026-12-23 Claudien runs (`../2026-12-23_claudien/raw*`) were made before this
   fix; they are correct, but a rerun may pick the other variable in such pairs.
2. **Subsumption under object identity.** With distinct objects, the subsumption check
   used for pruning must keep variables apart too. It does now. This only matters when
   `claudien.OI` is set; the default families runs are unaffected.
3. **Two bugs in the adapter's grounding, found because rules came out wrong.** The
   types' domains grew during enumeration, so facts about objects not yet in a domain
   were skipped. This gave `false :- gap_r(...)` on n-queens and a wrong
   `triangle(O1) :- in(O0, O1), triangle(O0)` on Bongard. Fixed: the arguments to bind
   are fixed before enumeration, and every predicate is also called with all arguments
   free.

`claudien.py` gained `set_language` (any types and predicates), `discover(...,
vacuous=True)` and the `OI` switch. The defaults leave the families runs unchanged
(checked on washer, l_bracket and housing).

## Next

- Keep only the violating substitutions (from theirs) and add their "no contribution"
  pruning: less memory and time on the families.
- Disjunctive heads, if the CAD data asks for them (e.g. "an edge is convex, concave
  or smooth" is known; "a hole ends blind or through" would be a learned one).

## Rerun 2026-12-24 (later): disjunctive heads, defined predicates

`claudien.py` changed to follow the paper more closely (see
`../2026-12-24_claudien_faithful/README.md`):
- disjunctive heads of up to 3 literals;
- `=` heads;
- "some related entity" as predicates defined in the background theory, instead of
  existential head variables.

The four problems were rerun with the same settings. `raw/<problem>.txt|json` now hold
this run.

| problem | theirs | same | implied | missing (why) |
|---|---|---|---|---|
| family | 4 | 4 | 0 | 0 |
| grandmother | 12 | 0 | 9 | 3: reflexive literal |
| n-queens (theirs at length 5) | 72 | 4 | 10 | 58: 46 reflexive, 8 longer than our limit, 4 ternary heads |
| Bongard (theirs at length 4) | 32 | 23 | 2 | 7: 1 reflexive, 2 a variable in a constant position, 4 two values of a constant |

- **Every disjunctive clause of theirs is now found:**
  - family: `is_mother ; is_father :- is_parent`;
  - Bongard: four disjunctions, among them `pos ; square(A2) :- in(A1, A2), config(A1, up)`.
- **All remaining misses are outside our language by design:**
  - reflexive literals;
  - heads with three arguments;
  - bodies longer than our limit;
  - constant attributes treated as functional.
- **The adapter had a filter bug, now removed.** A filter left over from the
  existential conjunction heads dropped every head that contained a 0-ary flag. That
  hid the Bongard disjunction with `pos` above.
- **The problems' head modes don't name the defined predicates (`ex_...`),** so they
  are never heads here. The "existential heads" point above no longer applies.
