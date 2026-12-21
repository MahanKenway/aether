extends Node2D

func _ready() -> void:
	var city_scene = load("res://scenes/world/city.tscn")
	if city_scene:
		var instance = city_scene.instantiate()
		add_child(instance)
		print("[Screenshot] City scene loaded, waiting for render...")
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		var image := get_viewport().get_texture().get_image()
		image.save_png("user://screenshot_city.png")
		print("[Screenshot] Saved to user://screenshot_city.png")
		get_tree().quit()
	else:
		print("[Screenshot] Failed to load city scene")
		get_tree().quit()
