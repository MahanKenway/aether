extends Node2D

# Verifies Pepper companion fix: slice rects + live fight anims + HP bar + no errors.
func _ready() -> void:
	_unit_asserts()
	await _live_fight()
	get_tree().quit()

func _unit_asserts() -> void:
	var tex := load("res://assets/game/chars/pepper.png") as Texture2D
	var frames := SpriteAnimBuilder.build_rm_companion(tex, 3, Vector2(24, 32))
	var fails := 0
	var checks := 0
	var idles := {
		"Idle_DOWN": Rect2(24, 0, 24, 32),
		"Idle_LEFT": Rect2(24, 32, 24, 32),
		"Idle_RIGHT": Rect2(24, 64, 24, 32),
		"Idle_TOP": Rect2(24, 96, 24, 32),
	}
	var bounds := Rect2(0, 0, 72, 128)
	for anim_name in ["Idle_DOWN", "Idle_TOP", "Idle_LEFT", "Idle_RIGHT", "Run_DOWN", "Run_TOP", "Run_LEFT", "Run_RIGHT", "Attack_DOWN", "Attack_TOP", "Attack_LEFT", "Attack_RIGHT"]:
		checks += 1
		if not frames.has_animation(anim_name):
			fails += 1
			push_error("[PepperTest] missing anim: " + anim_name)
			continue
		for f in frames.get_frame_count(anim_name):
			var region := (frames.get_frame_texture(anim_name, f) as AtlasTexture).region
			checks += 1
			if not bounds.encloses(region):
				fails += 1
				push_error("[PepperTest] frame outside sprite block: %s f=%d %s" % [anim_name, f, str(region)])
	for anim_name in idles.keys():
		checks += 1
		var region := (frames.get_frame_texture(anim_name, 0) as AtlasTexture).region
		if region != idles[anim_name]:
			fails += 1
			push_error("[PepperTest] idle frame wrong: %s got %s" % [anim_name, str(region)])
	print("[PepperTest] UNIT: %d checks, %d failures" % [checks, fails])

func _live_fight() -> void:
	var pepper_data := load("res://data/character_pepper.tres") as CharacterData
	print("[PepperTest] pepper cell: ", pepper_data.anim_cell, " style: ", pepper_data.anim_style)
	var w = load("res://scenes/world/world.tscn").instantiate()
	var comp = w.get_node("Entities/Companion")
	comp.set("character_data", pepper_data)
	(w.get_node("Entities/Companion/Visual") as AnimatedSprite2D).scale = Vector2(2, 2)
	add_child(w)
	var player = w.get_node("Entities/Player")
	var slime = w.get_node("Entities/Slime1")
	player.global_position = Vector2(180, -80)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var bar := w.get_node("Entities/Companion/HPBar") as ProgressBar
	print("[PepperTest] HPBar offsets top/bottom (expect ~-52/-45): ", bar.offset_top, "/", bar.offset_bottom)
	var hist := {}
	var last := ""
	for i in 700:
		await get_tree().physics_frame
		var vis := comp.get("anim_visual") as AnimatedSprite2D
		if vis != null:
			hist[vis.animation] = int(hist.get(vis.animation, 0)) + 1
		var st: String = (comp.get("state_machine") as StateMachine).current_state.name
		if st != last:
			print("[PepperTest] f=", i, " state=", st, " slime_hp=", slime.current_hp if is_instance_valid(slime) else -1)
			last = st
		if i == 150:
			var vis_mid := comp.get("anim_visual") as AnimatedSprite2D
			print("[PepperTest] mid comp pos=", comp.global_position, " visible=", (comp as Node2D).visible, " modulate=", vis_mid.modulate, " frame=", vis_mid.frame, " scale=", vis_mid.scale)
			get_viewport().get_texture().get_image().save_png("user://pepper_mid.png")
		if not is_instance_valid(slime) or not slime.is_alive():
			print("[PepperTest] slime dead at f=", i)
			break
	print("[PepperTest] anim histogram: ", hist)
	var foe_info := ""
	for f in get_tree().get_nodes_in_group("enemies"):
		foe_info += "%s hp=%d alive=%s | " % [(f as Node2D).name, (f as EnemyController).current_hp, (f as EnemyController).is_alive()]
	print("[PepperTest] END foes: ", foe_info)
	var bar_end := w.get_node("Entities/Companion/HPBar") as ProgressBar
	var vis_end := comp.get("anim_visual") as AnimatedSprite2D
	print("[PepperTest] HPBar end top/bottom (expect ~-52/-45): ", bar_end.offset_top, "/", bar_end.offset_bottom)
	print("[PepperTest] visual scale end (expect ~(2,2) +/- bob): ", vis_end.scale)
	get_viewport().get_texture().get_image().save_png("user://pepper_end.png")
	print("[PepperTest] saved pepper_mid/end")
