# BRASSWATER: layered industrial city

A rebuilt Godot 4.3+ exterior-city prototype based on the generated city and asset sheet from this conversation. This is a usable source package, not a promise of production-complete game content or an engine-tested release.

## Start here
1. Extract the entire ZIP, preserving folders.
2. Install/open Godot 4.3 or newer, Standard edition. No .NET or plugins required.
3. Import `Brasswater/project.godot` in the Project Manager.
4. Let Godot import the textures, then press F6 with `scenes/Brasswater.tscn` open, or F5 to run the project.
5. The main scene is already assigned. The player starts in Meridian Market.

## Controls
- WASD or arrows: walk. Shift: run.
- Right mouse button on clear ground: A* navigation.
- Mouse wheel: camera zoom. Tab: whole-city overview / return.
- N: daylight/night tint and local lamps.
- R: show/hide separated upper roof overlays.
- E: inspect a nearby named exterior. This does not enter interiors.
- M: mute/unmute the generated industrial ambience. Escape: cancel a route / close overview.

## What is included
- One continuous 3584 x 2688 reconstructed city, 8 connected districts.
- 68 placed building instances, 183 total placed environment objects.
- 58 source environment PNGs: original extracted parts, assembled buildings, color variants and newly drawn props.
- 13 full-resolution art layers, including a static reference frame for effects.
- OpenRaster layered source: `Brasswater_Layered_Source.ora`, editable in Krita or GIMP.
- 6 industrial animation families: steam, furnace, sparks, water ripples, lamp glow, drive gear. 44 effect frames total, individually exported and as strips.
- 76 placed animated effects, a water shader and toggleable local night lights.
- Four-direction mechanic avatar, 16 walking/idle frames, collision and camera.
- Footprint-based static collision and 16px A* navigation grid with both bridges left open.
- 32px terrain atlas, eight source terrain tiles and a configured TileSet resource for expansion.
- Editable main scene with 917 nodes and 64 reusable art/effect prefab scenes.
- Original generated reference images, JSON layout/animation manifests, navigation debug and build report.
- Original synthesized low-level industrial ambience; no external audio pack.

## Layer ownership
`Ground`: terrain, paving, ground details, canal water/banks, tracks, bridges and reconstructed floor slabs.
`Actors`: individually editable, foot-anchored structures, props and the Y-sorted player. Each building has separate facade/roof PNGs and an approximate collision footprint.
`OverheadPipes`: separate transparent network overlay.
`AnimatedIndustry`: editable AnimatedSprite2D effects and local lights.
`WaterBoundary` and `WorldBoundary`: collision geometry.
`HUD`: controls, district name and inspection notices.

The ORA contains art layers only, not Godot node metadata or animation timelines. Its effects layer is one reference frame. The GIF shows sample animation; the actual reusable frames and runtime SpriteFrames are in assets/animations and scenes/prefabs.

## Editing and expansion
Drag assets from `scenes/prefabs` into `Actors`. Keep an object's origin at its ground-contact point for Y sorting. Footprints should follow ground occupancy, not its entire drawn height. Roof source art is an upper/lower visual split, not a recovered original layered painting.

After moving existing structures or altering footprints, open the main scene, open `tools/rebuild_navigation.gd` in the Godot script editor, then use File > Run (editor script). Save the scene. This updates the A* grid and existing object anchor coordinates. For new structures, add their descriptive records manually to city_layout.json if you want inspection text. Do not rotate footprint nodes without reviewing navigation bounds.

The ready-placed city uses Sprite2D ground layers and individual environment nodes, NOT a fully terrain-painted TileMap. The TileSet is provided for future modular expansion; terrain autotile transition rules are not configured. `assets/layers` and the ORA are art-source exports, not live exports after editor changes.

## Honest limitations
- Godot was not installed in the build environment. Resource paths, image readability, polygon validity, spawn clearance and connectivity were checked, but the scene and scripts have NOT been run inside Godot. Perform the engine smoke test below before adopting this in your game.
- This is a reconstruction, not pixel-perfect extraction of every object in the original overview. Some silhouettes, density, details and materials differ. Procedural replacement props are simpler than the generated building artwork.
- Roof overlays are approximate visual separations. Hidden footprint slabs are invented placeholders, not furnished or enterable interiors. No quests, inventory, save/load, NPC schedules, sewer level, airship terminal gameplay or shop systems are implemented.
- Collision rectangles are conservative initial footprints, not pixel-perfect collider contours. Navigation is grid based, not a baked NavigationRegion2D mesh.
- Trains and boats are stationary environmental props with steam effects, not transportation systems. The crane is static. The gear, steam, furnace, sparks, lamps and water are animated.
- The source artwork has mixed apparent pixel sizes and architectural scales. PNG resampling uses nearest-neighbor, but this is not a manually repainted, rigorously uniform production pixel atlas. Some color-key edge cleanup may still be desirable.
- Static global layers cost memory; split into streamed chunks before targeting memory-constrained devices. No executable export templates/builds are included.

## Engine smoke test
1. Import and open the main scene. Check the Output/Debugger for parse/import errors.
2. Run F5. Move with arrows/WASD and test collision against a facade and canal edge.
3. Cross both bridges and right-click reachable streets on each bank.
4. Toggle map, zoom, roofs and night. Confirm you can return to the player camera.
5. Inspect steam, gears, furnace and ripples close up. Confirm loop timing and audio mute.
6. Review roof occlusion, building entrances and collider dimensions at your actual player scale.

## Provenance
The city and source sheet were generated during this conversation. This package reuses those images and adds procedural reconstruction, code and animation. No paid marketplace pack or web-reference imagery has been downloaded or bundled. Generated-image usage remains subject to the image service's applicable terms; this document does not assert third-party copyright clearance or exclusivity.
