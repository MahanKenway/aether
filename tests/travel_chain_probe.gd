# فایل: travel_chain_probe.gd
# پروب سفرِ دوبه‌دو گیت‌ها — زنجیره‌ی کامل: برس‌واتر → صف فشار → چاه بخار → برس‌واتر (+ رایزر شرقی).
# اجرا: godot --path . --script res://tests/travel_chain_probe.gd
# ورود «واقعی» به گیت‌ها: گیت‌های تعاملی (require_interact) با پرتوِ E شبیه‌سازی‌شده،
# گیت‌های تماسی با ورود فیزیکی بدن رهبر به تریگر — هرگز مستقیم change_scene نمی‌زنیم.
# هر جهش: فید ≤۳۰۰ms | فرود در اسپاون مقصد (dist<60) | چرخش پروفایل دوربین |
#   ۹۰ فریم آرامش بدون پینگ‌پنگ | فاصلهٔ امن بدن تا هر تریگر ≥۱۴px.
extends SceneTree

const BRASS := "res://scenes/world/brasswater_city.tscn"
const ROW := "res://scenes/world/pressure_row.tscn"
const SHAFT := "res://scenes/world/steam_shaft.tscn"

# نقاط پرش — دقیقاً کنار خودِ گیت (هویت از tscn/generation فعلی):
const ROW_GATE_IN_BRASS := Vector2(3400, 1152)   # هچ «Pressure Row >» — تعاملی (برس‌واتر ۳۴۰۰,۱۱۴۴)
const SHAFT_GATE_IN_ROW := Vector2(2348, 742)    # هچ «> Steam Shaft — Vent Line» — تعاملی (۲۳۶۸,۷۴۸)
const BRASS_GATE_IN_SHAFT := Vector2(24, 676)    # «< Brasswater — Pressure Hatch» — تماسی (۲۴,۶۷۶)
const RISER_IN_BRASS := Vector2(3200, 1150)      # «East Steam Shaft >» — تماسی (۳۲۰۰,۱۱۴۴)

# اسپاون‌های مقصد (قرارداد فرود):
const ROW_ENTRY := Vector2(120, 700)             # Spawn_RowEntry
const SHAFT_RETURN := Vector2(2240, 1388)        # Spawn_ShaftReturn چاه بخار
const SHAFT_ENTRY := Vector2(136, 700)           # Spawn_ShaftEntry چاه بخار
const BRASS_SHAFTGATE := Vector2(3280, 1160)     # فرود هچ/رایزر در برس‌واتر (_place_at_pending_spawn)

