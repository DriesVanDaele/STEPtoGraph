# Role counts: presence as structure, count as measurement (option D) — untrained screen

Question: does shaft's loss under "all relations as roles" come from role counts that grow with the design (number of steps) acting as structure (a pairing veto)?

Implementation: `deeplog_sim --role-encoding {count,presence,fraction}` (stored in the model; also in select_matcher / cross_validate).
- count (default, unchanged): log(1 + instances) as structure;
- presence (D): [instances > 0] as structure, log(1 + instances) as a measurement;
- fraction (B): instances / entities of the type in the part, as structure.

All numbers: untrained matcher (λ 0.5, σ 0.3), within-family ρ on the training parts (20 per family), roles = primitives/roles_no_eqlen.txt with --role-measures (min/median/max). Untrained only: a screen, not a result.

## 1. Encodings (screen.txt, screen.json)

| | description | count | presence | fraction |
|---|---|---|---|---|
| mean ρ (14 families) | 0.419 | 0.467 | 0.461 | 0.453 |
| shaft | 0.490 | 0.487 | 0.491 | 0.400 |

Presence does not recover shaft, and is mean-neutral (family trade-offs: + u_channel, profile, pulley; − lid, ribbed_plate, hinge). Fraction is worse.

## 2. What does hurt shaft (shaft_diag.txt)

| shaft, untrained | count+stats | presence+stats | count only | presence only |
|---|---|---|---|---|
| consecutive | 0.552 | 0.552 | 0.540 | 0.546 |
| between | 0.416 | 0.402 | 0.416 | 0.402 |
| parallel | 0.476 | 0.471 | 0.542 | 0.551 |
| consecutive + between | 0.425 | 0.426 | 0.414 | 0.402 |
| consecutive + parallel | 0.462 | 0.485 | 0.554 | 0.556 |

consecutive + parallel (presence), parallel's separation summary restricted to: min 0.542, median 0.481, max 0.484, min+max 0.482, all 0.485.

- **The counts are not the cause.** parallel hurts shaft only through its *median and maximum* separations; its count (either encoding) and its nearest separation are harmless.
- **between hurts in every encoding**, even as presence only.
- Common factor: quantities that are **global** along a direction (how far the farthest parallel face is, which planes lie on both sides) depend on the whole sequence of planes, i.e. on a shaft's number and lengths of steps; the **local** ones (consecutive, the nearest parallel face) do not.

## 3. Local-only variants across all families (global_screen_fixed.txt, global_screen.json)

| variant (presence) | mean ρ | shaft | biggest losses | biggest gains |
|---|---|---|---|---|
| all relations | 0.461 | 0.491 | | |
| without between | 0.462 | 0.461 | profile −0.04 | lid +0.04 |
| minima only (no median/max) | 0.456 | 0.490 | u_channel −0.10, pulley −0.04 | collar +0.04, hinge +0.04 |
| without between, minima only | 0.457 | 0.506 | u_channel −0.10 | collar, hinge, lid +0.04 |

Global quantities are what u_channel, pulley and profile use; local ones suit shaft, hinge, collar. Neither is better on the mean: the trade-off is family-specific again, as for single patterns (2026-12-26_matcher_select).
