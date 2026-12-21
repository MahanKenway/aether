# Implementation Plan: Steam Shaft (001-steam-shaft)

**Branch**: `001-steam-shaft` | **Date**: 2026-09-15 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/001-steam-shaft/spec.md`

## Summary

Build the game's single side-scroll wing — `scenes/world/steam_shaft.tscn` — as 6–8 authored rooms teaching climbing, gating with the Wisp Boost gap, hazard-threading a vertical climb (steam vents + spike strips), resting at a safe-room checkpoint (plus a mini-checkpoint before the climb), and terminating at a bottom landing. Technical approach: one TileMapLayer scene painted via a `shaft_painter.gd` script (deterministic, code-authored geometry — the project's established pattern for hand-verifiable levels), reusing the existing `steam_vent.tscn`, `spike_strip.tscn`, `safe_point.tscn` actors unchanged, with acceptance proven by a scripted traversal probe plus captures.

## Technical Context

**Language/Version**: GDScript (Godot 4.x, project binary `godot.windows.opt.tools.64.exe` at `J:/SteamLibrary/steamapps/common/Godot Engine/`)

**Primary Dependencies**: None new — reuses player controller (Phase 1 jump feel), companion controller Boost/Vent (Phase 2), pressure gauge HUD, existing hazard actors, exit_door/scene spawn mechanism

**Storage**: N/A (checkpoint state rides the existing safe-point/scene-spawn persistence)

**Testing**: Scripted acceptance probes (`SceneTree` scripts simulating real input via `Input.action_press`, precedent: `tests/phase12_accept_probe.gd`) + screenshot runner (`SHOT_SCENE=... tests/screenshot_runner.gd` style) + headless import gate

**Target Platform**: Windows desktop (Godot), 60 fps gameplay

**Project Type**: Godot 4 game (scene + script project, no build pipeline beyond engine import)

**Performance Goals**: 60 fps in the wing; TileMapLayer single-node rendering (DESIGN.md budget: never per-tile sprites)

**Constraints**: All deaths must trace to authored hazards; fades/transitions out of scope (Phase 4); no new currencies/UI beyond existing HUD; Zero unused-actor rule — every placed vent/spike participates in a route decision

**Scale/Scope**: 1 new scene + 1 painter script + 1 traversal probe; 6–8 rooms; ~2 gameplay minutes per full run

## Constitution Check

*GATE: Must pass before implementation. Re-checked against `.specify/memory/constitution.md`:*

| Principle | Status | Evidence |
|---|---|---|
| I. Phase-Faithful | ✅ PASS | Phase 3 only — no crypt content, no Phase 4 doors; test-only entry per FR-012 |
| II. Verify In-Engine | ✅ PLANNED | Headless import + windowed captures + probe with metrics |
| III. Acceptance Probes | ✅ PLANNED | Traversal probe with numeric gap margins (SC-002: ≥10% both sides) |
| IV. Respect Authored Content | ✅ PASS | New scene only; existing actors reused via instancing, their scripts untouched |
| V. Feel Is A Feature | ✅ PASS | Room geometry exports (tile sizes, gap widths) as named constants in painter, tuned by probe |
| VI. Simplicity / YAGNI | ✅ PASS | No new autoloads, no new UI widgets, no enemy AI changes |
| VII. Keep The Build Green | ✅ PLANNED | Regression boots (city + brasswater) after implementation |

## Project Structure

### Documentation (this feature)

```text
specs/001-steam-shaft/
├── plan.md              # This file
├── research.md          # Phase 0 output — room grammar & prior art (below)
├── data-model.md        # Phase 1 output — level entities & geometry contract
├── quickstart.md        # Phase 1 output — how to boot/test the wing
└── tasks.md             # Phase 2 output (created by /speckit.tasks, NOT here)
```

### Source Code (repository root)

```text
scenes/world/
└── steam_shaft.tscn         # NEW — the wing: TileMapLayer + hazards + safe points + spawns
scripts/world/
└── shaft_painter.gd         # NEW — deterministic room painter (walls, caps, faces, props, hazards)
tests/
└── shaft_traversal_probe.gd # NEW — scripted start-to-bottom traversal with metrics
```

**Structure Decision**: Godot single-project layout, following the existing `scenes/world/` + `scripts/world/` pairing used by every other wing (city.tscn/city_ground.gd, brasswater_city.tscn/brasswater_city.gd). No new directories, no new autoloads.

## Research Summary (Phase 0)

Key findings from `research/dungeon-design/` + established project facts:

1. **Room grammar (dungeon-design report, adopted by spec FR-006)**: combat/floor rooms 70–85% walkable; corridors 3–5 tiles; door landings 2–3 tiles deep. The painter will validate its own output against these bands at build time (fail loudly, not silently).
2. **Hazards are telegraphed already**: `steam_vent.gd` cycles idle 2.4s → warn 0.8s (visible buildup = the telegraph) → erupt 0.6s, radius 60. `spike_strip.gd` ticks every 0.8s, radius 40. Spec FR-005 (readable, learnable) is satisfiable with stock actors placed on the route's rhythm line — no script changes.
3. **Boost geometry from Phase 2 acceptance data**: single jump arc ≈ 73–77px @ 0.72s; Boost-extended arc ≈ +65px (gate test: 120px wall cleared only with Boost). The Boost gap will be authored between these: ~100–108px horizontal → single jump < gap (≥10% margin), Boost > gap (≥10% margin). Exact constants verified by probe, not vibes.
4. **Safe point contract**: `safe_point.gd` exposes `interact()` (heal + cleanse + save/switch UI). Checkpoint respawn mechanics ride the scene's spawn-marker pattern (`Spawn_*` markers + existing respawn flow) — same as cities; no new persistence.
5. **Prior art for code-painted scenes**: city_ground.gd builds terrain from code; brasswater_city.gd spawns actors from data. The painter merges both patterns: geometry from code constants, hazards/props from a data table — deterministic, auditable, diff-able.

## Key Decisions

- **Painter script, not hand-placed nodes**: 6–8 rooms of precise tile geometry by hand in the editor is error-prone and unreviewable; a painter with named constants + self-audit (walkable %, corridor widths) is both. This also matches SLICE_PLAN's "painter script per DESIGN.md".
- **Hazards unchanged**: stock actors keep their contracts (Constitution IV). Placement, timing offsets (`idle_sec` per instance), and grouping carry the level design.
- **Bottom landing is terminal**: a sealed rest area with a visible "to be continued" style prop language — no exit door in this phase (FR-007, Phase 4 will add the diegetic verb).
- **Mini-checkpoint before the climb**: second safe point instance (clarify decision), giving SC-003's one-room rule a physical anchor.

## Complexity Tracking

No constitution violations to justify.