var _fails := 0
var _bus: Node = null
var _sm: Node = null
var _t_start := 0
var _t_end := 0
var _black_frames := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	await process_frame
	await process_frame
	_bus = root.get_node("EventBus")
	_sm = root.get_node("SceneManager")
	_bus.scene_transition_started.connect(func(_p): _t_start = Time.get_ticks_msec())
	_bus.scene_transition_finished.connect(func(_p): _t_end = Time.get_ticks_msec())

	# ------------------------------------------------ بوت برس‌واتر
	change_scene_to_file(BRASS)
	if not await _wait_scene(BRASS, 900):
		_finish("FAIL boot: brasswater did not boot")
		return
	await _wait_frames(30)
	var leader := get_first_node_in_group("leader") as Node2D
	if leader == null:
		_finish("FAIL boot: no leader in brasswater")
		return
	if _profile_mode() == 0:
		print("PASS boot-brass: top_down profile applied")
	else:
		_fails += 1
		print("FAIL boot-brass: camera profile mode=", _profile_mode())

	# ------------------------------------------------ HOP1: برس‌واتر → صف فشار (پرتوِ E روی هچ تعاملی)
	_teleport(leader, ROW_GATE_IN_BRASS)
	await _wait_frames(20)
	_press_interact()
	var ms := await _travel_to(ROW)
	if ms < 0:
		_fails += 1
		print("FAIL hop1: stuck in ", current_scene.scene_file_path)
		_finish("DONE fails=%d" % _fails)
		return
	_report_fade("hop1(brass→row)", ms)
	await _wait_frames(30)
	leader = get_first_node_in_group("leader") as Node2D
	if leader == null:
		_fails += 1
		print("FAIL hop1: no leader in row")
		_finish("DONE fails=%d" % _fails)
		return
	var d := leader.global_position.distance_to(ROW_ENTRY)
	if d < 60.0:
		print("PASS fr5-row-entry: landed at RowEntry (dist %.0f)" % d)
	else:
		_fails += 1
		print("FAIL fr5-row-entry: landed at %s (dist %.0f)" % [leader.global_position, d])
	if _profile_mode() == 1:
		print("PASS fr8-flip-row: SIDE_SCROLL applied on row arrival")
	else:
		_fails += 1
		print("FAIL fr8-flip-row: mode=", _profile_mode())
	await _calm_check("row")

	# ------------------------------------------------ HOP2: صف فشار → چاه بخار (پرتوِ E روی هچ تعاملی)
	leader = get_first_node_in_group("leader") as Node2D
	_teleport(leader, SHAFT_GATE_IN_ROW)
	await _wait_frames(20)
	_press_interact()
	ms = await _travel_to(SHAFT)
	if ms < 0:
		_fails += 1
		print("FAIL hop2: stuck in ", current_scene.scene_file_path)
		_finish("DONE fails=%d" % _fails)
		return
	_report_fade("hop2(row→shaft)", ms)
	await _wait_frames(30)
	leader = get_first_node_in_group("leader") as Node2D
	if leader == null:
		_fails += 1
		print("FAIL hop2: no leader in shaft")
		_finish("DONE fails=%d" % _fails)
		return
	d = leader.global_position.distance_to(SHAFT_RETURN)
	if d < 60.0:
		print("PASS fr5-shaft-return: landed at Spawn_ShaftReturn (dist %.0f)" % d)
	else:
		_fails += 1
		print("FAIL fr5-shaft-return: landed at %s (dist %.0f)" % [leader.global_position, d])
	if _profile_mode() == 1:
		print("PASS fr8-keep-shaft: SIDE_SCROLL kept on shaft arrival")
	else:
		_fails += 1
		print("FAIL fr8-keep-shaft: mode=", _profile_mode())
	await _calm_check("shaft")

	# ------------------------------------------------ HOP3: چاه بخار → برس‌واتر (ورود فیزیکی به گیت تماسی)
	leader = get_first_node_in_group("leader") as Node2D
	_teleport(leader, BRASS_GATE_IN_SHAFT)
	ms = await _travel_to(BRASS)
	if ms < 0:
		_fails += 1
		print("FAIL hop3: stuck in ", current_scene.scene_file_path)
		_finish("DONE fails=%d" % _fails)
		return
	_report_fade("hop3(shaft→brass)", ms)
	await _wait_frames(30)
	leader = get_first_node_in_group("leader") as Node2D
	if leader == null:
		_fails += 1
		print("FAIL hop3: no leader in brasswater")
		_finish("DONE fails=%d" % _fails)
		return
	d = leader.global_position.distance_to(BRASS_SHAFTGATE)
	if d < 60.0:
		print("PASS fr9-hatch-landing: ShaftGate spawn placed at (3280,1160) (dist %.0f)" % d)
	else:
		_fails += 1
		print("FAIL fr9-hatch-landing: landed at %s (dist %.0f)" % [leader.global_position, d])
	if _profile_mode() == 0:
		print("PASS fr8-flip-brass: TOP_DOWN restored on brass arrival")
	else:
		_fails += 1
		print("FAIL fr8-flip-brass: mode=", _profile_mode())
	await _calm_check("brass")

	# ------------------------------------------------ HOP4: برس‌واتر → چاه بخار (ورود به رایزر تماسی — بستن حلقه)
	leader = get_first_node_in_group("leader") as Node2D
	_teleport(leader, RISER_IN_BRASS)
	ms = await _travel_to(SHAFT)
	if ms < 0:
		_fails += 1
		print("FAIL hop4: stuck in ", current_scene.scene_file_path)
		_finish("DONE fails=%d" % _fails)
		return
	_report_fade("hop4(brass→shaft riser)", ms)
	await _wait_frames(30)
	leader = get_first_node_in_group("leader") as Node2D
	if leader == null:
		_fails += 1
		print("FAIL hop4: no leader in shaft")
		_finish("DONE fails=%d" % _fails)
		return
	d = leader.global_position.distance_to(SHAFT_ENTRY)
	if d < 60.0:
		print("PASS fr5-shaft-entry: landed at ShaftEntry (dist %.0f)" % d)
	else:
		_fails += 1
		print("FAIL fr5-shaft-entry: landed at %s (dist %.0f)" % [leader.global_position, d])
	await _calm_check("shaft-entry")

	print("NOTE chain: brass→row→shaft→brass→shaft — 4 real gate entries, %d fail(s)" % _fails)
	_finish("DONE fails=%d" % _fails)

