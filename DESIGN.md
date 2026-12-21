# DESIGN.md — Aether Dungeon / Tileset Rooms

## 1. Objective
Every dungeon room in Aether should read as a **complete, walkable stone crypt** at a glance: clear walls, uniform floor, readable combat space, props that belong to the architecture — matching CraftPix/Kenney top-down reference packs.

## 2. Product Context
- 2D top-down action RPG (Godot 4.7, GL Compatibility)
- Player + companion vs skeleton/mummy packs
- Existing packs: CraftPix pixel dungeon (169442), undead tileset, Kenney dungeon
- Tile source size: **16×16**; on-screen scale: **2× → 32px** (preferred) or 3× → 48px for grand halls

## 3. Visual Foundations

### Palette (pixel dungeon pack)
| Role | Hex | Use |
|------|-----|-----|
| Floor | `#8B9BB4` blue-gray | uniform room floor |
| Wall cap | `#3A3F4E` dark with light stones | south-facing cap row |
| Wall face | `#2A2E3A` brick | wall body when floor is below |
| Wood door | `#A67C52` | doorways |
| Water | `#4A7AB5` bright blue | basins |
| Fire | `#E8A040` orange | torches |
| CanvasModulate | `#EBECF9` slight cool | dungeon ambient |

### Type / UI
- Combat HUD: CraftPix cream panels (`theme.tres`) — unchanged
- Labels in-world: dark brown on cream, or cream with shadow over dark floor

### Geometry (research-backed)
| Room type | Size (tiles, 16px source) |
|-----------|---------------------------|
| Corridor / connector | 3–5 wide × 6–30 long |
| Treasure / secret | ~8×8 – 12×12 |
| Combat arena (small) | ~14×10 – 16×12 |
| Combat arena (hub) | ~20×14 – 28×20 |
| Boss | ~1.5–2× largest combat; clear center |

- Wall: **1 tile** solid border; visual **cap + face**
- Combat floor: **70–85% walkable**; 2–3 tile landing at doors
- Corridor width: **2–3 tiles** walkable
- Door opening: **1 tile** wide

## 4. Accessibility
- Player collision vs wall collision aligned to tile grid
- No walkable tile visually covered by a solid wall face
- Exit always marked with label + distinct door art

## 5. Voice & Tone
Quiet stone crypt: torch flicker, sparse water, cluttered corners — not neon, not empty gray void.

## 6. Implementation Practices

### Preferred architecture (target)
```
WestGateDungeon
├── CanvasModulate
├── Ground (TileMap: floor + water)
├── Walls (TileMap: wall tiles + collision layer 1)
├── Decor (Y-sort Node2D: doors, barrels, torches, chests)
├── Entities (Y-sort: player, enemies, exit door)
└── UI (HUD)
```

**Do not** emit one Sprite2D per floor tile for production rooms. Use **TileMap + TileSet** with:
- Atlas: `walls_floor.png` (or sliced `v2/*.png` atlas)
- Terrain/autotile: floor blob, wall blob (or 16-tile)
- Physics layer on wall cells only

### Wall visual rule
```
if cell south of wall is walkable → wall_face (brick)
else → wall_top (cap stones)
corners/ends → wall_side if available
```

### Prop rule
- Torches **on wall tiles** (offset -Y), not mid-floor
- Barrels/crates in **room corners** and against walls
- Chests in dead-ends / treasure rooms only
- Water: full basin of water tiles, not mixed with floor mid-pool

### Lighting
- `CanvasModulate` ~`0.85–0.95` cool gray (not black)
- Optional: PointLight2D on fire props (later)

## 7. Anti-Patterns
- Random mixed floor tiles (noisy carpet)
- Walls that use only one texture for top+face
- Props floating in combat center
- 4× scale tiles with 128px player (player should be ~1–1.5 tiles tall visually)
- Dark `0.3` CanvasModulate that hides art
- One God-object scene with 4000 Sprite2D nodes for floors

## 8. Decision-Making
When adding a new room:
1. Draw grid on paper (rooms + doors)
2. Paint floor/walls with TileMap terrain
3. Place doors as Decor + ExitDoor Area2D
4. Place 4–8 props against walls
5. Spawn enemies in room center / alcoves
6. Playtest collision vs visual alignment

## 9. Workflow
- TileSet authored once; rooms reuse it
- New dungeon packs → extract 16px tiles → add to atlas → terrain
- No Python scene generators for production .tscn
