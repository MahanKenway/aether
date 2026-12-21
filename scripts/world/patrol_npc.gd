# فایل: patrol_npc.gd
# شهروند گشت‌وگذر: روی مسیر تعریف‌شده (نقاط نسبی) راه می‌رود، در هر ایستگاه
# مکث می‌کند و دوباره راه می‌افتد. شیت ویکتوریایی: 8 فریم walk (عرض 97).
# تعاملی است (خط کوتاه) و با Y-sort در شهر درست رندر می‌شود.
class_name PatrolNpc
extends CharacterBody2D

@export var speaker_name: String = "Townsfolk"
@export var lines: Array = ["Fine weather for steam.", "..."]
@export var npc_texture: Texture2D = null
@export var visual_scale: float = 2.5
## نقاط گشت به‌صورت نسبی به جای اسپان؛ حداقل ۲ نقطه
@export var patrol_points: Array[Vector2] = [Vector2(0, 0), Vector2(120, 0)]
## فقط در این اندیس‌ها مکث کن (ایستگاه‌های اصلی)؛ خالی = مکث در همه نقاط
@export var pause_at: Array[int] = []
## مکث در هر ایستگاه (ثانیه)
@export var pause_sec: float = 2.2
## سرعت راه رفتن (پیکسل بر ثانیه)
@export var walk_speed: float = 42.0

var _points: Array[Vector2] = []
var _idx: int = 0
var _dir: int = 1
var _pause_left: float = 0.0
var _walking: bool = false
var _vis: AnimatedSprite2D
# ضد گیر کردن: ایستگاه‌هایی که پشت دیوار لمیدند تا رسیدن بعدی رد می‌شوند
var _unreachable: Dictionary = {}
var _stuck_time: float = 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	add_to_group("scheduled_npcs")
	add_to_group("interactables")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(14, 10)
	shape.shape = rect
	shape.position = Vector2(0, 10)  # فقط پاها برخورد دارند
	add_child(shape)
	_vis = get_node_or_null("Visual") as AnimatedSprite2D
	if _vis == null:
		_vis = AnimatedSprite2D.new()
		_vis.name = "Visual"
		add_child(_vis)
	if npc_texture != null:
		_vis.sprite_frames = SpriteAnimBuilder.build_strip(npc_texture, 8, Vector2(97, 97), 9.0, "idle")
		_vis.scale = Vector2(visual_scale / 4.0, visual_scale / 4.0)  # فریم 97px ~ چهار برابر NPCهای 24px
		_vis.play("idle")
	# سایهٔ نرمِ مشترک؛ اندازه از شکلِ برخورد (ساقِ پا) درمی‌آید (GroundShadow)
	GroundShadow.attach(self)
	var name_label := Label.new()
	name_label.name = "NameLabel"
	name_label.text = speaker_name
	name_label.add_theme_font_size_override("font_size", 11)
	name_label.add_theme_color_override("font_color", Color(0.95, 0.88, 0.7))
	name_label.position = Vector2(-48, -66)
	name_label.size = Vector2(96, 14)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(name_label)
	var area := Area2D.new()
	area.name = "InteractArea"
	area.collision_layer = 2
	area.collision_mask = 0
	var ashape := CollisionShape2D.new()
	var arect := RectangleShape2D.new()
	arect.size = Vector2(34, 40)
	ashape.shape = arect
	area.add_child(ashape)
	area.set_script(load("res://scripts/world/interact_forward.gd"))
	area.set("owner_npc", self)
	add_child(area)
	AetherWorld.register_interactable(area)
	# نقاط جهانی را یک بار قفل کن (اسپان ممکن است بعداً جابه‌جا شود)
	for p in patrol_points:
		_points.append(global_position + p)
	_pause_left = randf_range(0.4, 1.4)

func _physics_process(delta: float) -> void:
	# ترس از دشمن زندهٔ نزدیک → توقف (مثل بقیهٔ NPCها ایست می‌کند، فرار نمی‌کند)
	if AetherWorld.ai_brains_enabled:
		for enemy in AetherWorld.enemies:
			if is_instance_valid(enemy) and enemy.is_alive() and global_position.distance_squared_to(enemy.global_position) < 48400.0:
				velocity = Vector2.ZERO
				if _vis != null and _vis.is_playing():
					_vis.stop()
				return
	if _pause_left > 0.0:
		_pause_left -= delta
		velocity = Vector2.ZERO
		if _vis != null and _vis.is_playing():
			_vis.stop()
			_vis.frame = 0
		return
	if not _walking:
		# ایستگاه بعدی که هنوز مسدود نشده (دور زدن نقاط پشت دیوار)
		var tries: int = _points.size()
		while tries > 0:
			tries -= 1
			_idx += _dir
			if _idx >= _points.size():
				_idx = maxi(_points.size() - 2, 0)
				_dir = -1
			elif _idx < 0:
				_idx = mini(1, _points.size() - 1)
				_dir = 1
			if not _unreachable.has(_idx):
				break
		_walking = true
	var to: Vector2 = _points[_idx] - global_position
	if to.length() < 6.0:
		_walking = false
		_unreachable.clear()  # رسیدن موفق → شانس دوباره به ایستگاه‌های ردشده
		# در مسیرهای شبکه‌ای فقط در ایستگاه‌های اصلی مکث می‌کنیم، نه هر سلول/گوشه
		if pause_at.is_empty() or pause_at.has(_idx):
			_pause_left = pause_sec
		velocity = Vector2.ZERO
		return
	velocity = to.normalized() * walk_speed
	var before := global_position
	move_and_slide()
	# ضد ساییدگی روی دیوار: پیشرفت واقعی کمتر از ¼ گامِ برنامه‌ریزی → رد کردن ایستگاه
	var step_len := walk_speed * delta
	if global_position.distance_squared_to(before) < step_len * step_len * 0.0625:
		_stuck_time += delta
		if _stuck_time >= 0.8:
			_stuck_time = 0.0
			_unreachable[_idx] = true
			_walking = false
			_pause_left = 0.5
	else:
		_stuck_time = 0.0
	if _vis != null:
		if absf(to.x) > 2.0:
			_vis.flip_h = to.x < 0.0
		if not _vis.is_playing():
			_vis.play("idle")

func interact() -> void:
	var panel := get_tree().get_first_node_in_group("dialogue_panel")
	if panel != null and panel.has_method("open"):
		var typed: Array[String] = []
		for line in lines:
			typed.append(str(line))
		panel.call("open", speaker_name, typed, null)

func is_alive() -> bool:
	return true
