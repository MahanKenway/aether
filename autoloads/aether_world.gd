extends Node
## Registry + integration boundary. No AI/ML, no input-event guessing.
## Set opt-ins before loading the city/arena. Existing .tres files remain unchanged.
const Rules := preload("res://scripts/systems/aether_rules.gd")
var seed_value: int = 4707
var npc_life_enabled: bool = false
var companion_life_enabled: bool = false
# --- AI Brain v1 (opt-in): مغز IAUS سه‌عاملی + برنامه‌ریز GOAP + دیالوگ داستانی NPC
var ai_brains_enabled: bool = false
var npc_dialogues_enabled: bool = true # دیالوگ‌های داستانی NPC فعال (تحویل اصلی این فاز)
var npc_profiles: Dictionary = {} # Stable npc_id -> {barks: {stage: [...]}, anchors: [...]}
var enemies: Array = []
var fighters: Array = []
var interactables: Array[Node2D] = []
var hazards: Array[Node2D] = [] # Explicit report/register API, not guessed tile internals.
var doors: Array[Node] = []
var door_original: Dictionary = {}
var door_owners: Dictionary = {}
var leader: Node2D = null
var camera: Camera2D = null
var combat_clock: float = 0.0
var coordination_until: float = -1.0
var coordination_next: float = 0.0
var oldest_attacker: Node2D = null
var center: Vector2 = Vector2.ZERO
var aura_origin: Vector2 = Vector2.ZERO
var aura_active: bool = false
var melee_count: int = 0
var fight_serial: int = 0
var spawn_serial: int = 0
var fight_active: bool = false
var potion_count: int = 0
var burst_spent: bool = false
var drought: int = 0 # Session-local; connect save/load explicitly for persistence.
var _dodge_times := PackedFloat64Array()
var _parry_times := PackedFloat64Array()
var _dodge_cursor: int = 0
var _parry_cursor: int = 0
var _bark_at: float = -1000.0
var _rng := RandomNumberGenerator.new()
var _slow_until: float = -1.0
var _old_scale: float = 1.0
var _transitioning: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_physics_priority = -100
	_rng.seed = seed_value
	_dodge_times.resize(32)
	_parry_times.resize(32)
	_dodge_times.fill(-1000.0)
	_parry_times.fill(-1000.0)
	EventBus.scene_transition_started.connect(_on_transition)
	EventBus.scene_transition_finished.connect(_on_transition_finished)
	# --- AI Brain v1: پروفایل‌های دیالوگ داستانی (فقط زیر فلگ opt-in) ---
	if npc_dialogues_enabled:
		NpcDialogues.apply_profiles()
	var timer := Timer.new()
	timer.wait_time = 0.2
	timer.ignore_time_scale = true
	timer.timeout.connect(_refresh)
	add_child(timer)
	timer.start()
	call_deferred("_refresh")

func _refresh() -> void:
	leader = get_tree().get_first_node_in_group("leader") as Node2D
	camera = get_viewport().get_camera_2d()
	fighters.clear()
	if is_instance_valid(leader):
		fighters.append(leader)
	for node in get_tree().get_nodes_in_group("companions"):
		if node is Node2D and fighters.size() < 8:
			fighters.append(node)
	for i in range(enemies.size() - 1, -1, -1):
		if not is_instance_valid(enemies[i]) or not enemies[i].is_inside_tree():
			enemies.remove_at(i)
	for i in range(interactables.size() - 1, -1, -1):
		if not is_instance_valid(interactables[i]):
			interactables.remove_at(i)
	for i in range(hazards.size() - 1, -1, -1):
		if not is_instance_valid(hazards[i]):
			hazards.remove_at(i)
	if fight_active and alive_count() == 0:
		fight_active = false
		restore_doors()

func _physics_process(delta: float) -> void:
	if get_tree().paused or _transitioning:
		return
	combat_clock += delta
	center = Vector2.ZERO
	melee_count = 0
	oldest_attacker = null
	aura_active = false
	var alive := 0
	for foe in enemies:
		if not is_instance_valid(foe) or not foe.is_alive():
			continue
		alive += 1
		center += foe.global_position
		var brain: Variant = foe.get("aether_brain")
		if brain == null:
			continue
		if not foe.enemy_data.is_ranged:
			brain.slot_index = melee_count
			melee_count += 1
		if oldest_attacker == null and brain.mode != brain.FLEE and brain.mode != brain.KNEEL:
			oldest_attacker = foe
		if brain.is_boss and foe.current_hp > foe.max_hp * 0.5:
			aura_active = true
			aura_origin = foe.global_position
	active_count = alive
	if alive > 0:
		center /= float(alive)

