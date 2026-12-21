# Research Report: Dungeon Room Design with Tilesets (Godot 4)

**Date:** 2026-09-11 · Depth: standard · Project: Aether

## Key conclusions

1. **Room grammar (Gungeon/Zelda)** — Types: entrance, connector, combat, hub, treasure, boss. Flow: entrance → hub → legs → boss. Combat arenas ~14×10 to 28×20 tiles; corridors 3–5 wide × 6–30 long; treasure ~8×8–12×12; boss ~1.5–2× combat [1].

2. **Readable combat floor** — Target **70–85% walkable** interior; obstacles as 2–4 islands or wall-to-wall cover; leave 2–3 tile landing at each door [1].

3. **Wall language (CraftPix/Diablo)** — 1-tile solid border; **cap** (lighter, south of north wall) + **face** (dark brick, visible when floor is south of the wall); corners/ends needed for a complete silhouette [1][4].

4. **Godot 4 implementation** — Prefer **TileMapLayer** (not deprecated TileMap); physics layer on wall tiles; Y-sort only on occluding layers + entities; 16×16 tiles, no chunking needed for ~1k tiles [2][3].

5. **Open-source pattern** — Level-as-scene; props/enemies as separate Y-sorted instances; complete look = layered maps + dense props + shadows, not tile paint alone [3].

6. **CraftPix convention** — Canonical **16×16**; modular wall kit (top-cap, front face, corners, arch/door); floors lighter and flatter than walls; animated water/torch/door [4].

## Applied to Aether
- `DESIGN.md` updated with size ladder + wall/prop rules
- New `DungeonRoom` GDScript painter using TileMapLayer + atlas tiles
- `undercroft.tscn` as reference room under West Gate

## Open questions
- Full Wang terrain autotile for all wall joins (needs editor pass or generated TileSet)
- PointLight2D on fire props (performance vs mood)

## Sources
1. https://www.boristhebrave.com/2019/07/28/dungeon-generation-in-enter-the-gungeon/
2. https://docs.godotengine.org/en/stable/tutorials/2d/using_tilemaps.html
3. https://github.com/godotengine/godot-demo-projects/tree/master/2d/role_playing_game
4. CraftPix free dungeon / undead pack previews + Kenney Tiny Dungeon
