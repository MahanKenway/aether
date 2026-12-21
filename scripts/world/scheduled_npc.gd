# فایل: scheduled_npc.gd
# NPC با برنامه روزانه (MVP): راه رفتن بین Markerها + گفتگو در توقف.
extends CharacterBody2D

@export var speaker_name: String = "Worker"
@export var lines: Array = ["..."]
@export var npc_texture: Texture2D = null
@export var visual_scale: float = 2.5
@export var schedule: Resource = null
@export var stop_markers: Array = []

var _stop_index: int = 0
var _walking: bool = false
var _target: Vector2 = Vector2.ZERO
var _vis: AnimatedSprite2D
var _talkable: bool = true

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	add_to_group("scheduled_npcs")
	add_to_group("interactables")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 16)
	shape.shape = rect
	add_child(shape)
	_vis = get_node_or_null("Visual") as AnimatedSprite2D
	if _vis == null:
		_vis = AnimatedSprite2D.new()
		_vis.name = "Visual"
		add_child(_vis)
	if npc_texture != null:
		_vis.sprite_frames = SpriteAnimBuilder.build_npc(npc_texture, "rep24")
		_vis.scale = Vector2(visual_scale, visual_scale)
		_vis.play("idle")
	# سایهٔ نرمِ مشترک؛ اندازه از شکلِ برخورد درمی‌آید (GroundShadow)
	GroundShadow.attach(self)
	var name_label := Label.new()
	name_label.name = "NameLabel"
	name_label.text = speaker_name
	name_label.add_theme_font_size_override("font_size", 11)
	name_label.add_theme_color_override("font_color", Color(0.95, 0.88, 0.7))
	name_label.position = Vector2(-48, -70)
	name_label.size = Vector2(96, 14)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(name_label)
	# ناحیه تعامل — interact باید روی Area2D باشد (raycast بازیکن)
	var area := Area2D.new()
	area.name = "InteractArea"
	area.collision_layer = 2
	area.collision_mask = 0
	var ashape := CollisionShape2D.new()
	var arect := RectangleShape2D.new()
	arect.size = Vector2(32, 32)
	ashape.shape = arect
	area.add_child(ashape)
	area.set_script(load("res://scripts/world/interact_forward.gd"))
	area.set("owner_npc", self)
	add_child(area)
	AetherWorld.register_interactable(area)
	if WorldClock != null:
		if not WorldClock.time_tick.is_connected(_on_time_tick):
			WorldClock.time_tick.connect(_on_time_tick)
	_go_to_current_stop()

func _on_time_tick(_h: int, _m: int) -> void:
	if schedule == null:
		return
	var idx: int = int(schedule.call("index_for_hour", WorldClock.hour))
	if idx != _stop_index:
		_stop_index = idx
		_go_to_current_stop()

func _go_to_current_stop() -> void:
	if schedule == null or stop_markers.is_empty():
		return
	_stop_index = clampi(_stop_index, 0, stop_markers.size() - 1)
	var marker := get_node_or_null(stop_markers[_stop_index]) as Node2D
	if marker == null:
		return
	_target = marker.global_position
	_walking = true
	_talkable = false

func _physics_process(_delta: float) -> void:
	# --- AI Brain v1: ترس از دشمن زندهٔ نزدیک → بازگشت به ایستگاه اول (خانه) ---
	if AetherWorld.ai_brains_enabled:
		var scared := false
		for enemy in AetherWorld.enemies:
			if is_instance_valid(enemy) and enemy.is_alive() and global_position.distance_squared_to(enemy.global_position) < 48400.0:
				scared = true
				break
		if scared and _stop_index != 0:
			_stop_index = 0
			_go_to_current_stop()
	if not _walking:
		velocity = Vector2.ZERO
		return
	var to: Vector2 = _target - global_position
	if to.length() < 10.0:
		_walking = false
		_talkable = true
		velocity = Vector2.ZERO
		if _vis != null:
			_vis.stop()
			_vis.frame = 0
		return
	var speed := 55.0
	if schedule != null and schedule.get("walk_speed") != null:
		speed = float(schedule.get("walk_speed"))
	velocity = to.normalized() * speed
	move_and_slide()
	if _vis != null and not _vis.is_playing():
		_vis.play("idle")

func interact() -> void:
	if not _talkable:
		ToastManager.show_message(speaker_name + " is walking…", "info")
		return
	var panel := get_tree().get_first_node_in_group("dialogue_panel")
	if panel != null and panel.has_method("open"):
		var typed: Array[String] = []
		for line in lines:
			typed.append(str(line))
		panel.call("open", speaker_name, typed, null)

func is_alive() -> bool:
	return true
