# فایل: shaft_traversal_probe.gd
# پروب پذیرش فاز ۳ (T008/T010/T013 — specs/001-steam-shaft).
# اجرا: godot --path . --script res://tests/shaft_traversal_probe.gd
# شبیه‌ساز ورودی واقعی (Input.action_press/release) + مشاهده‌محور؛ خروجی: PASS/FAIL خط‌ها.
# نکته: مرگ → respawn خودش hp را پر می‌کند؛ پس مرگ را با «بازگشت x به ورود + hp پر» می‌بینیم.
extends SceneTree

const SHAFT := "res://scenes/world/steam_shaft.tscn"

const GAP_FROM := Vector2(31 * 16, 46 * 16)   # لبه‌ی غربی گپ (ردیف ایستادن ۴۶)
const GAP_TO := Vector2(44 * 16 + 8, 46 * 16) # لبه‌ی شرقی گپ
const SAFE := Vector2(84 * 16 + 8, 66 * 16)   # اتاق امن R4
const MINI := Vector2(55 * 16 + 8, 50 * 16)   # چک‌پوینت mini در R3
const WELL := Vector2(26 * 16, 47 * 16)       # چاه رزونانس (FR-010)
const LANDING := 135 * 16                     # x مطلوب فرود پایانی
const GAP_AIR_ROW := 810.0                    # بالای لبه‌ی گپ (ردیف ایستادن ~46.2×۱۶) (R7)
const DEATH_Y := 1490.0                       # زیر کف مرگ (۹۲×۱۶=۱۴۷۲؛ مرگ در ۱۴۷۲+150 فعال می‌شود)

var _fails := 0
var _leader: CharacterBody2D

func _initialize() -> void:
	change_scene_to_file(SHAFT)
	_run.call_deferred()

