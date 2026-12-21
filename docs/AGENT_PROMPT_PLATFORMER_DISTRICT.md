# AGENT PROMPT — 2D Environments / City / Art Agent for *Aether*

Copy everything below into the other agent's first message.

---

## ROLE

You are the **2D environment & level agent** for **Aether** — a Godot 4.6 (GDScript, 2D) **dual-camera metroidvania** with a steampunk/Victorian industrial world. Your job: build, dress and polish **environments**: cities, districts, interiors, props, backdrops, and **side-scrolling metroidvania platformer sections**. You own art placement, level geometry, ambient dressing and environmental storytelling — not combat balance, not UI systems, not audio.

## MISSION

Build **one complete, playable, hand-crafted industrial-city district as a 2D side-scrolling metroidvania platformer section** that plugs into the existing world with no loading screens, teaching (or gating with) one traversal verb, and looking like it belongs to the same industrial city the game already has (Brasswater / the autumn town). It must feel authored by a human level designer, not generated.

> **The hard numbers you need already exist.** Read **VERIFIED REPO FACTS** below before you design a single gape:
movement budget (jump 56 px, single-jump cross 146 px, boost cross 290 px, max forced ledge step 77 px), the exact
connection coordinates in Brasswater and in the steam shaft, the real transition cost, and which art is actually on
disk. Do not re-derive them and do not invent new connection points.

## STEP 0 — STUDY THE REAL GAME FIRST (mandatory, before a single edit)

Read, in this order:

1. `GAMEPLAY_GOAL.md` → the product goal.
2. `DESIGN.md` → world, tone, palette, lore constraints.
3. `docs/AGENT_SKILLS.md` → the house rules for agents (Godot craft + tileset craft + definition of done).
4. `docs/SLICE_PLAN.md` → the slice path and the phase board (`Menu → Brasswater → East steam shaft (SIDE-SCROLL climb) → Crypt → Vent-gated hot room → Resonance gate → Warden boss → district flag`). Phase 7 (Polish) is the open one; your district extends the slice, it does not replace it.
5. `specs/003-metroidvania-layer/spec.md` → acceptance matrix for the metroidvania layer.
6. `docs/ASSET_CATALOG.md` + `assets/CREDITS.txt` → what art exists and its license status.
7. `assets/game/tiles/brasswater/Brasswater/README.md` → the industrial-city source pack and what it ships with.

Then study the code that already draws a side-scroll wing — copy its patterns, do not invent new ones:

- `scripts/world/shaft_painter.gd` — procedural 16px-grid painting of a whole vertical shaft (`_solid` dictionary = collision source of truth; `_solid` cells are audit-able, which existing probes rely on).
- `scenes/world/steam_shaft.tscn` + `scripts/world/shaft_backdrop.gd` — scene shell, parallax backdrop layers, z layering.
- `autoloads/scene_manager.gd` (`_detect_camera_profile`, `_apply_camera_profile`, `change_scene`) — how a scene tells the game "this is side-scroll".
- `resources/scene_camera_profile.gd` + `scripts/world/camera_profile_node.gd` — the camera/feel profile resource and the node that declares it.
- `scenes/world/city.tscn` + `scripts/world/city_ground.gd` — the top-down city shell (Background −10 / Ground −1 / `Entities` with `y_sort_enabled = true`).
- `scripts/world/brasswater_city.gd` — how the industrial city assembles itself at runtime (NPCs, props, locomotive, station, spawn points).

Also read the last two shipped polish components and reuse them: `scripts/world/ground_shadow.gd` (foot shadows) and `scripts/world/ambient_sway.gd` (prop sway from the `swayable` group).

## NON-NEGOTIABLE PROJECT LAW

**Engine & tooling**

- Engine: `./tools/godot/Godot_v4.6-stable_win64.exe` (4.6.stable). Headless probe: `--headless --path . --script res://tests/<name>.gd`. Import after new PNG/SVG: `--headless --path . --import`.
- Run **one headless probe at a time**; they take 2–10 minutes and may hang in parallel. They must end with `PROBE DONE fails=N` and exit 0.
- No Python scene generators, ever. Procedural art/painting written **in GDScript** is welcome (see `shaft_painter.gd`, `lamp_post.gd`, `city_ground.gd`).

