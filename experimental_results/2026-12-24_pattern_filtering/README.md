# Pattern filtering, step 1: tautologies and simplification with the background (2026-12-24)

**Question.** The Warmr pool has 3069 classes of queries, each class grouping the
queries that hold in the same set of parts. Before any set selection, we want to remove
what is detectably useless or redundant, using no labels:
- tautologies: classes that hold in every part;
- contradictions: classes that hold in no part;
- literals implied by the background knowledge B and Claudien's general rules.

Each step is its own module, reading and writing one shared file format.

## Modules

- `relational/patternset.py`: the shared format. It is Warmr's `closed.json` plus a
  `steps` list, in which every module records its name, parameters and summary. It also
  parses and prints queries. `representative(class)` is the shortest generator.
- `relational/filter_tautologies.py`: drops classes with frequency 0 or n.
  `python -m relational.filter_tautologies IN OUT [--report R.md]`
- `relational/simplify_bk.py`: simplifies the closed queries of each class.
  `python -m relational.simplify_bk IN OUT [--max-closed 20] [--jobs 7] [--budget 1.0] [--report R.md]`
  - Theory: B (`claudien.background_theory()`) plus the 1801 general rules kept by the
    faithful Claudien run (`2026-12-24_claudien_faithful/raw/clauses.json`). 635 of these
    are usable as chase rules (`entail.axiom`).
  - *reduced*: a literal is dropped greedily if the rest of the query entails it with its
    variables fixed. The instances stay the same.
  - *core*: a literal is dropped if the rest entails the whole query existentially. The
    set of parts stays the same.
  - *explained*: a class is explained if every closed query it has follows from one of
    its generators.
  - The chase has a time budget of 1 s. If the chase runs out of time, nothing is
    concluded from it.
  - Fields added per class: `closed_checked`, `closed_reduced`, `closed_core`,
    `explained_closed`, `explained`.

## Why the representatives cannot change

- Warmr is complete, and a class is the set of all queries that hold in one part set.
- Claudien's general rules hold in every part, so B ∪ rules ⊨ (Q ↔ Q') implies that Q and
  Q' hold in the same parts. A simplified query Q' would therefore be in the same class
  already.
- The generators are the minimal queries of a class, so none of them can be simplified.
  `representatives_changed` checks this and is 0.
- Only closed (maximal) queries contain implied literals. Simplifying them keeps the pool
  the same size. It does two other things:
  1. The closed queries become readable.
  2. It separates two kinds of class:
     - *explained*: the whole closed query follows from the generators through geometry;
     - *not explained*: the closed query contains co-occurrence that only holds in these
       parts, such as "a congruent pair and also a convex edge".

## Results

Input: `2026-12-24_warmr/raw/closed.json`, with 3069 classes over 440 family parts.

| step | classes | note |
|---|---|---|
| as mined | 3069 | min frequency 10 → 0 contradictions |
| tautologies removed | 3068 | `?- adjacent(F0, F1, E0).` (440 parts, 238 queries) |
| simplify_bk | 3068 | annotates only |

Closed queries checked (at most 20 per class; 27394 in total):

| | closed queries shortened | literals |
|---|---|---|
| as mined | – | 136969 |
| reduced (same instances) | 6914 | 129661 (−5.3%) |
| core (same parts) | 9096 | 126796 (−7.4%) |

- **Explained:** 1713 of 3068 classes (56%), and 16383 of 27394 closed queries.
- **Representatives with a shorter core:** 0, as argued above.
- **Chases out of time:** 1069. "Explained" and the reductions are therefore lower
  bounds.
- **Run:** 4101 s with 7 workers, 330 MB peak (per worker). A cache of chases per class
  sped it up about 5× on a test of 140 classes, with identical results.

The most common implied literals are the ones you would expect:
- `face_edge` given `adjacent`;
- `same_area` given `congruent`;
- `curve(E, circle)` given a cylinder–plane adjacency;
- `parallel(F0, F1)` given two faces each parallel to a third.

Examples are in `2_simplify_bk.md`.

## What this means for the plan

- The low-hanging fruit removes almost nothing from the pool: 1 class. The data already
  had no contradictions, no complements and no duplicate part sets, because classes are
  defined by part set.
- The redundancy that remains is *near*-duplication. 2043 of the 3069 classes have a
  twin at Jaccard ≥ 0.95 over parts (474 at ≥ 0.99). Grouping those is the next
  label-free step that actually shrinks the pool. After it come the set-selection methods
  (submodular coverage, sparse Ising / L1 with stability selection), each evaluated in a
  common harness.
- The explained flag is a candidate selection feature. An explained class is a
  consequence of geometry plus a minimal pattern. A class that is not explained carries
  extra co-occurrence, which may be a family signature or chance.

## Files

- `1_tautologies.json.gz`, `1_tautologies.md`: the pool without the tautology.
- `2_simplify_bk.json.gz`, `2_simplify_bk.md`, `2_simplify_bk.log`: the annotated pool,
  the report with 15 examples, and the summary with timing.
