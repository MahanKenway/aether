extends RefCounted
## Pure, asset-free deterministic rules. Never consumes the game's global RNG.
const ENEMY_CAP := 8

static func phase(hp: int, maximum: int) -> int:
	var ratio := float(hp) / float(maxi(1, maximum))
	return 3 if ratio <= 0.33 else (2 if ratio <= 0.66 else 1)

static func slots(alive: int, reserved: int = 0) -> int:
	return maxi(0, ENEMY_CAP - alive - reserved)

static func allow_ranged(melee: int, ranged: int) -> bool:
	return (ranged + 1) * 3 <= melee

static func flank(index: int, count: int, radius: float) -> Vector2:
	return Vector2.from_angle(float(index) * TAU / float(maxi(1, count))) * radius

static func ranged_direction(distance: float) -> float:
	return -1.0 if distance < 260.0 else (1.0 if distance > 340.0 else 0.0)

static func may_flee(courage: float, elite: bool, boss: bool, enraged: bool) -> bool:
	return courage < 25.0 and not elite and not boss and not enraged

static func loot_tier(roll: float, drought: int) -> int:
	# 90.5% common, 8% rare, 1.5% epic. Rare-or-better on kill 12.
	return 2 if roll < 0.015 else (1 if drought >= 11 or roll < 0.095 else 0)

static func stage_lines(stages: Dictionary, stage: int, fallback: Array[String]) -> Array[String]:
	var raw: Variant = stages.get(stage, stages.get(str(stage), null))
	if not raw is Array or raw.is_empty():
		return fallback
	var result: Array[String] = []
	for line in raw:
		if line is String:
			result.append(line)
	return fallback if result.is_empty() else result

static func follow_speed(distance: float, base: float) -> float:
	return 0.0 if distance <= 70.0 else base * (1.4 if distance > 220.0 else 1.0)

static func speed_multiplier(swift: bool, burst: bool, aura: bool) -> float:
	return (1.2 if swift else 1.0) * (1.25 if burst else 1.0) * (1.2 if aura else 1.0)

static func windup(heavy: bool, panic: bool, delayed: bool) -> float:
	return (0.45 if heavy else 0.35) + (0.25 if panic else 0.0) + (0.35 if delayed else 0.0)

static func patterns(rng: RandomNumberGenerator, previous: int) -> PackedInt32Array:
	var values := PackedInt32Array([0, 1, 2])
	for i in range(2, 0, -1):
		var j := rng.randi_range(0, i)
		var temp := values[i]
		values[i] = values[j]
		values[j] = temp
	if values[0] == previous:
		var temp := values[0]
		values[0] = values[1]
		values[1] = temp
	return values

static func affixes(rng: RandomNumberGenerator, count: int, slime: bool) -> Array[String]:
	var pool: Array[String] = ["swift", "brutal", "siphon"]
	if slime:
		pool.append("splitter")
	var chosen: Array[String] = []
	for i in mini(clampi(count, 0, 2), pool.size()):
		var index := rng.randi_range(0, pool.size() - 1)
		chosen.append(pool[index])
		pool.remove_at(index)
	return chosen
