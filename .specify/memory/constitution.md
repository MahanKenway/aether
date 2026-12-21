# Aether Constitution

## Core Principles

### I. Phase-Faithful Development
`docs/SLICE_PLAN.md` is the law. Features are implemented phase by phase, in plan order; no phase starts before its predecessors' acceptance checks pass. Each phase ends with measurable proof, not vibes.

### II. Verify In-Engine
Every gameplay change must be proven by: (1) a clean headless import (`godot.windows.opt.tools.64.exe --headless --path . --import`, zero script/parse errors) and (2) in-engine evidence — screenshot captures via the runner, or an acceptance probe (`Input.action_press` simulators like `tests/phase12_accept_probe.gd`) with numeric metrics. "It compiles" is not verification.

### III. Acceptance Probes Over Eyeballing
Behavioral claims (jump feel, gates, gauges) need scripted probes with PASS/FAIL + metrics committed under `tests/`. Gate designs must make the impossible case measurable (e.g. a wall taller than a single jump but clearable with Boost).

### IV. Respect Authored Content
Hand-built scenes the user authored (cities, layouts, art direction) are sacred. Never redesign, relocate, or regenerate them without an explicit instruction. Bug fixes are surgical: minimal diffs, no adjacent refactors, no opportunistic rewrites.

### V. Feel Is a Feature
Game-feel parameters (coyote time, jump buffering, apex hang, animation tempo-sync) are first-class, tunable exports — never magic numbers buried in logic. Player-facing text and UX copy follow the established Persian-language, steam-punk identity.

### VI. Simplicity And YAGNI
Prefer editing existing files over creating new ones. New systems (AI, UI widgets) listen to existing signals and reuse existing resources instead of duplicating state. Cut features that don't serve the current phase; log deliberate cuts.

### VII. Keep The Build Green
After every change set: headless import must be error-free, and the last known-good screenshots must still match behavior. If a change breaks a previously passing probe, fixing that regression precedes new work.

## Quality Gates

- **Gate 1 (before implement):** spec + plan written under `specs/<branch>/`; ambiguities resolved via clarify, not guessed.
- **Gate 2 (before done):** acceptance probe green OR screenshots reviewed; import clean; regression scene booted.
- **Gate 3 (convergence):** no leftover TODOs from the phase; CUT_LOG/decisions recorded; constitution unchanged unless a principle truly evolved.

## Governance

This constitution supersedes ad-hoc decisions. Amendments require explicit user approval and a note in this file. All phase artifacts live under `specs/`; reports and probes live under `tests/`.
