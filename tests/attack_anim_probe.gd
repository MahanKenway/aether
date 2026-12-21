# پروب ماندگارِ هم‌گامیِ انیمیشن ضربه با پنجرهٔ وضعیت (باگ: فریم‌های ضربه هرگز دیده نمی‌شدند).
#  ۱) ضریب سرعتِ حمله از سقفِ قدیمی ۲× گذشته است (یعنی انیمیشن واقعاً جا می‌شود)
#  ۲) هر چهار جهتِ حملهٔ سبک: *همهٔ* فریم‌های چرخه روی صفحه می‌آیند (نه فقط آماده‌باش)
#  ۳) فریمِ کشیدگیِ شمشیر (لبهٔ تیزِ سلاح، اندازه‌گیری‌شده از خودِ بافت) دیده می‌شود
#  ۴) ضربه زودتر از لبهٔ پایانِ چرخه می‌نشیند (بقیهٔ چرخه = دنبالهٔ ضربه)
#  ۵) حملهٔ سنگین (run_attack) هم کامل و داخلِ پنجره پخش می‌شود
#  ۶) ستِ fallback (مثل Mira با Attack_RIGHT و ۴ فریم) هم همین قاعده را دارد
#  ۷) هیچ حرکتِ ژستی وسطِ راه قطع نمی‌شود (حمله/آسیب/دش/پری)
#  ۸) بعد از پایانِ حمله، speed_scale به ۱ برمی‌گردد (انیمیشن بعدی کُند/تند نمی‌شود)
# اجرا: godot --headless --path . res://tests/attack_anim_probe.tscn
# نکته: نمونه‌گیری روی فریمِ process است، نه physics — وگرنه فریم‌های ۲۶ms ای
# ممکن است بین دو تیک ۱۶ms ای گم شوند و پروب لرزان شود.
extends Node2D

const PLAYER_SCENE := "res://scenes/characters/player.tscn"
const HERO_DATA := "res://data/character_hero.tres"
const MIRA_DATA := "res://data/character_mira.tres"
const TOL_SEC := 0.02          # یک تیک فیزیک ۶۰Hz ≈ ۰٫۰۱۷s
const PIXEL_STEP := 2          # پلهٔ نمونه‌گیریِ بافت (سرعتِ پروب، نه دقتِ پیکسلی)
const ALPHA_CUT := 0.15        # آستانهٔ «جسمِ شخصیت» در فریم
# پنجره‌های وضعیت، هم‌ارزِ constهای خودِ کنترلر و stateها (DASH_TIME=0.18 و پنجره‌های ۰٫۲۵s)
const DASH_WINDOW_SEC := 0.18
const HURT_WINDOW_SEC := 0.25
const PARRY_WINDOW_SEC := 0.25

var _fails := 0
var _player: Node = null
var _vis: AnimatedSprite2D = null
var _skipped_reach := false

