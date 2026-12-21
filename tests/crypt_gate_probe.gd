# فایل: crypt_gate_probe.gd
# پروب پذیرش فاز ۵ (SLICE_PLAN): گیت مهارتی + گیت رزونانس همراه در Sunken Crypt.
# اجرا: godot --path . --script res://tests/crypt_gate_probe.gd
# قواعد: زنجیرهٔ pickup مهارت → باز شدن گیت مهارتی؛ انفجار رزونانس نزدیک گیت دوم.
# نکته: ارجاع استاتیک به autoload/class_name در --script باعث کامپایل زودهنگام می‌شود —
# همه‌چیز با lookup زمان‌اجرا (group/duck-typing) انجام می‌شود.
extends SceneTree

const CRYPT := "res://scenes/world/east_dungeon.tscn"

var _fails := 0
var _leader: CharacterBody2D

func _initialize() -> void:
	change_scene_to_file(CRYPT)
	_run.call_deferred()

func _run() -> void:
	await process_frame
	await process_frame
	_leader = get_first_node_in_group("player")
	if _leader == null:
		_finish("FAIL boot: no player")
		return
	print("PASS boot: crypt loaded (camera_mode=", _leader.camera_mode, ")")

	# --- چک ۰: فیکس جهت راه‌رفتن در تاپ-داون (باگ اسپرایت همیشه یک‌سمت) ---
	# دور از DoorExit (-844): اول راست، بعد چپ — دو بار جهت ثبت می‌شود
	_teleport(Vector2(-748, 0))
	await _settle()
	var faced_right := false
	var faced_left := false
	Input.action_press("move_right")
	for i in 18:
		await physics_frame
		if _leader.facing_direction.x > 0.0:
			faced_right = true
	Input.action_release("move_right")
	Input.action_press("move_left")
	for i in 18:
		await physics_frame
		if _leader.facing_direction.x < 0.0:
			faced_left = true
	Input.action_release("move_left")
	_assert(faced_right and faced_left, "facing follows walk (right, then left)")

	# قطعیت: دشمن‌ها و اسپاونر حذف — این پروب گیت‌ها را تست می‌کند نه مبارزه را
	for e in get_nodes_in_group("enemies"):
		e.queue_free()
	var spawner := current_scene.get_node_or_null("Entities/Spawner")
	if spawner != null:
		spawner.queue_free()
	for i in 3:
		await process_frame

	var skill_gate := _find_gate("ability_gates")
	var seal_gate := _find_gate("matriarch_gates")
	if skill_gate == null or seal_gate == null:
		_finish("FAIL gates-present: skill=%s seal=%s" % [skill_gate != null, seal_gate != null])
		return

	# --- چک ۱: هر دو گیت در شروع بسته‌اند ---
	if not _assert(not skill_gate.call("is_open"), "skill-gate starts sealed"): return
	if not _assert(not seal_gate.call("is_open"), "matriarch-gate starts sealed"): return

	# --- چک ۲: بدون مهارت عبور ممکن نیست ---
	_teleport(Vector2(-112, 0))
	await _settle()
	var crossed := await _walk_east_to(80.0, 200)
	if not _assert(not crossed, "blocked: cannot pass skill gate without ghost_step"): return
	if not _assert(_leader.global_position.x < 40.0, "player stayed west (x=%.0f)" % _leader.global_position.x): return

	# --- چک ۳: pickup مهارت → گیت خودش باز می‌شود ---
	var tome := _find_skill_pickup()
	if not _assert(tome != null, "skill pickup exists in crypt"): return
	tome.call("_collect", _leader)
	for i in 10:
		await process_frame
	if not _assert(skill_gate.call("is_open"), "skill-gate opens on pickup"): return

	# --- چک ۴: حالا عبور ممکن است ---
	crossed = await _walk_east_to(80.0, 260)
	if not _assert(crossed, "passable: walk through opened skill gate"): return

	# --- چک ۵: گیت رزونانس هنوز بسته است ---
	if not _assert(not seal_gate.call("is_open"), "seal closed before burst"): return

	# --- چک ۶: انفجار دور از گیت بازش نمی‌کند (فقط راهنما) ---
	_teleport(Vector2(100, 0))
	await _settle()
	_emit_burst()
	for i in 5:
		await process_frame
	if not _assert(not seal_gate.call("is_open"), "distant burst does NOT open seal"): return

	# --- چک ۷: انفجار نزدیک گیت بازش می‌کند ---
	_teleport(Vector2(170, 0))
	await _settle()
	_emit_burst()
	for i in 5:
		await process_frame
	if not _assert(seal_gate.call("is_open"), "close burst opens seal"): return

	# --- چک ۸: تالار شرقی در دسترس است ---
	var deep := await _walk_east_to(300.0, 260)
	if not _assert(deep, "east hall reachable after seal opens"): return

	# --- چک ۹: زنده‌بودن نودهای اتاق داغ — SteamGate/Heat با درخت صحنه بوت شده‌اند؟ ---
	var vg := _find_gate("vent_gates")
	var hz := current_scene.get_node_or_null("Entities/HotRoom/Heat")
	if vg != null and hz != null:
		print("PASS hot-room nodes: steam gate + heat zone alive (gate_open=%s)" % str(vg.call("is_open")))
	else:
		_fails += 1
		print("FAIL hot-room nodes: vent_gates=%s heat=%s" % [str(vg != null), str(hz != null)])

	# --- چک ۱۰-۱۳: اتاق داغ و گیت بخار (زنجیرهٔ واقعی Vent) ---
	var vg2 := _find_gate("vent_gates")
	if vg2 == null:
		_finish("DONE fails=%d (no steam gate)" % _fails)
		return
	_teleport(Vector2(128, 0))  # سکوی سرد کنار گیت بخار — خارج از ناحیهٔ گرمای اتاق
	await _settle()
	var rt2 = null
	if _leader.has_method("get_runtime"):
		rt2 = _leader.call("get_runtime")
	# ~۲۰ فریم گرما: فشار زیر آستانه — F (رخداد واقعی) نباید ونت کند
	# پاک‌سازی آلودگی: عبور قبلی از اتاق داغ ممکن است بازیکن را مسلح کرده باشد؛
	# صبر تا برطرف‌شدن (پنجرهٔ اورهیت ≤۳ث) و افت فشار — بعد چک منفی تمیز
	for i in 300:
		await physics_frame
		if rt2 != null and not bool(rt2.get("overheat_armed")) and int(rt2.get("current_pressure")) < 90:
			break
	var pre_open: bool = vg2.call("is_open")
	_press_vent()
	for i in 15:
		await physics_frame
	var armed_early: bool = rt2 != null and bool(rt2.get("overheat_armed"))
	var rt_note := str(rt2.get("current_pressure")) if rt2 != null else "?"
	if not _assert(not armed_early and not vg2.call("is_open"), "gate closed + F-without-armed does NOT vent (pre_open=%s p=%s/100)" % [str(pre_open), rt_note]): return
	# ورود واقعی به ناحیهٔ گرمای اتاق (مرکز جهانی ≈ x=0، عرض ۹۶px)
	_teleport(Vector2(0, 0))
	await _settle()
	# گرمای ناحیه تا آستانه — مسیر واقعی add_pressure ⇒ overheat_armed
	var armed := false
	for i in 150:
		await physics_frame
		if rt2 != null and bool(rt2.get("overheat_armed")):
			armed = true
			break
	if not _assert(armed, "heat zone arms overheat via real add_pressure path (p=%s/100)" % (str(rt2.get("current_pressure")) if rt2 != null else "?")): return
	# F در حالت armed → _vent_overheat → سیگنال واقعی → گیت بخار باز
	_press_vent()
	var opened := false
	for i in 60:
		await physics_frame
		if vg2.call("is_open"):
			opened = true
			break
	if not _assert(opened, "steam gate opens via REAL vent path (F while armed → vent_used)"): return
	var deep2 := await _walk_east_to(300.0, 240)
	if not _assert(deep2, "east hall reachable through steam gate after vent"): return

	_finish("DONE fails=%d" % _fails)

