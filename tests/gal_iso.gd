extends Node2D

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.12, 0.1, 0.14)
	bg.position = Vector2(-800, 100)
	bg.size = Vector2(400, 420)
	add_child(bg)
	var gal = load("res://scripts/world/model_gallery.gd").new()
	gal.position = Vector2.ZERO
	add_child(gal)
	var cam := Camera2D.new()
	cam.position = Vector2(-610, 280)
	cam.zoom = Vector2(2.0, 2.0)
	cam.enabled = true
	add_child(cam)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("user://gal_iso.png")
	print("[GalIso] saved")
	get_tree().quit()
