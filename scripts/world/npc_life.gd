# فایل: npc_life.gd
# رفتار طبیعی NPC در یک فایل مشترک: تنفس، پلاک اسم، پرسه‌زنی.
# npc.gd و merchant.gd هر دو از همین کامپوننت استفاده می‌کنند؛ صحنه‌ها دست نخورده‌اند.
# منطق فعلی عیناً از npc.gd منتقل شده (بدون تغییر رفتار).
# بخش‌های EXTEND محل افزودن رفتارهای بعدی‌اند (نگاه به بازیکن، واکنش، برنامه روزانه).
class_name NpcLife
extends Node

var target_visual: AnimatedSprite2D = null
var nameplate: Label = null
var plate_width: float = 96.0
# تنفس: سرعت و عمق متفاوت برای هر NPC + فاز تصادفی شروع
var breath_rate: float = 1.6
var breath_depth: float = 0.03
# پرسه‌زدن: شعاع گشت (۰ = ثابت)، سرعت، مکث بین قدم‌ها
var wander_radius: float = 0.0
var wander_speed: float = 36.0
var wander_wait: float = 2.5

var _home: Vector2
var _walk_target: Vector2
var _walk_timer: float = 0.0
var _walking: bool = false

func _ready() -> void:
	_style_nameplate()
	if life_enabled:
		_life_ready()
		return
	var owner_body := get_parent() as Node2D
	if owner_body != null:
		_home = owner_body.global_position
	if target_visual != null:
		_start_idle_bob(target_visual)
	_walk_timer = wander_wait * randf_range(0.3, 1.0)

func _process(delta: float) -> void:
	if life_enabled:
		_life_tick()
		return
	# گشت‌زنی ساده: راه رفتن تا هدف، مکث، هدف جدید (تکنیک JRPG ambient NPC)
	if wander_radius <= 0.0 or target_visual == null:
		return
	var owner_body := get_parent() as Node2D
	if owner_body == null:
		return
	_walk_timer -= delta
	if _walking:
		var to: Vector2 = _walk_target - owner_body.global_position
		if to.length() < 4.0:
			_walking = false
			_walk_timer = wander_wait * randf_range(0.7, 1.4)
			if target_visual.sprite_frames != null and target_visual.sprite_frames.has_animation("walk"):
				target_visual.play("idle")
		else:
			var step: Vector2 = to.normalized() * wander_speed * delta
			owner_body.global_position += step
			target_visual.flip_h = step.x < 0.0
			if target_visual.sprite_frames != null and target_visual.sprite_frames.has_animation("walk") and target_visual.animation != "walk":
				target_visual.play("walk")
	elif _walk_timer <= 0.0:
		var ang := randf() * TAU
		var dist := randf_range(wander_radius * 0.4, wander_radius)
		_walk_target = _home + Vector2(cos(ang), sin(ang)) * dist
		_walking = true

# پلاک اسم بالای سر: وسط‌چین، سایه‌دار، همیشه روی اسپرایت (z=5)
func _style_nameplate() -> void:
	var plate := nameplate
	if plate == null:
		return
	var w := plate_width
	plate.z_index = 5
	plate.offset_left = -w * 0.5
	plate.offset_top = -62.0
	plate.offset_right = w * 0.5
	plate.offset_bottom = -48.0
	plate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	plate.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	plate.add_theme_constant_override("shadow_offset_x", 1)
	plate.add_theme_constant_override("shadow_offset_y", 2)

# تنفس واقعی (استایل JRPG): پالس ملایم اسکیل، نه پرش مکانی
func _start_idle_bob(visual: AnimatedSprite2D) -> void:
	var sx := visual.scale.x
	var sy := visual.scale.y
	var d := clampf(breath_depth, 0.005, 0.08)
	var tw := create_tween().set_loops()
	tw.tween_interval(randf() * breath_rate)
	tw.tween_property(visual, "scale", Vector2(sx * (1.0 - d * 0.4), sy * (1.0 + d)), breath_rate).set_trans(Tween.TRANS_SINE)
	tw.tween_property(visual, "scale", Vector2(sx, sy), breath_rate).set_trans(Tween.TRANS_SINE)

