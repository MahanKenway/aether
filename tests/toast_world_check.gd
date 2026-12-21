extends Node2D

# In-project verification: CombatArea.show_message adapter delegates to toast.
func _ready() -> void:
	var w := load("res://scenes/world/world.tscn") as PackedScene
	add_child(w.instantiate())
	for i in 10:
		await get_tree().process_frame
	var area := get_tree().get_first_node_in_group("combat_area")
	print("[ToastTest] combat_area found (expect true): ", area != null)
	if area != null and area.has_method("show_message"):
		area.call("show_message", "Adapter check from CombatArea.")
	for i in 6:
		await get_tree().process_frame
	var old_label: Label = null
	if area != null:
		old_label = area.get_node_or_null("%CombatMessage") as Label
	print("[ToastTest] old label hidden by adapter (expect true): ", old_label == null or not old_label.visible)
	var panel: Control = ToastManager.get("_panel")
	var active: Dictionary = ToastManager.get("_active")
	print("[ToastTest] panel visible: ", panel.visible, " size: ", panel.size)
	print("[ToastTest] active: ", str(active.get("text", "")))
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://toast_world.png")
	print("[ToastTest] saved toast_world.png")
	get_tree().quit()
