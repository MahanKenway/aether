# فایل: backtrack_payload_probe.gd
# پروب پذیرش payloadهای بازگشت (فاز ۵ — عیب ۷ تشخیص: پاداش بازگشت=صفر).
# اجرا: godot --path . --script res://tests/backtrack_payload_probe.gd
# Payload A: میان‌بُر یک‌طرفهٔ ونت (شفت R4 → براس‌واتر، اسپاون ShaftGate).
# Payload B: قفسهٔ Boost+Dash روی گپ شفت — بدون Boost ناممکن، با Boost ممکن،
#            با پاداش واقعی (۲ تیکهٔ رزونانس + ۳ سکه).
# نکته: ارجاع استاتیک به autoload/class_name در --script ممنوع — lookup زمان‌اجرا.
extends SceneTree

const SHAFT := "res://scenes/world/steam_shaft.tscn"

var _fails := 0
var _leader: CharacterBody2D

func _initialize() -> void:
	change_scene_to_file(SHAFT)
	_run.call_deferred()

func _run() -> void:
	await process_frame
	await process_frame
	_leader = get_first_node_in_group("player")
	if _leader == null:
		_finish("FAIL boot: no player")
		return
	for i in 90:
		if _leader.camera_mode == "side_scroll":
			break
		await process_frame
	if not _assert(_leader.camera_mode == "side_scroll", "boot: side_scroll profile"): return

	# --- Payload B: قفسهٔ Boost+Dash ---
	# چک ۱: قفسه در هندسهٔ رندرشده وجود دارد — کوئری سلید (بدون تلپورت، بدون عوارض جانبی:
	# سکه‌های قفسه شعاع مگنت ۹۰px دارند؛ تلپورت روی قفسه پاداش را می‌خورد و چک ۴ را می‌کُشد)
	var painter := _find_painter()
	# painter ریشهٔ صحنه است و _solid را در _ready می‌سازد — تا پرشدن صبر می‌کنیم
	var solids: Dictionary = {}
	for i in 30:
		if painter != null:
			solids = painter.get("_solid")
			if not solids.is_empty():
				break
		await process_frame
		painter = _find_painter()
	# قفسه در ردیف ۳۸: از پلتفرم غربی (ردیف ۴۳) با jump+boost قابل‌دسترس؛ پرش تکی ۵۶px < ۸۰px فاصله
	var shelf_cells := [Vector2i(37, 38), Vector2i(40, 38), Vector2i(43, 38)]
	var shelf_ok := not solids.is_empty()
	for c in shelf_cells:
		if not solids.has(c):
			shelf_ok = false
			break
	if not _assert(shelf_ok, "boost shelf exists in geometry (cells 37..43 @ row 38)"): return
	var shelf_pos := Vector2(37 * 16 + 8, 38 * 16)

	# چک ۲: بدون Boost از پلتفرم غربی (ردیف ۴۳) قابل‌دسترس نیست — پرش تکی ۵۶px < ۸۰px اختلاف
	_teleport(Vector2(30 * 16 + 8, 43 * 16))
	await _settle()
	var y_before := _leader.global_position.y
	Input.action_press("move_right")
	Input.action_press("move_up")
	for i in 45:
		await physics_frame
	Input.action_release("move_up")
	var reached_shelf := false
	for i in 40:
		await physics_frame
		if _leader.global_position.y < 41.5 * 16 and _leader.global_position.x > 36 * 16:
			reached_shelf = true
			break
	Input.action_release("move_right")
	if not _assert(not reached_shelf, "shelf impossible with single jump (no boost)"): return
	# قفل پاداش: پس از نزدیک‌ترین تلاش ممکن، سکه‌ها هنوز باید سالم باشند (مگنت ۹۰px + برداشت ۲۴px
	# ولی لبهٔ پرش در فاصلهٔ افقی ~۷۸px و اختلاف ارتفاع ۹۶px است — مگنت از پایین نمی‌رسد)
	var gold_locked := _gold() == 0

	# چک ۳: با Boost ممکن است — از پلتفرم غربی (۹۶px اختلاف قدیمی، حالا ۸۰px): پرش + F در air+10
	_teleport(Vector2(30 * 16 + 8, 43 * 16))
	await _settle()
	var air := -1
	Input.action_press("move_right")
	Input.action_press("move_up")
	# نگه‌داشتن کامل (۰٫۲۳s > variable_jump_sec) → اوج کامل ۵۶px؛ برش ۸ فریمی قوس را ۳px کوتاه می‌کند
	for i in 14:
		await physics_frame
	Input.action_release("move_up")
	for i in 140:
		await physics_frame
		if air < 0 and not _leader.is_on_floor():
			air = i
		# air+10: هنوز در صعودِ قوس اول (y≈693) → اوج قوس دوم ≈628 (۱۲px بالای لبهٔ ۶۴۰)
		# — زودتر (air+6) اوج ۶۳۷ دقیقاً لبه است و به پیشانی غربی می‌خورد؛ دیرتر (air+20) از اوج اول
		# پایین می‌آید و همان برخورد رخ می‌دهد (شواهد دو اجرا)
		if air >= 0 and i == air + 10:
			var ev := InputEventAction.new()
			ev.action = "companion_special"
			ev.pressed = true
			Input.parse_input_event(ev)
		if air >= 0 and i == air + 18:
			var up := InputEventAction.new()
			up.action = "companion_special"
			up.pressed = false
			Input.parse_input_event(up)
		# فرود هوشمند (رفتار واقعی بازیکن): فقط وقتی واقعاً بالای سطح قفسه است (x≥۵۹۶ بعد از
		# لبهٔ غربی ۵۹۲ و y≤۶۱۲ نزدیک ایستادنِ ۶۰۸) ورودی رها می‌شود — رهاکردن زودتر (x=578،
		# شواهد ردیابی i=16) بازیکن را روی لبه میخکوب و در گپ می‌اندازد
		if not _leader.is_on_floor() and _leader.global_position.y <= 612.0 \
				and _leader.global_position.x >= 596.0 and _leader.global_position.x <= 700.0:
			Input.action_release("move_right")
		if air >= 0 and _leader.is_on_floor():
			break  # هر فرود، روی سکو یا برگشت — قرارداد روی فرود نهایی سنجیده می‌شود
	Input.action_release("move_right")
	await _settle()
	if not _assert(_leader.is_on_floor() and _leader.global_position.x > 36 * 16 and absf(_leader.global_position.y - shelf_pos.y) < 20.0,			"shelf reachable with jump+boost (landed on shelf)"): return

	# چک ۴: پاداش واقعی پشت قفسه — سکه‌ها فقط با عبور واقعی جمع می‌شوند
	if not _assert(_gold() >= 3, "shelf reward real: +%d gold collected from shelf coins" % _gold()): return
	if not _assert(gold_locked, "reward was locked before boost (magnet can't cheese)"): return

	# --- Payload A: میان‌بُر یک‌طرفهٔ ونت ---
	var gate := _find_shortcut()
	if not _assert(gate != null, "vent shortcut gate exists in shaft (R4)"): return
	# هچ تعاملی است (require_interact — عبورِ تصادفی مسیرِ اصلی را مسموم نمی‌کند):
	# ایست روی دهانه + E (پرتو تعامل، الگوی safe_point)
	_teleport(gate.position + Vector2(6, 0))
	await _settle()
	var ev := InputEventAction.new()
	ev.action = "interact"
	ev.pressed = true
	Input.parse_input_event(ev)
	var dest: bool = await _travel()
	if not _assert(dest, "one-way shortcut travels to brasswater (ShaftGate spawn)"): return
	var city := current_scene.scene_file_path
	if not _assert(city.ends_with("brasswater_city.tscn"), "landed in brasswater (%s)" % city): return
	_finish("DONE fails=%d" % _fails)

