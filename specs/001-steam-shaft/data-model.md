# Data Model: Steam Shaft

Entities and the geometry contract the painter must produce. Units: pixels (16px tile grid).

## Level Entities

| Entity | Definition | Key attributes |
|---|---|---|
| **Room** | Traversal unit; a vertical/horizontal segment of the shaft | id, order, walkable_ratio (0.70–0.85 for floor rooms), corridor_width (3–5 tiles), landing_depth (2–3 tiles), verb_requirement (none / jump / boost), hazard_budget |
| **Shaft** | Ordered chain of rooms, one camera profile (side-scroll) | room_order: R1→R7, entry_spawn, terminal_area, tile_size=16 |
| **Checkpoint** | Safe-point instance; sets respawn, heals, cleanses | position (hazard-clear, ground-anchored), radius (stock), role: mini (pre-climb) / safe room |
| **Hazard** | Authored danger actor (stock, unmodified) | type: steam_vent (idle 2.4s → warn 0.8s → erupt 0.6s, r60) / spike_strip (tick 0.8s, r40); placement_cell; phase_offset (per-instance idle_sec) |
| **Boost gap** | Horizontal void whose width sits between arcs | width_target ≈ 100–108px; constraint: single_jump_arc (≈77px) < gap×0.9 AND gap < boost_arc×0.9 |
| **Refill source** | In-scene resonance pickup/source before the gap (FR-010) | position (reachable without Boost), type: existing resonance source actor if one exists, else minimal static source node |
| **Bottom landing** | Terminal safe area (FR-007) | sealed geometry, no exit door, rest props |
| **Spawn markers** | `Spawn_*` node pattern used by existing scene flow | Spawn_ShaftEntry (R1 ground), respawn anchors owned by checkpoints |

## Geometry Contract (painter must satisfy, self-audited)

1. Tile grid: 16px; every solid cell is TileMapLayer terrain with wall cap + wall face per DESIGN.md; no per-tile sprites.
2. Floors: walkable_ratio ∈ [0.70, 0.85] for floor/combat rooms — painter computes and logs; outside band = build error.
3. Corridors: 3–5 tiles wide; door landings 2–3 tiles deep at every room junction.
4. Climb reachability: every ledge ≤ 77px vertical step (single jump) except the Boost gap — painter asserts max ledge height.
5. Hazard-clear zones: 40px radius around both checkpoints and the entry spawn contains zero hazard effect radii at any phase of their cycles.
6. Death floor: falls below the shaft's bottom bound route to the last checkpoint (existing hazard/fall flow), never out-of-world.

## State Flow (checkpoint / respawn)

1. Player touches checkpoint zone → existing safe-point interact flow sets respawn anchor.
2. Death (hazard) → respawn at last anchor; pre-climb death → mini-checkpoint (R3), post-climb death → safe room (R4); never the shaft entrance once R3's checkpoint is taken.
3. No checkpoint taken → entry spawn anchor (R1).

## Non-Goals

- No enemy entities in this wing (room grammar's "combat floors" refers to walkable ratio, not enemies — the slice plan's hazard-focused wing; enemies remain city/dungeon content).
- No persistence schema changes; respawn anchor rides existing flow.
