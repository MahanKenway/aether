extends Node

var frame_count := 0

func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	frame_count += 1
	if frame_count >= 10:
		var image := get_viewport().get_texture().get_image()
		image.save_png("user://screenshot_city.png")
		print("[Screenshot] Saved after " + str(frame_count) + " frames")
		get_tree().quit()
