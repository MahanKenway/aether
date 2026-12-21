extends Node2D

# In-project verification: city has no CombatArea; toasts must still display.
func _ready() -> void:
	print("[ToastTest] ToastManager autoload present: ", ToastManager != null)
	print("[ToastTest] combat_area in city (expect false): ", get_tree().get_first_node_in_group("combat_area") != null)
	var city := load("res://scenes/world/city.tscn") as PackedScene
	add_child(city.instantiate())
	for i in 6:
		await get_tree().process_frame
	print("[ToastTest] combat_area in city after load (expect false): ", get_tree().get_first_node_in_group("combat_area") != null)
	ToastManager.show_message("Rested. Party healed, rot cleansed.", "success")
	await get_tree().process_frame
	await get_tree().process_frame
	ToastManager.show_message("Bought a Potion.", "success")
	for i in 8:
		await get_tree().process_frame
	var panel: Control = ToastManager.get("_panel")
	var active: Dictionary = ToastManager.get("_active")
	var pending: Array = ToastManager.get("_pending")
	print("[ToastTest] panel visible: ", panel.visible, " size: ", panel.size)
	print("[ToastTest] active: ", str(active.get("text", "")))
	print("[ToastTest] pending count (expect 1): ", pending.size())
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://toast_city.png")
	print("[ToastTest] saved toast_city.png")
	get_tree().quit()
