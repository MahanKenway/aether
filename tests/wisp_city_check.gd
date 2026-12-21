extends Node2D

# Deterministic city portrait: snap camera to player, wisp must idle beside.
func _ready() -> void:
	var city := load("res://scenes/world/city.tscn") as PackedScene
	var inst := city.instantiate()
	add_child(inst)
	for i in 6:
		await get_tree().process_frame
	var player := inst.get_node("Entities/Player") as Node2D
	var wisp := inst.get_node("Entities/Wisp") as Node2D
	print("[WispCity] wisp data: ", (wisp.get("character_data") as CharacterData).display_name)
	player.global_position = Vector2(-100, 100)
	var cam := inst.get_node("Entities/Player/Camera2D") as Camera2D
	cam.position_smoothing_enabled = false
	cam.reset_smoothing()
	cam.make_current()
	for i in 90:
		await get_tree().process_frame
	var vis := wisp.get("anim_visual") as AnimatedSprite2D
	print("[WispCity] wisp pos: ", wisp.global_position, " anim: ", vis.animation, " playing: ", vis.is_playing(), " scale: ", vis.scale)
	var bar := inst.get_node("Entities/Wisp/HPBar") as ProgressBar
	print("[WispCity] HPBar top/bottom: ", bar.offset_top, "/", bar.offset_bottom)
	var pvis := player.get_node("Visual") as AnimatedSprite2D
	var f0: int = pvis.frame
	print("[WispCity] hero anim: ", pvis.animation, " playing: ", pvis.is_playing(), " frame0: ", f0, " speed_scale: ", pvis.speed_scale)
	for i in 40:
		await get_tree().process_frame
	print("[WispCity] hero frame1: ", pvis.frame, " playing: ", pvis.is_playing())
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://wisp_city.png")
	print("[WispCity] saved wisp_city.png")
	get_tree().quit()
