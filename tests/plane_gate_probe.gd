# فایل: plane_gate_probe.gd
# پروب پذیرش فاز ۴ (specs/002-plane-gate — T007).
# اجرا: godot --path . --script res://tests/plane_gate_probe.gd
# SC-001 بودجه‌ی فید | SC-002 زنجیره‌ی واقعی | SC-003 بازگشت آسانسور
# SC-004 بوت مستقیم شفت (بدون تداخل) | SC-005 امنیت اسپاون‌ها / تک‌شلیک
extends SceneTree

const CITY := "res://scenes/world/city.tscn"
const BRASS := "res://scenes/world/brasswater_city.tscn"
const SHAFT := "res://scenes/world/steam_shaft.tscn"

# نقطه‌های تریگر (با spec FR-005 هم‌خوان): پای city↔brasswater درِ ترم قطار است،
# نه در شرقی (که به world.tscn می‌رود — خارج از زنجیره‌ی اسلایس)
const CITY_TRAM_DOOR := Vector2(70, -246)
const BRASS_RISER := Vector2(3200, 1144)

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

	# --- SC-004: بوت مستقیم شفت — بدون سفر، بدون تداخل ---
	change_scene_to_file(SHAFT)
	if not await _wait_scene(SHAFT, 300):
		_fails += 1
		print("FAIL sc4-boot: shaft did not boot")
		_finish("DONE fails=%d" % _fails)
		return
	await _wait_frames(40)
	if current_scene.scene_file_path == SHAFT:
		print("PASS sc4-boot: direct boot stays in shaft (gates never yank the probe player)")
	else:
		_fails += 1
		print("FAIL sc4-boot: boot landed in ", current_scene.scene_file_path)
	var marker := _find_marker("Spawn_ShaftReturn")
	if marker != null and absf(marker.position.x - 2240.0) < 1.0 and absf(marker.position.y - 1388.0) < 1.0:
		print("PASS fr6-shaft-return-marker: shaft-side marker at (2240,1388)")
	else:
		_fails += 1
		print("FAIL fr6-shaft-return-marker: ", marker)

	# --- SC-002: زنجیره‌ی واقعی — شهر → براس‌واتر → شفت ---
	change_scene_to_file(CITY)
	if not await _wait_scene(CITY, 300):
		_fails += 1
		print("FAIL sc2: city did not boot")
		_finish("DONE fails=%d" % _fails)
		return
	await _wait_frames(30)
	var leader := get_first_node_in_group("leader") as Node2D
	if leader == null:
		_fails += 1
		print("FAIL sc2: no leader in city")
		_finish("DONE fails=%d" % _fails)
		return
	_teleport(leader, CITY_TRAM_DOOR)
	var ms := await _travel_to(BRASS)
	if ms >= 0:
		_report_fade("sc2-hop1(city→brass)", ms)
	else:
		_fails += 1
		print("FAIL sc2-hop1: stuck in ", current_scene.scene_file_path)
	print("NOTE hop1-landed: ", current_scene.scene_file_path)
	await _wait_frames(30)
	leader = get_first_node_in_group("leader") as Node2D
	if leader == null:
		_fails += 1
		print("FAIL sc2-hop2: no leader in brasswater")
		_finish("DONE fails=%d" % _fails)
		return
	# SC-006: کپچر رایزر شرقی (تلپورت رانر در براس‌واتر اثر ندارد — از اینجا می‌گیریم)
	_teleport(leader, Vector2(3140, 1120))
	await _wait_frames(170)
	# اسکرین‌شات تزئینی — فقط در محیط رندردار؛ headless تکسچر ویوپورت ندارد (کراش: save_png روی null)
	var tex := root.get_viewport().get_texture()
	if tex != null:
		var img := tex.get_image()
		if img != null:
			img.save_png("res://tests/shots/pg_riser.png")
	leader = get_first_node_in_group("leader") as Node2D
	if leader == null:
		_fails += 1
		print("FAIL sc2-hop2: no leader in brasswater")
		_finish("DONE fails=%d" % _fails)
		return
	# ریسر شرقی (مسیر اسلایس) → شفت
	_teleport(leader, BRASS_RISER)
	ms = await _travel_to(SHAFT)
	if ms >= 0:
		_report_fade("sc2-hop2(brass→shaft)", ms)
	else:
		_fails += 1
		print("FAIL sc2-hop2: stuck in ", current_scene.scene_file_path)
	await _wait_frames(30)
	leader = get_first_node_in_group("leader") as Node2D
	if leader == null:
		_fails += 1
		print("FAIL sc2: no leader in shaft")
		_finish("DONE fails=%d" % _fails)
		return
	var prof: SceneCameraProfile = _sm.current_camera_profile
	if prof != null and int(prof.camera_mode) == 1:
		print("PASS fr8-flip-shaft: SIDE_SCROLL applied on shaft arrival")
	else:
		_fails += 1
		print("FAIL fr8-flip-shaft: mode=", prof.camera_mode if prof != null else "null")
	var d_spawn: float = leader.global_position.distance_to(Vector2(136, 700))
	if d_spawn < 60.0:
		print("PASS fr5-arrival-align: landed at ShaftEntry (dist %.0f)" % d_spawn)
	else:
		_fails += 1
		print("FAIL fr5-arrival-align: landed at %s (dist %.0f from entry)" % [leader.global_position, d_spawn])
	# SC-005: بعد از ورود، هیچ سفر فوری دیگری (بدون پینگ‌پنگ)
	await _wait_frames(90)
	if current_scene.scene_file_path == SHAFT:
		print("PASS sc5-calm-arrival: 90 frames after arrival — no bounce-back")
	else:
		_fails += 1
		print("FAIL sc5-calm-arrival: scene changed to ", current_scene.scene_file_path)
	# امنیت هم‌پوشانی اسپاون نسبت به هر تریگر
	leader = get_first_node_in_group("leader") as Node2D
	if leader != null:
		var gap := _min_trigger_gap(leader)
		if gap >= 14.0:
			print("PASS sc5-overlap-safe: min trigger gap %.0fpx (≥14)" % gap)
		else:
			_fails += 1
			print("FAIL sc5-overlap-safe: min trigger gap %.0fpx (<14) at %s" % [gap, leader.global_position])

	# --- SC-003: آسانسور ته‌چاه → شهر پاییزی (top-down) ---
	if leader != null:
		_teleport(leader, Vector2(2304, 1388))
		ms = await _travel_to(CITY)
		if ms >= 0:
			_report_fade("sc3-hop(lift→city)", ms)
		else:
			_fails += 1
			print("FAIL sc3: lift travel stuck in ", current_scene.scene_file_path)
		await _wait_frames(30)
		leader = get_first_node_in_group("leader") as Node2D
		if leader == null:
			_fails += 1
			print("FAIL sc3: no leader in city")
		else:
			var prof2: SceneCameraProfile = _sm.current_camera_profile
			if prof2 != null and int(prof2.camera_mode) == 0:
				print("PASS fr8-flip-city: TOP_DOWN applied on city arrival")
			else:
				_fails += 1
				print("FAIL fr8-flip-city: mode=", prof2.camera_mode if prof2 != null else "null")
			var d_ret := leader.global_position.distance_to(Vector2(490, 0))
			if d_ret < 60.0:
				print("PASS fr7-arrival-align: landed at city Spawn_ShaftReturn (dist %.0f)" % d_ret)
			else:
				_fails += 1
				print("FAIL fr7-arrival-align: landed at %s (dist %.0f)" % [leader.global_position, d_ret])
			var gap2 := _min_trigger_gap(leader)
			if gap2 >= 14.0:
				print("PASS sc5-city-safe: min trigger gap %.0fpx" % gap2)
			else:
				_fails += 1
				print("FAIL sc5-city-safe: min trigger gap %.0fpx at %s" % [gap2, leader.global_position])
	_finish("DONE fails=%d" % _fails)

