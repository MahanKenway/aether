extends Node2D

var frame := 0

func _ready() -> void:
	var packed := load("res://scenes/world/east_dungeon.tscn") as PackedScene
	add_child(packed.instantiate())
	await get_tree().process_frame
	await get_tree().process_frame
	var player := get_tree().get_first_node_in_group("leader") as Node2D
	if player:
		player.global_position = Vector2(1000, 80)
		var camera := player.get_node_or_null("Camera2D") as Camera2D
		if camera:
			camera.position_smoothing_enabled = false
			camera.zoom = Vector2(0.45, 0.45)
			camera.reset_smoothing()
			camera.make_current()

func _process(_delta: float) -> void:
	frame += 1
	if frame == 100:
		var img := get_viewport().get_texture().get_image()
		img.save_png("C:/Users/IHC/Documents/aether/tests/dungeon_boss2.png")
		print("[Shot] dungeon_boss2.png")
		get_tree().quit()
