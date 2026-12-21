# فایل: projectile.gd
# پرتابه دشمن: حرکت مستقیم، برخورد با رهبر/همراهان، عمر محدود.
class_name Projectile
extends Node2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 220.0
var damage: int = 5
var life_timer: float = 3.0

const HIT_RADIUS: float = 12.0

func _ready() -> void:
	add_to_group("projectiles")
	# سقف پرفورمنس: پرتابه اضافی حذف می‌شود
	if get_tree().get_nodes_in_group("projectiles").size() > 40:
		queue_free()
		return
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	life_timer -= delta
	if life_timer <= 0.0:
		queue_free()
		return
	global_position += direction * speed * delta
	for node in get_tree().get_nodes_in_group("leader"):
		if _try_hit(node):
			return
	for node in get_tree().get_nodes_in_group("companions"):
		if _try_hit(node):
			return

func _try_hit(node: Node) -> bool:
	if not (node is Node2D):
		return false
	if not node.has_method("is_alive") or not node.has_method("take_damage"):
		return false
	if not bool(node.call("is_alive")):
		return false
	if not (node as Node2D).visible:
		return false
	if global_position.distance_to((node as Node2D).global_position) <= HIT_RADIUS + 8.0:
		node.call("take_damage", damage, true)
		queue_free()
		return true
	return false
