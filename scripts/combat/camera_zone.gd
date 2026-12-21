# فایل: camera_zone.gd
# ناحیه دوربین: با ورود رهبر، حدود/زوم دوربین را عوض می‌کند.
# اولویت بالاتر در هم‌پوشانی برنده است.
class_name CameraZone
extends Area2D

@export var zone_priority: int = 0
@export var use_zoom: bool = false
@export var zone_zoom: Vector2 = Vector2(1, 1)

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func zone_rect() -> Rect2:
	for child in get_children():
		if child is CollisionShape2D:
			var shape := (child as CollisionShape2D).shape
			if shape is RectangleShape2D:
				var ext: Vector2 = (shape as RectangleShape2D).size * 0.5
				var center: Vector2 = (child as CollisionShape2D).global_position
				return Rect2(center - ext, ext * 2.0)
	return Rect2()

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("leader"):
		return
	var camera := get_tree().get_first_node_in_group("shake_camera")
	if camera != null and camera.has_method("enter_zone"):
		camera.call("enter_zone", self)

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("leader"):
		return
	var camera := get_tree().get_first_node_in_group("shake_camera")
	if camera != null and camera.has_method("exit_zone"):
		camera.call("exit_zone", self)