# EXTEND: هوک نگاه به بازیکن (فلیپ به سمت نزدیک‌ترین رهبر) — بعداً
# EXTEND: هوک واکنش (توقف گشت هنگام نزدیک شدن بازیکن) — بعداً
# EXTEND: هوک برنامه روزانه (نقاط کار/استراحت بر اساس ساعت بازی) — بعداً

# EXTEND implementation: opt-in only. Original exports and legacy path are retained.
var life_enabled: bool = false
var npc_id: String = ""
var is_merchant: bool = false
# --- AI Brain v1 (opt-in): مغز + برنامه GOAP + حافظه ترس ---
var ai_brain: AiBrain = null
var _schedule: Resource = null # NpcSchedule یا هم‌قرارداد (index_for_hour)
var _plan: Array[String] = []
var _plan_step: int = 0
var _goal_spot: Vector2 = Vector2.ZERO
var _has_goal_spot: bool = false
var _fleeing_home: bool = false
var greeting_lines: Dictionary = {}
var flat_greetings: Array[String] = []
var movement_mask: int = 1
var _rng: RandomNumberGenerator = null
var _body: Node2D = null
var _base_scale: Vector2 = Vector2.ONE
var _anchors := PackedVector2Array()
var _anchor_index: int = 0
var _last_real: float = 0.0
var _last_greeting: float = -1000.0
var _attention_until: float = -1.0
var _was_near: bool = false
var _near: bool = false
var _fear: bool = false
var _culled: bool = false
var _blocked: bool = false
var _last_progress: Vector2 = Vector2.ZERO
var _stuck_time: float = 0.0
var _breath_phase: float = 0.0

func _life_ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_body = get_parent() as Node2D
	if _body == null:
		return
	_home = _body.global_position
	_last_progress = _home
	if npc_id.is_empty():
		npc_id = str(_body.get_path())
	# --- AI Brain v1: مغز IAUS برای هر NPC (شخصیت ثابت از npc_id مشتق می‌شود) ---
	if AetherWorld.ai_brains_enabled:
		ai_brain = AiBrain.new()
		var persona := float(abs(npc_id.hash()) % 100) / 100.0
		ai_brain.setup(AetherWorld.seed_value + npc_id.hash(), 0.3 + persona * 0.3, 0.5 + persona * 0.2, 0.5 + persona * 0.3)
		ai_brain.knowledge.setup(_body, AetherWorld.seed_value + npc_id.hash())
		# برنامه روزانه اختیاری: فقط Resource دارای قرارداد index_for_hour (نه آرایه)
		var sched: Variant = _body.get("schedule")
		if sched is Resource:
			_schedule = sched
	_rng = RandomNumberGenerator.new()
	_rng.seed = AetherWorld.seed_value + npc_id.hash()
	_breath_phase = _rng.randf_range(0.0, TAU)
	_last_real = AetherWorld.real_seconds()
	if target_visual != null:
		_base_scale = target_visual.scale
	var profile: Dictionary = AetherWorld.npc_profiles.get(npc_id, {})
	if profile.has("barks"):
		greeting_lines = profile["barks"]
	var supplied: Variant = profile.get("anchors", [])
	if supplied is Array:
		for point in supplied:
			if point is Vector2 and _anchors.size() < 4:
				_anchors.append(point.limit_length(wander_radius))
	if _anchors.size() < 2:
		_anchors.clear()
		var count := _rng.randi_range(2, 4)
		for i in count:
			_anchors.append(Vector2.from_angle(TAU * i / count + _rng.randf_range(-0.2, 0.2)) * wander_radius * _rng.randf_range(0.4, 1.0))
	_walk_timer = wander_wait * _rng.randf_range(0.3, 1.0)
	var timer := Timer.new()
	timer.wait_time = 0.2
	timer.ignore_time_scale = true
	timer.timeout.connect(_life_sense)
	add_child(timer)
	timer.start()
	AetherWorld.register_interactable(_body)
	_blocked = false
	_life_sense()