func _ready() -> void:
	_build_arena()
	_player = load(PLAYER_SCENE).instantiate()
	add_child(_player)
	_player.camera_mode = "side_scroll"
	_player.global_position = Vector2(0, 20)
	await _settle(4)
	_vis = _player.get_node_or_null("Visual") as AnimatedSprite2D
	if _vis == null:
		_finish("FAIL boot: no Visual")
		return

	var light_window: float = _player.light_attack.duration_sec
	var heavy_window: float = _player.heavy_attack.duration_sec
	var attack_len: float = _player._prod_len("attack")
	var attack_tempo: float = _player._state_tempo("attack", light_window)
	print("[AtkAnim] hero: attack len=%.3fs window=%.3fs tempo=%.2fx → %.3fs on screen" % [
		attack_len, light_window, attack_tempo, attack_len / attack_tempo])
	_check(attack_tempo > 2.01, "attack tempo escapes the old 2x cap (%.2fx)" % attack_tempo)
	_check(attack_len / attack_tempo <= light_window + TOL_SEC,
		"attack cycle fits the light window (%.3fs <= %.3fs)" % [attack_len / attack_tempo, light_window])

	# ۲+۳+۴) چهار جهتِ حملهٔ سبک
	for facing in [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]:
		var anim_name := "attack_%s" % _prod_suffix(facing)
		var frames := _vis.sprite_frames.get_frame_count(anim_name)
		var reach := _reach_frame(anim_name, facing)
		var m := await _swing(facing, "LightAttack", anim_name)
		var seen: Array = m["frames_seen"]
		_check(seen.size() == frames,
			"%s: every frame is shown (%d of %d; reach f%d at %.3fs)" % [anim_name, seen.size(), frames, reach, m["reach_time"]])
		if not _skipped_reach:
			_check(seen.has(reach), "%s: the sword-extension frame f%d is visible" % [anim_name, reach])
		_check(m["strike_frame"] >= 0 and m["strike_frame"] <= frames / 2,
			"%s: hit lands early in the swing (frame %d of %d at %.3fs)" % [anim_name, m["strike_frame"], frames, m["strike_time"]])
		_check(_vis.animation != anim_name and absf(_vis.speed_scale - 1.0) <= 0.001,
			"%s: leaves a clean slate (anim=%s speed=%.2f)" % [anim_name, _vis.animation, _vis.speed_scale])

	# ۵) حملهٔ سنگین (نیازمند runtime؛ از همان مسیری که CombatArea می‌سازد)
	var runtime := CombatantRuntimeState.create("probe", 120, 100, null)
	runtime.current_pressure = 100
	_player.runtime = runtime
	var heavy_len: float = _player._prod_len("run_attack")
	var heavy_tempo: float = _player._state_tempo("run_attack", heavy_window)
	print("[AtkAnim] hero: run_attack len=%.3fs window=%.3fs tempo=%.2fx → %.3fs on screen" % [
		heavy_len, heavy_window, heavy_tempo, heavy_len / heavy_tempo])
	var heavy := await _swing(Vector2.RIGHT, "HeavyAttack", "run_attack_right")
	var heavy_frames := _vis.sprite_frames.get_frame_count("run_attack_right")
	_check((heavy["frames_seen"] as Array).size() == heavy_frames,
		"run_attack_right: every frame is shown (%d of %d)" % [(heavy["frames_seen"] as Array).size(), heavy_frames])

	# ۶) ستِ fallback (Mira): Attack_* با نامِ حروف بزرگ و ۴ فریم
	_player.runtime = null
	_player.character_data = load(MIRA_DATA)
	await _settle(3)
	_check(not _player._using_production, "Mira falls back to the built-in adventurer set")
	for facing in [Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2.UP]:
		var anim_name := "Attack_%s" % _fallback_suffix(facing)
		if not _vis.sprite_frames.has_animation(anim_name):
			_check(false, "missing fallback anim %s" % anim_name)
			continue
		var frames := _vis.sprite_frames.get_frame_count(anim_name)
		var m := await _swing(facing, "LightAttack", anim_name)
		_check((m["frames_seen"] as Array).size() == frames,
			"%s (fallback): every frame is shown (%d of %d)" % [anim_name, (m["frames_seen"] as Array).size(), frames])

	# ۷) هیچ ژستِ دیگری هم قطع نمی‌شود
	_player.character_data = load(HERO_DATA)
	await _settle(3)
	for entry in [["attack", _player._light_window_sec()], ["run_attack", _player._heavy_window_sec()],
			["hurt", HURT_WINDOW_SEC], ["dodge", DASH_WINDOW_SEC], ["adjust_goggles", PARRY_WINDOW_SEC]]:
		var kind: String = entry[0]
		var window: float = entry[1]
		var length: float = _player._prod_len(kind)
		var tempo: float = _player._state_tempo(kind, window)
		var shown: float = length / tempo
		print("[AtkAnim] %-15s len=%.3fs window=%.3fs tempo=%.2fx shown=%.3fs" % [kind, length, window, tempo, shown])
		_check(shown <= window + TOL_SEC, "%s is not cut off (shown %.3fs <= window %.3fs)" % [kind, shown, window])

	_finish("DONE fails=%d" % _fails)