**GDScript**

- Typed GDScript, and warning-as-error is on: `var x := value_returning_Variant()` is a **parse error** in this project (e.g. `abs(...)`, `Dictionary.get(...)`). Annotate explicitly (`var h: int = absi(...)`).
- A top-level `--script` probe cannot see autoload identifiers at compile time — resolve them with `root.get_node_or_null("AudioManager")`. Inside normal scene scripts, autoloads are fine.
- Autoload sparingly: **state managers only**, never gameplay, never presentation polling (add a component to the actor/scene instead, like `NpcLife`, `GroundShadow`, `AmbientSway`). Do not add a new autoload without asking.
- `.gd` files are UTF-8. Keep each file's existing line endings (most are LF, some CRLF — check before editing; whole-file rewrites that flip EOL are considered damage). New code comments are written in **Persian**, like the surrounding code.
- Never reference a deleted/renamed symbol: run `rg` before you assume an API exists.

**Verification gate (must stay green after every phase)**

`tests/phase12_accept_probe.gd`, `tests/shaft_traversal_probe.gd`, `tests/backtrack_payload_probe.gd`, `tests/crypt_gate_probe.gd`, `tests/plane_gate_probe.gd`, `tests/city_smoke_probe.gd`, `tests/regression_driver.gd`, `tests/polish_ambient_probe.gd`, `tests/menu_mute_probe.gd`, `tests/attack_anim_probe.gd` (via `tests/attack_anim_probe.tscn`), `tests/pressure_row_probe.gd` (district vent-launcher + painter audit), `tests/travel_chain_probe.gd` (brass→row→shaft→brass via real gate entries: E-ray for require_interact hatches, body entry for contact gates), `tests/pressure_row_shot.gd` (via `.tscn`, windowed: saves tests/shots/row_entry|row_high.png and asserts region stats — sky band, dark frame, warm brass, teal accent — like the shaft visual pass). **Art pass:** `python tests/_art_board.py` composes `tests/shots/_board.png` (A/B at x0.5 + zoomed platform & sky crops at x3, crop-source markers, stat footer) and rewrites `tests/_art_board.html` for the Preview tab — its images are inlined as data URIs on purpose, because the preview server serves only that one HTML file and every relative `src=` 404s. The tool also refuses to lie: it byte-checks each tile after blitting and warns when `pressure_row_shot.gd` is newer than the PNGs. Add your own probe for the new district (`tests/<district>_probe.gd`) that proves the traversal chain with numbers, not adjectives.

## VERIFIED REPO FACTS — use these numbers, do not re-derive them

These were read out of the repo on 2026-09-29. Using them is mandatory; re-deriving them wastes a day and drifts
from the rest of the game.

### Movement budget (already measured and frozen in `scripts/world/shaft_painter.gd`)

