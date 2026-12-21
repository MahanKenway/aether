# Quickstart: Steam Shaft (testing the wing)

## Boot the wing directly (test entry, per FR-012)

```powershell
# Screenshot runner (windowed, real renderer) — 3 captures at frames 110/400/700
$env:SHOT_SCENE="res://scenes/world/steam_shaft.tscn"; $env:SHOT_OUT="tests/shots/shaft.png"; $env:SHOT_TIMES="110,400,700"
"J:/SteamLibrary/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe" --path . --script res://tests/screenshot_runner.gd

# Headless import gate (must print zero script/parse errors)
"J:/SteamLibrary/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe" --headless --path . --import
```

## Acceptance probe (traversal with metrics)

```powershell
"J:/SteamLibrary/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe" --path . --script res://tests/shaft_traversal_probe.gd
```

Probe reports per check: `PASS`/`FAIL` + metric. Checks: full traversal reaches bottom landing; boost-gap margins (single-jump < gap×0.9, gap < boost×0.9); deaths only at authored hazards; checkpoint round-trip; respawn positions hazard-clear; room-grammar audit (walkable %, corridor widths) from the painter's self-audit log.

## Manual play checklist

1. Boot → player spawns at shaft entry (R1), side-scroll camera, jump feel active (coyote/buffer/apex).
2. Climb tutorial rooms: every ledge clearable with a single jump.
3. Boost gap: empty resonance → walk back to the in-scene refill source (FR-010), refill, boost across.
4. Vent-hazard climb: vents telegraph (0.8s buildup) before each eruption; spikes tick on a fixed rhythm.
5. Mini-checkpoint (pre-climb) and safe room (R4): interact → heal/cleanse UI, respawn anchor set.
6. Die deliberately after the safe room → respawn at safe room, one-room retry (SC-003).
7. Bottom landing: sealed rest area — no exit, no fall-through, no void.
