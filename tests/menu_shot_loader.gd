extends Node2D

# NOTE: menu instance must sit under a sized Control, otherwise anchors
# resolve against a zero-size rect (Node2D has no rect).
func _ready() -> void:
	var menu_scene = load("res://scenes/ui/main_menu.tscn")
	if menu_scene:
		var instance: Node = (menu_scene as PackedScene).instantiate()
		var holder := Control.new()
		holder.size = get_viewport().get_visible_rect().size
		add_child(holder)
		holder.add_child(instance)
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		var image := get_viewport().get_texture().get_image()
		image.save_png("user://screenshot_menu.png")
		print("[Screenshot] Saved menu to user://screenshot_menu.png")
		get_tree().quit()
	else:
		print("[Screenshot] Failed to load menu scene")
		get_tree().quit()
