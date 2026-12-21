# Checklist: Hazard Fairness Requirements Quality

**Purpose**: Validate the requirements quality of the hazard-fairness dimension of the Steam Shaft spec (standard depth; reviewer-owned)
**Created**: 2026-09-15
**Feature**: [spec.md](../spec.md)

> `[x]` means the reviewer determined the requirements-quality criterion is satisfied. It does NOT mean implementation is complete. `/speckit.implement` reads checklist state but does not modify markers.

## Requirement Completeness

- [ ] CHK001 - Are telegraph requirements defined for every hazard type placed in the wing (vent buildup AND spike rhythm), not only vents? [Completeness, Spec §FR-005]
- [ ] CHK002 - Are requirements defined for hazard phase offsets between adjacent vents (rhythm vs. wall-of-death)? [Gap, Spec §FR-005]
- [ ] CHK003 - Is the in-scene resonance refill source's reachability requirement quantified (reachable without Boost, from the gap's landing side)? [Completeness, Spec §FR-010]

## Requirement Clarity

- [ ] CHK004 - Is "readable hazard timing" quantified beyond the stock actor timings (e.g., minimum recovery space between hazards on the climb route)? [Clarity, Spec §FR-005]
- [ ] CHK005 - Is "authored hazards only" death attribution auditable — does the spec define what evidence distinguishes a hazard death from a geometry death? [Clarity, Spec §FR-003, SC-004]

## Requirement Consistency

- [ ] CHK006 - Do the one-room respawn rule (SC-003) and the mini-checkpoint placement (FR-011) agree on which rooms sit below vs. above the pre-climb checkpoint? [Consistency, Spec §SC-003, §FR-011]
- [ ] CHK007 - Are the boost-gap margins (SC-002, ≥10% both sides) consistent with the data-model constraint (×0.9) and the Phase 2 measured arcs? [Consistency, Spec §SC-002, Data Model §Boost gap]

## Acceptance Criteria Quality

- [ ] CHK008 - Can "checkpoint round-trip" be objectively measured without human judgement (respawn anchor identity + route completion flag)? [Measurability, Spec §SC-003]
- [ ] CHK009 - Can "deaths only from real hazards" be measured by the probe (death source logging), and is that evidence source named? [Measurability, Spec §SC-004]

## Scenario Coverage

- [x] CHK010 - Are requirements defined for dying during the boost-gap crossing itself (above the void, no checkpoint below)? [Coverage, Edge Case — resolved: added to Spec §Edge Cases 2026-09-15]
- [ ] CHK011 - Are requirements defined for hazard contact during checkpoint interaction (vent erupting while the player stands in the safe-point zone)? [Coverage, Exception Flow, Spec §FR-004]
- [ ] CHK012 - Are requirements defined for the player reaching the bottom landing with zero checkpoints taken (no death, full clear run)? [Coverage, Alternate Flow, Spec §FR-011]

## Edge Case Coverage

- [ ] CHK013 - Is the hazard-clear spawn zone requirement defined against the FULL hazard cycle (spawn remains clear during erupt phase, not just idle)? [Edge Cases, Spec §FR-004, Data Model §Geometry Contract 5]
- [ ] CHK014 - Are requirements defined for sequence-break attempts (skipping rooms via geometry) — fail-safe behavior rather than undefined? [Edge Cases, Spec §Edge Cases]

## Dependencies & Assumptions

- [ ] CHK015 - Is the assumption that stock hazard actors remain unmodified validated against the fairness requirements (does any fairness need require an actor change, which Constitution IV forbids silently)? [Assumption, Spec §Assumptions]
- [ ] CHK016 - Is the dependency on the existing respawn flow named with its failure mode (what happens on respawn if no anchor was ever set)? [Dependency, Spec §FR-011]
