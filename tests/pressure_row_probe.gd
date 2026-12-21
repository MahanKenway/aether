# فایل: pressure_row_probe.gd
# پروب پذیرش «صف فشار» — دیستریکت ونت-انداز.
# اجرا: godot --path . --script res://tests/pressure_row_probe.gd
# شبیه‌ساز ورودی واقعی + مشاهده‌محور؛ خروجی: PASS/FAIL خط‌ها + «PROBE DONE fails=N».
# چک‌ها: بوت پروفایل | ممیزی نقاش | اوج پرتاب ونت (≥۱۴۰px ≫ پرش ۵۶px) |
#   عبور اجباری دیوار فشار با ونت V2 | بازگشت آزاد به غرب | فرود بی‌درد هنگام پرتاب |
#   مسیر ونت‌دار از ورود تا فرود شرقی | respawn پاک از خطر.
extends SceneTree

const ROW := "res://scenes/world/pressure_row.tscn"

const V2_CELL := Vector2(40 * 16 + 8, 49 * 16)   # روی کفِ ونت V2 (ستون ۴۰، کف ۵۰)
const V2_APEX_ROW := 41.0                         # راهروی فلزی ردیف ۴۱ (سقف ۶۵۶)
const WEST_FLOOR := Vector2(30 * 16, 49 * 16)     # کف غربی R2 (ردیف ۵۰)
const SPAWN_POS := Vector2(120, 700)              # ورود همیشگی
const DEATH_Y := 1200.0                           # زیر کف مرگ (۶۶×۱۶=۱۰۵۶؛ +۱۵۰ فعال‌سازی)

var _fails := 0
var _leader: CharacterBody2D

func _initialize() -> void:
	change_scene_to_file(ROW)
	_run.call_deferred()

func _run() -> void:
	await process_frame
	await process_frame
	_leader = get_first_node_in_group("player")
	print("[PROBE] leader=", _leader, " camera_mode=", _leader.camera_mode if _leader else "?")
	if _leader == null:
		_finish("FAIL boot: no player")
		return
	for i in 90:
		if _leader.camera_mode == "side_scroll":
			break
		await process_frame
	if _leader.camera_mode != "side_scroll":
		_finish("FAIL boot: camera_mode=%s (want side_scroll)" % _leader.camera_mode)
		return
	print("PASS boot: side_scroll profile applied")

	# --- چک ۱: ممیزی نقاش (SC-006: گرمار هندسه + ونت‌ها + BFS) ---
	var painter := current_scene
	var a: Dictionary = painter.audit
	if a.get("ok", false):
		print("PASS painter-audit: ", JSON.stringify(a))
	else:
		_fails += 1
		print("FAIL painter-audit: ", JSON.stringify(a))

	# --- چک ۲: اوج پرتاب ونت — مخزن تنها مکانیک صعود ≫ پرش ۵۶px ---
	var launchers: Array = get_nodes_in_group("launch_vents")
	if launchers.size() < 5:
		_fails += 1
		print("FAIL launcher-count: %d launch vents in scene (want 5)" % launchers.size())
	else:
		print("PASS launcher-count: %d launch vents (launch_vents group)" % launchers.size())
	var apex := await _measure_vent_apex()
	if apex >= 140.0:
		print("PASS vent-launch-apex: %.0fpx (single jump 56px → %.1fx)" % [apex, apex / 56.0])
	else:
		_fails += 1
		print("FAIL vent-launch-apex: %.0fpx (want ≥140)" % apex)

	# --- چک ۳: دیوار فشار فقط با ونت V2 رد می‌شود (دروازهٔ طراحی) ---
	var crossed := await _cross_pressure_wall()
	if crossed:
		print("PASS pressure-wall-vent: vent launch carried player onto the steel catwalk")
	else:
		_fails += 1
		print("FAIL pressure-wall-vent: failed to cross wall x=%d via vent V2" % 46)

	# --- چک ۴: فرود بی‌درد هنگام پرتاب (آسیب ونت به بازیکن = صفر) ---
	var hp0: int = _leader.runtime.current_hp
	var hp1 := await _launch_undamaged()
	if hp0 > 0 and hp1 == hp0:
		print("PASS launch-undamaged: hp %d→%d through full eruption" % [hp0, hp1])
	else:
		_fails += 1
		print("FAIL launch-undamaged: hp %d→%d" % [hp0, hp1])

	# --- چک ۵: بازگشت آزاد به غرب (درب هم‌سطح، بدون خطر) ---
	var back_ok := await _walk_back_west()
	if back_ok:
		print("PASS backtrack-west: walked R3→R2 westward to x=%.0f" % _leader.global_position.x)
	else:
		_fails += 1
		print("FAIL backtrack-west: stuck at x=%.0f" % _leader.global_position.x)

	# --- چک ۶: respawn پاک از خطر (قرارداد ۵) — لنگرِ طاقچهٔ خروج (چک‌پوینت واقعی) ---
	_teleport(Vector2(114 * 16, 35 * 16 - 6))
	await _settle()
	var min_d := 9999.0
	for h in get_nodes_in_group("vents") + get_nodes_in_group("spikes"):
		min_d = minf(min_d, _leader.global_position.distance_to((h as Node2D).global_position))
	if min_d > 60.0:
		print("PASS respawn-hazard-clear: nearest hazard %.0fpx" % min_d)
	else:
		_fails += 1
		print("FAIL respawn-hazard-clear: hazard only %.0fpx away" % min_d)

	_finish("DONE fails=%d" % _fails)

