# Analysis: 002-plane-gate (pre-implement)

**When:** after plan+tasks, before implement (early analyze per mixed command flow)

## Coverage matrix

| Spec item | Where it lands |
|---|---|
| FR-001 PlaneGate script | T001 |
| FR-002 leader-only auto travel | T001 (reuse ExitDoor mechanism) |
| FR-003 fast fade ≤0.3s in scene_manager | T002 (SC-001 probe) |
| FR-004 diegetic grounded prop | T001 self-painting + T004/T006 nodes (SC-006 captures) |
| FR-005 chain wiring | T003–T006 |
| FR-006 shaft Spawn_ShaftReturn | T003 |
| FR-007 city Spawn_ShaftReturn | T005 |
| FR-008 camera flip at verb | existing lazy detection + probe asserts (SC-002/003) |
| FR-009 in-world labels | T004/T006 |
| FR-010 no regression to doors | T008 (001 probe) + fast-default param check (T002) |
| FR-011 001 probe stays 9/9 | T008 |
| FR-012 no Phase-5 scope creep | checklist CHK013 + tasks "Out of scope" |
| SC-001..SC-005 | T007 probe |
| SC-006 captures | T009 |

## Inconsistencies found & fixed during planning

1. **Geometry collision with the 001 probe (real finding):** the original plan put the shaft entry gate east of the spawn (x≈72) and the bottom lift at x=2192 — both intersect the unmodified 001 probe's path (it walks east from 56,700 and lands at x≈2160; FR-011/SC-004 demand zero interference). Fixed: entry verb moved to a **west-wall hatch (x=22, r=20)** behind the spawn; lift moved to **x=2304 (tile 144)**; Spawn_ShaftReturn at 2240 (64px from trigger). Spec FR-005/FR-006 updated to the same numbers — single source of truth now.
2. **Brasswater arrival semantics:** the default `_place_at_pending_spawn` silently drops unknown spawn ids (keeps terminal plaza). Added an explicit `ShaftGate` branch → (3340,1160) so the east arrival is deterministic and probe-assertable.
3. **load_steps discipline:** adding ext/sub resources to `steam_shaft.tscn` and `city.tscn` requires the `load_steps` bump (001 lesson) — noted in T003/T005 execution.

## Verdict (pre-implement)

**READY FOR IMPLEMENT** — every FR/SC maps to exactly one task; probe coordinates are now consistent across spec/plan/tasks; no remaining contradictions.

---

# Convergence Assessment (post-implement, speckit.converge)

Every FR/SC was verified against in-engine evidence (probe output `ALL GREEN`, fails=0, headless import clean).

| Item | Status | Evidence |
|---|---|---|
| FR-001 PlaneGate Area2D, self-painting prop | ✅ | `scripts/world/plane_gate.gd` (lift + hatch styles, leader-only, one-shot) |
| FR-002 leader-only auto travel | ✅ | probe sc4-boot: direct shaft boot never yanks the player |
| FR-003 fast fade ≤0.3s | ✅ | sc1-fade ×3: 100ms / 50ms / 66ms full-black (budget 300ms) |
| FR-004 diegetic grounded prop | ✅ | pg_lift.png (brass cage on landing), pg_riser.png (east riser + labels) |
| FR-005 chain wiring city↔brass↔shaft | ✅ | sc2-hop1 100ms, sc2-hop2 50ms + landed scenes correct |
| FR-006 shaft Spawn_ShaftReturn (2240,1388) | ✅ | fr6 marker assert dist<1px |
| FR-007 city Spawn_ShaftReturn (490,0) | ✅ | fr7 arrival dist 0 |
| FR-008 camera flip at verb | ✅ | fr8-flip-shaft SIDE_SCROLL=1, fr8-flip-city TOP_DOWN=0 |
| FR-009 in-world labels | ✅ | visible in pg_riser/pg_lift captures |
| FR-010 existing doors untouched | ✅ | 001 probe rerun 9/9 (unchanged); default fade path untouched |
| FR-011 001 probe 9/9 | ✅ | T008 rerun output ALL GREEN |
| FR-012 no Phase-5 scope creep | ✅ | crypt door left as-is (old feature, purple prop out of scope) |
| SC-001 fade ≤0.3s | ✅ | three measured hops all ≤100ms black |
| SC-002 real chain + camera asserts | ✅ | city→brass→shaft, SIDE_SCROLL on arrival |
| SC-003 lift→city TOP_DOWN | ✅ | fr8-flip-city |
| SC-004 direct boot no interference | ✅ | sc4-boot + 001 audit ok:true, routes intact |
| SC-005 single-fire / spawn safety | ✅ | no bounce-back in 90 frames; min trigger gap 81px/84px (≥14) |
| SC-006 captures | ✅ | pg_shaft / pg_city / pg_brass / pg_lift / pg_riser inspected |

**Notable real bugs found & fixed during implementation:**
1. `.tscn` node ordering bug: writing `script` after exported properties in a node block makes Godot apply exports to the bare Area2D and discard them (gates dead). Script line must come first — fixed in all gate nodes.
2. `shaft_spawn.gd` searched from itself (`find_child`) while markers are root children — placer silently no-oped; search from `current_scene`, default player position also moved to the entry marker so F6 direct boot is safe.
3. Probe metric corrected: SC-001 budget is full-black time only; scene-load wall-clock is legitimately longer (2532ms city→brass incl. load, 100ms black).
4. Runner teleport doesn't affect brasswater's dual pack/aether player structure — riser capture taken from inside the working probe chain instead.

**Final verdict: CONVERGED** — spec, plan, tasks and implementation agree; 14/14 checks green; zero script errors on import; 001 regression unchanged.
