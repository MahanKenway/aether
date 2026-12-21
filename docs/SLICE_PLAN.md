# SLICE PLAN — Aether Vertical Slice (Dual-Camera Spine)

> **خلاصه:** ساخت برش عمودی بازی — مسیر کامل منو تا باس با دو دوربین، یک گیج، و ویسپ — فاز به فاز با تست پذیرش.

**Status:** Approved 2026-09-13 · **Status sync:** 2026-09-26 (probe-proven; see table) · **Execution order:** strict, phase by phase · **Ship unit:** the slice path itself

---

## The slice path (this is the product)

```
Menu → Brasswater → East steam shaft (SIDE-SCROLL climb) → Crypt floor (TOP-DOWN)
     → Vent-gated hot room → Resonance gate → Warden boss → district flag → Brasswater reacts
```

A new player must traverse this with **zero loading screens**, **one gauge on screen**, and two new verbs learned in the world (Boost, Vent).

### Phase status board (synced 2026-09-26 — full table + gate matrix in `specs/003-metroidvania-layer/spec.md`)

| Phase | Verdict | Evidence (probe) |
|---|---|---|
| 1–2 · Feel + Boost | ✅ proven | `phase12_accept_probe` 6/6 (jump_buffer fixed & re-proven; arc tuned 2026-09-26 → 56px = 2.55× body, in contract) |
| 3 · Steam Shaft | ✅ proven | `shaft_traversal_probe` fails=0 (9 PASS + painter BFS audit) |
| 3.5 · City | ✅ proven | `city_smoke_probe` 4/4 |
| 4 · Plane gates | ✅ proven | `plane_gate_probe` ALL GREEN (2026-09-26: probe-side headless crash + no-quit fixed; black-time 66–133ms ≤ 300) |
| 5 · Crypt + ability gates | ✅ core proven · backtrack payloads shipped | `crypt_gate_probe` 18 checks fails=0 + `backtrack_payload_probe` 9 checks fails=0 (boost shelf R2 impossible-without/possible-with + magnet-locked coins; vent shortcut hatch → Brasswater, E-interact) |
| 6 · Warden + hub | ✅ proven (legacy chain) | `regression_driver` 25 PASS / 0 false (boss, vent, quest, save/continue) |
| 7 · Polish | ❌ not started | — |
| Platformer slice · Pressure Row | ✅ proven | `pressure_row_probe` fails=0 (8 checks: painter audit 0.74–0.84, vent-launch apex 211px = 3.8× jump, pressure-wall crossed only via vent V2) + `travel_chain_probe` fails=0 (20 PASS — 4 real gate entries brass→row→shaft→brass→shaft, full-black 66–83ms, spawn landings dist ≤7px) |

---

## Phase 1 — Platform feel pack  *(first move — risk-first)*

**Files:** `scripts/characters/player_controller.gd` (side-scroll block), `resources/scene_camera_profile.gd` (new exported feel params).

| Param | Value (from `research/platformer-companion/REPORT.md`) |
|---|---|
| Coyote time | **0.1s** |
| Variable jump | **0.2s** hold-clamp (release cuts rise) |
| Jump buffer | **0.15s** (reuse existing buffer pattern) |
| Apex hang | half gravity near apex |
| Jump arc | ≈ **2.5 body heights** (Hollow Knight lean, not floaty Celeste) |
| Air dash | from profile flag (already exported) |

**Accept test:** physics probe scene measures jump height/duration; frame captures prove coyote + buffer; top-down mode unchanged (regression check).

## Phase 2 — Wisp owns the bridge (Kazooie rule)

**Files:** `scripts/combat/companion_controller.gd`, `player_controller.gd` (F handling), one tutorial gap in Phase 3's shaft.

| Verb | Input | Effect | Cost |
|---|---|---|---|
| **Wisp Boost** | F in air | extra impulse; Wisp swoops beneath player | Resonance |
| **Wisp Vent** | F when overheat armed | clears overheat (pressure valve) | long cooldown |
| Follow (shaft) | passive | hard-follow, no free-roam pet AI | — |

**Accept test:** a gap impossible without Boost; Vent visibly clears the overheat gauge.

## Phase 3 — Steam Shaft (the one side-scroll wing)

**Files:** new `scenes/world/steam_shaft.tscn` + painter script per `DESIGN.md` (TileMapLayer, wall cap+face, props against walls); reuse `steam_vent.tscn`, `spike_strip.tscn`, `safe_point.tscn`.

