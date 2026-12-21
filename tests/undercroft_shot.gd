extends Node2D
var frame := 0
func _ready() -> void:
	add_child((load("res://scenes/world/undercroft.tscn") as PackedScene).instantiate())
	await get_tree().process_frame
	await get_tree().process_frame
	var cam := Camera2D.new()
	cam.zoom = Vector2(0.7, 0.7)
	add_child(cam)
	cam.make_current()
func _process(_d: float) -> void:
	frame += 1
	if frame == 80:
		get_viewport().get_texture().get_image().save_png("C:/Users/IHC/Documents/aether/tests/undercroft.png")
		print("[Shot] undercroft.png")
		get_tree().quit()