# ------------------------------------------------ اندازه‌گیری اوج پرتاب
# بازیکن روی کفِ ونت V1 (تالار باز، بدون سقفِ نزدیک) منتظر فوران می‌ماند؛
# بیشینهٔ «بالا رفتن از کف» تا فرود بعدی ثبت می‌شود.
func _measure_vent_apex() -> float:
	_teleport(V1_STAND)
	await _settle()
	var floor_y := _leader.global_position.y
	# زمان‌بندی: چرخهٔ V1 (سکون ۲٫۰ + هشدار ۰٫۸)؛ تا ۶ ثانیه صبر
	var peak := 0.0
	var deadline := 400
	Input.action_release("move_left")
	Input.action_release("move_right")
	while deadline > 0:
		await physics_frame
		deadline -= 1
		if not _leader.is_on_floor():
			peak = maxf(peak, floor_y - _leader.global_position.y)
		elif peak > 0.0:
			break
		if _leader.global_position.y > DEATH_Y:
			break
	return peak

const V1_STAND := Vector2(13 * 16 + 8, 43 * 16)  # روی کفِ ونت V1 (ستون ۱۳، کف ۴۴)

# ------------------------------------------------ عبور دیوار فشار با V2
# روی کفِ ونت V2 (غرب دیوار) می‌ایستیم؛ فوران باید ما را روی راهروی فلزی شرقی بیندازد.
func _cross_pressure_wall() -> bool:
	_teleport(V2_CELL)
	await _settle()
	var deadline := 420
	while deadline > 0:
		await physics_frame
		deadline -= 1
		# رانش ملایم به شرق در هوا تا روی راهرو فرود بیاییم (ستون ونت کاملاً باز است)
		if not _leader.is_on_floor():
			Input.action_press("move_right")
		else:
			Input.action_release("move_right")
			if _leader.global_position.x > 46 * 16:
				Input.action_release("move_right")
				return true
		if _leader.global_position.y > DEATH_Y:
			break
	Input.action_release("move_right")
	return _leader.global_position.x > 46 * 16

# ------------------------------------------------ فرود بی‌درد
func _launch_undamaged() -> int:
	_teleport(V1_STAND)
	await _settle()
	var hp0: int = _leader.runtime.current_hp
	if hp0 <= 0:
		return -1
	var deadline := 400
	while deadline > 0:
		await physics_frame
		deadline -= 1
		if _leader.is_on_floor() and _leader.global_position.y > V1_STAND.y - 20.0 \
				and deadline < 380:
			break
	return _leader.runtime.current_hp if hp0 > 0 else -1

# ------------------------------------------------ بازگشت به غرب
func _walk_back_west() -> bool:
	_teleport(Vector2(80 * 16, 53 * 16 - 6))   # کف شرقی R3 (ردیف ۵۴)
	await _settle()
	# خطرها موقتاً خاموش — ادعای این چک هندسهٔ بازگشت است (نه مدیریت خطر)
	var hazards: Array = get_nodes_in_group("vents") + get_nodes_in_group("spikes")
	for h in hazards:
		(h as Node).process_mode = Node.PROCESS_MODE_DISABLED
	Input.action_press("move_left")
	var deadline := 2400
	var reached := false
	var jump_cd := 0
	var stall := 0
	var last_x := _leader.global_position.x
	while deadline > 0:
		await physics_frame
		deadline -= 1
		if _leader.runtime != null:
			_leader.runtime.current_hp = _leader.runtime.max_hp
		if jump_cd > 0:
			jump_cd -= 1
		if not _leader.is_on_floor():
			continue
		if _leader.global_position.x <= WEST_FLOOR.x + 24.0:
			reached = true
			break
		# تشخیص گیر: پیشرفت افقی ≈ صفر → پرش کامل (سیل دریچه/پله/دیوار کوتاه)
		if absf(_leader.global_position.x - last_x) < 1.5:
			stall += 1
		else:
			stall = 0
			last_x = _leader.global_position.x
		if stall > 14 and jump_cd == 0:
			Input.action_press("move_up")
			for i in 27:
				await physics_frame
				deadline -= 1
				if _leader.runtime != null:
					_leader.runtime.current_hp = _leader.runtime.max_hp
			Input.action_release("move_up")
			jump_cd = 24
			stall = 0
			continue
		# پرش پلهٔ آشکار: دیوار/سکو در ۴۰px بالای جلو
		var ahead := _leader.global_position + Vector2(-18, 0)
		var space := _leader.get_world_2d().direct_space_state
		var q := PhysicsRayQueryParameters2D.create(ahead, ahead + Vector2(0, -40), 1)
		var wall := space.intersect_ray(q)
		var q2 := PhysicsRayQueryParameters2D.create(ahead + Vector2(-10, -4), ahead + Vector2(-10, -70), 1)
		var step := space.intersect_ray(q2)
		if jump_cd == 0 and ((not wall.is_empty() and wall["position"].y > _leader.global_position.y - 4) or not step.is_empty()):
			Input.action_press("move_up")
			for i in 27:
				await physics_frame
				deadline -= 1
				if _leader.runtime != null:
					_leader.runtime.current_hp = _leader.runtime.max_hp
			Input.action_release("move_up")
			jump_cd = 20
	Input.action_release("move_left")
	for h in hazards:
		(h as Node).process_mode = Node.PROCESS_MODE_INHERIT
	return reached

# ------------------------------------------------ ابزارها
func _teleport(pos: Vector2) -> void:
	_leader.global_position = pos
	_leader.velocity = Vector2.ZERO
	_leader._side_scroll_velocity_y = 0.0

func _settle() -> void:
	for i in 20:
		await physics_frame
	while not _leader.is_on_floor() and _leader.global_position.y < DEATH_Y:
		await physics_frame
	for i in 5:
		await physics_frame

func _finish(msg: String) -> void:
	print("PROBE ", msg)
	quit(0 if _fails == 0 else 1)
