# فایل: scene_manager.gd
# مدیریت جابجایی بین صحنه‌ها با افکت محو (fade).
extends Node

var fade_layer: ColorRect = null

# مسیر صحنه‌ای که از آن آمده‌ایم (برای بازگشت از نبرد به دنیا)
var last_scene_path: String = ""
# شناسه نقطه ورود در صحنه مقصد (برای درها بین اتاق‌ها)
var pending_spawn_id: String = ""
# موقعیت دقیق ورود (برای ادامه سیو) + پرچم اعتبار
var pending_position: Vector2 = Vector2.ZERO
var has_pending_position: bool = false
# رهبر ذخیره‌شده (نام) برای ادامه سیو
var pending_leader: String = ""
# قفل جابجایی + صف درخواست: درخواست حین transition صف می‌شود، نه حذف
var _transitioning: bool = false
var _queued_path: String = ""
var _queued_spawn: String = ""
var _has_queued: bool = false
var _queued_fast: bool = false
# نسل hit-stop فعال (فقط یکی)
var _hitstop_gen: int = 0

# پروفایل دوربین صحنه فعلی
var current_camera_profile: SceneCameraProfile = null
# صحنه‌ای که پروفایلش قبلاً اعمال شده (برای تشخیص تنبل — صحنه‌های لودشده خارج از change_scene)
var _profile_applied_for: Node = null

func _process(_delta: float) -> void:
	# صحنه‌ی روت می‌تواند خارج از change_scene عوض شود (F6، اسکریپت تست، بوت مستقیم)؛
	# تشخیص پروفایل را تنبل انجام بده تا هر صحنه‌ای پروفایلش را بگیرد.
	var current := get_tree().current_scene if get_tree() != null else null
	if current != null and current != _profile_applied_for:
		_profile_applied_for = current
		_detect_camera_profile(current)

# توقف کوتاه جهان در لحظه ضربه — اینجاست (نه صحنه) تا با تعویض صحنه نمیرد
# در headless (تست خودکار) کوتاه‌تر می‌شود تا ران‌ها طول نکشند
func hitstop(duration_sec: float) -> void:
	if duration_sec <= 0.0:
		return
	if DisplayServer.get_name() == "headless":
		duration_sec *= 0.1
	_hitstop_gen += 1
	var gen := _hitstop_gen
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration_sec, true, false, true).timeout
	if gen == _hitstop_gen:
		Engine.time_scale = 1.0

func _ready() -> void:
	# لایه محو را به خود Autoload اضافه می‌کنیم تا بین صحنه‌ها باقی بماند
	_create_fade_layer()

# ساخت لایه محو به صورت پویا
func _create_fade_layer() -> void:
	if fade_layer != null:
		return
	var canvas := CanvasLayer.new()
	canvas.name = "SceneFadeLayer"
	canvas.layer = 100
	var rect := ColorRect.new()
	rect.name = "FadeRect"
	rect.color = Color(0, 0, 0, 0)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(rect)
	add_child(canvas)
	fade_layer = rect

# تغییر صحنه با افکت محو و تعیین نقطه ورود
# fast=true → مسیر دروازه‌ی صفحه (فاز ۴): هر دو فید ≤۰٫۱۵s (مجموع ≤۰٫۳s)
func change_scene(scene_path: String, spawn_point: String = "", fast: bool = false) -> void:
	if _transitioning:
		_queued_path = scene_path
		_queued_spawn = spawn_point
		_queued_fast = fast
		_has_queued = true
		return
	_transitioning = true
	var current := get_tree().current_scene
	if current != null:
		last_scene_path = current.scene_file_path
	pending_spawn_id = spawn_point
	print("[SceneManager] رفتن به: ", scene_path)
	EventBus.scene_transition_started.emit(scene_path)
	# پنل‌ها/مهارت‌ها نباید pause را با خود به صحنه بعدی ببرند
	GameManager.force_unpause()
	await _fade_out(fast)
	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame
	await get_tree().process_frame
	await _fade_in(fast)
	var landed := get_tree().current_scene
	if landed != null:
		print("[SceneManager] صحنه فعلی: ", landed.scene_file_path)
		_detect_camera_profile(landed)
	_transitioning = false
	EventBus.scene_transition_finished.emit(scene_path)
	if _has_queued:
		_has_queued = false
		change_scene(_queued_path, _queued_spawn, _queued_fast)

func _fade_out(fast: bool = false) -> void:
	if fade_layer == null:
		return
	var tween := create_tween()
	tween.tween_property(fade_layer, "color:a", 1.0, 0.15 if fast else 0.4)
	await tween.finished

func _fade_in(fast: bool = false) -> void:
	if fade_layer == null:
		return
	var tween := create_tween()
	tween.tween_property(fade_layer, "color:a", 0.0, 0.15 if fast else 0.4)
	await tween.finished

# تشخیص پروفایل دوربین صحنه (از فرزند مستقیم یا گروه)
func _detect_camera_profile(scene: Node) -> void:
	current_camera_profile = null
	for child in scene.get_children():
		if child is CameraProfileNode and child.profile != null:
			current_camera_profile = child.profile
			break
	if current_camera_profile == null:
		# پیش‌فرض: TOP_DOWN
		current_camera_profile = SceneCameraProfile.new()
	_apply_camera_profile()

# اعمال پروفایل دوربین روی بازیکن و دوربین
func _apply_camera_profile() -> void:
	if current_camera_profile == null:
		return
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	# بازیکنِ قدیمی (مثلاً brasswater player.gd) این پراپرتی‌ها را ندارد —
	# پروفایل فقط روی بازیکنِ فاز ۱+ معنا دارد
	if not ("camera_mode" in player):
		return
	# دوربین اختیاری است — پارامترهای گیم‌پلی بازیکن باید بدون آن هم اعمال شوند
	# (بازیکنِ خام player.tscn دوربین داخلی ندارد؛ شهرها دوربین را خودشان اضافه می‌کنند)
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	match current_camera_profile.camera_mode:
		SceneCameraProfile.CameraMode.TOP_DOWN:
			if camera != null:
				camera.rotation = 0.0
			player.camera_mode = "top_down"
			player.set_physics_process(true)
		SceneCameraProfile.CameraMode.SIDE_SCROLL:
			player.camera_mode = "side_scroll"
			# قوس پرش از Balance (منبع حقیقت واحد — spec 003 FR-005):
			# jump_velocity/profile فقط تفاوت‌های بین‌صحنه‌ای است؛ گره‌های سالم چون -323 balance می‌مانند
			player.gravity_scale = current_camera_profile.gravity_scale
			player.jump_velocity = current_camera_profile.jump_velocity
			player.air_dash_enabled = current_camera_profile.air_dash
			player.coyote_sec = current_camera_profile.coyote_sec
			player.variable_jump_sec = current_camera_profile.variable_jump_sec
			player.apex_hang = current_camera_profile.apex_hang
			player.jump_buffer_sec = current_camera_profile.jump_buffer_sec
		SceneCameraProfile.CameraMode.BEHIND_FOLLOW:
			player.camera_mode = "behind_follow"
			player.set_meta("scroll_speed", current_camera_profile.scroll_speed)
			player.set_meta("lane_width", current_camera_profile.lane_width)
