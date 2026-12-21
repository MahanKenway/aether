# Checklist: Transition Robustness & Fairness (002)

**Feature:** 002-plane-gate · **Focus:** the transition verb must never trap, bounce, or lie to the player.

- [x] CHK001 — Every gate arrival lands ≥60px from its own trigger (no instant re-fire). (FR-005/006/007, SC-005)
- [x] CHK002 — Every gate arrival lands on walkable ground verified against the scene's collision (shaft placer falls back to Spawn_ShaftEntry, not void).
- [x] CHK003 — Two overlapping travel requests resolve in order (SceneManager queue) with no lost or duplicated hops. (Edge case, SC-005)
- [x] CHK004 — The fast-fade path is the only change to scene_manager travel; every existing caller keeps the default 0.4s fade (no behavioral regression for ordinary doors). (FR-003)
- [x] CHK005 — The gate prop never floats: base row is a solid floor row in the painter's own audit data. (FR-004)
- [x] CHK006 — The 001 probe (9 checks) is re-run unmodified and stays green — gates must not sit on the R1 spawn path. (FR-011, SC-004)
- [x] CHK007 — No new save flags / no quest data changes (pure scene wiring; old saves keep loading). (Edge cases)
- [x] CHK008 — Direct F6 boot of every touched scene still applies the correct camera profile (lazy detection, guarded for legacy player). (Edge cases)
- [x] CHK009 — Labels name the destination in-world (same pattern as Brasswater door labels); no UI-chrome tooltips. (FR-009, diegetic rule)
- [x] CHK010 — Camera mode flips exactly at the verb: SIDE_SCROLL asserted after shaft arrival, TOP_DOWN after city/brasswater arrival. (FR-008, SC-002/003)
- [x] CHK011 — Death mid-chain still respawns at the last checkpoint (001 flow untouched by gate nodes). (Edge cases)
- [x] CHK012 — The brasswater CryptExit pending-spawn handler lands the player at the shaft gate plaza, and east_dungeon stays reachable via the separate riser. (FR-005, Q3 decision)
- [x] CHK013 — Out-of-scope guard: no crypt floor scene, no ability gates, no Undercroft payload in this feature. (FR-012)
- [x] CHK014 — Fade ≤0.3s is measured, not assumed (probe samples transition timing). (SC-001)

**Result:** 14/14 addressed at plan time — items verified during implement; any failure reopens the checklist.
