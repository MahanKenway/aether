# Tasks: 002-plane-gate

> Append-only during implementation. Each task names its acceptance evidence.

## Setup

- [x] T001 Create `scripts/world/plane_gate.gd` (class PlaneGate, Area2D): exports target_scene/target_spawn/gate_name/flip_camera/style; self-painting lift-cage prop (brass frame + cable + floor base) in `_ready()`; body_entered → leader-only → `SceneManager.change_scene(target, spawn, fast=true)`; one-shot guard. Evidence: file + headless import clean.
- [x] T002 Add `fast: bool = false` param to `SceneManager.change_scene`; clamp both fade tweens to ≤0.15s when fast; default behavior byte-identical for existing callers. Evidence: scene_manager.gd diff + import clean.

## Scene wiring

- [x] T003 Add `shaft_spawn.gd` placer to `steam_shaft.tscn` root (city_spawn pattern) + `Spawn_ShaftReturn` marker (2240,1388 on the R7 landing). Evidence: tscn diff; direct boot lands player at entry.
- [x] T004 Add shaft gates: west-wall return hatch (x≈22, R1 floor, r=20 trigger, → brasswater `ShaftGate`, style hatch) and bottom lift cage (x=2304, R7 landing, r=24 trigger, → city `Spawn_ShaftReturn`, style lift), each with an in-world label. Geometry chosen so the 001 probe path (spawn→east, LANDING x≈2160) never touches a trigger. Evidence: steam_shaft.tscn diff; labels visible in capture.
- [x] T005 Add `Spawn_ShaftReturn` to `city.tscn` Entities (walkable east area, ≥60px from DoorEast trigger, inside camera limits). Evidence: tscn diff + coordinate math in task note.
- [x] T006 Re-point brasswater east door: swap the crypt ExitDoor block for a PlaneGate (riser style) → `steam_shaft.tscn` @ `ShaftEntry`, label "East Steam Shaft >"; spawn a separate crypt ExitDoor a short walk west (3100,1144 → east_dungeon `Entry`, label "Sunken Crypt >"); `ShaftGate` arrival branch in `_place_at_pending_spawn` → (3340,1160). Evidence: brasswater_city.gd diff; both doors outside each other's 34px radius.

## Probes & captures

- [x] T007 Write `tests/plane_gate_probe.gd`: SC-001 fade timing ≤0.3s; SC-002 chain city→brasswater→shaft with SIDE_SCROLL assert; SC-003 lift→city @Spawn_ShaftReturn TOP_DOWN assert; SC-004 direct shaft boot + 001 probe non-interference; SC-005 single-fire re-entry. Evidence: all PASS, exit 0.
- [x] T006b (merged into T007) — probe also asserts brasswater `ShaftGate` arrival lands at the gate plaza (3280,1160 area).
- [x] T008 Re-run `tests/shaft_traversal_probe.gd` unmodified → 9/9 green. Evidence: probe output.
- [x] T009 Captures: pg_shaft.png, pg_city.png, pg_brass.png — gate props grounded, labels readable. Evidence: screenshots inspected.

## Closeout

- [x] T010 Headless import clean (zero script errors); file-change hooks pass. Evidence: import log.
- [x] T011 speckit.converge — verify FR-001..FR-012 & SC-001..SC-006 against implementation evidence; record assessment in specs/002-plane-gate/analysis.md. Evidence: analysis.md.

## Out of scope (do NOT build here)

- Crypt floor scene, ability gates, Undercroft Boost ledge, Vent shortcut loop (Phase 5).