Rooms (6–8): climb tutorial → Boost-gap → vent-hazard climb → **safe room (checkpoint)** → bottom landing into crypt.
Room grammar (dungeon-design report): combat floors 70–85% walkable, corridors 3–5 tiles wide, 2–3 tile door landings.

**Accept test:** playable top-to-bottom; deaths only from real hazards; checkpoint round-trips.

## Phase 4 — Diegetic transitions (the signature)

**Files:** new `scripts/world/plane_gate.gd` (Area2D + interact → instant scene change, fade ≤ **0.3s**, camera-profile flip on arrival, spawn-id alignment via existing exit/spawn mechanism); wire chain city ↔ brasswater ↔ shaft ↔ crypt.

**Rule:** transition is a verb on shared geometry (elevator/pipe) — never a cutscene, never a loading screen.

**Accept test:** whole slice path traversable with zero fades >0.3s; camera mode flips exactly at the verb.

## Phase 5 — Crypt floor + ability gates (top-down)

**Files:** new crypt scene(s) from the same painter; gate scripts.

- Entry hall + 2 combat rooms + **hot room**: steam jets block the corridor → **Vent is the hard gate** (ability-as-key).
- **Resonance Burst gate** seals the boss door (burst link already exists).
- Backtracking payload (metroidvania report): Boost re-opens a high ledge in Undercroft (secret chest); Vent opens a shortcut shaft ↔ Brasswater (loop closure).

**Visual pass 2026-09-28 (steampunk identity):** 3-layer procedural parallax backdrop (`shaft_backdrop.gd` — industrial sky w/ smokestacks+drifting smoke, machine wall w/ giant cogs+pipes+flickering windows, foreground depth frame of girders+chains) + diegetic machinery in-world (brass pressure gauges, half-sunk rotating wall cogs, live steam wisps at gap/hallway edges) + room-number stencils (WD P-orientation, minimal). **Non-linearity:** three optional boost-only ledges (R1 row 34, R3 rows 51/55 — each 64px above launch floor > 56px single jump) with real coin rewards; audit+robot-route kept green (R6 lesson: ledges must clear walker headroom).

**Visual pass 2 (2026-09-28, "why does it still look like brown mush"):** two structural bugs were killing the identity, not the palette. (1) `ShaftBackdrop` gave far+mid the **same `z_index`** and the mid layer drew an **opaque full-screen wall**, so the sky was painted over every frame — the visible "backdrop" was one flat brown rect. (2) The foreground layer was authored in half-height coords, so its near-black girder band landed **across the middle of the screen** and buried the level. Fixes: explicit z ladder (far −22 < mid −21 < scene 0 < fore 6), **screen-space authoring** (`_sx/_sy` convert a screen position into layer-local coords around `ANCHOR`, so content sits where it is written and drifts by `factor`/`vfactor`), and the **three-value depth rule**: bright hazy sky + dark factory silhouette at the horizon line, mid-value riveted plating with brass pipes/flanges/cogs/furnace windows below it, near-black girders as the frame. Also: the "hanging lamp" was `steam_sprites.png` at `Rect2(224,272,32,80)` — an **empty/blue** region, not a lantern (each lamp rendered as a blue blob); replaced with a procedural brass wall lamp. Real props from the found pack now in-world: `crucible.png` boilers (9 animated furnace spots), `conveyor.png` belt runs, brass **catwalk lips** on every walkable platform top + valve wheels on pipe columns, cogs from `cog.png`. Verified: `[Shaft][AUDIT] PASS`, `shaft_traversal_probe`/`backtrack_payload_probe` `fails=0`, `phase12` 6/6 (jump 56px untouched); `tests/shaft_shot.png` 52KB→76KB and `shaft_mid.png` 45KB→68KB (more detail on screen), region table now shows a bright sky band (~0.53–0.59) against 0.15 silhouette instead of a uniform 0.27 brown.

**Frame-time pass (2026-09-29, side-view was ~3fps on GT 720M):** root cause was per-frame `queue_redraw()` in all three `ShaftBackdrop` layers — ~265k primitives re-tessellated + re-uploaded every frame (77% of the frame, measured with `tests/frame_probe.gd`, kept as the perf probe). Fix: each layer bakes its static content **once** into an `ImageTexture` via SubViewport (5157→195 draw calls) and keeps only time-true elements (furnace flicker, chimney smoke, vent steam) in a small per-frame child. Baked output is pixel-equivalent to the old live painting (16-cell diff: 13 cells within ±0.02; the 3 differ only in flame/smoke animation phase). Numbers: 295.7→8.6 ms/frame avg (~34×, ~117fps), shaft_shot capture 61s→8.9s. Layout/gameplay untouched; shaft/backtrack/phase12 probes all green.