func _process(_delta: float) -> void:
	if _slow_until >= 0.0 and real_seconds() >= _slow_until:
		_restore_scale()

func real_seconds() -> float:
	return float(Time.get_ticks_msec()) / 1000.0

func register_enemy(foe: Node2D) -> int:
	if not enemies.has(foe):
		enemies.append(foe)
	spawn_serial += 1
	return seed_value + spawn_serial * 7919

func begin_fight() -> void:
	if fight_active:
		return
	fight_active = true
	fight_serial += 1
	potion_count = 0
	burst_spent = false
	_dodge_times.fill(-1000.0)
	_parry_times.fill(-1000.0)
	coordination_next = combat_clock
	coordination_until = -1.0
	for foe in enemies:
		if is_instance_valid(foe) and foe.get("aether_brain") != null:
			foe.aether_brain.reset_fight()

func alive_count() -> int:
	var total := 0
	for foe in enemies:
		if is_instance_valid(foe) and foe.is_alive() and not foe.is_queued_for_deletion():
			total += 1
	return total

func free_slots() -> int:
	# Synchronous add_child -> _ready -> registry; recheck before EVERY spawn.
	return Rules.slots(alive_count())

func report_dodge(actor: Node) -> void:
	if actor != leader or not fight_active or get_tree().paused:
		return
	_dodge_times[_dodge_cursor] = combat_clock
	_dodge_cursor = (_dodge_cursor + 1) % 32

func report_parry(actor: Node) -> void:
	if actor != leader or not fight_active or get_tree().paused:
		return
	_parry_times[_parry_cursor] = combat_clock
	_parry_cursor = (_parry_cursor + 1) % 32

func panic_dodges() -> bool:
	var count := 0
	for stamp in _dodge_times:
		if combat_clock - stamp <= 10.0:
			count += 1
	return count >= 3

func repeated_parries() -> bool:
	var count := 0
	for stamp in _parry_times:
		if combat_clock - stamp <= 15.0:
			count += 1
	return count >= 2

func report_potion(actor: Node) -> void:
	# Call ONLY after a successful consumption, never from a UI button.
	if actor != leader or not fight_active or get_tree().paused:
		return
	potion_count += 1
	if potion_count != 2 or burst_spent:
		return
	for foe in enemies:
		if not is_instance_valid(foe) or not foe.is_alive():
			continue
		var brain: Variant = foe.get("aether_brain")
		if brain != null and foe.enemy_data.adaptive_pressure and not brain.is_boss:
			brain.burst_until = combat_clock + 6.0
			burst_spent = true
			break

func report_damage(source: Node2D, victim: Node2D, actual_damage: int) -> void:
	# Explicit source attribution; a position is not a reliable attacker ID.
	if is_instance_valid(victim) and victim.get("aether_brain") != null:
		victim.aether_brain.record_damage(source, maxi(0, actual_damage))

func coordination_open(requester: Node2D) -> bool:
	if requester == oldest_attacker and combat_clock >= coordination_next:
		coordination_until = combat_clock + 0.8
		coordination_next = combat_clock + 2.4
	return combat_clock < coordination_until

func notify_death(dead: Node2D) -> void:
	for foe in enemies:
		if foe == dead or not is_instance_valid(foe) or foe.get("aether_brain") == null:
			continue
		if foe.global_position.distance_squared_to(dead.global_position) <= 90000.0:
			foe.aether_brain.courage = maxf(0.0, foe.aether_brain.courage - 20.0)
	unlock_doors(dead)

func bark(text: String) -> bool:
	var now := real_seconds()
	if _transitioning or now - _bark_at < 20.0:
		return false
	_bark_at = now
	ToastManager.show_message(text, "info", 2.5)
	return true

func roll_loot() -> int:
	var tier := Rules.loot_tier(_rng.randf(), drought)
	drought = 0 if tier > 0 else drought + 1
	return tier

func register_hazard(hazard: Node2D) -> void:
	# Adapter contract: aether_is_hot() -> bool, aether_radius() -> float.
	if hazard.has_method("aether_is_hot") and hazard.has_method("aether_radius") and not hazards.has(hazard):
		hazards.append(hazard)

