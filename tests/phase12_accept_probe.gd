# ابزار تست پذیرش فاز ۱+۲ — v5: هر مرحله setup مستقل (تلپورت) + مشاهده‌محور.
# هندسه: پرش تکی ۷۷px < دیوار دروازه ۱۲۰px < پرش+بوست ~۱۴۰px
extends SceneTree

var _stage := 0
var _sf := 0
var _f := 0
var _results: Array[String] = []
var _air_frame := -1
var _jump_frame := -1
var _waiting_floor := false
var _gate_bump_seen := false
var _land_frame := -1
# فلگ‌های فشار (به‌جای فریم دقیق — چون _sf حین انتظارِ فرود هم جلو می‌رود)
var _t1 := false
var _t1_sf := 0
var _t2 := false
var _t2_sf := 0

func _initialize() -> void:
	var err := change_scene_to_file("res://scenes/test/phase12_accept.tscn")
	if err != 0:
		print("FAIL: cannot load accept scene")
		quit(1)

func _p() -> Node:
	return get_first_node_in_group("leader")

func _release_all() -> void:
	for a in ["move_left", "move_right", "move_up", "companion_special"]:
		Input.action_release(a)

func _teleport(pos: Vector2) -> void:
	var p := _p()
	if p != null:
		p.global_position = pos
		p.velocity = Vector2.ZERO
		p._side_scroll_velocity_y = 0.0
		_waiting_floor = true

func _next() -> void:
	_stage += 1
	_sf = 0
	_air_frame = -1
	_jump_frame = -1
	_gate_bump_seen = false
	_land_frame = -1
	_t1 = false
	_t2 = false
	_t1_sf = 0
	_t2_sf = 0
	_release_all()

