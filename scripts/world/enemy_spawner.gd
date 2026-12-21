# فایل: enemy_spawner.gd
# کمین دست‌ساز: با ورود رهبر به محدوده، دشمنان از پیش تعیین‌شده ظاهر می‌شوند.
# برخلاف roguelike، همه‌چیز خطی و از پیش طراحی‌شده است.
class_name EnemySpawner
extends Node2D

const EnemyScene := preload("res://scenes/characters/enemy.tscn")

@export var enemies: Array[EnemyData] = []
@export var trigger_radius: float = 170.0
@export var spawn_radius: float = 90.0

var _spent: bool = false

func _ready() -> void:
	add_to_group("spawners")
	if AetherWorld.director_presets_enabled:
		director_enabled = true
	if director_enabled:
		_director_ready()
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 1
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = trigger_radius
	shape.shape = circle
	area.add_child(shape)
	add_child(area)
	area.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if director_enabled:
		if body.is_in_group("leader"):
			call_deferred("_director_tick")
		return
	if _spent:
		return
	if not body.is_in_group("leader"):
		return
	_spent = true
	# ساخت نود فیزیکی داخل کال‌بک فیزیک خطاست؛ deferred انجام می‌شود
	call_deferred("_spawn_wave")

func _spawn_wave() -> void:
	# سقف پرفورمنس: حداکثر ۸ دشمن همزمان
	if get_tree().get_nodes_in_group("enemies").size() >= 8:
		print("[Spawner] Enemy cap reached, ambush skipped.")
		return
	var count := enemies.size()
	var spawned := 0
	for i in count:
		if get_tree().get_nodes_in_group("enemies").size() >= 8:
			break
		if enemies[i] == null:
			continue
		var foe := EnemyScene.instantiate() as EnemyController
		foe.enemy_data = enemies[i]
		var angle := TAU * float(i) / float(maxi(1, count))
		foe.position = position + Vector2(cos(angle), sin(angle)) * spawn_radius
		get_parent().add_child(foe)
		foe.global_position = global_position + Vector2(cos(angle), sin(angle)) * spawn_radius
		spawned += 1
	ToastManager.show_message("Ambush! %d enemies!" % spawned, "warning")
	print("[Spawner] Ambush: %d enemies." % spawned)

@export var director_enabled: bool = false
@export var zone_budget: int = 12
@export var director_seed: int = 4707
var _director_next: float = 0.0
var _director_rng := RandomNumberGenerator.new()
const WaveRules := preload("res://scripts/systems/wave_rules.gd")

func _director_ready() -> void:
	_director_rng.seed = director_seed + str(get_path()).hash()
	var timer := Timer.new()
	timer.wait_time = 0.5
	timer.timeout.connect(_director_tick)
	add_child(timer)
	timer.start()

func _director_tick() -> void:
	if not director_enabled or not AetherWorld.combat_allowed() or AetherWorld.combat_clock < _director_next:
		return
	var leader := AetherWorld.leader
	if is_instance_valid(leader) and global_position.distance_squared_to(leader.global_position) <= trigger_radius * trigger_radius:
		_director_wave()

func _director_wave() -> void:
	if AetherWorld.combat_clock < _director_next or AetherWorld.free_slots() <= 0:
		return
	var costs := PackedInt32Array()
	var roles := PackedByteArray()
	var candidates: Array[EnemyData] = []
	for data in enemies:
		if data == null:
			continue
		candidates.append(data)
		costs.append(maxi(1, data.director_cost))
		roles.append(1 if data.is_ranged else 0)
	var plan := WaveRules.plan(costs, roles, zone_budget, AetherWorld.free_slots(), _director_rng)
	var count := 0
	for index in plan:
		if AetherWorld.free_slots() <= 0:
			break
		var foe := EnemyScene.instantiate() as EnemyController
		foe.enemy_data = candidates[index]
		foe.position = (get_parent() as Node2D).to_local(global_position + Vector2.from_angle(_director_rng.randf() * TAU) * spawn_radius)
		get_parent().add_child(foe)
		count += 1
	if count > 0:
		_director_next = AetherWorld.combat_clock + 20.0
		ToastManager.show_message("Ambush! %d enemies!" % count, "warning")