func _life_sense() -> void:
	if not is_instance_valid(_body):
		return
	var camera := AetherWorld.camera
	var observer := AetherWorld.leader
	_culled = is_instance_valid(camera) and _body.global_position.distance_squared_to(camera.get_screen_center_position()) > 490000.0
	if _culled:
		_near = false
		_was_near = false
		_fear = false
		return
	_fear = false
	for enemy in AetherWorld.enemies:
		if is_instance_valid(enemy) and enemy.is_alive() and _body.global_position.distance_squared_to(enemy.global_position) < 48400.0:
			_fear = true
			break
	# مغز: تصمیم غیرنبردی (پرسه/برنامه/فرار به خانه/سکون) — هر ۰٫۶ ثانیه خودش ثابت می‌ماند
	if ai_brain != null and not _culled:
		ai_brain.decay_needs(0.2)
		var urgency := 0.0
		# فقط Resourceهای دارای قرارداد index_for_hour (کاوش نوعی با has_method)
		if _schedule != null and _schedule.has_method("index_for_hour"):
			var idx: int = int(_schedule.call("index_for_hour", WorldClock.hour))
			urgency = 1.0 if idx != _anchor_index else 0.3
		var choice := ai_brain.decide_life(urgency, _fear, _near_home(), AetherWorld.real_seconds())
		_fleeing_home = choice == 2 # LifeOption.FLEE_HOME
		if _fleeing_home:
			_walk_target = _home
			_walking = true
	_near = is_instance_valid(observer) and _body.global_position.distance_squared_to(observer.global_position) <= 19600.0
	var now := AetherWorld.real_seconds()
	if _near:
		_attention_until = now + 2.0
		if not _was_near and not _fear and now - _last_greeting >= 45.0:
			_last_greeting = now
			var choices := _context_barks()
			if not choices.is_empty():
				AetherWorld.bark(choices[_rng.randi_range(0, choices.size() - 1)])
	_was_near = _near
	_blocked = false
	if _walking and not get_tree().paused:
		var goal := _home if _fear or _body.global_position.distance_to(_home) > wander_radius * 1.6 else _walk_target
		var to := goal - _body.global_position
		if to.length_squared() > 1.0:
			# سبیل کوتاه رو به جلو: فقط مسیرِ این فریم چک می‌شود (جهت حفظ می‌شود)
			var whisker := maxf(wander_speed * 0.2, 10.0)
			var query := PhysicsRayQueryParameters2D.create(_body.global_position, _body.global_position + to.normalized() * whisker, movement_mask)
			query.collide_with_areas = false
			query.hit_from_inside = false
			if _body is CollisionObject2D:
				query.exclude = [(_body as CollisionObject2D).get_rid()]
			_blocked = not _body.get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func _life_tick() -> void:
	if not is_instance_valid(_body) or target_visual == null:
		return
	var now := AetherWorld.real_seconds()
	var dt := clampf(now - _last_real, 0.0, 0.1)
	_last_real = now
	var breath := sin(now * TAU / maxf(0.1, breath_rate * 2.0) + _breath_phase)
	var depth := clampf(breath_depth, 0.005, 0.08)
	target_visual.scale = Vector2(_base_scale.x * (1.0 - depth * 0.4 * breath), _base_scale.y * (1.0 + depth * breath) * (0.92 if _fear and is_merchant else 1.0))
	if _culled:
		return
	if _near and is_instance_valid(AetherWorld.leader):
		target_visual.flip_h = AetherWorld.leader.global_position.x < _body.global_position.x
	if get_tree().paused or (is_merchant and _fear):
		_life_animation(false)
		return
	var leashed := wander_radius > 0.0 and _body.global_position.distance_to(_home) > wander_radius * 1.6
	if _fear or _fleeing_home or leashed:
		_walk_target = _home
		_walking = true
	elif now < _attention_until and not _fleeing_home:
		_life_animation(false)
		return
	elif wander_radius <= 0.0 and not _fleeing_home:
		return
	_walk_timer -= dt
	if not _walking:
		if _walk_timer <= 0.0:
			_pick_anchor()
		return
	var to := _walk_target - _body.global_position
	if to.length_squared() < 16.0:
		_walking = false
		_walk_timer = wander_wait * _rng.randf_range(0.7, 1.4)
		_stuck_time = 0.0
		_life_animation(false)
		return
	if _blocked:
		# دیوار جلوی راه است: فریم بعد دوباره امتحان کن — نه فریز دائمی
		_life_animation(false)
		return
	var step := to.limit_length(wander_speed * (1.4 if _fear else 1.0) * dt)
	_body.global_position += step
	target_visual.flip_h = step.x < 0.0
	_life_animation(true)
	if _body.global_position.distance_squared_to(_last_progress) > 9.0:
		_last_progress = _body.global_position
		_stuck_time = 0.0
	else:
		_stuck_time += dt
		if _stuck_time >= 3.0:
			_stuck_time = 0.0
			_pick_anchor()

