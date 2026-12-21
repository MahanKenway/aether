# Feature Spec: Plane Gate — Diegetic Transitions (Phase 4)

**Feature ID:** 002-plane-gate
**Branch name:** `002-plane-gate`
**Created:** 2026-09-16
**Feature dir:** `specs/002-plane-gate/`
**Status:** Clarified (all questions resolved)
**Source:** SLICE_PLAN.md Phase 4 · GAMEPLAY_GOAL.md glue rule #2

## Summary

Phase 3 shipped the steam shaft (scene `steam_shaft.tscn`) but its entry is a temporary direct-boot spawn (FR-012 of 001). This feature builds the **plane gate** — the diegetic transition verb — and wires the slice-path world chain so the player can walk `city ↔ brasswater ↔ steam shaft` with **zero fades > 0.3s** and the camera mode flipping exactly at the verb.

A plane gate is an Area2D standing on shared world geometry (an elevator cage / pressure hatch — NOT a floating portal) that carries the player to the connected scene instantly. It reuses the proven ExitDoor travel mechanism (auto travel on leader entry, spawn-id alignment, transition lock + queue) but replaces the long 0.4s+0.4s fade with a fast diegetic feel and keeps every arrival on a dedicated spawn marker so no arrival lands on a trigger (no ping-pong — the 001 city audit rule).

## Why this priority

The slice path is `Menu → Brasswater → shaft (side-scroll) → crypt (top-down) → Warden`. Without this feature the shaft is an island; without camera-flip-at-the-verb the two-camera premise of the whole game doesn't exist in play. Phase 5 (crypt + ability gates) and Phase 6 (boss) both depend on this chain being walkable.

## User stories

1. **[P1] Walk the real chain:** As a player, I board the tram in the autumn city into Brasswater, find the east steam riser, step in — and I am climbing the shaft in side-scroll without noticing a load. Then at the shaft bottom I board the lift and I'm back in the autumn city. The world reads as one connected place.
2. **[P2] Arrive, don't bounce:** As a player, every arrival drops me just outside the gate I came through, so I can walk around and only re-enter deliberately — no portal ping-pong, ever (the defect found and fixed in the 001 city audit must not reappear here).
3. **[P3] The verb is furniture:** As a player, I recognize each transition as a physical prop in the world (a lift cage, a hatch on the wall) — something I could point at — not a shimmering hole.

## Functional requirements

