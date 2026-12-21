# Feature Specification: Steam Shaft (the one side-scroll wing)

**Feature Branch**: `001-steam-shaft`

**Created**: 2026-09-15

**Status**: Draft

**Input**: User description: "Phase 3 of SLICE_PLAN — build the Steam Shaft: the game's single side-scroll wing. 6–8 rooms in sequence: climb tutorial → Boost gap → vent-hazard climb → safe room (checkpoint) → bottom landing into the crypt. Reuses existing steam vent hazards, spike strips, and safe points. Room grammar from the dungeon-design report: combat floors 70–85% walkable, corridors 3–5 tiles wide, 2–3 tile door landings. Wisp Boost and Vent verbs (already built) get their first real level design. Acceptance: playable top-to-bottom; deaths only from real hazards; checkpoint round-trips."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Climb the shaft top-to-bottom (Priority: P1)

A player enters the Steam Shaft and descends/climbs through 6–8 connected rooms to the bottom landing. The journey teaches climbing first (safe ground, obvious ledges), then asks for a Wisp-Boost crossing that is impossible without the verb, then presents a vertical climb threaded with steam-vent hazards and spike strips, and finally arrives at a restful safe room and the bottom landing that will connect to the crypt. Every fall that kills comes from a real, visible hazard — never from unfair geometry, invisible walls, or janky feel.

**Why this priority**: This wing is the spine of the slice path; without it the diegetic transitions (Phase 4) and the crypt (Phase 5) have nothing to connect to. It is also the first real level design for the Boost/Vent verbs — if the verbs don't hold up here, everything downstream is built on sand.

**Independent Test**: Boot the shaft scene directly and play it start to finish without touching any other scene. Delivers: a complete, replayable traversal wing that exercises the game's core movement feel.

**Acceptance Scenarios**:

1. **Given** the player at the shaft entrance, **When** they play through all rooms to the bottom landing, **Then** the route is completable using only the intended verbs (jump, variable jump, Boost) and no route requires abilities outside this slice.
2. **Given** the Boost-gap room, **When** the player attempts the crossing with a normal jump only, **Then** they fail (gap measured wider than a single jump arc), and **When** they use Wisp Boost, **Then** they cross.
3. **Given** the vent-hazard climb, **When** the player is hit by steam vents or spikes, **Then** damage/death comes only from those authored hazards, and hazard timing is readable (telegraphed, rhythmic) rather than random.
4. **Given** the safe room mid-wing, **When** the player stands on the safe point, **Then** it restores/heals and sets a checkpoint consistent with the game's existing safe-point behavior.

### User Story 2 - Checkpoint round-trips (Priority: P2)

A player who dies in the vent-hazard climb (or any later room) respawns at the last activated checkpoint and can immediately retry the segment — the run never sends them back to the very start of the wing for a mid-wing death, and never strands them in a state where the remaining route is impossible from the checkpoint.

**Why this priority**: The shaft's hazard density makes fair retries essential; broken checkpoint flow would turn every lesson room into a punishment loop.

**Independent Test**: Die deliberately after activating the safe room's checkpoint; verify respawn location, retry viability, and that a full round-trip (checkpoint → death → respawn → continue → finish) is possible.

**Acceptance Scenarios**:

1. **Given** a checkpoint activated at the safe room, **When** the player dies in a later room, **Then** they respawn at that checkpoint with the route from it fully completable.
2. **Given** the player has never activated any checkpoint, **When** they die, **Then** they respawn at the shaft entrance and the whole wing remains completable from there.

### User Story 3 - The wing teaches without words (Priority: P3)

A first-time player reaches the Boost gap having already internalized the climb from the tutorial rooms, so the gap reads as "the game asking for the new verb" rather than a wall. Signposting is environmental (ledge design, hazard rhythm, wisp behavior) rather than text walls.

**Why this priority**: The wing doubles as the tutor for the game's signature verbs; if players understand it silently, later gates (Phase 5 ability-gates) will inherit that vocabulary.

**Independent Test**: Observe (or probe) a fresh traversal: the first Boost requirement is preceded by a lower-stakes Boost opportunity, and no room requires knowledge the player hasn't been given.

**Acceptance Scenarios**:

1. **Given** a fresh player at the entrance, **When** they reach the first mandatory Boost gap, **Then** they have already passed at least one optional, low-cost Boost opportunity earlier in the wing.
2. **Given** any hazard room, **When** the player observes before acting, **Then** hazard cycles are visually telegraphed (e.g., vent buildup) so deaths feel earned, not random.

### Edge Cases