func _pick_anchor() -> void:
	if _anchors.is_empty():
		return
	# نقطه‌ای انتخاب کن که سرراست قابل رسیدن باشد؛ وگرنه شفاف رد شو
	for _attempt in range(3):
		var cand: Vector2 = _home + _anchors[_anchor_index]
		_anchor_index = (_anchor_index + 1) % _anchors.size()
		var to := cand - _body.global_position
		if to.length_squared() < 64.0:
			continue
		var probe := PhysicsRayQueryParameters2D.create(_body.global_position, cand, movement_mask)
		probe.collide_with_areas = false
		probe.hit_from_inside = false
		if _body is CollisionObject2D:
			probe.exclude = [(_body as CollisionObject2D).get_rid()]
		if _body.get_world_2d().direct_space_state.intersect_ray(probe).is_empty():
			_walk_target = cand
			_walking = true
			return
	# هیچ‌کدام سرراست نبود: همان نقطه (قدم‌های کوتاه + ردِ فریمی گلوگاه را باز می‌کند)
	_walk_target = _home + _anchors[(_anchor_index + _anchors.size() - 1) % _anchors.size()]
	_walking = true

# آیا نزدیک خانه‌ایم؟ (ورودی تصمیم FLEE_HOME)
func _near_home() -> bool:
	if _body == null:
		return true
	return _body.global_position.distance_squared_to(_home) < 3600.0 # ۶۰px

# --- AI Brain v1: انتخاب bark بر اساس کانتکست (شب/عادی) از پروفایل دیالوگ ---
func _context_barks() -> Array[String]:
	if AetherWorld.npc_dialogues_enabled:
		var profile: Variant = AetherWorld.npc_profiles.get(npc_id, null)
		if profile is Dictionary:
			var is_night := WorldClock.hour >= 20 or WorldClock.hour < 6
			var key := "night" if is_night else "barks"
			var pool: Variant = profile.get(key, null)
			if pool is Array and not (pool as Array).is_empty():
				var typed: Array[String] = []
				for line in pool:
					typed.append(str(line))
				return typed
	# کانال موجود: barks مرحله‌ای + خطوط ثابت صحنه
	return AetherWorld.Rules.stage_lines(greeting_lines, GameManager.quest_stage, flat_greetings)

func _life_animation(walk: bool) -> void:
	if target_visual == null or target_visual.sprite_frames == null:
		return
	var animation_name := &"walk" if walk else &"idle"
	if target_visual.animation != animation_name and target_visual.sprite_frames.has_animation(animation_name):
		target_visual.play(animation_name)
