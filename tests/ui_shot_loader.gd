extends Node2D

# Screenshots dialogue, pause and shop panels in one run.
func _ready() -> void:
	var vp_size := get_viewport().get_visible_rect().size
	var holder := Control.new()
	holder.size = vp_size
	add_child(holder)

	# 1. Dialogue panel with sample content.
	var dlg_scene := load("res://scenes/world/dialogue_panel.tscn") as PackedScene
	var dlg: CanvasLayer = (dlg_scene as PackedScene).instantiate()
	holder.add_child(dlg)
	var portrait: Texture2D = load("res://assets/game/chars/pepper_portrait.png")
	var sample_lines: Array[String] = ["The rust took the lower fields, but the windmill still turns.", "Bring me three cogs and I will make it worth your while."]
	dlg.open("Pepper", sample_lines, portrait)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	_shot("screenshot_dlg.png")
	dlg.close_panel()

	# 2. Pause panel.
	var pause_scene := load("res://scenes/ui/pause_panel.tscn") as PackedScene
	var pause: CanvasLayer = (pause_scene as PackedScene).instantiate()
	holder.add_child(pause)
	pause.visible = true
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	_shot("screenshot_pause.png")
	pause.visible = false

	# 3. Merchant shop panel.
	var merch_scene := load("res://scenes/world/merchant.tscn") as PackedScene
	var merch: Node = (merch_scene as PackedScene).instantiate()
	add_child(merch)
	merch.interact()
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	_shot("screenshot_shop.png")

	print("[Screenshot] Saved dlg/pause/shop")
	get_tree().quit()

func _shot(file_name: String) -> void:
	var image := get_viewport().get_texture().get_image()
	image.save_png("user://" + file_name)
