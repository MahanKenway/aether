# Agent Skills — Godot Game Code · Tilesets · AI Polish · Tools

Skills an agent must have when working on Aether. Not game-character skills.

---

## 1. Godot 4 game programming

| Skill | Do | Don't |
|-------|-----|-------|
| **Scene composition** | Small scenes, compose upward | One 4000-node tscn |
| **Signals over polling** | EventBus for cross-system | Global `get_node` every frame |
| **Autoload sparingly** | State managers only | Put gameplay on autoload |
| **Resources for data** | `.tres` for balance, skills, quests | Magic numbers in code |
| **Typed GDScript** | `:=`, typed arrays when safe | Untyped `var x` everywhere |
| **Physics layers** | Layer 1 World, 2 Interact, 3 Enemies, 4 Companions | Everything on layer 1 |
| **Y-sort** | Parent with `y_sort_enabled` for actors | Floors Y-sorted |
| **Input Map** | `is_action_*` only | Raw `KEY_J` in combat |

**Aether-specific:**
- `PlayerController` + StateMachine for combat
- `CombatArea` owns HUD + fighter runtime
- Foot shadows: `GroundShadow.attach(self)` in the actor's `_ready` (shared component, procedural soft ellipse, sized from the collision footprint; `z_index=-1` so it sits on the floor and behind the sprite)
- Ambient prop sway: tag the scene node with the `swayable` group; the scene script calls `AmbientSway.attach` on that group (rotates around the sprite's bottom edge, so the base stays planted)
- Gesture animations (attack/hurt/dodge/parry) are **time-fitted to their state window**: `_state_tempo` = animation length ÷ window, so the whole cycle — including the hit/extension frame — actually reaches the screen. Never cap that ratio below what the longest cycle needs (regression: `tests/attack_anim_probe.tscn`)
- No Python scene generators

---

## 2. Tileset craft (arrange tiles so it looks good)

| Rule | Why |
|------|-----|
| **16×16 source**, scale 2–3 | CraftPix/Kenney standard |
| **Floor = one tile** (or 2 variants max) | Noisy carpet reads as AI slop |
| **Wall cap + face** | Cap when floor north; face when floor south |
| **70–85% walkable** combat floor | Readability (research) |
| **Props against walls/corners** | Not floating mid-arena |
| **Y-sort actors**, not floors | Depth without glitches |
| **Collision 1:1 with visual** | Player doesn't clip into art |
| **Grayscale silhouette test** | Hero/torches/boss must read |

**Workflow:** extract 16px cells → atlas or TileMapLayer → paint floor uniform → wall rule → props last.

---

## 3. AI-assisted beauty (use AI, don't let it invent)

| Do | Don't |
|----|-------|
| AI for **research, drafts, naming, copy** | AI inventing palette/lore that fights DESIGN.md |
| AI **style transfer** only if palette locked | Random neon dungeons |
| AI **variation** on approved tiles | New art style per district |
| Human/AI **screenshot + compare** to reference | Ship without grayscale test |
| Prompt AI with **exact hex + tile size** | "cool dungeon" |

**Beauty checklist after any AI pass:**
1. Palette still ≤40 colors, accent `#E8A040` only  
2. Floor uniform  
3. Silhouette test  
4. Player scale ~1–1.5 tiles  

---

## 4. Tool usage (correct tools)

| Task | Tool |
|------|------|
| Run game / import | Steam Godot `godot.windows.opt.tools.64.exe` |
| Screenshot | `tests/*_shot.tscn` + viewport save_png |
| Tile inspect | Pillow grid contact sheet |
| Docs | Markdown in `docs/` + `research/` |
| Skills catalog | `docs/SKILLS.md` (player) · this file (agent) |
| Playbook | `research/game-craft-playbook/PLAYBOOK.md` |
| Goal | `GAMEPLAY_GOAL.md` first |

**Steam Godot** needs Steam running. Headless `--import` after new PNGs.

---

## 5. Definition of done (any tile/room/UI task)

- [ ] Loads without parse errors  
- [ ] Grayscale silhouette OK  
- [ ] Floor not noisy  
- [ ] No clip through walls  
- [ ] Screenshot vs reference pack  
- [ ] No new systems unless Must in MoSCoW  
