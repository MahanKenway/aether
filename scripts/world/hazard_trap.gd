# فایل: hazard_trap.gd
# تله سنگی: به رهبر آسیب می‌زند و با نور قرمز چشمک می‌زند.
extends Node2D

@export var damage: int = 8
@export var radius: float = 18.0
@export var cooldown_sec: float = 1.2

var _timer: float = 0.0
var _vis: Sprite2D = null

func _ready() -> void:
	_vis = get_node_or_null("Vis") as Sprite2D

func _process(delta: float) -> void:
	if _timer > 0.0:
		_timer -= delta
	var leader := get_tree().get_first_node_in_group("leader") as Node2D
	if leader == null or _timer > 0.0:
		return
	if global_position.distance_to(leader.global_position) > radius:
		return
	if leader.has_method("take_damage"):
		leader.call("take_damage", damage, true)
		_timer = cooldown_sec
		ToastManager.show_message("Spike trap!", "warning")