func register_door(door: Node) -> void:
	# Adapter contract: door has an actual _used field; registration is explicit.
	if not doors.has(door):
		doors.append(door)

func lock_doors(owner_node: Node) -> void:
	door_owners[owner_node.get_instance_id()] = true
	for door in doors:
		if not is_instance_valid(door):
			continue
		if not door_original.has(door):
			door_original[door] = door.get("_used")
		door.set("_used", true)

func unlock_doors(owner_node: Node) -> void:
	door_owners.erase(owner_node.get_instance_id())
	if door_owners.is_empty():
		restore_doors()

func restore_doors() -> void:
	for door in door_original:
		if is_instance_valid(door):
			door.set("_used", door_original[door])
	door_original.clear()
	door_owners.clear()

func boss_intro(boss: Node2D) -> void:
	# gate_warning adapter calls this once it has resolved its boss.
	if is_instance_valid(boss) and boss.get("aether_brain") != null:
		boss.aether_brain.intro()

func boss_hitstop() -> void:
	# Independent of tree pause. Does NOT release anyone's pause holder.
	if _slow_until < 0.0:
		_old_scale = Engine.time_scale
	Engine.time_scale = minf(_old_scale, 0.15)
	_slow_until = maxf(_slow_until, real_seconds() + 0.6)

func _restore_scale() -> void:
	# Do not overwrite an unrelated time-scale owner that changed the value.
	if is_equal_approx(Engine.time_scale, minf(_old_scale, 0.15)):
		Engine.time_scale = _old_scale
	_slow_until = -1.0

func _on_transition(_scene: String) -> void:
	_transitioning = true
	restore_doors()
	_restore_scale()
	fight_active = false
	leader = null
	camera = null
	fighters.clear()
	hazards.clear()
	doors.clear()

func _on_transition_finished(_scene: String) -> void:
	_transitioning = false
	_refresh()

func _exit_tree() -> void:
	restore_doors()
	_restore_scale()

# Code-only presets: duplicate resources, never mutate shared .tres instances.
var combat_presets_enabled: bool = false
var director_presets_enabled: bool = false
var active_count: int = 0

func preset(original: EnemyData) -> EnemyData:
	if original == null:
		return null
	var result := original.duplicate() as EnemyData
	result.emergent_enabled = true
	result.morale_enabled = true
	result.pack_tactics = true
	result.heavy_telegraph = original.resource_path.get_file() == "enemy_brute.tres"
	result.adaptive_pressure = true
	result.hazard_awareness = true
	result.brute_knockback = result.heavy_telegraph
	result.slime_split_allowed = original.resource_path.get_file().begins_with("enemy_slime")
	# Affixes and rarity loot require explicit opt-in/content, not random inflation.
	if original.resource_path.get_file() == "enemy_warden.tres":
		result.boss_profile = "warden"
	elif original.resource_path.get_file() == "enemy_matriarch.tres":
		result.boss_profile = "matriarch"
	return result

func roar(profile: String) -> void:
	# Procedural 0.7s growl. Local RNG; no file assets or AudioManager synth keys.
	var audio := AudioStreamPlayer.new()
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var samples := 15435
	var bytes := PackedByteArray()
	bytes.resize(samples * 2)
	var noise := RandomNumberGenerator.new()
	noise.seed = seed_value + (71 if profile == "warden" else 131)
	var oscillator := 0.0
	for i in samples:
		var t := float(i) / float(samples)
		var frequency := lerpf(95.0 if profile == "warden" else 160.0, 38.0, t)
		oscillator += TAU * frequency / 22050.0
		var envelope := sin(PI * t) * minf(1.0, t * 20.0)
		var sample := (sin(oscillator) * 0.65 + noise.randf_range(-1.0, 1.0) * 0.2) * envelope * 0.3
		bytes.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	stream.data = bytes
	audio.stream = stream
	audio.volume_db = AudioManager.sfx_volume_db
	audio.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(audio)
	audio.finished.connect(audio.queue_free)
	audio.play()

func register_interactable(node: Node2D) -> void:
	if not interactables.has(node):
		interactables.append(node)

# Enable only after ALL player/companion damage paths preserve attacker identity.
var event_attribution_ready: bool = false

func combat_allowed() -> bool:
	return not _transitioning and not get_tree().paused
