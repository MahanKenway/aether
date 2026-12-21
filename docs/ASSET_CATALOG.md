# Aether Asset Catalog — Downloaded Assets

## Kenney Roguelike/RPG Pack (CC0)

**Location**: `assets/game/tiles/kenney/roguelikeSheet.png`
**Size**: 968×526px, 16×16 tiles
**License**: CC0 Public Domain

### Tile Types (from spritesheetInfo.txt)
- Floors, walls, roofs
- Flora: trees, bushes, hedges
- Doors and windows
- Furniture: beds, chairs, bookcases
- Mining supplies
- Flags and banners
- UI elements: panels, buttons

### Usage in Godot
- Import as Texture2D
- Use AtlasTexture to slice individual tiles
- Or use TileSet with tile_atlas

---

## Tiny RPG Forest (CC0)

**Location**: `assets/game/tiles/tiny_rpg_forest/tiny-RPG-forest-files/PNG/`
**Size**: 16×16 tiles
**License**: CC0 Public Domain

### Contents
- `environment/tileset.png` — Complete overworld tileset
- `environment/objects.png` — Decorative objects
- `spritesheets/hero/` — Archer character (walk, idle, attack, attack-weapon)
- `spritesheets/treant/` — Treant enemy (walk, idle)
- `spritesheets/mole/` — Mole enemy (walk, idle)
- `spritesheets/misc/` — Coin, gem, enemy-death, hearts, arrow

### Character Sprites (16×16 base)
- Hero: 4 directions × 6 walk frames, 4 attack frames, idle
- Treant: 4 directions × 4 walk frames, idle
- Mole: 4 directions × 4 walk frames, idle

---

## LPC Character Bases v3.1 (CC-BY-SA 3.0)

**Location**: `assets/game/characters/new/`
**Size**: 64×64 per frame (64px wide, 64px tall per frame)
**License**: CC-BY-SA 3.0 (must credit + share-alike)
**Generator**: https://sanderfrenken.github.io/Universal-LPC-Spritesheet-Character-Generator/

### Body Types (8)
| Body | Animations |
|------|-----------|
| male | idle, jump, run, sit, universal |
| female | idle, jump, run, sit, universal |
| muscular | idle, jump, run, sit, universal |
| pregnant | idle, jump, run, sit, universal |
| teen | idle, jump, run, sit, universal |
| child | idle, jump, sit, universal |
| skeleton | idle, universal |
| zombie | idle, universal |

### Head Types (20+)
Human (male, female, child, elderly), Orc (male, female, child), Wolf (male, female, child), Lizard (male, female, child), Minotaur (male, child), Boarman (male, child), Skeleton, Zombie

### LPC Spritesheet Layout (Universal)
- 4 directions: Down, Left, Right, Up
- Per direction: cast(4), thrust(4), walk(6), slash(4), shoot(8), hurt(6), sit(1)
- Total universal: 13 columns × 4 rows = 52 frames

---

## Packs Requiring Manual Download

See `docs/ASSET_DOWNLOAD_GUIDE.md` for URLs and instructions.

| Pack | Price | Commercial | Priority |
|------|-------|------------|----------|
| Pixel Crawler Free | Free | YES | HIGH |
| Autumn Farming | Free | YES | HIGH |
| Sprout Lands | $3.99 | YES (paid) | HIGH |
| Colorful RPG Assets | Free | YES | MEDIUM |
| Bloomseed | Free | NO | MEDIUM |