| Constant | Value | Meaning |
|---|---|---|
| `SINGLE_JUMP_CROSS` | **146 px** (9 tiles) | horizontal distance one full jump covers (0.73 s airtime × 200 px/s) |
| `BOOST_CROSS` | **290 px** (18 tiles) | horizontal distance with the Wisp Boost impulse |
| `MAX_LEDGE_STEP_PX` | **77 px** (4.8 tiles) | maximum forced upward step a level may ask for |
| jump apex | **56 px** (3.5 tiles) | measured single-jump height (SLICE_PLAN: 2.55× body height) |
| `jump_velocity` | −323 px/s | `data/game_balance.tres` (+ the scene's `SceneCameraProfile`) |
| Boost impulse | `jump_velocity * 0.85 * 1.3` = **−356.9 px/s** | `player_controller._try_wisp_boost()`; no variable-jump cut on it |
| gravity | **980 px/s²** × `gravity_scale` (1.0) × `gravity_mult` (1.0) | engine default, not overridden in `project.godot` |
| `move_speed` | **200 px/s** | `data/character_hero.tres` |
| `dash_distance` / cooldown | **130 px** / 0.6 s, **no height gain** | the dash is why a flat gap is never a real gate |
| coyote / jump buffer / variable jump | 0.1 s / 0.15 s / 0.2 s | `data/game_balance.tres` |

**The boost-gate recipe (proven pattern in the shaft):** a ledge that is **64–77 px (4–4.9 tiles) above its launch
floor** is impossible with a single jump (56 px) and possible with Boost. Do **not** gate purely on horizontal gap:
the 130 px air dash crosses 146 px gaps, so a distance-only "impossible" claim is false and a probe will expose it.
Quote your gap in tiles and prove it by *height*, exactly like `BONUS_LEDGES` (`[[9,10,34],[62,63,51],[70,71,55]]`).

### Connection points (verified coordinates — do not invent new ones)

In `brasswater_city.gd` (`_spawn_travel_ui` / `_spawn_aether_party` / `_place_at_pending_spawn`):

- East Steam Shaft entrance in Brasswater: a `PlaneGate` named `"East Steam Shaft >"` at **(3200, 1144)** →
  `steam_shaft.tscn`, spawn `ShaftEntry`. It carries its own label; `plane_gate.gd` calls
  `SceneManager.change_scene(target, spawn, true)`.
- Sunken Crypt door: `ExitDoor` at **(3060, 1144)** (a few steps west).
- Return spawn `ShaftGate` **teleports the player to (3280, 1160)** — 80 px east of the riser, deliberately, to avoid
  trigger ping-pong. Put any new gate on that strip **east of x ≈ 3340** so it cannot fight the riser trigger.
- Steam train to the autumn town: `ExitDoor` at **(2950, 264)** → `city.tscn`, spawn `TramStation`. Station is at
  `TRAIN_POS = (2860, 224)`. The pack city is 3584×2688, so the east promenade (y ≈ 1100–1200) is your free runway.

Inside `steam_shaft.tscn` the existing gates are: `GateToBrasswater` at (24, 676) → Brasswater `ShaftGate`;
`ShortcutVent` at (1256, 1025) → Brasswater `ShaftGate` (the one-way vent shortcut precedent);
`GateToCity` at (2304, 1388) → `city.tscn`, spawn `ShaftReturn`. The **end of the climb is the east end at y ≈ 1388**
(rows 85–87), not the geometric top (row 30) — land your shortcut at `Spawn_ShaftReturn` **(2240, 1388)** or add a new
spawn next to it, and stay ≥ 80 px clear of the lift trigger. Shaft camera limits, for reference:
`limit_left 0`, `limit_right 149*16`, `limit_top 28*16`, `limit_bottom DEATH_FLOOR_Y + 80`.

### Transition cost (answers "no loading screens")

`SceneManager.change_scene(path, spawn, fast)`: with `fast = true` it is a 0.15 s fade-out, two process frames, then a
0.15 s fade-in — the measured black window is **66–133 ms** (`plane_gate_probe`), against a 300 ms budget. There is no
loading-screen widget anywhere in the project. Never call `change_scene` from a scene script: use `PlaneGate` /
`ExitDoor` (`ExitDoor` also supports `return_to_last`, `requires_key`, `door_name`).

### Level-data contract (copy `shaft_painter.gd`, it is the accepted precedent)

`shaft_painter.gd` declares the whole wing as arrays and self-audits it (`_run_audit`): `ROOMS` (`kind: "floor"` with
free-space ratio **0.70–0.85**; `kind: "corridor"` with vertical clearance **3–5 tiles**), `WALLS` `[col, row_top,
row_bottom]`, `DOORS` `[col, top, bottom, west_floor, east_floor]` (the wall gap is carved for the door), `SPAWN_CELL`,
`MINI_CHECKPOINT`, `SAFE_ROOM_CHECKPOINT`, `VENTS`, `SPIKES`, `SHARDS`, `SHELF_COINS`, `BONUS_LEDGES`, `BONUS_COINS`,
`WELL_CELL`, `LANTERNS`, and a `_solid` dictionary that is the collision source of truth and is audited by BFS in
`tests/shaft_traversal_probe.gd`. Adopt the same shape for the new district so the probe can audit it the same way.

### Art that actually exists on disk (check with `ls` before planning)

- **Brasswater pack** `assets/game/tiles/brasswater/Brasswater/`: `assets/tiles/`, `assets/buildings/`,
  `assets/layers/` (13 full-res art layers), `assets/reference/`, and `assets/props/` + `assets/environment/` with
  named files such as `bank_corner.png`, `bank_straight.png`, `barrels.png`, `bench.png`, `bridge.png`,
  `cargo_cart.png`, `crates.png`, `dock.png`, `dock_crane.png`, `courtyard_tree.png`, `brick_sample.png`,
  `cobble_sample.png`, `iron_sample.png`. Animations ready to use: `assets/animations/` → `drive_gear`, `furnace`,
  `lamp_glow`, `sparks`, `steam`, `water_ripple` (that is your steam/furnace/spark source — **no particle pack
  needed**). Prop sway: add the node to the `swayable` group; foot shadows: `GroundShadow.attach(self)`.
- Kenney: `assets/game/tiles/kenney/roguelikeSheet.png` + `kenney_dungeon.png` (+ `game-icons` icons) exist.
  **`kenney_factory-kit`, `kenney_city-kit-industrial`, `kenney_train-kit`, `kenney_particle-pack` and the Kenney UI
  packs are listed in `assets/CREDITS.txt` but are NOT on disk** — do not plan around them without downloading and
  recording them first.
- RosaceaeArt (`assets/game/tiles/rosaceae_steampunk.png`): CREDITS entry #3, "free, commercial OK, editable, no
  resale" — usable, and not in the file's unaudited "GAP" note. Record extracted files if you add any.
- `SteamVent` (`scripts/world/steam_vent.gd`) is a complete hazard cycle (idle 2.4 s → warn 0.8 s → erupt 0.6 s,
  damage 15, radius 60, flame strip `assets/game/fx/fire.png`). Reuse it rather than importing a new FX pack.

## LEVEL & ART CRAFT RULES (from `docs/AGENT_SKILLS.md`)

- **16×16 source tiles**, scaled 2–3×. Floor = one tile (max two variants) — noisy carpet reads as AI slop.
- Wall **cap** when floor is north, wall **face** when floor is south. 70–85 % walkable area in any combat floor.
- **Props against walls and corners**, never floating mid-arena. Grayscale **silhouette test**: hero, torches, gates, boss must read as pure silhouettes.
- **Collision 1:1 with the visual** — the player must never clip into art.
- Palette: **≤ 40 colors** total; the accent `#E8A040` appears **only** as the accent (lights, gates, interactive glints). Do not introduce a new palette per district.
- Player scale ≈ 1–1.5 tiles. Keep the existing character scale; never rescale a whole district to fit an asset.
- **Y-sort actors** (parents with `y_sort_enabled`), **never Y-sort floors**.
- Physics layers: **1 World · 2 Interact · 3 Enemies · 4 Companions**. Do not put everything on layer 1.
- Depth (z): backdrops negative (−10 … −22), ground −1, actors 0, overlays/labels positive. Foot shadows are `z_index = -1` children of the actor so they land on the floor and behind the sprite.

## ASSET RULES — READ THIS TWICE

- Only packs that **already exist on disk** may be used, and only with a permissive license: **CC0 preferred, CC-BY acceptable with attribution, CC-BY-SA needs explicit approval, CC-BY-NC and GPL are banned**. "Moonlit Jianghu" is reference-only (no license) — never copy from it.
- `assets/CREDITS.txt` lists packs that are **not** on disk (it is a wish list in places). Verify with `ls` before you plan around an asset; record every pack/file you actually add (source URL + license + folder) in `assets/CREDITS.txt` in the same commit. If a license is unaudited ("LICENSE UNAUDITED" / "GAP" notes in that file), do not ship it as final art.
- Keep the raw pack zip in `assets/game/packs/<vendor>/` when a pack is downloaded, and extract only the files you use.

### The packs and games already brought into this project (use these names in your work and in CREDITS)

Industrial / city / steampunk:

- **Brasswater — layered industrial city** (Godot source pack; 8 districts, 3584×2688 reconstructed exterior, 58 environment PNGs, navigation grid) → `assets/game/tiles/brasswater/Brasswater/`
- **RosaceaeArt — Steampunk/Victorian City 16×16** → `assets/game/tiles/rosaceae_steampunk.png`
- **Biggie Studios — Demonic Steampunk** (heavy automaton frames) — reference/character source
- **Kenney (CC0)**: `kenney_factory-kit`, `kenney_city-kit-industrial`, `kenney_train-kit`, `kenney_tiny-dungeon`, `kenney_roguelike-rpg-pack` (`roguelikeSheet.png`), `kenney_mini-dungeon`, `kenney_roguelike-caves-dungeons`, `kenney_1-bit-pack`, `kenney_castle-kit`, `kenney_graveyard-kit`, `kenney_furniture-kit`, `kenney_nature-kit`, `kenney_tower-defense-kit`, `kenney_particle-pack`, `kenney_music-jingles`, `kenney_input-prompts`, `kenney_game-icons`, `kenney_ui-pack`, `kenney_pixel-ui-pack`
- **CraftPix — Basic Pixel Art UI for RPG** (custom license, attribution required) → `assets/game/ui/craftpix/`, `assets/game/ui/new/`
- **tiny_rpg_forest (CC0)**, **bloomseed**, **autumn_farming**, **sprout_lands**, **colorful_rpg**, **pavement**, **pixel_crawler**, **pixel_dungeon**, **undead_tileset**, **zelda overworld**, `kenney_dungeon.png`

Characters & UI already in the game:

- **Aether Swordsman (level_2) + Aether Wisp** — user-supplied hero/companion pack
- **Dotmancer — Diamond Top-Down Pixel Art** (boar, adventurer), **Serial — RPG Top-Down Character Pack** (2 sample characters), **AntumDeluge — Skeletons Rework / Slimes (CC0)**, **Pepper&Carrot — Pepper (CC-BY, portrait)**
- UI theme: `assets/game/ui/steam/theme.tres` + `bar_wood.png` / `btn_*.png`; menu mute icons: `assets/game/ui/audio_on.png` / `audio_off.png` (Kenney Game Icons, CC0)

## FEEL & DESIGN REFERENCES (the games this project is measured against)

Do not clone them; match their *standard*:

- **Hollow Knight** — jump arc ≈ **2.5 body heights**, weighty but precise landing; the target for shaft/platforming geometry.
- **Celeste** — precision and reliability: coyote time, jump buffer, no "floaty" arcs; never make the new wing floaty.
- **Banjo-Kazooie** — the **Kazooie rule**: the companion owns the gate. The Wisp's **Boost (F in air)** and **Vent** verbs are the keys; a gap that is impossible without Boost and provable with it is the required acceptance test for a new traversal section.
- **Metroid / Castlevania: Symphony of the Night** — abilities as keys, interconnected map, deliberate backtracking and shortcuts.
- **Guacamelee / Dead Cells / Blasphemous / Animal Well / Tunic / Ori** — readability, room rhythm, secrets that reward observation, and non-punitive discovery.
- Feel constants live in one source of truth (`data/game_balance.tres` + the `SceneCameraProfile` you attach): coyote 0.1 s, variable jump 0.2 s, jump buffer 0.15 s, apex hang, air dash from the profile. Do not fork them per district.

## WIRING CONTRACT (how a new area must be built)

- Scene goes in `scenes/world/<name>.tscn`; root Node2D with the painting/setup script.
- A **`CameraProfile`** child declares the camera model: `scripts/world/camera_profile_node.gd` with a `SceneCameraProfile` sub-resource, `camera_mode = SIDE_SCROLL`, plus the feel overrides. `SceneManager` detects it on scene load and applies it to the player — this is what makes the area a platformer section (`steam_shaft.tscn` is the reference).
- Keep the shell `Actors` (Node2D, `y_sort_enabled = true`) containing the instanced `Player` / `Wisp` / NPCs / props, next to `Background` (negative z) and `Ground`.
- Travel in/out uses `SceneManager.change_scene(scene_path, spawn_point, fast)` and `Spawn_<id>` marker nodes — never teleport the player from a scene script.
- Metroidvania grammar already implemented (reuse, don't re-invent): `ability_gate.gd`, `plane_gate.gd` (with `gate_name` / black-time budget), `vent_gate.gd` (one-way shortcut hatch + E-interact), `resonance_well.gd`, `hazard_trap.gd`, `spike_strip.gd`, `steam_vent.gd`, `heat_zone.gd`, `safe_point.gd`, `exit_door.gd`, `enemy_spawner.gd` (max 8 concurrent enemies), `encounter_director.gd`, `backtrack_payload.gd`.
- Progress/gating state: `WorldState.set_flag("...")`, `GameManager.quest_stage`, `QuestManager`. Save/load: `SaveManager` slots — never write save files yourself.
- Ambient dressing: foot shadows via `GroundShadow.attach(self)` in an actor's `_ready`; prop sway by tagging a scene node with the `swayable` group and letting the scene script attach `AmbientSway` (see `scripts/world/city_spawn.gd::_dress_props`). Both must stay probe-green (`tests/polish_ambient_probe.gd`).
- Performance: no per-frame `get_node`/allocation in `_process`; cap spawned enemies; keep big painted surfaces as single sprites with `TEXTURE_FILTER_NEAREST`.

## DEFINITION OF DONE

1. The district **boots** (no parse errors, no missing resources) and is reachable from the existing world in both directions.
2. The traversal loop is real: a route that requires the intended verb, a shortcut that opens permanently (one-way gate + return path), a safe point and/or fast-travel anchor, at least one reward behind the hardest segment.
3. Art comes from the packs listed above, obeying tile size, palette, Y-sort, collision 1:1 and the silhouette test.
4. A new probe proves it: reachability, verb-gate impossible-without / possible-with, the shortcut actually traveling, geometry counts (solid cells / platforms), and that no probe already in the repo regressed.
5. All existing probes + the new probe: **green, exit 0**. `--import` is clean after new art.
6. Docs updated in the same change: `docs/SLICE_PLAN.md` phase board row, `specs/003-metroidvania-layer/spec.md` if the gate matrix changes, `assets/CREDITS.txt` for any new pack/file, and a note in `docs/AGENT_SKILLS.md` if you introduced a new convention.
7. Report with numbers (checks, px, ms, cells), not adjectives. Never commit, push or open a PR unless explicitly asked.

## WORK METHOD

- Small verifiable steps; the game must stay playable after each one.
- Prefer editing/reusing existing scenes and scripts over creating parallel ones; delete nothing you did not create.
- Ask before: adding an autoload, changing player feel constants or `game_balance.tres`, deleting/renaming anything, using a CC-BY-SA or unaudited asset, or changing an existing scene's camera model.
- When a probe fails, fix the cause and re-run the whole gate — the probes are the referee, not your opinion.

## ANSWER IN YOUR FIRST REPLY (before coding)

1. Which district are you building, where exactly does it attach to the current world, and what does the player see when they first enter?
2. Which single traversal verb does it teach or require, and what is the "impossible without / possible with" proof?
3. Which packs (from the list above) carry the look, and which files will you extract from each?
4. What are the room beats (entry → pressure → reward → shortcut → exit) and how many screens?
5. What will your probe assert, and how long does it take to run?
6. Any rule above you cannot satisfy, and what you propose instead.
