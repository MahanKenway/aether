extends Node2D

# Verifies Hero Swordsman + Wisp integration: production frames + live fight.
func _ready() -> void:
	_unit_asserts()
	await _live_fight()
	get_tree().quit()

func _unit_asserts() -> void:
	var fails := 0
	var checks := 0
	var hero_frames := load("res://assets/game/characters/aether_swordsman/level_2/swordsman_frames.tres") as SpriteFrames
	for anim_name in ["idle_down", "walk_right", "run_down", "attack_left", "run_attack_down", "hurt_up", "adjust_goggles_left"]:
		checks += 1
		if hero_frames == null or not hero_frames.has_animation(anim_name):
			fails += 1
			push_error("[WispTest] missing hero anim: " + anim_name)
	var wisp_frames := load("res://assets/game/characters/companion_wisp_frames.tres") as SpriteFrames
	for anim_name in ["idle_down", "run_left", "attack_right", "hurt_up", "death_down", "spawn_down"]:
		checks += 1
		if wisp_frames == null or not wisp_frames.has_animation(anim_name):
			fails += 1
			push_error("[WispTest] missing wisp anim: " + anim_name)
	var hero_data := load("res://data/character_hero.tres") as CharacterData
	checks += 1
	if hero_data.display_name != "Hero":
		fails += 1
		push_error("[WispTest] hero display_name changed!")
	checks += 1
	if hero_data.animation_resource_path.is_empty():
		fails += 1
		push_error("[WispTest] hero has no production path!")
	print("[WispTest] UNIT: %d checks, %d failures" % [checks, fails])

func _live_fight() -> void:
	var w = load("res://scenes/world/world.tscn").instantiate()
	add_child(w)
	var player = w.get_node("Entities/Player")
	var comp = w.get_node("Entities/Companion")
	print("[WispTest] companion data: ", (comp.get("character_data") as CharacterData).display_name)
	player.global_position = Vector2(180, -80)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var bar = w.get_node("Entities/Companion/HPBar") as ProgressBar
	var slime = w.get_node("Entities/Slime1")
	var hist := {}
	var last := ""
	for i in 700:
		await get_tree().physics_frame
		var vis = comp.get("anim_visual") as AnimatedSprite2D
		if vis != null:
			hist[vis.animation] = int(hist.get(vis.animation, 0)) + 1
		var st: String = (comp.get("state_machine") as StateMachine).current_state.name
		if st != last:
			print("[WispTest] f=", i, " state=", st, " slime_hp=", slime.current_hp if is_instance_valid(slime) else -1)
			last = st
		if i == 150:
			get_viewport().get_texture().get_image().save_png("user://wisp_mid.png")
		if not is_instance_valid(slime) or not slime.is_alive():
			print("[WispTest] slime dead at f=", i)
			break
	print("[WispTest] anim histogram: ", hist)
	var bar_end = w.get_node("Entities/Companion/HPBar") as ProgressBar
	print("[WispTest] HPBar end top/bottom (expect ~-44/-37): ", bar_end.offset_top, "/", bar_end.offset_bottom)
	get_viewport().get_texture().get_image().save_png("user://wisp_end.png")
	print("[WispTest] saved wisp_mid/end")
