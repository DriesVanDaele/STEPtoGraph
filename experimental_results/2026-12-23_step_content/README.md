# What STEP files carry beyond the B-rep (2026-12-23)

## Question

Our similarity uses the B-rep (canonical faces, edges, relational patterns). STEP files can
carry much more: product names, colours, layers, validation properties, semantic PMI
(dimensions, geometric tolerances, datums tied to faces), PMI graphics, saved views. Before
designing anything on top of it: **what is actually in our data, and in what form?** The
goal is to show it to domain experts, who can judge which of it matters for similarity
(and whether a bespoke data set is needed).

## Setup

- `canon/content.py` (cadquery env) reads each file twice: as text (`canon/stepfile.py`:
  header, entity census by class from `entity_classes.csv`, values as written) and with
  OpenCascade's XDE reader (`STEPCAFControl_Reader`, colour / layer / name / props / GD&T /
  view modes on). Every face or edge an item refers to is mapped to our canonical id
  (XDE shape → STEP entity id through the reader's transfer map → canonical element whose
  `prov` lists that id), so the viewer can highlight it. Output: `<stem>.content.json` next
  to the canonical files.
- Corrections over XDE, from the text:
  - tolerance magnitudes, which XDE leaves at 0 in these files;
  - dimension values (for cross-checking);
  - PMI graphics from `TESSELLATED_CURVE_SET`s with their `REPOSITIONED_TESSELLATED_ITEM`
    placement, and `POLYLINE`s. XDE reads only part of these.
  - validation volumes and areas, converted through each measure's own unit. XDE converts
    units inconsistently: some inch files come out converted, others not.
