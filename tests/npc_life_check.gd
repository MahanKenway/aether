extends Node2D

# Verifies NpcLife consolidation: city boots, wanderers move, no errors.
func _ready() -> void:
	var city := load("res://scenes/world/city.tscn") as PackedScene
	var city_inst := city.instantiate()
	add_child(city_inst)
	for i in 6:
		await get_tree().process_frame
	var life_nodes := []
	_find_life(city_inst, life_nodes)
	print("[NpcLifeTest] NpcLife components (expect 10: 8 npc + 2 merchants): ", life_nodes.size())
	var targets := {}
	for npc_name in ["Pip", "Joren", "Kitty", "Bracken"]:
		var n := city_inst.get_node_or_null("Entities/" + npc_name) as Node2D
		if n != null:
			targets[npc_name] = n.global_position
			print("[NpcLifeTest] ", npc_name, " start: ", n.global_position)
	for i in 300:
		await get_tree().process_frame
	for npc_name in targets.keys():
		var n := city_inst.get_node_or_null("Entities/" + npc_name) as Node2D
		var moved: float = (n.global_position as Vector2).distance_to(targets[npc_name])
		print("[NpcLifeTest] ", npc_name, " moved: ", snappedf(moved, 0.1), "px")
	var joren_vis := city_inst.get_node_or_null("Entities/Joren/Visual") as AnimatedSprite2D
	print("[NpcLifeTest] Joren visual playing: ", joren_vis != null and joren_vis.is_playing())
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://npc_life.png")
	print("[NpcLifeTest] saved npc_life.png")
	get_tree().quit()

func _find_life(node: Node, out: Array) -> void:
	for child in node.get_children():
		if child.get_script() != null and str(child.get_script().resource_path).ends_with("npc_life.gd"):
			out.append(child)
		_find_life(child, out)
