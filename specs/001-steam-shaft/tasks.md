# Tasks: Steam Shaft (001-steam-shaft)

**Input**: Design documents from `/specs/001-steam-shaft/`
**Prerequisites**: plan.md ✅, spec.md ✅, research summary (in plan.md) ✅, data-model.md ✅

**Tests**: Acceptance probes explicitly required by spec (SC-001…SC-006) — included.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: parallelizable (different files, no dependencies)
- **[Story]**: user story this task belongs to

## Phase 1: Setup (shared)

- [ ] T001 [P] Create `scripts/world/shaft_painter.gd` skeleton: deterministic painter node with named constants (TILE=16, room table, gap/arc constants from plan §Research 3), terrain-building helpers (floor/wall/cap/face per DESIGN.md), and a build-time self-audit that logs walkable_ratio, corridor widths, ledge max, gap margins — logging outside bands = push_error.
- [ ] T002 Create `scenes/world/steam_shaft.tscn`: root Node2D named SteamShaft, child TileMapLayer with the project's brick tileset, child Node2D "Actors", player scene instanced at Spawn_ShaftEntry, side-scroll camera profile hookup (same pattern as phase12_accept.tscn), pressure gauge autoload behavior verified present.

## Phase 2: Foundational (blocking)

- [ ] T003 Painter: implement the R1–R7 room chain per data-model room table — geometry only (floors, walls, ceilings, climb ledges ≤77px, corridors 3–5 tiles, landings 2–3 tiles, sealed bottom landing). No hazards yet.
- [ ] T004 [P] Painter: wall props (pipes, gauges, lanterns at walls) against solid cells only — props never float; cap+face rendering pass so no raw tile edges show.

## Phase 3: US1 — Climb the shaft top-to-bottom (P1) 🎯 MVP

**Goal**: A completable traversal wing exercising jump feel + Boost.

- [ ] T005 [US1] Place the Boost gap (R2→R3): width authored between arcs per data-model constraint; add the in-scene resonance refill source before the gap (FR-010) at a reachable-without-boost cell; assert margins in painter audit (gap×0.9 > single arc; gap < boost arc×0.9).
- [ ] T006 [US1] Thread the vent-hazard climb (R3→R4): stock steam_vent instances at climb ledges with per-instance idle_sec phase offsets (no wall-of-death), spike strips on rhythm lines; every vent/spike participates in route timing (Zero unused-actor rule).
- [ ] T007 [US1] Wire traversal verification: extend painter self-audit to assert full-route reachability (ledge chain + gap + hazard timing windows) and log SC-002 margins as numbers.
- [ ] T008 [US1] Probe `tests/shaft_traversal_probe.gd`: scripted input traversal R1→bottom landing; metrics: run completion, gap margins measured from physics (not constants), hazard-death source log, 0 unintended deaths; PASS/FAIL per SC-001/002/004.

## Phase 4: US2 — Checkpoint round-trips (P2)

**Goal**: Fair retry flow; one-room respawn rule.

- [ ] T009 [US2] Place mini-checkpoint (safe_point instance) at R3 landing before the climb and the safe-room checkpoint at R4; spawn zones verified hazard-clear across FULL hazard cycles (painter audit + data-model contract 5).
- [ ] T010 [US2] Probe: death-after-safe-room → respawn at safe room; pre-climb death → mini-checkpoint; never entrance after R3 checkpoint; round-trip completion (SC-003).
- [ ] T011 [US2] Edge wiring: death mid-Boost-gap → respawn to last anchor with gap retryable (spec Edge Case); no-checkpoint death → entry spawn (FR-011).

## Phase 5: US3 — Teaches without words (P3)

**Goal**: Environmental signposting; silent first-time comprehension.

- [ ] T012 [US3] Environmental teaching: optional low-cost boost opportunity before the mandatory gap (framed by wisp-follow behavior and ledge design); telegraph sightlines: vents visible from approach angle before their cycle (FR-005/US3).
- [ ] T013 [US3] Probe/manual checklist: fresh-run path passes ≥1 optional boost opportunity pre-gap; hazard telegraphs observable from approach (US3 acceptance scenarios 1–2).

## Phase 6: Polish & Verification (all stories)

- [ ] T014 Full-run captures via screenshot runner (entry, gap, climb, safe room, landing) — visual gate for props/wall caps.
- [ ] T015 Regression: headless import zero errors; boot city.tscn + brasswater_city.tscn unchanged behavior; pressure gauge renders in wing (top-right, no overlap).
- [ ] T016 Mark tasks done; update spec SC status; log any deliberate cuts (research/CUT_LOG.md if any).

## Dependencies

- T001→T002→T003→T005→T006→T007 (painter chain, geometry before hazards before verification)
- T004/T009 props+checkpoints after T003 geometry
- T008/T010 probes after their implementation tasks; T012 after T005 (gap exists)
- T014–T016 last

## Parallel Opportunities

- T001/T002 skeleton+scene can proceed together (T002 needs only painter node reference)
- T004 (props) parallel to T005/T006 (hazards) — different data tables in the painter
- T013 manual checklist parallel to T014 captures

## Notes

- Constitution II/III: T007/T008/T010/T015 are the in-engine proof; without them the feature is not done.
- The gap/arcs numbers come from Phase 2 measured data; probe measures reality, constants are just the authoring intent.