func _process(_delta: float) -> bool:
	_f += 1
	_sf += 1
	if _f > 20000:
		_results.append("FAIL timeout at stage %d" % _stage)
		_finish()
		return true
	var p := _p()
	if p == null:
		return false
	var floor_now: bool = p.is_on_floor()
	# انتظار برای فرود بعد از هر تلپورت
	if _waiting_floor:
		if floor_now:
			_waiting_floor = false
		else:
			return false
	match _stage:
		0:
			_teleport(Vector2(200, 500))
			_next()
		1: # --- قوس کامل پرش → تلمتری
			if not _t1 and floor_now and _sf > 5:
				Input.action_press("move_up")
				_t1 = true
				_t1_sf = _sf
			if _t1 and _sf >= _t1_sf + 40:
				Input.action_release("move_up")
			if _t1 and floor_now and _sf > _t1_sf + 55 and p.last_jump_air_time > 0.0:
				var h: float = p.last_jump_peak_height
				var t: float = p.last_jump_air_time
				# قرارداد اسلایس: ≈۲٫۵ برابر قد بدن (Hollow-Knight lean؛ قد بدن=22px ⇒ هدف ~55px)
				# تیون 2026-09-26 (Balance: jump_velocity=-323, gravity_mult=1.0): اندازه‌گیری 56px = 2.55× — در قرارداد
				_results.append("METRIC jump_peak_px=%.1f air_time=%.2f body_ratio=%.2f" % [h, t, h / 22.0])
				_results.append("PASS jump_arc" if (h > 45.0 and h < 70.0 and t > 0.3 and t < 1.0) else "FAIL jump_arc h=%.1f t=%.2f" % [h, t])
				_teleport(Vector2(820, 500))
				_next()
			elif _sf > 700:
				_results.append("FAIL jump_arc (air=%s floor=%s)" % [str(p.last_jump_air_time), str(floor_now)])
				_teleport(Vector2(820, 500))
				_next()
		2: # --- Coyote: بدو از لبه؛ ۴ فریم بعد از ترک زمین فشار پرش
			if _sf == 20:
				Input.action_press("move_right")
			if not floor_now and _air_frame < 0:
				_air_frame = _sf
			if _air_frame > 0 and _jump_frame < 0 and _sf <= _air_frame + 4:
				Input.action_press("move_up")
				_jump_frame = _sf
			if _jump_frame > 0 and _sf >= _jump_frame + 14:
				Input.action_release("move_up")
				Input.action_release("move_right")
			if _jump_frame > 0 and p.velocity.y < -150.0:
				_results.append("PASS coyote (rose after leaving edge)")
				_teleport(Vector2(1100, 500))
				_next()
			elif _sf > 600:
				_results.append("FAIL coyote (no rise; vy=%.0f)" % p.velocity.y)
				_teleport(Vector2(1100, 500))
				_next()
		3: # --- Buffer: بپر، در سقوطِ نزدیک زمین دوباره فشار بده → بعد از فرود پرش خودکار
			if not _t1 and floor_now and _sf > 5:
				Input.action_press("move_up")
				_t1 = true
				_t1_sf = _sf
			if _t1 and not _t2 and _sf >= _t1_sf + 10:
				Input.action_release("move_up")
			if _t1 and not _t2 and not floor_now and _sf > _t1_sf + 12 and p.velocity.y > 150.0 and p.global_position.y > 515.0:
				Input.action_press("move_up")  # در هوا، نزدیک فرود → بافر (خود-همگام با فرود)
				_t2 = true
				_t2_sf = _sf
			if _t2 and _sf >= _t2_sf + 12:
				Input.action_release("move_up")
			# مدرک بافر: فرودِ اولِ بعد از فشار#۲ ⇒ برخاست خودکار در ≤۶ فریم
			# (کلید هنوز نگه‌داشته است ⇒ فقط بافر می‌تواند برخاست بسازد؛ مسندِ قبلی فرود اول را از دست می‌داد)
			if _t2 and floor_now and _land_frame < 0:
				_land_frame = _sf
			if _land_frame > 0 and not floor_now and _sf <= _land_frame + 6:
				_results.append("PASS jump_buffer (auto-jump %d frame(s) after landing)" % (_sf - _land_frame))
				_teleport(Vector2(2250, 500))
				_next()
			elif _t2 and _land_frame < 0 and _sf > _t2_sf + 300:
				_results.append("FAIL jump_buffer (staging: never landed after press#2)")
				_teleport(Vector2(2250, 500))
				_next()
			elif _land_frame > 0 and _sf > _land_frame + 6:
				_results.append("FAIL jump_buffer (no auto-rise within 6 frames of landing)")
				_teleport(Vector2(2250, 500))
				_next()
		4: # --- دروازه بدون Boost ناممکن است: پرش کامل به دیوار → برمی‌گردیم
			if _sf == 20:
				Input.action_press("move_right")
			if _sf == 30 and floor_now:
				Input.action_press("move_up")
			if _sf == 80:
				Input.action_release("move_up")
			if floor_now and p.global_position.x > 2340.0:
				_results.append("FAIL gate (crossed without boost!)")
				_teleport(Vector2(2250, 500))
				_next()
			elif floor_now and _sf > 150 and p.global_position.x < 2340.0:
				_results.append("PASS gate (blocked without boost; x=%.0f)" % p.global_position.x)
				_next()
			elif _sf > 700:
				_results.append("FAIL gate (inconclusive; x=%.0f floor=%s)" % [p.global_position.x, str(floor_now)])
				_teleport(Vector2(2250, 500))
				_next()
		5: # --- Boost: پرش + F نزدیک اوج → از دیوار ۱۲۰px رد می‌شود
			if _sf == 20:
				Input.action_press("move_right")
			if _sf == 30 and floor_now:
				Input.action_press("move_up")
				_jump_frame = _sf
			if not floor_now and _air_frame < 0:
				_air_frame = _sf
			if _air_frame > 0 and _sf == _air_frame + 22:
				Input.action_press("companion_special")
			if _air_frame > 0 and _sf == _air_frame + 30:
				Input.action_release("companion_special")
				Input.action_release("move_up")
			if floor_now and _sf > 120 and p.global_position.x > 2370.0 and p.global_position.y < 545.0:
				_results.append("PASS wisp_boost (over the gate, x=%.0f)" % p.global_position.x)
				_next()
			elif _sf > 700:
				_results.append("FAIL wisp_boost (x=%.0f y=%.0f vy=%.0f)" % [p.global_position.x, p.global_position.y, p.velocity.y])
				_next()
		6:
			_finish()
			return true
	return false

func _finish() -> void:
	print("=== PHASE 1+2 ACCEPT RESULTS ===")
	for r in _results:
		print(r)
	var fails := 0
	for r in _results:
		if r.begins_with("FAIL"):
			fails += 1
	print("SUMMARY: %d checks, %d failures" % [_results.size(), fails])
	quit(1 if fails > 0 else 0)