# ---------------------------------------------------------------- ابزارها
func _teleport(leader: Node2D, pos: Vector2) -> void:
	leader.global_position = pos
	if "velocity" in leader:
		leader.velocity = Vector2.ZERO

# صبر تا رسیدن به صحنه‌ی مقصد؛ هم‌زمان زمان سفر و فریم‌های کاملاً سیاه را می‌شمارد.
# خروجی: مدت سفر (ms) یا -۱ در تایم‌اوت.
func _travel_to(target: String) -> int:
	var waited := 0
	var started := false
	_black_frames = 0
	_t_start = 0
	_t_end = 0
	while waited < 900:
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
	# SC-001 = بودجه‌ی سیاهی کامل؛ زمان سفر کل شامل لود صحنه است (فریم‌های لود بدون سیاهی مجاز)
	var black_ms := _black_frames * 1000 / 60
	if black_ms <= 300:
		print("PASS sc1-fade[%s]: full-black %dms ≤ 300 (travel wall-clock %dms incl. scene load)" % [label, black_ms, ms])
	else:
		_fails += 1
		print("FAIL sc1-fade[%s]: full-black %dms > 300" % [label, black_ms])

# کم‌ترین فاصله‌ی امن بدن بازیکن تا هر تریگر دروازه/در صحنه‌ی فعلی
# (فاصله‌ی مرکز − شعاع تریگر − شعاع تقریبی بدن ۱۲px)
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

func _find_marker(mname: String) -> Node2D:
	var stack := [current_scene]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			if c.name == mname and c is Node2D:
				return c
			stack.append(c)
	return null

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
	print(msg)
	if _fails == 0:
		print("ALL GREEN")
	quit(0 if _fails == 0 else 1)
