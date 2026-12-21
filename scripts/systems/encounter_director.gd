# فایل: encounter_director.gd
# کارگردان برخورد: اسپاون مقیاس‌پذیر بر اساس لول/قدرت بازیکن (الگوی AAA AI Director).
extends Node

const EnemyScene := preload("res://scenes/characters/enemy.tscn")

@export var base_budget: int = 8
@export var per_level_budget: int = 2
@export var max_alive: int = 8

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func player_power() -> int:
	var leader := get_tree().get_first_node_in_group("leader")
	if leader == null or not leader.has_method("get_runtime"):
		return 1
	var rt: CombatantRuntimeState = leader.call("get_runtime")
	if rt == null:
		return 1
	return PartyManager.get_level(rt.combatant_id)

func threat_budget() -> int:
	return base_budget + (player_power() - 1) * per_level_budget

func spawn_wave(pool: Array[EnemyData], origin: Vector2, radius: float = 90.0) -> int:
	if pool.is_empty():
		return 0
	var budget := threat_budget()
	var alive := get_tree().get_nodes_in_group("enemies").size()
	var count := 0
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	while budget > 0 and alive + count < max_alive:
		var data := pool[rng.randi_range(0, pool.size() - 1)]
		if data == null:
			break
		var cost := maxi(1, data.max_hp / 40)
		budget -= cost
		var foe := EnemyScene.instantiate() as EnemyController
		foe.enemy_data = data
		var angle := rng.randf() * TAU
		foe.position = origin + Vector2(cos(angle), sin(angle)) * radius
		get_tree().current_scene.add_child(foe)
		foe.global_position = origin + Vector2(cos(angle), sin(angle)) * radius
		count += 1
	if count > 0:
		ToastManager.show_message("Threat wave: %d hostiles" % count, "warning")
	return count
