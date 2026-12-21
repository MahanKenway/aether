extends Node2D

func _ready() -> void:
	var w = load("res://scenes/world/world.tscn").instantiate()
	add_child(w)
	_run(w)

func _run(w: Node2D) -> void:
	var player = w.get_node("Entities/Player")
	var comp = w.get_node("Entities/Companion")
	var slime = w.get_node("Entities/Slime1")
	player.global_position = Vector2(180, -80)
	await get_tree().physics_frame
	await get_tree().physics_frame
	print("[Fight] start: comp=", comp.global_position, " slime_hp=", slime.current_hp)
	print("[Fight] basic_attack=", comp.get("basic_attack"), " chara=", (comp.get("character_data") as Resource).get("display_name") if comp.get("character_data") != null else "NULL")
	var last := ""
	var shot_mid := false
	for i in 900:
		await get_tree().physics_frame
		var st: String = (comp.get("state_machine") as StateMachine).current_state.name
		if st != last:
			print("[Fight] f=", i, " comp_state=", st, " slime_hp=", slime.current_hp if is_instance_valid(slime) else -1, " comp_pos=", comp.global_position)
			last = st
		if i % 120 == 0:
			var foes := get_tree().get_nodes_in_group("enemies")
			var info := ""
			for f in foes:
				info += "%s hp=%d pos=%s alive=%s | " % [(f as Node2D).name, (f as EnemyController).current_hp, (f as Node2D).global_position, (f as EnemyController).is_alive()]
			print("[Fight] f=", i, " foes=", foes.size(), " :: ", info, " cd=", comp.get("attack_cooldown_timer"), " comp=", comp.global_position, " player=", player.global_position)
		if i == 150 and not shot_mid:
			shot_mid = true
			get_viewport().get_texture().get_image().save_png("user://fight_mid.png")
			print("[Fight] shot mid saved, slime_hp=", slime.current_hp if is_instance_valid(slime) else -1)
		if not is_instance_valid(slime) or not slime.is_alive():
			print("[Fight] slime dead at f=", i, " comp_state=", st)
			get_viewport().get_texture().get_image().save_png("user://fight_end.png")
			break
	var st2: String = (comp.get("state_machine") as StateMachine).current_state.name
	print("[Fight] final comp_state=", st2, " comp_pos=", comp.global_position, " player_pos=", player.global_position)
	get_tree().quit()
