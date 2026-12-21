# Feature Spec: Metroidvania Layer â€” Gate Matrix, Map, Comfort (Phase 5+)

**Feature ID:** 003-metroidvania-layer
**Branch name:** `003-metroidvania-layer`
**Created:** 2026-09-26
**Feature dir:** `specs/003-metroidvania-layer/`
**Status:** Draft (documentation pass â€” implementation next)
**Source:** SLICE_PLAN.md phases 5â€“7 Â· `research/peer-metroidvania/findings/F1.md` (P1â€“P8, source-labeled) Â· diagnosis gaps: backtrack=0, orientation=0, forgiveness=0, jump arc 3.51Ã— body vs 2.5Ã— contract, phase-4 probe hang

## Summary

Phase 5's gate chain now exists and is probe-proven, but the slice is missing the three pillars that make it *read* as a metroidvania: designed backtracking payload, an orientation layer (map/landmarks), and the comfort layer (fast travel). This spec freezes the current proven state in a **living gate matrix**, and sequences the peer-research-inspired additions (Well Dweller P1â€“P8) so the next passes implement them in order.

**Key correction carried from research (F1):** Well Dweller is a full interconnected kingdom metroidvania â€” the well is narrative framing, **not** single-screen level structure. Do not import a "single-screen well rhythm" framing into Aether docs.

## Ground truth â€” phase status per probes (2026-09-26)

| Phase | Claim | Evidence (probe â†’ result) | Verdict |
|---|---|---|---|
| 1â€“2 Feel + Boost | coyote/variable/apex/buffer, Boost gate | `tests/phase12_accept_probe.gd` â†’ **6/6** (`jump_buffer` now proven as auto-jump â‰¤6 frames after landing) | âœ… proven |
| 1 Feel metric | jump arc â‰ˆ2.5 body heights | same probe â†’ `METRIC jump_peak_px=56.0 body_ratio=2.55` | âœ… in contract (tuned 2026-09-26: `jump_velocity=-323`, `gravity_mult=1.0` in Balance; probe band re-locked 45â€“70px) |
| 3 Steam Shaft | traversal, boost gap, checkpoints, hazards | `tests/shaft_traversal_probe.gd` â†’ **fails=0** (9 PASS incl. painter BFS audit) | âœ… proven |
| 3 Visual shaft | steampunk parallax + machinery + room stencils | 3-layer `shaft_backdrop.gd` (screen-space authored; z far −22 / mid −21 / fore 6; three-value depth rule: bright sky+dark silhouette → mid-value riveted plating → near-black girder frame) + real pack art in-world (boilers `crucible.png`, belts `conveyor.png`, cogs `cog.png`, procedural brass wall lamps) + brass catwalk lips and valve wheels in `shaft_painter`; render-verified via `tests/shaft_shot.png` / `shaft_mid.png` | ✅ built (probe-relevant invariants re-proven; audit PASS, traversal+backtrack `fails=0`, phase12 6/6) |
| 3.5 City | NPCs, shop, interaction | `tests/city_smoke_probe.gd` â†’ **4/4** | âœ… proven |
| â€” Persistence | 4 systems round-trip | `tests/save_load_probe.gd` â†’ **fails=0** | âœ… proven |
| 4 Plane gates | zero-fade chain, camera flip at verb | `tests/plane_gate_probe.gd` â†’ **ALL GREEN, fails=0** (2026-09-26 fix: probe crashed on headless viewport snapshot + never quit on fail paths; SC-001 measured 66â€“133ms full-black) | âœ… proven |
| 5 Crypt gates | skill gate, steam vent gate, resonance gate | `tests/crypt_gate_probe.gd` â†’ **18 checks, fails=0** (incl. negative: distant burst does NOT open; F unarmed does NOT vent) | âœ… proven |
| 5 Backtrack payload | Boost shelf (shaft R2) + Vent shortcut (shaft→Brasswater) | `tests/backtrack_payload_probe.gd` → **9 checks, fails=0** (2026-09-26: shelf impossible-without-jump, possible-with-boost, coins real + magnet-locked, hatch E-interact → ShaftGate spawn) | ✅ proven |
| 6 Warden + hub | boss fight, quest, city reaction | `tests/regression_driver.gd` (autoload) â†’ **25 PASS, 0 false** incl. `boss`, `vent`, `quest`, `pause_menu`, `continue` | âœ… proven (legacy world chain) |
| 6 End-to-end *through new crypt chain* | menu â†’ crypt gates â†’ Warden â†’ city | no probe crosses crypt chain into Warden | âŒ unproven |
| 7 Polish | â€” | not started | âŒ |

## Gate matrix (living doc â€” update with every ability/room change)