# ---------------------------------------------------------------- اندازه‌گیریِ یک ضربه
# هر فریمِ process نمونه می‌شود تا هیچ فریمی از چرخه گم نشود.
func _swing(facing: Vector2, state: String, anim_name: String) -> Dictionary:
	_player.state_machine.change_state("Idle")
	await _settle(2)
	_player.facing_direction = facing
	_player.want_light = false
	_player.want_heavy = false
	var reach := _reach_frame(anim_name, facing)
	_player.state_machine.change_state(state)
	var frames_seen: Array = []
	var strike_time := -1.0
	var strike_frame := -1
	var reach_time := -1.0
	var t := 0.0
	var ticks := 0
	while _player.state_machine.current_state.name == state and ticks < 4000:
		await get_tree().process_frame
		t += get_process_delta_time()
		ticks += 1
		if _vis.animation == anim_name:
			if not frames_seen.has(_vis.frame):
				frames_seen.append(_vis.frame)
			if _vis.frame == reach and reach_time < 0.0:
				reach_time = t
		if strike_time < 0.0 and bool(_player.state_machine.current_state.get("struck")):
			strike_time = t
			strike_frame = _vis.frame if _vis.animation == anim_name else -1
	await _settle(3)
	return {"frames_seen": frames_seen, "strike_time": strike_time, "strike_frame": strike_frame, "reach_time": reach_time, "ticks": ticks}

# فریم با بیشترین کشیدگیِ جسم در جهتِ نگاه = لبهٔ تیزِ سلاح (از بافت، نه حدس)
func _reach_frame(anim_name: String, axis: Vector2) -> int:
	if not _vis.sprite_frames.has_animation(anim_name):
		return -1
	var frames := _vis.sprite_frames.get_frame_count(anim_name)
	var best := -1
	var best_reach := -1e9
	for i in frames:
		var atlas := _vis.sprite_frames.get_frame_texture(anim_name, i) as AtlasTexture
		if atlas == null or atlas.atlas == null:
			_skipped_reach = true
			return -1
		var img := atlas.atlas.get_image()
		if img == null:
			_skipped_reach = true
			return -1
		var region := atlas.region
		var centre := region.get_center()
		var reach := -1e9
		for y in range(int(region.position.y), int(region.end.y), PIXEL_STEP):
			for x in range(int(region.position.x), int(region.end.x), PIXEL_STEP):
				if img.get_pixel(x, y).a <= ALPHA_CUT:
					continue
				# مختصات محلی نسبت به مرکز سلول؛ محورِ تصویر رو به پایین است
				reach = maxf(reach, Vector2(x - centre.x, y - centre.y).dot(axis))
		if reach > best_reach:
			best_reach = reach
			best = i
	return best

func _prod_suffix(facing: Vector2) -> String:
	if facing.y > 0.5:
		return "down"
	if facing.y < -0.5:
		return "up"
	return "right" if facing.x > 0.0 else "left"

func _fallback_suffix(facing: Vector2) -> String:
	if facing.y > 0.5:
		return "DOWN"
	if facing.y < -0.5:
		return "TOP"
	return "RIGHT" if facing.x > 0.0 else "LEFT"

func _build_arena() -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(4000, 40)
	shape.shape = rect
	shape.position = Vector2(0, 60)
	body.add_child(shape)
	body.collision_layer = 1
	body.collision_mask = 1
	add_child(body)

func _settle(frames: int) -> void:
	for i in frames:
		await get_tree().process_frame
		await get_tree().physics_frame

func _check(cond: bool, label: String) -> void:
	if not cond:
		_fails += 1
	print("[AtkAnim] ", "ok   " if cond else "FAIL ", label)

func _finish(msg: String) -> void:
	print("[AtkAnim] PROBE ", msg)
	get_tree().quit(0 if _fails == 0 else 1)