**Status 2026-09-26:** gate chain **built and probe-proven** (`crypt_gate_probe`, 18 checks): skill rune gate (x=-64, opens via `SkillLoadout.skill_unlocked` ← SkillTome pickup) → **hot room + steam vent gate (x=160)** — heat builds pressure through the real `add_pressure` path, gate opens **only** via real `EventBus.vent_used` from `_vent_overheat`; cool platform by the gate = readable diegetic filter → resonance seal (x=212, burst within 96px). Negative cases asserted (no vent without armed, no distant burst). **Backtrack payloads shipped** (`backtrack_payload_probe`, 9 checks fails=0): boost shelf in shaft R2 (cells 37–43 @ row 38, impossible without Boost, 3 magnet-locked coins behind) + one-way vent shortcut hatch R4→Brasswater (`require_interact` E-hatch → ShaftGate spawn). **Still missing:** Ghost-Step Undercroft ledge.

**Accept test:** gates truly block without the abilities; both payloads claimable on revisit.

## Phase 6 — Warden boss + hub reaction

**Files:** boss data `.tres` + controller + boss room; `autoloads/quest_manager.gd` final step; Brasswater NPC barks.

- Top-down Warden: **6–10× trash HP, adds over sponges**, Pressure-pattern phases; checkpoint at boss door.
- Defeat → flag `warden_felled` → Brasswater barks + quest completion (Hades hub loop).
- Save-version compat: backfill new flags exactly like `brasswater_intro` was handled.

**Accept test:** full end-to-end run: menu → Warden dead → city changes; save/continue round-trips clean.

## Phase 7 — Polish pass (only after the path works)

Diegetic pipe gauges (Tunic-style) · beacon heal-or-bank choice · grayscale silhouette test per new room · juice = clarity · one playtest variable at a time.

---

## Tracked risks

| Risk | Mitigation |
|---|---|
| Enemy steering breaks in side-scroll mode | profile-aware steering spike early (Phase 3) |
| New flags break old saves | backfill pattern (proven with `brasswater_intro`) |
| TileMap perf | DESIGN.md budget: TileMapLayer, never per-tile sprites |

## Cut-list this slice

No new districts · no multiplayer · no crafting · no skill-tree UI · no cutscenes >8s · no new currencies or map markers.

**Log every cut in `research/CUT_LOG.md`.**

---

## Next-step roadmap (added 2026-09-26 — from `research/peer-metroidvania/findings/F1.md` picks, ordered)

Peer patterns P1–P8 live in spec 003 with source/trust labels. Implementation order (each with its own probe check):

1. ~~**Jump-arc tuning to contract**~~ *(done 2026-09-26 — Balance `jump_velocity=-323`/`gravity_mult=1.0`; METRIC 56px=2.55×, all 5 probes green)*
2. ~~**Un-hang phase-4 probe**~~ *(done 2026-09-26 — root cause probe-side: headless viewport snapshot null-crash + missing quit on fail paths; chain + flips proven ALL GREEN)*
3. **Pause grid map** (P1+P3): cells per room, gate-locked cells, reveal-on-unlock; lives in existing pause panel. *(closes: orientation=0)*
4. **Safe-point collectible counter** (P4): text-only remaining shards/tomes per region. *(closes: backtrack visibility)*
5. **Fast travel after first city return** (P5): safe-point ↔ safe-point via existing transitions; boss-adjacent save guaranteed. *(closes: comfort layer)*
6. ~~**Backtrack payloads** (FR-004)~~ **done 2026-09-26**: Boost shelf R2 + vent shortcut hatch→Brasswater, `backtrack_payload_probe` 9/9, matrix rows in spec 003. *(closes: backtrack=0; remaining: Ghost-Step Undercroft ledge)*
7. **End-to-end crypt-chain probe** (FR-007): menu → all three crypt gates → Warden → hub reaction in one headless run. *(closes: phase-6 new-chain gap)*

Evidence discipline: WD-derived claims stay inside F1's trust labels; numbers always from `research/platformer-companion`.

---

## Agent rules (unchanged from playbook)

1. Read `GAMEPLAY_GOAL.md` before any feature — serve dual-camera + one gauge or cut it.
2. One change per playtest note. 3. Juice clarifies or dies. 4. Never cut the core loop or slice path; cut Could first.