| Gate (room) | Location (scene, world x) | Key (ability) | Real mechanic path | Opens via | Probe check |
|---|---|---|---|---|---|
| Boost gap (R2â€“R3, shaft) | `steam_shaft.tscn`, tiles 31â€“44 | Wisp Boost (F in air) | `companion_controller` boost impulse + resonance spend | physical crossing | shaft probe `boost-cross` (+`gap-margin-single` proves impossible without) |
| Skill rune gate (crypt west) | `east_dungeon.tscn`, x=-64 | `ghost_step` skill | `SkillLoadout.skill_unlocked` signal â† `pickup.grant_skill` | pickup of SkillTome | crypt probe `blockedâ€¦`/`opens on pickup` |
| Steam vent gate (hot room) | `east_dungeon.tscn`, x=160 | Wisp Vent (F while overheat_armed) | `heat_zone` â†’ `runtime.add_pressure` â†’ `_vent_overheat` â†’ `EventBus.vent_used` | real vent only | crypt probe `F-without-armed does NOT vent` / `opens via REAL vent path` |
| Resonance seal (east crypt) | `east_dungeon.tscn`, x=212 | Resonance Burst (R) | `EventBus.resonance_burst_used` â† `player_controller.try_burst` | burst within 96px | crypt probe `distant burst does NOT open` / `close burst opens` |
| Boost shelf (R2, shaft) | `steam_shaft.tscn`, cells 37–43 @ row 38 (west platform row 43) | Wisp Boost (jump+F) | boost impulse ≈80px above west platform; single jump 56px < 80px | physical crossing | backtrack probe `impossible with single jump`/`reachable with jump+boost` (reward: 3 shelf coins, magnet-locked) |
| Vent shortcut hatch (R4→Brasswater) | `steam_shaft.tscn`, x=1256, wall y=1025 (`require_interact=true`) | Wisp Vent (narratively) — physically: E-interact at hatch | `plane_gate.require_interact` → E-ray/proximity fallback → `interact()` | E at hatch only | backtrack probe `one-way shortcut travels to brasswater (ShaftGate spawn)`; shaft probe `route-noboost` proves no accidental transit |
| Foundry Gate door (legacy world chain) | `world.tscn`, col 110 zone | key item | `PartyManager.add_key` (pickup) | key | regression `key`/`boss_door` |

Rule (F1 rule 2 + WD P6/P8): every gate must be a readable terrain filter matching one ability family, the key must remain a dual-use verb, and the gate must read from â‰¥3 tiles away. New gates get a matrix row + a probe row **before** merge.

## Peer patterns (from `research/peer-metroidvania/findings/F1.md` â€” source/trust labels; WD = Well Dweller)

| # | Pattern | Source (trust) | Closes gap |
|---|---|---|---|
| P1 | Grid-mode map + toggleable minimap | WD player review (med-high) | orientation=0 |\n| P1b | **Waypoint compass** (direction + distance to nearest gate) | WD P2 + Aether shipping | orientation |
| P2 | Buyable lost-item/next-goal marker | WD player review (med-high) | orientation=0 |
| P3 | "Abilities expand your map" â€” reveal gated cells | WD official store copy (high) | backtrack=0 + orientation |
| P4 | Built-in missed-collectible finder | WD player review (med-high) | backtrack=0 |
| P5 | No death penalty Â· save before every boss Â· always-on fast travel | WD player review (med-high) | comfort layer |
| P6 | Dual-use key (matchstick = light + weapon) | WD official store copy (high) | gate/verb contract |
| P7 | Hazards â‰  contact damage | WD player review (med) | hazard readability |
| P8 | Challenges "very well indicated" | WD player review (med) | lock/key readability |

Anti-patterns (same source): buried mechanics (Animal Well review, negative), late map discovery (Islets review, negative), single-mistake death pits without forgiveness margins (Animal Well review). Shaft painter audit already enforces the last one â€” keep it.

## User stories

1. **[P1] Orientation:** As a player, I can open a pause map showing crypt/shaft cells, with gate-locked cells marked and revealed as abilities unlock â€” I always know where I am and what locked me out.
2. **[P2] No dead ends:** As a player, revisiting with a new ability reveals at least one previously-impossible sightline (Boost ledge / Vent shortcut), with the missed-collectible counter at safe points telling me what remains.
3. **[P3] Comfort:** As a player, after my first return to Brasswater I can fast-travel between visited safe points; boss attempts always start from a nearby save.

## Functional requirements

- **FR-001**: Pause grid map (P1+P3): cells per room; gate cells show lock icon until their matrix key is unlocked; reveal is progressive. Lives in the existing pause panel â€” no new HUD chrome.
- **FR-002**: Safe-point collectible counter (P4): remaining shards/tomes in current region, text-only.
- **FR-003**: Fast travel (P5): unlock after first city return; safe-point-to-safe-point only; reuses existing scene transition (no new travel system).
- **FR-004** *(shelf+shortcut done 2026-09-26)*: Backtrack payload (F1 rule 4): Boost shelf in shaft R2 (impossible-without / possible-with, real coin reward magnet-locked) + one-way Vent shortcut hatch R4→Brasswater (ShaftGate spawn, `require_interact`). Probe: `backtrack_payload_probe.gd` 9 checks fails=0. Remaining: Ghost-Step re-opened sightline (Undercroft ledge).
- **FR-005** *(done 2026-09-26)*: Jump-arc tuning â€” `game_balance.tres` `jump_velocity=-323`, `gravity_mult=1.0` (scene profiles aligned); METRIC 56px = 2.55Ã— body, probe band re-locked 45â€“70px. All 5 acceptance probes re-run green.
- **FR-006**: Phase-4 proof: un-hang `plane_gate_probe.gd` and assert the zero-fade chain + camera flip at the verb (no new travel code).
- **FR-007**: End-to-end probe: menu â†’ crypt chain (all three gates) â†’ Warden â†’ hub reaction, single headless run.

## Success criteria

- **SC-001**: Gate matrix rows and probe names match 1:1 (this doc is the index).
- **SC-002**: crypt_gate_probe stays 18/18+ after each addition; no probe in Â§Ground truth regresses.
- **SC-003**: Map + counter + fast travel each ship with their own acceptance check appended to city/crypt probes.
- **SC-004**: Tuned arc lands within the documented contract band and METRIC asserts it.
- **SC-005**: Docs never carry WD claims beyond F1's trust labels (check against Â§Peer patterns).

## Assumptions

- Feel numbers still come from `research/platformer-companion` (WD numbers were **not** found â€” see F1 Â§5); no platformer-physics claims sourced from reviews.
- The gate implementations of 2026-09-26 (AbilityGate, HeatZone, VentGate, MatriarchGate) keep their contracts; matrix updates, not rewrites.