# ---------------------------------------------------------------- ابزارهای سفر
func _profile_mode() -> int:
	var prof = _sm.current_camera_profile
	return int(prof.camera_mode) if prof != null else -1

# پس از هر فرود: ۹۰ فریم بدون سفر بعدی + کم‌ترین فاصلهٔ امن تا هر تریگر ≥۱۴px
func _calm_check(label: String) -> void:
	await _wait_frames(90)
	if current_scene == null:
		_fails += 1
		print("FAIL sc5-calm[%s]: scene freed" % label)
		return
	var scene_path: String = current_scene.scene_file_path
	var expected := ""
	match label:
		"row": expected = ROW
		"shaft", "shaft-entry": expected = SHAFT
		"brass": expected = BRASS
	if scene_path == expected:
		print("PASS sc5-calm[%s]: 90 frames — no bounce-back" % label)
	else:
		_fails += 1
		print("FAIL sc5-calm[%s]: scene changed to %s" % [label, scene_path])
	var leader := get_first_node_in_group("leader") as Node2D
	if leader != null:
		var gap := _min_trigger_gap(leader)
		if gap >= 14.0:
			print("PASS sc5-overlap-safe[%s]: min trigger gap %.0fpx (≥14)" % [label, gap])
		else:
			_fails += 1
			print("FAIL sc5-overlap-safe[%s]: gap %.0fpx (<14) at %s" % [label, gap, leader.global_position])

# پرتوِ تعامل شبیه‌سازی‌شده — همان مسیر رانندهٔ رگرسیون (InputEventAction → _unhandled_input)
func _press_interact() -> void:
	var ev := InputEventAction.new()
	ev.action = "interact"
	ev.pressed = true
	Input.parse_input_event(ev)

func _teleport(leader: Node2D, pos: Vector2) -> void:
	leader.global_position = pos
	if "velocity" in leader:
		leader.velocity = Vector2.ZERO
	if "_side_scroll_velocity_y" in leader:
		leader._side_scroll_velocity_y = 0.0

# صبر تا رسیدن به مقصد؛ زمان سفر و فریم‌های کاملاً سیاه را می‌شمارد.
# خروجی: مدت سفر (ms) یا -۱ در تایم‌اوت.
func _travel_to(target: String) -> int:
	var waited := 0
	var started := false
	_black_frames = 0
	_t_start = 0
	_t_end = 0
	while waited < 1500:
		await process_frame
		waited += 1
		if not started and _t_start > 0:
			started = true
		if started and _t_end > 0:
			return _t_end - _t_start
		var layer := _sm.fade_layer as ColorRect
		if layer != null and layer.color.a >= 0.9:
			_black_frames += 1
	return -1

func _report_fade(label: String, ms: int) -> void:
	var black_ms := _black_frames * 1000 / 60
	if black_ms <= 300:
		print("PASS sc1-fade[%s]: full-black %dms ≤ 300 (travel wall-clock %dms incl. load)" % [label, black_ms, ms])
	else:
		_fails += 1
		print("FAIL sc1-fade[%s]: full-black %dms > 300" % [label, black_ms])

# کم‌ترین فاصلهٔ امن بدن تا هر تریگر دروازه/در (مرکز − شعاع − ۱۲px بدن)
func _min_trigger_gap(leader: Node2D) -> float:
	var best := 1e12
	var stack := [current_scene]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
			if c is Area2D:
				var script_path := ""
				if c.get_script() != null:
					script_path = str((c.get_script() as Script).resource_path)
				if script_path.ends_with("plane_gate.gd") or script_path.ends_with("exit_door.gd"):
					var shape := (c as Area2D).get_node_or_null("Trigger") as CollisionShape2D
					if shape == null:
						shape = (c as Area2D).get_node_or_null("CollisionShape2D") as CollisionShape2D
					var r := 20.0
					if shape != null and shape.shape is CircleShape2D:
						r = (shape.shape as CircleShape2D).radius
					var d: float = (c as Node2D).global_position.distance_to(leader.global_position) - r - 12.0
					best = minf(best, d)
	return best

func _wait_scene(target: String, frames: int) -> bool:
	for i in frames:
		await process_frame
		if current_scene != null and current_scene.scene_file_path == target:
			return true
	return false

func _wait_frames(n: int) -> void:
	for i in n:
		await physics_frame

func _finish(msg: String) -> void:
	print("PROBE ", msg)
	if _fails == 0:
		print("ALL GREEN")
	quit(0 if _fails == 0 else 1)
