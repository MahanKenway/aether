# فایل: spike_strip.gd
# نوار نیزه ثابت: هر ضربان به همه ایستاده‌ها در شعاع آسیب می‌زند.
class_name SpikeStrip
extends Node2D

@export var damage: int = 10
@export var tick_sec: float = 0.8
@export var effect_radius: float = 40.0

var _timer: float = 0.0

func _physics_process(delta: float) -> void:
	_timer += delta
	if _timer < tick_sec:
		return
	_timer = 0.0
	for node in get_tree().get_nodes_in_group("leader"):
		_try_hurt(node)
	for node in get_tree().get_nodes_in_group("companions"):
		_try_hurt(node)
	for node in get_tree().get_nodes_in_group("enemies"):
		_try_hurt(node)

func _try_hurt(node: Node) -> void:
	if not (node is Node2D):
		return
	if not node.has_method("is_alive") or not node.has_method("take_damage"):
		return
	if not bool(node.call("is_alive")):
		return
	var target := node as Node2D
	if global_position.distance_to(target.global_position) > effect_radius:
		return
	if node is EnemyController:
		(node as EnemyController).take_damage(damage, global_position)
	else:
		node.call("take_damage", damage, true)
