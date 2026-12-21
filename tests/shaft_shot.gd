extends Node2D
var frame := 0
func _ready() -> void:
	var scene := (load("res://scenes/world/steam_shaft.tscn") as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	await get_tree().process_frame
	# دوربین صحنه خودش ساخته می‌شود — فقط مطمئن شو current است
	var player := get_tree().get_first_node_in_group("leader") as Node2D
	if player != null:
		var cam := player.get_node_or_null("Camera2D") as Camera2D
		if cam != null:
			cam.make_current()
			cam.position_smoothing_enabled = false
			print("[Shot] scene camera current, player=", player.global_position)
	# هیچ Camera2D اضافه نساز — با دوربین صحنه تداخل می‌کند
func _process(_d: float) -> void:
	frame += 1
	if frame == 80:
		get_viewport().get_texture().get_image().save_png("C:/Users/IHC/Documents/aether/tests/shaft_shot.png")
		print("[Shot] shaft_shot.png")
	if frame == 140:
		var player := get_tree().get_first_node_in_group("leader") as Node2D
		if player != null:
			player.global_position = Vector2(1100, 900)
			var cam := player.get_node_or_null("Camera2D") as Camera2D
			if cam != null:
				cam.reset_smoothing()
	if frame == 200:
		get_viewport().get_texture().get_image().save_png("C:/Users/IHC/Documents/aether/tests/shaft_mid.png")
		print("[Shot] shaft_mid.png")
		get_tree().quit()
