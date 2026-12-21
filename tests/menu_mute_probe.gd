# پروب ماندگار میوت موسیقی منو — همه‌چیز از مسیر واقعی:
#   ۱) بوت: باسِ موسیقی با حالتِ ذخیره‌شده در settings.json هم‌خوان است
#   ۲) دکمهٔ MusicToggle با کلیکِ واقعیِ ماوس: هندسهٔ گوشهٔ بالا-راست، تعویضِ پیکسل‌های آیکون، ماندگاری
#   ۳) بوتِ واقعی: یک پروسهٔ تازه با music_muted:true از مسیر واقعیِ GameManager بالا می‌آید
#      (حالت فرزند: پروب خودش را دوباره اجرا می‌کند و فقط همین را می‌سنجد)
#   ۴) میوت وسط کراس‌فید واقعی: باس همان فریم −60dB و فید بُرده نمی‌شود
#   ۵) توقف/تعویض ترک در حالت میوت: صدا برنمی‌گردد
#   ۶) گذرِ واقعیِ صحنه (منو→دنیا→منو) با نمونه‌برداریِ هر-فریم: باس هرگز از −60 بالاتر نمی‌رود
#   ۷) در پایان settings.json بایت‌به‌بایت به همان حالتی که یافت شد برمی‌گردد
# اجرا: godot --headless --path . --script res://tests/menu_mute_probe.gd
extends SceneTree

const MUTED_DB := -60.0
const SILENCE_DB := -50.0
const EPS := 0.01
const MENU_SCENE := "res://scenes/ui/main_menu.tscn"
const WORLD_SCENE := "res://scenes/world/city.tscn"
const CHILD_FLAG := "boot_only"
const CHILD_ENV := "AETHER_MUTE_CHILD"
var _fails: int = 0
var _watch_bus := false
var _bus_max := -999.0
var _orig_exists := false
var _orig_bytes := PackedByteArray()

func _initialize() -> void:
	if _is_child():
		_child_boot.call_deferred()
		return
	_capture_settings()
	process_frame.connect(_tick)
	change_scene_to_file(MENU_SCENE)
	_run.call_deferred()

# حالت فرزند با دو نشانهٔ مستقل تشخیص داده می‌شود تا هیچ‌وقت بازگشتی نشود
func _is_child() -> bool:
	return OS.get_environment(CHILD_ENV) == "1" or OS.get_cmdline_args().has(CHILD_FLAG)

func _am() -> Node:
	return root.get_node_or_null("AudioManager")

func _gm() -> Node:
	return root.get_node_or_null("GameManager")

func _bus_db() -> float:
	var idx := AudioServer.get_bus_index("Music")
	if idx == -1:
		return 0.0
	return AudioServer.get_bus_volume_db(idx)

func _deck(name: String) -> AudioStreamPlayer:
	var am := _am()
	if am == null:
		return null
	return am.get(name) as AudioStreamPlayer

func _deck_db(name: String) -> float:
	var d := _deck(name)
	return 0.0 if d == null else d.volume_db

func _settings() -> Variant:
	if not FileAccess.file_exists("user://settings.json"):
		return null
	var f := FileAccess.open("user://settings.json", FileAccess.READ)
	if f == null:
		return null
	var txt := f.get_as_text()
	f.close()
	return JSON.parse_string(txt)

func _capture_settings() -> void:
	_orig_exists = FileAccess.file_exists("user://settings.json")
	if _orig_exists:
		_orig_bytes = FileAccess.get_file_as_bytes("user://settings.json")

func _restore_settings() -> void:
	if not _orig_exists:
		if FileAccess.file_exists("user://settings.json"):
			DirAccess.remove_absolute(ProjectSettings.globalize_path("user://settings.json"))
		return
	var f := FileAccess.open("user://settings.json", FileAccess.WRITE)
	if f != null:
		f.store_buffer(_orig_bytes)
		f.close()

func _tick() -> void:
	if _watch_bus:
		_bus_max = maxf(_bus_max, _bus_db())

func _check(cond: bool, label: String) -> void:
	if not cond:
		_fails += 1
	print("[MuteProbe] ", "ok   " if cond else "FAIL ", label)