# --- هلپرها ---
func _find_gate(group: String) -> Node:
	for n in get_nodes_in_group(group):
		return n
	return null

func _find_skill_pickup() -> Node:
	for p in get_nodes_in_group("pickups"):
		if p.get("grant_skill") != null:
			return p
	return null

# تزریق رخداد واقعی F — want_ally در _unhandled_input تغذیه می‌شود، نه از وضعیت polled
func _press_vent() -> void:
	var ev := InputEventAction.new()
	ev.action = "companion_special"
	ev.pressed = true
	Input.parse_input_event(ev)
	var up := InputEventAction.new()
	up.action = "companion_special"
	up.pressed = false
	Input.parse_input_event(up)

func _emit_burst() -> void:
	var bus := root.get_node_or_null("/root/EventBus")
	if bus == null:
		return
	var id := "hero"
	if _leader.has_method("get_runtime"):
		var rt = _leader.call("get_runtime")
		if rt != null:
			id = str(rt.get("combatant_id"))
	bus.emit_signal("resonance_burst_used", id, "wisp")

func _teleport(pos: Vector2) -> void:
	_leader.global_position = pos
	_leader.velocity = Vector2.ZERO

func _settle() -> void:
	for i in 20:
		await physics_frame

func _walk_east_to(target_x: float, frames: int) -> bool:
	Input.action_press("move_right")
	var ok := false
	for i in frames:
		await physics_frame
		if _leader.global_position.x >= target_x:
			ok = true
			break
	Input.action_release("move_right")
	return ok

func _assert(cond: bool, label: String) -> bool:
	if cond:
		print("PASS ", label)
		return true
	_fails += 1
	print("FAIL ", label)
	return true # ادامه بده تا همهٔ خطاها دیده شوند

func _finish(msg: String) -> void:
	print("PROBE ", msg)
	quit(0 if _fails == 0 else 1)
