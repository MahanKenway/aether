# Quickstart: 002-plane-gate

## Run the acceptance probe

```powershell
& "J:/SteamLibrary/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe" --path . --script res://tests/plane_gate_probe.gd
```

Expected: PASS lines for SC-001..SC-005 (fade budget, chain travel, lift return, 001 probe non-interference, single-fire), exit code 0.

## Re-run the 001 regression

```powershell
& "J:/SteamLibrary/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe" --path . --script res://tests/shaft_traversal_probe.gd
```

Expected: 9/9 checks green (gate nodes must not interfere with the R1 spawn path).

## Visual captures

```powershell
$env:SHOT_SCENE="res://scenes/world/steam_shaft.tscn"; $env:SHOT_OUT="tests/shots/pg_shaft.png"; $env:SHOT_TIMES="40"
& "J:/SteamLibrary/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe" --path . --script res://tests/screenshot_runner.gd
```

Repeat with `res://scenes/world/city.tscn` → `tests/shots/pg_city.png`, and Brasswater via its scene boot → `tests/shots/pg_brass.png`. Check: gate props stand on the ground, labels readable, no floating geometry.

## Manual smoke (editor)

1. F5 → main menu → start → autumn city → walk to DoorEast → Brasswater.
2. Walk east to the steam riser gate → instant (fast) hop into the shaft, side-scroll camera.
3. Ride the whole wing (or teleport probe) → board the bottom lift → back in the autumn city at the east spawn.