- What happens when the player dies to a hazard mid-climb above the safe room — is there an earlier fallback checkpoint, or does the wing accept entrance respawn for that stretch?
- What happens when the player reaches the bottom landing in this phase (the crypt scene does not exist yet)? The landing must be a safe terminal area, not a hole that drops the player into nothing.
- What happens when the player enters the wing with an empty Resonance gauge at the Boost gap — is there resonance available before the gap, or a safe fallback route back to refill?
- What happens when the player attempts to skip rooms (sequence breaks) — the wing must not require them, but must not crash or soft-lock if geometry allows a shortcut.
- What happens when the player dies mid-Boost-gap crossing (over the void) — respawn routes to the last anchor (entry spawn if none was taken), and the gap must remain retryable from the respawn side without soft-lock.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The wing MUST contain 6–8 rooms in the authored sequence: climb tutorial → Boost gap → vent-hazard climb → safe room (checkpoint) → bottom landing (intermediate rooms allowed to hit the room-count target).
- **FR-002**: The Boost gap MUST be geometrically impossible with a single jump and completable with Wisp Boost, with the margin verified numerically (gap width vs. jump arc vs. Boost-extended arc).
- **FR-003**: All deaths in the wing MUST be attributable to authored hazards (steam vents, spike strips, falls into hazard pits) — zero deaths from collision bugs, soft-locks, or unfair geometry.
- **FR-004**: The safe room MUST function as a checkpoint via the existing safe-point behavior (heal + state cleanse + checkpoint set) and MUST be hazard-clear at its spawn area.
- **FR-005**: Hazard timing (vent cycles, spike rhythms) MUST be fixed/readable and telegraphed, not random; a player can learn the rhythm.
- **FR-006**: Room geometry MUST follow the room grammar: combat/floor rooms 70–85% walkable, corridors 3–5 tiles wide, door landings 2–3 tiles deep.
- **FR-007**: The bottom landing MUST be a safe terminal area in this phase (no drop into void; no required exit to a nonexistent scene).
- **FR-008**: The wing MUST render and play under the side-scroll camera profile with the movement feel parameters (coyote time, jump buffer, apex hang) active throughout.
- **FR-009**: The wing MUST be independently bootable for testing (direct scene load) without requiring the full game flow.
- **FR-010**: Resonance economy in the wing MUST make the Boost gap fair: a resonance refill source MUST exist in the scene before the gap, so a player arriving with an empty gauge walks back, refills, and retries — the refill is part of the level design (decided in clarify: in-scene refill).
- **FR-011**: Checkpoint respawn MUST place the player at a hazard-clear position and MUST make the remaining route completable from that point. A mini-checkpoint MUST exist before the vent-hazard climb so death during the climb never sends the player back to the shaft entrance (decided in clarify: mini-checkpoint; SC-003's one-room rule holds for the climb).
- **FR-012**: The wing's entry point in this phase is a temporary test entry (direct scene boot with a defined spawn) — the real connecting door is Phase 4 work and MUST NOT be built now (decided in clarify: test entry only).

### Key Entities *(include if feature involves data)*

- **Steam Shaft (wing)**: A single side-scroll level; sequence of rooms with an authored order, one side-scroll camera profile, entry and terminal areas.
- **Room**: A traversal unit with a grammar (walkable %, corridor width, landing depth), hazards, and optional verbs required.
- **Checkpoint (safe point)**: Existing restorable state location — sets respawn, heals, cleanses status.
- **Hazard (steam vent / spike strip)**: Existing reusable danger actors with telegraphed, fixed timing.
- **Boost gap**: A traversal challenge whose width sits between single-jump range and Boost range.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The wing is completable start-to-finish; a scripted traversal probe reaches the bottom landing with zero unintended deaths (deaths only at authored hazards).
- **SC-002**: The Boost gap failure margin is numerically proven: single-jump arc < gap width < Boost arc, with at least a 10% margin on both sides.
- **SC-003**: A checkpoint round-trip (checkpoint → death → respawn → completion) succeeds; respawn-to-death distance never exceeds one room.
- **SC-004**: 100% of hazard kills in a probe run trace to authored hazards with telegraphed timing.
- **SC-005**: Booting the wing directly produces zero script errors and a clean headless import.
- **SC-006**: Room grammar holds on audit: all floor rooms within 70–85% walkable, all corridors 3–5 tiles wide, all landings 2–3 tiles.

## Assumptions

- Boost and Vent verbs, the Pressure/Resonance gauge, jump feel parameters (coyote/buffer/apex hang), and the side-scroll camera profile all exist and work (Phase 1+2 complete and verified).
- Existing hazard actors (steam vent, spike strip) and safe point are reusable as-is; any small extensions keep their current contracts.
- The crypt scene does not exist yet; the bottom landing is a terminal area until Phase 4/5 connect it.
- Difficulty tuning follows the slice plan's "juice clarifies or dies" rule — no decorative difficulty.
- Visual style follows the established steam-punk identity and the painter approach in DESIGN.md (no per-tile sprites).

**Feature readiness**: Clarifications resolved (3/3 answered 2026-09-15); ready for `/speckit.plan`.
