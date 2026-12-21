# Implementation Plan: Plane Gate — Diegetic Transitions (002)

**Branch:** `002-plane-gate` · **Source spec:** [spec.md](spec.md) · **Phase:** 4 of SLICE_PLAN

## Technical context

- **Language/version:** GDScript (Godot 4.x), project = Aether dual-camera vertical slice.
- **Existing travel mechanism (proven, reuse-don't-reinvent):** `scripts/world/exit_door.gd` — Area2D, `body_entered` on group `leader`, one-shot `_used`, key check, `SceneManager.change_scene(dest, spawn_id)`; SceneManager owns the transition lock + queue (queued requests survive, not dropped).
- **Fade budget:** `scene_manager.gd` currently tweens 0.4s out + 0.4s in (`_fade_out`/`_fade_in`). The fast gate path adds a `fast: bool` param on `change_scene` that shortens both tweens to ≤0.15s each (total ≤0.3s black) — the single travel code path stays, no duplicate mechanism (constitution rule).
- **Spawn alignment (proven):** destination scenes place the player via `pending_spawn_id` → `Spawn_<id>` marker lookup (`city_spawn.gd` for autumn city; `brasswater_city.gd::_place_at_pending_spawn` for Brasswater). Steam shaft has no placer yet — this feature adds one (same 15-line pattern) so `ShaftEntry`/`ShaftReturn` work from gates and probes.
- **Camera flip:** lazy profile detection in `SceneManager._process` applies the destination scene's `CameraProfileNode` on load — including player physics params (guarded for legacy `player.gd`). The "flip at the verb" requirement is satisfied by the profile nodes already standing in each scene; the probe asserts the mode after each hop.
- **Hazards learned from 001:** arrival markers must sit ≥60px from their gate trigger (city audit rule); gates must stay OFF the 001 probe's walking path (probe walks EAST from 56,700 → the shaft's own return verb is a **west-wall hatch**, not an east gate).

## Target architecture

```
scripts/world/plane_gate.gd        # new: class PlaneGate extends Area2D
                                   #   exports: target_scene, target_spawn, gate_name, flip_camera
                                   #   _ready(): self-paints the diegetic prop ("lift" cage / "hatch" riser),
                                   #             body_entered → leader check → SceneManager.change_scene(fast)
autoloads/scene_manager.gd        # + fast param on change_scene (≤0.15s tweens), everything else untouched
scripts/world/shaft_spawn.gd      # new: 15-line placer (city_spawn.gd pattern) — lives in steam_shaft.tscn
scenes/world/steam_shaft.tscn     # + shaft_spawn script, + gate nodes (west hatch, bottom lift), + Spawn_ShaftReturn
scenes/world/city.tscn            # + Spawn_ShaftReturn marker (east area, ≥60px from DoorEast)
scripts/world/brasswater_city.gd  # east door → PlaneGate (riser style) → shaft @ShaftEntry; crypt ExitDoor respawned
                                  # west (3100,1144); CryptExit handler branch → ShaftGate arrival (3340,1160)
tests/plane_gate_probe.gd         # new: SC-001..SC-005 asserts (SceneTree script, input/action-free travel)
```

**Probe-interference geometry (drives every coordinate above):** the 001 probe walks EAST from (56,700) and lands its final stage at x≈2160 — so no gate trigger may intersect the spawn path or the R7 x≤2176 band; the 001 probe stays unmodified and green (FR-011).

## Constitution check

| Rule | How this plan complies |
|---|---|
| Slice-path fidelity | Builds exactly SLICE_PLAN Phase 4; no adjacent refactors (crypt floor stays Phase 5 — FR-012). |
| In-engine proof | `plane_gate_probe.gd` asserts SC-001..SC-005 in-engine + screenshots per scene. |
| Probes over guessing | Every measurable SC has a probe assertion; no manual-claims-only items. |
| Hand-crafted content untouched | Brasswater edit = re-pointing one spawned door + adding one riser (data, not scene surgery); autumn city only gains a spawn marker (no existing node moves). |
| Feel is a feature | Fast fade ≤0.3s measured by probe; camera flip asserted at each hop. |

## Research (from 001 + repo evidence)

- **Trigger geometry:** ExitDoor = CircleShape2D r=34. Gate reuse: same radius, arrival spawns 60px+ away → deliberate re-entry only (SC-005 proves).
- **Stand convention:** `Spawn_ShaftEntry` y = floor_row×16 − 4. R7 landing floor row 87 → `Spawn_ShaftReturn` y = 1388. Entry gate stands on R1 floor row 44 → base y ≈ 704.
- **R7 landing usable x:** seg2 runs x 135..147 (tiles), BFS-verified walkable ≥136 → **lift at tile 144 (x=2304)** — safely beyond the 001 probe's LANDING metric (x≈2160/2176, ≥128px from the trigger edge). Spawn_ShaftReturn at x=2240 (64px west of trigger center, ≥60px rule). The shaft-top **return hatch hugs the west wall at x=22 with a r=20 trigger** (behind the 56,700 spawn, 14px clear of the body — off the probe's east-walking path entirely).
- **Brasswater labels:** Label-over-door pattern exists (`"Sunken Crypt >"`) — rename + reposition exactly that block.
- **Measurements carried from 001 probe:** single jump cross 146px, boost cross 290px — irrelevant here (no gaps), but the probe harness pattern (`SceneTree`, scene-load await loops, group lookups) is reused as-is.

## Risks & mitigations

| Risk | Mitigation |
|---|---|
| Gate fires on boot if player spawns inside trigger | Spawn markers ≥60px from trigger centers; SC-004 boots shaft directly and asserts no travel. |
| Double travel when queue resolves two requests | ExitDoor `_used` one-shot + SceneManager `_transitioning` lock already serial this; probe SC-005 asserts single-fire. |
| Brasswater placer ignores unknown spawn ids | `_place_at_pending_spawn` clears pending id and keeps default plaza spawn — the handler gains a `ShaftGate` branch placing the player at (3340,1160): 100px east of the riser door (outside its 34px trigger, on the audited east plaza ground). Probe asserts arrival position. |
| fast-fade breaks combat return path | Only PlaneGate passes `fast=true`; all existing callers unchanged (default false). |