- **FR-001**: New script `scripts/world/plane_gate.gd` (class `PlaneGate`, extends Area2D) with exports: `target_scene: String`, `target_spawn: String`, `gate_name: String`, `flip_camera: bool = true` (arrival applies the destination scene's camera profile — via the existing SceneManager lazy detection).
- **FR-002**: Travel triggers automatically when the **leader** (group `leader`) enters the gate area — same mechanism as `exit_door.gd` (body_entered + `_used` one-shot + transition lock; queued requests during a transition are kept, not dropped, via `SceneManager` queue).
- **FR-003**: The fast path must not regress safety: reuse `SceneManager.change_scene` (its 0.4+0.4s fade stays the engine default for ordinary doors), but PlaneGate requests the **fast transition mode**: total black-time ≤ 0.3s (measured, SC-001). Implementation must be in `scene_manager.gd` (e.g. a `fast` flag shortening the tween), not a duplicate travel path.
- **FR-004**: Gate visual is diegetic geometry drawn by the gate (self-contained sprite/polygon build in `_ready()`, same self-painting discipline as the shaft painter): a lift cage standing on the floor with a brass frame — it must read as climbable furniture, and it must sit on the ground, never floating.
- **FR-005**: Chain wiring (three gates + one spawn marker per arrival):
  - **Autumn city** (`city.tscn`): the existing legs are `TramStationDoor` (70,−246 → brasswater) and `DoorEast` (620,0 → world.tscn east road — NOT on the slice chain, untouched). A new `Spawn_ShaftReturn` arrival marker exists for the lift return leg, positioned ≥ 60px from every door trigger (001-audit pattern).
  - **Brasswater east** (`brasswater_city.gd`): the existing spawned "Sunken Crypt" exit door (3240,1144 → `east_dungeon.tscn`) is re-pointed to `steam_shaft.tscn` with target spawn `ShaftEntry`, and renamed visually to the east steam riser ("East Steam Shaft >") — this door becomes the slice-path gate. A **separate riser keeps the crypt reachable**: the east_dungeon door is re-spawned a short walk west of it (decided Q3 — old content stays, no removal), keeping both doors out of each other's 34px trigger radius. The `CryptExit` pending-spawn handler in the same script (respawn at 3280,1160) is re-pointed to the shaft-arrival spot.
  - **Shaft entry** (`steam_shaft.tscn`): arrival spawn `Spawn_ShaftEntry` (56,700 — existing) gets a **west-wall return hatch** (pressure hatch on the wall at x≈22, small r=20 trigger) behind the spawn — walking west into it travels to `brasswater_city.tscn` (spawn `ShaftGate`); it deliberately sits OFF the 001 probe's east-walking path.
  - **Shaft bottom** (`steam_shaft.tscn`): a **lift** gate on the final landing (R7 seg2, x=2304 — tile 144, beyond the 001 probe's landing band) travels to `city.tscn` with spawn `Spawn_ShaftReturn`; the lift visual is a **brass cage standing on the floor with a cable running up the shaft** (decided Q1 — "elevator to the surface" read).
- **FR-006**: `steam_shaft.tscn` gains `Spawn_ShaftReturn` on the R7 landing (floor row 87 → y = 87×16 − 4 = 1388, same −4 stand convention as `Spawn_ShaftEntry` at 700), placed at x=2240 — 64px west of the lift trigger center (≥60px rule) and ≥60px clear of the 001 probe's landing metric.
- **FR-007**: `city.tscn` gains `Spawn_ShaftReturn` (or an equivalent named marker) in the reachable area near the east door, ≥ 60px from the `DoorEast` trigger circle, on walkable ground inside the camera limits.
- **FR-008**: Camera-mode flip happens exactly at the verb: stepping into the shaft gate flips to SIDE_SCROLL on arrival (existing lazy profile detection handles this once the scene loads — verified by probe), and the city/brasswater arrivals flip back to TOP_DOWN. Gate activation is **walk-in auto-travel** (decided Q2 — same as ExitDoor; the ≥60px spawn-offset rule is what prevents accidental re-trigger).
- **FR-009**: Gate labels: each gate shows its destination name as a small in-world label (same Label-over-door pattern Brasswater already uses), e.g. "East Steam Shaft >", "< Autumn Town — Lift".
- **FR-010**: No regression to existing doors: `city ↔ world`, `city ↔ brasswater`, `brasswater ↔ city` trains, and the probe-booted shaft must all still travel correctly (regression probe covers the city legs).
- **FR-011**: The 001 traversal probe (`tests/shaft_traversal_probe.gd`) must still pass 9/9 after the scene gains gate nodes (gate Area2D must not overlap the R1 spawn path in a way that yanks the test player out of the scene on boot).
- **FR-012**: Out of scope (Phase 5): crypt floor scene, ability gates, Undercroft Boost ledge, Vent shortcut loop. The shaft bottom lift goes to the city, not a crypt.

## Success criteria (measurable)

- **SC-001**: Probe measures the full city→brasswater→shaft travel: total blacked-out time per hop ≤ 0.3s (fast mode), asserted from `scene_transition_started`→`scene_transition_finished` timing with fade sampling.
- **SC-002**: Probe walks the real chain: boot city → teleport to DoorEast → auto-travel → assert `brasswater_city.tscn` loaded; teleport to shaft gate → assert `steam_shaft.tscn` loaded with side-scroll profile applied (`SceneManager.current_camera_profile.camera_mode == SIDE_SCROLL`).
- **SC-003**: Probe rides the shaft-bottom lift → asserts `city.tscn` loaded at `Spawn_ShaftReturn` and profile is TOP_DOWN.
- **SC-004**: Probe boots shaft directly (001-style test entry) → 001 probe's 9 checks still pass unchanged (no gate interference at spawn).
- **SC-005**: Probe re-enters the arrival gate deliberately from 40px away → travel fires exactly once per entry (no double-fire, no immediate bounce-back on arrival: arrival position verified ≥ 60px from trigger center).
- **SC-006**: Captures: one screenshot per scene shows the gate prop standing on the ground with its label, no floating geometry, camera mode HUD consistent per scene.

## Edge cases

- **Gate + transition lock**: two gates entered in the same frame (e.g. spawn near two gates) — the SceneManager queue must resolve both in order, no lost or duplicated travel.
- **Death mid-chain**: falling in the shaft while its gates exist must still respawn at the last checkpoint (001 flow untouched).
- **Save/continue**: `pending_spawn_id`/`pending_position` flows (city_spawn, brasswater `_place_at_pending_spawn`) must honor the new spawn ids and not treat `ShaftGate`/`ShaftReturn` as unknown.
- **Direct F6 boot of any scene**: profile lazy-detection (fixed in Phase 1/3 work) keeps every scene correct without passing through a gate.
- **Old saves**: no new flags are introduced by this feature (pure scene wiring) — nothing to backfill.

## Stakeholders / dependencies

- Depends on: Phase 1–3 (all green), `exit_door.gd` mechanism (proven), city east audit fixes (proven).
- Feeds: Phase 5 crypt entry (the shaft bottom lift gains a second branch later — design keeps `target_scene` a plain export so adding the crypt leg is data, not code).

## Clarify decisions (2026-09-16, all recommended options chosen)

- **Q1 → Lift cage with cable** (brass frame, cable to top of screen; pairs with the Brasswater train terminal read).
- **Q2 → Walk-in auto-travel** (proven ExitDoor mechanism; no new input verb on the spine path; 60px spawn offsets prevent accidental re-entry).
- **Q3 → Re-point the crypt door to the shaft + separate riser for the crypt** (slice path becomes the prominent east gate; east_dungeon content stays reachable one short walk west).