func _run() -> void:
	await process_frame
	await process_frame
	_leader = get_first_node_in_group("player")
	print("[PROBE] leader=", _leader, " camera_mode=", _leader.camera_mode if _leader else "?")
	if _leader == null:
		_finish("FAIL boot: no player")
		return
	# تشخیص تنبل پروفایل چند فریم طول می‌کشد — پول کن، حدس نزن
	for i in 90:
		if _leader.camera_mode == "side_scroll":
			break
		await process_frame
	if _leader.camera_mode != "side_scroll":
		_finish("FAIL boot: camera_mode=%s (want side_scroll)" % _leader.camera_mode)
		return
	print("PASS boot: side_scroll profile applied")

	# --- چک ۱: آموزش محیطی (US3) — «قبل از هر حرکتی»: تیکه‌ها هنوز جمع نشده‌اند ---
	var pickups := get_nodes_in_group("pickups")
	var pre_gap := 0
	for p in pickups:
		if (p as Node2D).global_position.x < GAP_FROM.x:
			pre_gap += 1
	var wells := get_nodes_in_group("resonance_wells")
	if pre_gap >= 2 and wells.size() >= 1:
		print("PASS teaching: %d free resonance pickups + %d well(s) before the gap" % [pre_gap, wells.size()])
	else:
		_fails += 1
		print("FAIL teaching: pickups_pre_gap=%d wells=%d" % [pre_gap, wells.size()])

	# --- چک ۲: گپ بدون بوست رد نمی‌شود؛ سقوط → مرگ → respawn از ورود (FR-011/Edge) ---
	_teleport(GAP_FROM + Vector2(-40, 0))
	await _settle()
	Input.action_press("move_right")
	Input.action_press("move_up")
	await _wait_frames(45)          # پرش کامل + شروع سقوط
	await _settle()                 # تا فرودِ بعد از respawn صبر کن
	Input.action_release("move_right")
	Input.action_release("move_up")
	var x_after := _leader.global_position.x
	var hp_after: int = _leader.runtime.current_hp
	if x_after < 400.0 and hp_after == _leader.runtime.max_hp:
		print("PASS gap-no-boost: fell into gap → respawned at entry (x=%.0f, hp refilled %d/%d)" % [x_after, hp_after, _leader.runtime.max_hp])
	else:
		_fails += 1
		print("FAIL gap-no-boost: x=%.0f hp=%d/%d (expected entry-side respawn)" % [x_after, hp_after, _leader.runtime.max_hp])
	await _wait_frames(20)

	# --- چک ۳: عرض گپ از فیزیک (SC-002) — بیشینه‌ی x فقط تا لحظه‌ی مرگ/فرود ---
	var best := 0.0
	for attempt in 3:
		_teleport(GAP_FROM + Vector2(-40, 0))
		await _settle()
		var best_x := _leader.global_position.x
		Input.action_press("move_right")
		Input.action_press("move_up")
		await physics_frame
		await physics_frame
		Input.action_release("move_up")
		var died := false
		for i in 220:
			await physics_frame
			# سنجه‌ی درست: پیشرفت افقی «تا وقتی بالای لبه است» — سُرخوردن روی
			# دیواره‌ی چاله در سقوط، عبور نیست و نباید بشمارد
			if _leader.global_position.y <= GAP_AIR_ROW:
				best_x = maxf(best_x, _leader.global_position.x)
			# مرگ (سقوط به کف مرگ یا بازگشت به ریسپاون) → اندازه‌گیری تمام
			if _leader.global_position.y > DEATH_Y or _leader.global_position.x < 250.0:
				died = true
				break
			if i > 20 and _leader.is_on_floor():
				break
		Input.action_release("move_right")
		Input.action_release("move_up")
		# حتی اگر مرد، اوجِ پیشرفت افقی تا لحظه‌ی مرگ معتبر است
		best = maxf(best, best_x - (GAP_FROM.x - 40.0))
		await _wait_frames(10)
	var gap_w := GAP_TO.x - GAP_FROM.x
	if best < gap_w * 0.95:
		print("PASS gap-margin-single: single-jump cross %.0f < gap %.0f (margin %.0f%%)" % [best, gap_w, 100.0 * (gap_w - best) / gap_w])
	else:
		_fails += 1
		print("FAIL gap-margin-single: jump crossed %.0f vs gap %.0f" % [best, gap_w])

	# --- چک ۴: عبور با Boost — شروع «روی لبه» (مثل بازیکن واقعی)، شارژ از چاه ---
	_teleport(WELL)
	await _settle()
	await _wait_frames(25)          # چاه داخل شعاع → شارژ
	var res_before: int = _leader.runtime.resonance.value if _leader.runtime.resonance != null else -1
	print("[PROBE] resonance at well: %d" % res_before)
	_teleport(GAP_FROM + Vector2(-6, 0))    # پاشنه روی لبه
	await _settle()
	Input.action_press("move_right")
	Input.action_press("move_up")
	# F را «اواخر قوس اول» می‌زنیم (نزدیک ارتفاع لبه، در حال سقوط):
	# در اوج، آپکسِ بوست به سقف R2 می‌کوبد و زود می‌افتیم؛ بعد از فرود هم دیر است.
	for i in 50:
		await physics_frame
		if _leader._side_scroll_velocity_y > 0.0 and _leader.global_position.y >= 710.0:
			break
	var res_at_f: int = _leader.runtime.resonance.value if _leader.runtime.resonance != null else -1
	Input.action_press("companion_special")   # F → Boost
	await _wait_frames(2)
	Input.action_release("companion_special")
	var boost_fired := false
	for i in 40:
		await physics_frame
		var rv: int = _leader.runtime.resonance.value if _leader.runtime.resonance != null else -1
		if rv < res_at_f:
			boost_fired = true
			break
	var crossed := false
	if boost_fired:
		for i in 240:
			await physics_frame
			if _leader.global_position.x > GAP_TO.x and _leader.is_on_floor():
				crossed = true
				break
			if _leader.global_position.y > DEATH_Y:
				break
	Input.action_release("move_right")
	await _settle()
	var bx := _leader.global_position.x
	if boost_fired and crossed and bx > GAP_TO.x:
		print("PASS boost-cross: landed at x=%.0f > east edge %.0f (resonance %d→%d)" % [bx, GAP_TO.x, res_before, _leader.runtime.resonance.value])
	elif not boost_fired:
		_fails += 1
		print("FAIL boost-cross: F never fired boost (resonance %d before F)" % res_at_f)
	else:
		_fails += 1
		print("FAIL boost-cross: boost fired but only reached x=%.0f (edge %.0f)" % [bx, GAP_TO.x])

	# --- چک ۵: از چک‌پوینت mini تا فرود، بدون بوست (FR-011/SC-003) ---
	# رباتِ قدم‌زن در برابر خطرها بی‌مرگ است (ادعای مسیر است نه مدیریت خطر؛ خطرها جدا اثبات شدند)
	_teleport(MINI)
	await _settle()
	_leader.runtime.current_hp = _leader.runtime.max_hp
	# ادعای این چک «هندسه‌ی مسیر» است نه مدیریت خطر — خطرها موقتاً خاموش
	# (خطرها جداگانه در چک‌های مرگ/ریسپاون اثبات می‌شوند)
	for h in get_nodes_in_group("vents") + get_nodes_in_group("spikes"):
		(h as Node).process_mode = Node.PROCESS_MODE_DISABLED
	var reached_landing := await _walk_to_x(LANDING, 3600)
	for h in get_nodes_in_group("vents") + get_nodes_in_group("spikes"):
		(h as Node).process_mode = Node.PROCESS_MODE_INHERIT
	if reached_landing:
		print("PASS route-noboost: walked mini-checkpoint → landing (x≥%.0f) without boost" % LANDING)
	else:
		_fails += 1
		print("FAIL route-noboost: stuck at x=%.0f (want ≥%.0f)" % [_leader.global_position.x, LANDING])

	# --- چک ۶: مرگ بعد از safe room → respawn همان‌جا (SC-003) ---
	_teleport(SAFE + Vector2(0, -4))
	await _settle()
	var safe_node := _nearest_safe_point()
	if safe_node == null:
		_fails += 1
		print("FAIL checkpoint-roundtrip: no SafePoint node in scene")
	else:
		safe_node.call("interact")          # شفا + پنل + emit interacted → لنگر
		await _wait_frames(5)
		safe_node.call("close_panel")       # بستن پنل + رفع توقف
		await _wait_frames(5)
		_leader.take_damage(9999, false)    # مرگ مؤلف
		await _settle()
		await _wait_frames(20)
		var d := _leader.global_position.distance_to(safe_node.global_position)
		if _leader.runtime.current_hp > 0 and d < 160.0:
			print("PASS checkpoint-roundtrip: respawn at safe room (dist %.0f) — route continues" % d)
		else:
			_fails += 1
			print("FAIL checkpoint-roundtrip: pos=%s hp=%d dist=%.0f" % [_leader.global_position, _leader.runtime.current_hp, d])

	# --- چک ۷: نقطه‌ی respawn در ناحیه‌ی بی‌خطر (SC-005/قرارداد ۵) ---
	var hazards: Array = get_nodes_in_group("vents") + get_nodes_in_group("spikes")
	var min_d := 9999.0
	for h in hazards:
		min_d = minf(min_d, _leader.global_position.distance_to((h as Node2D).global_position))
	if min_d > 60.0:
		print("PASS respawn-hazard-clear: nearest hazard %.0fpx" % min_d)
	else:
		_fails += 1
		print("FAIL respawn-hazard-clear: hazard only %.0fpx away" % min_d)

	# --- چک ۸: ممیزی نقاش (SC-006: گرمار اتاق) ---
	var painter := current_scene
	var a: Dictionary = painter.audit
	if a.get("ok", false):
		print("PASS painter-audit: ", JSON.stringify(a))
	else:
		_fails += 1
		print("FAIL painter-audit: ", JSON.stringify(a))

	_finish("DONE fails=%d" % _fails)