# کلیکِ واقعیِ ماوس روی نود، از مسیرِ ورودیِ ویوپورت.
# در headless پنجرهٔ واقعی ۶۴×۶۴ است و final_transform مختصاتِ صفحه را ۱/۱۸ می‌کند،
# پس مختصاتِ محلی داده می‌شود وگرنه رویداد بیرونِ دکمه فرود می‌آید.
func _click(node: Node) -> void:
	var ctrl := node as Control
	if ctrl == null:
		return
	var at := ctrl.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = at
	motion.global_position = at
	root.push_input(motion, true)
	await process_frame
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.position = at
		ev.global_position = at
		root.push_input(ev, true)
		await process_frame

func _child_boot() -> void:
	await process_frame
	await create_timer(0.6).timeout
	var am := _am()
	var muted: bool = am != null and bool(am.music_muted)
	var ok := muted and absf(_bus_db() - MUTED_DB) <= EPS
	print("[MuteProbeChild] ", "BOOT_MUTED" if ok else "FAIL", " muted=", muted, " bus=", _bus_db())
	quit(0 if ok else 1)

func _run() -> void:
	await process_frame
	await process_frame
	var am := _am()
	var gm := _gm()
	var menu := current_scene
	if am == null or gm == null or menu == null:
		print("[MuteProbe] FAIL: autoloads or menu missing")
		quit(1)
		return
	var btn := menu.get_node_or_null("MusicToggle")
	if btn == null:
		print("[MuteProbe] FAIL: MusicToggle button missing")
		quit(1)
		return
	var loud := float(am.get("music_volume_db"))

	# --- ۱) بوت: فید ورودیِ موسیقی منو (۱.۲s) در حالت ذخیره‌شده اجرا می‌شود ---
	await create_timer(1.4).timeout
	var boot_muted: bool = am.music_muted
	var expect_boot := MUTED_DB if boot_muted else loud
	print("[MuteProbe] boot muted=", boot_muted, " bus=", _bus_db(), " deck=", _deck_db("_active_deck"))
	_check(absf(_bus_db() - expect_boot) <= EPS, "boot: Music bus matches the saved mute state")

	# --- ۲) دکمهٔ منو: کلیکِ واقعیِ ماوس + هندسه + آیکون + ماندگاری ---
	var rect := root.get_visible_rect()
	print("[MuteProbe] viewport=", rect.size, " btn_size=", btn.size, " btn_pos=", btn.position)
	_check(btn.size == Vector2(40, 40), "geometry: button is 40x40 (size=%s)" % btn.size)
	if rect.size.x > 0.0:
		_check(absf(rect.size.x - (btn.position.x + btn.size.x) - 16.0) <= 0.5,
			"geometry: 16px from the right edge (x=%s)" % btn.position.x)
		_check(absf(btn.position.y - 16.0) <= 0.5, "geometry: 16px from the top edge (y=%s)" % btn.position.y)
	var before: bool = am.music_muted
	var tex_before: Texture2D = btn.texture_normal
	_check(tex_before != null, "button has an icon texture")
	var px_before: PackedByteArray = (tex_before.get_image().get_data() if tex_before != null else PackedByteArray())
	await _click(btn)
	var after: bool = am.music_muted
	_check(after != before, "button flips the mute state on a real mouse click")
	var tex_after: Texture2D = btn.texture_normal
	_check(tex_after != null and tex_after.get_image().get_data() != px_before, "icon pixels change with the mute state")
	var s1 = _settings()
	_check(s1 is Dictionary and bool(s1.get("music_muted", false)) == after, "settings.json keeps the mute state")
	if _fails == 0:
		print("[MuteProbe] PASS muted=", after, " tex=", (Vector2.ZERO if tex_after == null else tex_after.get_size()))

	# --- ۳) بوتِ واقعی: یک پروسهٔ تازه از فایلِ میوت‌شده بالا می‌آید ---
	am.set_music_muted(true)
	gm.save_settings()
	var out: Array = []
	OS.set_environment(CHILD_ENV, "1")
	var code := OS.execute(OS.get_executable_path(), [
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"--script", "res://tests/menu_mute_probe.gd", "--", CHILD_FLAG,
	], out, true)
	OS.set_environment(CHILD_ENV, "")
	var child_text := ""
	for line in out:
		child_text += str(line)
	_check(code == 0 and child_text.contains("BOOT_MUTED"), "real boot: a fresh process comes up muted (exit=%d)" % code)
	print("[MuteProbe] child said: ", child_text.strip_edges())

	# --- ۴) میوت وسط کراس‌فید واقعی ---
	am.set_music_muted(false)
	await process_frame
	am.stop_music_faded(0.05)
	am.play_music_id("ui_menu", 1.2)  # از عرابهٔ در حال پخش به عرابهٔ دوم = کراس‌فید واقعی
	await create_timer(0.3).timeout
	var in_db := _deck_db("_active_deck")
	var out_deck := _deck("music_player") if _deck("_active_deck") == _deck("_deck_b") else _deck("_deck_b")
	_check(out_deck != null and out_deck.playing, "crossfade in flight: outgoing deck still playing")
	_check(in_db > SILENCE_DB + 1.0 and in_db < loud - 1.0, "crossfade in flight: incoming deck mid-ramp")
	_check(absf(_bus_db() - loud) <= EPS, "before mute: bus at the unmuted level")
	print("[MuteProbe] CF mid-fade bus=", _bus_db(), " in=", in_db, " out=", (0.0 if out_deck == null else out_deck.volume_db))
	am.set_music_muted(true)
	await process_frame
	_check(absf(_bus_db() - MUTED_DB) <= EPS, "mid-fade mute: bus -60dB on the same frame")
	_check(out_deck != null and out_deck.playing, "mid-fade mute: fade keeps running")
	await create_timer(1.4).timeout
	_check(absf(_bus_db() - MUTED_DB) <= EPS, "after the fade: bus still -60dB")
	_check(out_deck != null and not out_deck.playing, "after the fade: the fade stopped the outgoing deck")
	_check(absf(_deck_db("_active_deck") - loud) <= EPS, "after the fade: incoming deck at its normal level")

	# --- ۵) توقف/تعویض ترک در حالت میوت ---
	am.stop_music_faded(0.3)
	await create_timer(0.4).timeout
	_check(absf(_bus_db() - MUTED_DB) <= EPS, "stop while muted: bus stayed -60dB")
	_check(not _deck("_active_deck").playing, "stop while muted: deck really stopped")
	am.play_music_id("ui_menu", 1.2)
	await create_timer(1.5).timeout
	_check(absf(_bus_db() - MUTED_DB) <= EPS, "switch while muted: bus -60dB after the fade-in")

	# --- ۶) گذرِ واقعیِ صحنه با نمونه‌برداریِ هر-فریم ---
	am.set_music_muted(true)
	_bus_max = -999.0
	_watch_bus = true
	change_scene_to_file(WORLD_SCENE)
	await create_timer(1.8).timeout
	change_scene_to_file(MENU_SCENE)
	await create_timer(1.8).timeout
	_watch_bus = false
	var scene_path := "" if current_scene == null else String(current_scene.scene_file_path)
	print("[MuteProbe] scene-change window: bus_max=", _bus_max, " muted=", am.music_muted, " scene=", scene_path)
	_check(bool(am.music_muted), "scene change: mute survived menu→world→menu")
	_check(_bus_max <= MUTED_DB + EPS, "scene change: bus never rose above -60dB in the whole window (max=%.2f)" % _bus_max)
	_check(scene_path == MENU_SCENE, "scene change: the transition really happened and returned to the menu")

	# --- ۷) بازگرداندن: صدا و settings.json بایت‌به‌بایت ---
	am.set_music_muted(false)
	await process_frame
	_check(absf(_bus_db() - loud) <= EPS, "unmute: Music bus back to the unmuted level")
	_check(absf(_deck_db("_active_deck") - loud) <= EPS, "unmute: deck at its normal level")
	_restore_settings()
	var now: PackedByteArray = FileAccess.get_file_as_bytes("user://settings.json")
	_check(now == _orig_bytes, "settings.json restored byte-for-byte (%d bytes)" % now.size())
	print("[MuteProbe] RESTORED muted=", am.music_muted, " bus=", _bus_db(), " settings=", now.get_string_from_utf8())
	if _fails > 0:
		print("[MuteProbe] FAIL: ", _fails, " check(s) failed")
		quit(1)
		return
	print("[MuteProbe] DONE")
	quit(0)