- Viewer: new tab **STEP content**, filled from `viewer/data/content/` (`python -m
  viewer.build --content-only` refreshes it without the full rebuild). Hovering a row
  highlights the faces it refers to (a dimension's two sides in yellow and blue) and draws
  its annotation graphics in red. Toggles: all PMI graphics, file colours. Saved views:
  "look along". A census of entity classes and an overview table across collections are
  at the bottom.
- Collections: synthetic (56), families (440), ABC bank originals (166), NIST MBE PMI (32).

## Results

Files that have each item (`raw/overview.json`):

| item | synthetic (56) | families (440) | ABC bank (165 read) | NIST (32) |
|---|---|---|---|---|
| named product | 0 | 0 | 165 | 26 |
| colours | 0 | 0 | 165 (83 one colour, 82 with 2–8) | 29 |
| layers | 0 | 0 | 0 | 17 |
| validation properties | 0 | 0 | 0 | 16 |
| semantic PMI | 0 | 0 | 0 | 21 |
| PMI graphics | 0 | 0 | 0 | 21 |
| saved views | 0 | 0 | 1 | 15 |
| schema | AP214 | AP214 | AP214 (164), AP242 (1) | AP242 (16), AP203 (16) |

- **Our generated benchmarks carry geometry only** (written by OpenCascade). Measured on
  them, no method can gain from "the rest of STEP".
- **The ABC bank carries little extra.** Its files have product names ("Part 1", "Base",
  "2020X", ...) and per-face colours: one colour in 83 files, 2–8 in 82. Whether the
  colours mean anything (a designer's choice, or `ColorSegmentExtractor`, named in 75
  headers) is open. ABC's exporter left everything else out.
- The families and ABC canonical files predate provenance tracking, so their items are
  counted but not tied to faces (`faces_mapped: false`). Re-extracting them would fix this.
  An earlier version of this README said "76 ABC files, one colour each": that count only
  included colours tied to faces.
- **NIST is the only collection with rich content:**
  - 572 dimensions, 328 geometric tolerances and 754 datum entries (repeated per
    tolerance; a handful of names per part);
  - 1216 of 1654 PMI items are tied to canonical faces or edges;
  - tolerance kinds: position 136, surface profile 109, perpendicularity 35, flatness 18,
    parallelism 12, and a few each of runout, cylindricity, symmetry and others;
  - dimension kinds: diameter 128, linear distance 50, radius 39, thickness 13, curve
    length 10, and others;
  - 266 drawn-only dimensions: tied to faces, with the value only in the drawing.
  - Per file: `nist_per_file.md`.

### The validation properties found a problem in our canonical representation

Validation properties are the sender's own volume and area, stated so that a receiver can
check its reading. On NIST, the stated volume matches our canonical volume to about 1e-6
for most files. The exceptions:

| file | canonical / stated volume | cause |
|---|---|---|
| stc_08 ap242-e3 | 0.771 | geometry outside the solid (1 face) |
| ctc_02 ap242-e2 | 0.965 | geometry outside the solid (2 faces) |
| ctc_02 rc | 1.016 | idem (1 face) |
| ctc_05 rd | 1.011 | idem (1 face) |
| ftc_07 ap242-e2 | 1.0002 | idem (2 faces) |
| ctc_04 ap242-e1 | 0.99993 | idem (1 face) |
| stc_09 ap242-e3 | 16385 | **the file's error**: an in³ value labelled mm³ (25.4³ = 16387) |

`raw/nist_geometry_outside_solids.txt` lists 12 NIST files with faces outside their
(single) solid. These are probably supplemental or construction geometry, such as reference
planes. `canon/extract.py` kept them:

- as faces of the canonical graph, so they take part in the similarity;
- in the volume, centre and scale `L` (`VolumeProperties` of the whole compound, where
  open faces add signed contributions).

Taking the solid alone reproduces the stated volume exactly: stc_08 503592.2 mm³ vs
503592.18 stated. The ABC bank is not affected: its files with faces or edges outside
solids have no solid at all (sheet models).

**Fixed (2026-12-23, `canon/extract.py` `solids_only`):** when a shape has solids, only the
solids are read. What lay outside is recorded in `meta.outside_solids` and in the reading
stage of the pipeline log, which the viewer shows.

- 26 of 32 NIST files had such elements, mostly wireframe edges (up to 310, in ftc_09),
  and 12 had faces.
- After re-extraction every stated volume matches the canonical volume within 2e-5, except
  stc_09 (the file's own error).
- NIST benchmark before → after (`raw/nist_after_fix_*.log`):

| label | method | before mAP | after mAP |
|---|---|---|---|
| geometry | types-canon | 0.820 | 0.884 |
| geometry | wl3-canon | 0.865 | 0.938 |
| geometry | rel-log | 0.969 | 0.969 |
| geometry | match_best (s0–s2) | 0.969 | 0.969 |
| case | rel-log | 0.835 | 0.854 |
| case | match_best (s0–s2) | 0.890 | 0.872 |
| case | chamfer-norm | 0.907 | 0.963 |

The graph-label methods gain the most: they counted the stray elements. Patterns and the
match are unchanged on geometry: edges without faces formed no patterns. On the case label (which separates stc and ftc cases that share a geometry), the changes
are noise, not effects of the fix: see
[2026-12-23_nist_case_label](../2026-12-23_nist_case_label/README.md). The match's 0.890 was
a tie decided at 1e-12 (0.872 before and after, with ties counted), and chamfer's 0.963 is
its luckiest sampling seed (0.870–0.963 over 5 seeds).

## Observations / questions for domain experts

- Which of this would an engineer use to judge "the same part" or "a similar part"?
  For example:
  - the same tolerance scheme (datum reference frame A|B|C, position tolerances on hole
    patterns);
  - the same critical dimensions;
  - material, colours, layer names.
- Should two parts with identical geometry but different tolerancing count as the same
  part (NIST: AP203 vs AP242 exports of one test case)?
- Semantic PMI is tied to faces. It could become relations in our pattern language, such
  as `toleranced(F, position, 0.03, [a, b, c])` and `datum(F, a)`, so that the match could
  pair tolerances like it pairs holes. That needs data with PMI at scale, which none of our
  current sets has: hence a bespoke data set if the experts find it relevant.
- Validation properties are useful as a reading check (above). They catch both our errors
  and the file's.

## Reproduce

```
# per collection (cadquery env), writes <stem>.content.json next to the canonical files
python -m canon.content --tree data/nist_pmi/NIST-PMI-STEP-Files --canon-tree data/nist_pmi/canon --jobs 3
python -m canon.content --tree simbench/families/models --canon-tree simbench/families/canon
python -m canon.content --tree simbench/synthetic/models --canon-tree simbench/synthetic/canon
python -m canon.content --tree simbench/bank/originals --canon-tree simbench/bank/canon/originals
# viewer (smartem env)
python -m viewer.build --content-only
# geometry outside solids (cadquery env)
python experimental_results/2026-12-23_step_content/scripts/geometry_outside_solids.py data/nist_pmi/NIST-PMI-STEP-Files/*.stp
```