# ---------------------------------------------------------------- ابزارها
func _nearest_safe_point() -> Node:
	var best: Node = null
	var best_d := 1e12
	var stack := [current_scene]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			if c is Area2D and c.has_method("interact") and c.get_script() != null \
					and str(c.get_script().resource_path).ends_with("safe_point.gd"):
				var d: float = (c as Node2D).global_position.distance_to(_leader.global_position)
				if d < best_d:
					best_d = d
					best = c
			stack.append(c)
	return best

func _teleport(pos: Vector2) -> void:
	_leader.global_position = pos
	_leader.velocity = Vector2.ZERO
	_leader._side_scroll_velocity_y = 0.0

func _settle() -> void:
	for i in 20:
		await physics_frame
	while not _leader.is_on_floor() and _leader.global_position.y < 1600:
		await physics_frame
	for i in 5:
		await physics_frame

func _walk_to_x(target_x: float, timeout_frames: int) -> bool:
	var dir := 1.0 if target_x > _leader.global_position.x else -1.0
	var action := "move_right" if dir > 0 else "move_left"
	var deadline := timeout_frames
	var jump_cd := 0
	Input.action_press(action)
	while deadline > 0:
		await physics_frame
		deadline -= 1
		if jump_cd > 0:
			jump_cd -= 1
		# ربات بی‌مرگ: hp را پر نگه می‌داریم (مرگ وسط راه = بازگشت به ورود و شکست معنادار)
		if _leader.runtime != null:
			_leader.runtime.current_hp = _leader.runtime.max_hp
		# اگر ربات مرد و به ورود برگشت → مسیر نشکست، بات شکست
		if target_x > 1000.0 and _leader.global_position.x < 400.0:
			Input.action_release(action)
			return false
		if not _leader.is_on_floor():
			continue
		# پله/دیوار کوتاه → پرشِ کامل (قوس کامل: up را نیم‌ثانیه نگه دار)
		var ahead := _leader.global_position + Vector2(dir * 18, 0)
		var space := _leader.get_world_2d().direct_space_state
		var q := PhysicsRayQueryParameters2D.create(ahead, ahead + Vector2(0, -40), 1)
		var wall := space.intersect_ray(q)
		var q2 := PhysicsRayQueryParameters2D.create(ahead + Vector2(dir * 10, -4), ahead + Vector2(dir * 10, -70), 1)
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
		if absf(_leader.global_position.x - target_x) < 14.0:
			Input.action_release(action)
			return true
	Input.action_release(action)
	return false

func _wait_frames(n: int) -> void:
	for i in n:
		await process_frame

func _finish(msg: String) -> void:
	print("PROBE ", msg)
	quit(0 if _fails == 0 else 1)
