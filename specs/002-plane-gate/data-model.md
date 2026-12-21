# Data Model: Plane Gate (002)

## Entities

| Entity | Definition | Key attributes |
|---|---|---|
| **PlaneGate** | Area2D transition verb standing on world geometry | `target_scene: String`, `target_spawn: String`, `gate_name: String`, `flip_camera: bool = true`, `style: String = "lift"` (lift cage visual), trigger CircleShape2D r=34, one-shot `_used` per body-entered |
| **FastTransition** | SceneManager mode flag per request | `change_scene(path, spawn, fast:=false)` → tweens clamp to ≤0.15s each when fast; queue behavior identical |
| **Spawn marker** | `Spawn_<id>` Node2D in destination scene | `ShaftEntry` (56,700, exists), `ShaftReturn` shaft side (2240,1388 new), `ShaftReturn` city side (new, near DoorEast +≥60px), `ShaftGate` brasswater side (re-pointed CryptExit coords 3280,1160) |
| **Shaft placer** | `shaft_spawn.gd` on steam_shaft root | city_spawn.gd pattern: pending_position first, then `Spawn_<pending_spawn_id>` lookup, then default `Spawn_ShaftEntry` |

## Travel graph (this feature)

```
city.tscn --DoorEast (exists)--> brasswater_city.tscn (plaza spawn)
city.tscn <--Spawn_ShaftReturn (new marker) -- steam_shaft.tscn lift (R7 landing)
brasswater_city.tscn --east riser gate (re-pointed crypt door)--> steam_shaft.tscn @ShaftEntry
brasswater_city.tscn <--gate plaza 3280,1160 -- steam_shaft.tscn entry riser gate
steam_shaft.tscn entry riser --walk-in--> brasswater_city.tscn @ShaftGate
```

- DoorEast (city→brasswater) already exists — untouched.
- The 001 descent probe path (spawn → east → gap → ... → R7) is untouched; the lift only occupies the far-east landing cells.

## Invariants

1. Every arrival position ≥60px from any gate/door trigger center (no ping-pong).
2. One travel code path: ExitDoor and PlaneGate both end at `SceneManager.change_scene`; PlaneGate only adds `fast=true` and its own prop visual.
3. No new save flags, no quest data changes — pure scene wiring.
4. Gates stand on solid ground (entry riser base on R1 floor row 44; lift base on R7 floor row 87); never floating.
