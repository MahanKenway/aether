extends SceneTree
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	await process_frame
	change_scene_to_file("res://scenes/world/steam_shaft.tscn")
	for i in 40: await process_frame
	for g in get_nodes_in_group("plane_gates"):
		var gn := g as Node2D
		print("GATE %s pos=%s z=%d idx=%d vis=%s shape=%s" % [gn.name, gn.global_position, gn.z_index, gn.get_index(), gn.visible, gn.get_child_count()])
	for sp in ["Spawn_ShaftReturn", "Spawn_ShaftEntry"]:
		var m := current_scene.find_child(sp, true, false) as Node2D
		print("MARKER %s at %s idx=%d" % [sp, m.global_position if m != null else "null", m.get_index() if m != null else -1])
	var cam := (get_first_node_in_group("leader") as Node2D).get_node_or_null("Camera2D") as Camera2D
	print("CAM center=%s limit_r=%d" % [cam.get_screen_center_position(), cam.limit_right])
	quit(0)