# --- هلپرها ---
func _gold() -> int:
	var pm := root.get_node_or_null("/root/PartyManager")
	if pm == null:
		return 0
	return int(pm.get("gold"))

func _find_painter() -> Node2D:
	# painter ریشهٔ صحنهٔ شفت است (tscn خط ۲۵) — find_children ریشه را نمی‌گردد
	if current_scene != null:
		var rs: Script = current_scene.get_script()
		if rs != null and str((rs as Resource).resource_path).ends_with("shaft_painter.gd"):
			return current_scene as Node2D
		return null
	for n in current_scene.find_children("*", "Node2D", true, false):
		var s: Script = n.get_script()
		if s != null and str((s as Resource).resource_path).ends_with("shaft_painter.gd"):
			return n as Node2D
	return null

func _find_shortcut() -> Node2D:
	for n in get_nodes_in_group("plane_gates"):
		if n.get("gate_name") != null and str(n.get("gate_name")).contains("Vent Shortcut"):
			return n as Node2D
	return null

func _travel() -> bool:
	# پروب فقط از شفت سفر می‌کند — هر دیدِ براس‌واتر = موفقیت
	# (از_scene گرفته‌شدن پس از settle بی‌اعتبار است چون انتقال ممکن است همان‌جا تمام شود)
	for i in 1800:  # لود شهر headless کند است (walker ۳۹۳ waypoint) — ۶۰۰ فریم کافی نبود
		await process_frame
		# حین تعویض صحنه، رهبر لحظه‌ای آزاد می‌شود — رفرش پیش از هر تماس فیزیکی
		if _leader == null or not is_instance_valid(_leader):
			_leader = get_first_node_in_group("player")
		if current_scene != null and current_scene.scene_file_path.ends_with("brasswater_city.tscn"):
			return true
	return false

func _teleport(pos: Vector2) -> void:
	# گارد respawn: مرگ بازیکن را نود تازه می‌سازد — ارجاع کهنه free شده است
	if _leader == null or not is_instance_valid(_leader):
		_leader = get_first_node_in_group("player")
	_leader.global_position = pos
	_leader.velocity = Vector2.ZERO
	_leader._side_scroll_velocity_y = 0.0

func _settle() -> void:
	for i in 20:
		await physics_frame
	var guard := 0
	while guard < 600:
		guard += 1
		# حین انتقال صحنه رهبر آزاد می‌شود؛ صبرِ فرود فقط در صحنهٔ شفت معنا دارد
		if current_scene == null or not current_scene.scene_file_path.ends_with("steam_shaft.tscn"):
			break
		if _leader == null or not is_instance_valid(_leader):
			await process_frame
			continue
		if _leader.is_on_floor() or _leader.global_position.y >= 1600:
			break
		await physics_frame
	for i in 5:
		await physics_frame

func _assert(cond: bool, label: String) -> bool:
	if cond:
		print("PASS ", label)
	else:
		_fails += 1
		print("FAIL ", label)
	return true

func _finish(msg: String) -> void:
	print("PROBE ", msg)
	quit(0 if _fails == 0 else 1)
