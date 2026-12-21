# فایل: main_menu.gd
# منوی اصلی: بک‌گراند تصادفی استیم‌پنک + لوگو + شروع/ادامه/خروج.
extends Control

const SAVE_PATH := "user://savegame.json"
## مسیر جدید اسلات‌ها (SaveManager v3) — Continue اول این را می‌خواند، legacy فقط fallback
const BACKGROUNDS: Array[String] = [
	"res://assets/game/backgrounds/menu/steam_1.png",
	"res://assets/game/backgrounds/menu/steam_2.png",
	"res://assets/game/backgrounds/menu/steam_3.png",
	"res://assets/game/backgrounds/menu/steam_4.png",
]
const CLOUD_HAZE := "res://assets/game/backgrounds/sky/Clouds/Clouds 7/4.png"  # ورقه‌ی بی‌درز — درفت کامل، بدون برش
const CLOUD_SRC := "res://assets/game/backgrounds/sky/Clouds/Clouds 4/4.png"
const CLOUD_SHAPES: Array[Rect2] = [
	Rect2(171, 19, 132, 58),  # ابر کاملِ مستقل از ورقه
	Rect2(301, 172, 23, 26),  # ابر کوچک مستقل
]
const CLOUD_COUNT := 12
const CLOUD_TINT := Color(1.12, 0.74, 0.9, 1.0)  # بنفش‌طلایی هم‌خانواده‌ی دودِ بنفشِ آرت
const HAZE_ALPHA := 0.12
const SHIP_BIG := "res://assets/game/backgrounds/steampunk/background 4/6.png"
const SHIP_GHOST := "res://assets/game/backgrounds/steampunk/background 4/5.png"
const SLIDE_HOLD := 9.0   # ثانیه نمایش کامل هر اسلاید قبل از کراس‌فید
const SLIDE_FADE := 1.6   # طول کراس‌فید بین اسلایدها
const CLOUD_SPEED := 4.0  # مه: پیکسل بر ثانیه
const SHIP_SPEED := 6.0        # کشتی بزرگ: رانش دائمی آرام به یک جهت
const SHIP_GHOST_SPEED := 4.0  # شبح دور: کندتر = پارالاکس عمق
const SHIP_SLACK := 1280.0     # باید از عرض کامل آرتِ COVERED (~۱۲۲۰) بزرگ‌تر باشد تا کشتی کامل بیرون برود
const SHIP_FADE_EDGE := 200.0  # نوار محو شدن در لبه‌ها — پیچش بدون تلپورت دیده‌شدنی
const PAN_AMP_X := 14.0   # دامنه pan
const PAN_AMP_Y := 5.0
const PAN_MARGIN_X := 18.0 # مستطیل اسلاید باید بزرگ‌تر از صفحه باشد وگرنه pan لبه خاکستری نشان می‌دهد
const PAN_MARGIN_Y := 9.0

## آیکون‌های ولوم/میوت — Kenney Game Icons (CC0)، نسخهٔ White/1x که با modulate رنگ می‌گیرد
const AUDIO_ON_ICON := preload("res://assets/game/ui/audio_on.png")
const AUDIO_OFF_ICON := preload("res://assets/game/ui/audio_off.png")

var _back: Control
var _slides: Array[Control] = []
var _cloud_a: TextureRect
var _cloud_b: TextureRect
var _clouds: Array[TextureRect] = []
var _cloud_speeds: Array[float] = []
var _cloud_widths: Array[float] = []
var _cloud_dirs: Array[float] = []
var _ship_big: TextureRect
var _ship_ghost: TextureRect
var _ship_dx := 0.0
var _ship_gdx := 0.0
var _t := 0.0
var _pan_t := 0.0
var _pan_x := 0.0
var _slide_t := 0.0
var _slide_i := 0
var _music_btn: TextureButton = null

func _ready() -> void:
	GameManager.change_state(GameManager.GameState.MENU)
	AudioManager.play_music_id("ui_menu")  # آهنگ منو — ترک‌های بعدی فقط به رجیستری اضافه می‌شوند
	_build_background()
	(%NewButton as Button).pressed.connect(_on_new_pressed)
	(%ContinueButton as Button).pressed.connect(_on_continue_pressed)
	(%QuitButton as Button).pressed.connect(_on_quit_pressed)
	(%ContinueButton as Button).disabled = not (SaveManager.has_save(0) or FileAccess.file_exists(SAVE_PATH))
	_build_music_toggle()

func _process(delta: float) -> void:
	_t += delta
	_animate(delta)

func _build_background() -> void:
	var base := get_node_or_null("Background") as ColorRect
	if base != null:
		base.visible = false
	# ریشه‌ی پس‌زمینه: همه‌ی لایه‌های متحرک داخل این کنترل زندگی می‌کنند؛
	# چون اولین فرزند صحنه است، رابط کاربری (عنوان/داک/فوتر) همیشه روی آن می‌ماند
	_back = Control.new()
	_back.name = "Back"
	_back.set_anchors_preset(Control.PRESET_FULL_RECT)
	_back.offset_left = -PAN_MARGIN_X
	_back.offset_right = PAN_MARGIN_X
	_back.offset_top = -PAN_MARGIN_Y
	_back.offset_bottom = PAN_MARGIN_Y
	_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_back)
	move_child(_back, 0)
	# چهار اسلاید تمام‌صفحه با کراس‌فید نرم؛ اسلاید ۴ یک گروه است تا کشتی‌ها با هم فید شوند
	var loaded := 0
	for i in BACKGROUNDS.size():
		var path: String = BACKGROUNDS[i]
		var holder := Control.new()
		holder.name = "Slide%d" % (i + 1)
		holder.set_anchors_preset(Control.PRESET_FULL_RECT)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.modulate.a = 0.0
		var tex := load(path) as Texture2D
		if tex != null:
			var img := TextureRect.new()
			img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			img.set_anchors_preset(Control.PRESET_FULL_RECT)
			img.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			img.mouse_filter = Control.MOUSE_FILTER_IGNORE
			img.texture = tex
			var mat := ShaderMaterial.new()
			var sh := load("res://shaders/bg_pan.gdshader") as Shader
			if sh != null:
				mat.shader = sh
				mat.set_shader_parameter("speed_x", 0.012)
				mat.set_shader_parameter("speed_y", 0.006)
				mat.set_shader_parameter("amp_x", 0.008)
				mat.set_shader_parameter("amp_y", 0.003)
				img.material = mat
			holder.add_child(img)
			loaded += 1
		if i == 3 and tex != null:
			_add_ship_layers(holder)
		_back.add_child(holder)
		_slides.append(holder)
	if loaded == 0:
		if base != null:
			base.visible = true
		return
	# مه آسمان: ورقه‌ی کاملِ بی‌درز که دور خودش می‌پیچد — هیچ ابری هیچ‌وقت بریده نمی‌شود
	var haze_tex := load(CLOUD_HAZE) as Texture2D
	if haze_tex != null:
		_cloud_a = _make_cloud_layer(haze_tex, false, "HazeA", HAZE_ALPHA)
		_cloud_b = _make_cloud_layer(haze_tex, true, "HazeB", HAZE_ALPHA)
		if _cloud_a != null:
			_back.add_child(_cloud_a)
		if _cloud_b != null:
			_back.add_child(_cloud_b)
	# ابرهای مجزای کامل: هرکدام یک ابر درست‌وحسابی، بدون هیچ برشی
	var src := load(CLOUD_SRC) as Texture2D
	if src != null:
		var vw := get_viewport_rect().size.x
		for i in CLOUD_COUNT:
			var shape: Rect2 = CLOUD_SHAPES[0] if i % 4 != 3 else CLOUD_SHAPES[1]  # بیشتر ابرها حجیم
			var at := AtlasTexture.new()
			at.atlas = src
			at.region = shape
			var c := TextureRect.new()
			c.name = "Cloud%d" % i
			c.texture = at
			c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			c.flip_h = i % 3 == 0
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var sc := randf_range(2.2, 3.8)
			c.scale = Vector2(sc, sc)
			# پخش یکنواخت با لرزش — پوشش کل آسمان بدون کوهِ ابر در یک نقطه
			var slot := vw * (float(i) + randf_range(0.0, 0.7)) / float(CLOUD_COUNT)
			# باد لایه‌لایه: نیمه‌ی بالایی به چپ، نیمه‌ی پایینی به راست
			var top_band := i % 2 == 0
			c.position = Vector2(slot, randf_range(8.0, 84.0) if top_band else randf_range(94.0, 170.0))
			_cloud_dirs.append(-1.0 if top_band else 1.0)
			c.modulate = CLOUD_TINT
			c.modulate.a = randf_range(0.32, 0.5)
			_back.add_child(c)
			_clouds.append(c)
			_cloud_speeds.append(randf_range(3.0, 6.0) * (3.8 / sc))  # نزدیک‌تر = بزرگ‌تر = تندتر
			_cloud_widths.append(shape.size.x * sc)
	_slides[0].modulate.a = 1.0
	_slide_t = SLIDE_FADE  # شروع روی اسلاید اولِ کامل، بدون فیدِ اولیه
	# قلاب تست: AETHER_MENU_SLIDE=n → مستقیم روی اسلاید n (فقط برای اسکرین‌شات)
	var forced := OS.get_environment("AETHER_MENU_SLIDE")
	if not forced.is_empty():
		_slide_i = clampi(int(forced), 0, _slides.size() - 1)
		_slide_t = SLIDE_FADE
		for i in _slides.size():
			_slides[i].modulate.a = 1.0 if i == _slide_i else 0.0

func _add_ship_layers(group: Control) -> void:
	# کشتی‌ها با کانواس شفاف هم‌اندازه‌ی اسلاید: جابه‌جایی کل لایه = حرکت دقیق کشتی
	for cfg in [[SHIP_BIG, "ShipBig"], [SHIP_GHOST, "ShipGhost"]]:
		var tex := load(cfg[0]) as Texture2D
		if tex == null:
			continue
		var layer := TextureRect.new()
		layer.name = cfg[1]
		layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		layer.set_anchors_preset(Control.PRESET_FULL_RECT)
		layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.texture = tex
		group.add_child(layer)
		if cfg[1] == "ShipBig":
			_ship_big = layer
		else:
			_ship_ghost = layer

func _make_cloud_layer(tex: Texture2D, flipped: bool, layer_name: String, layer_alpha: float) -> TextureRect:
	if tex == null:
		return null
	var layer := TextureRect.new()
	layer.name = layer_name
	layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	layer.flip_h = flipped
	layer.modulate = Color(1, 1, 1, layer_alpha)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.texture = tex
	return layer

func _animate(delta: float) -> void:
	# pan روان مشترک: کل ریشه‌ی پس‌زمینه جابه‌جا می‌شود؛ خود ریشه با حاشیه رشد کرده
	# تا حرکت هیچ‌وقت لبه صفحه را باز نکند
	_pan_t += delta
	# پن بسیار کند و پیوسته — در هیچ بازه‌ی چندثانیه‌ای تغییر جهت حس نمی‌شود
	_pan_x = sin(_pan_t * 0.07) * PAN_AMP_X
	var pan_y := cos(_pan_t * 0.05) * PAN_AMP_Y
	# pan توسط shader روی هر لایه انجام می‌شود — نود جابجا نمی‌شود → بدون پارگی
	_update_slides(delta)
	_update_clouds(delta)
	_update_ships(delta)

func _update_slides(delta: float) -> void:
	if _slides.is_empty():
		return
	_slide_t += delta
	var n := _slides.size()
	if _slide_t >= SLIDE_HOLD + SLIDE_FADE:
		_slide_t = 0.0
		_slide_i = (_slide_i + 1) % n
		# اسلاید تازه باید «روی» اسلاید قبلی فید شود؛ در واپس‌گرد (۴→۱) ایندکس کوچک‌تر است
		# پس داخل Back بالا آورده می‌شود — همچنان زیر ابرها و رابط کاربری
		if _cloud_a != null:
			_back.move_child(_slides[_slide_i], _cloud_a.get_index())
		else:
			_back.move_child(_slides[_slide_i], _back.get_child_count() - 1)
	var k := clampf(_slide_t / SLIDE_FADE, 0.0, 1.0)
	var ke := k * k * (3.0 - 2.0 * k)  # نرم‌سازی کراس‌فید
	for i in n:
		var a := 0.0
		if i == _slide_i:
			a = ke
		elif i == (_slide_i + n - 1) % n and k < 1.0:
			a = 1.0  # اسلاید قبلی زیر اسلاید فعلی می‌ماند تا پوشیده شود
		_slides[i].modulate.a = a

func _update_clouds(delta: float) -> void:
	# مه: درفت خطی بی‌درز (ورقه دور خودش می‌پیچد) + pan تنفسی
	if _cloud_a != null and _cloud_b != null:
		var vw := get_viewport_rect().size.x + PAN_MARGIN_X * 2.0
		var cx := fposmod(_t * CLOUD_SPEED + _pan_x, vw)
		_cloud_a.offset_left = cx - vw
		_cloud_a.offset_right = cx
		_cloud_b.offset_left = cx
		_cloud_b.offset_right = cx + vw
	# ابرهای مجزا: باد لایه‌لایه — بالایی‌ها به چپ، پایینی‌ها به راست؛ خروج/ورود نرم
	var span := get_viewport_rect().size.x + PAN_MARGIN_X * 2.0
	for i in _clouds.size():
		var c := _clouds[i]
		c.position.x -= _cloud_dirs[i] * _cloud_speeds[i] * delta
		if _cloud_dirs[i] < 0.0 and c.position.x < -_cloud_widths[i]:
			c.position.x = span + randf_range(0.0, 160.0)
			c.position.y = randf_range(8.0, 84.0)
		elif _cloud_dirs[i] > 0.0 and c.position.x > span:
			c.position.x = -_cloud_widths[i] - randf_range(0.0, 160.0)
			c.position.y = randf_range(94.0, 170.0)

func _update_ships(delta: float) -> void:
	# کشتی‌ها: رانش دائمی به یک جهت (هرگز عقب نمی‌روند)؛ در لبه‌ی حاشیه در مه محو و
	# از سمت دیگر ظاهر می‌شوند — پیچش پیوسته بدون تلپورت و بدون تغییر جهت
	if _ship_big != null:
		_ship_dx = _wrap_drift(_ship_dx - SHIP_SPEED * delta)
		var dy := sin(_t * TAU / 11.0) * 2.0  # فقط نوسان عمودی ملایم پرواز
		_ship_big.offset_left = _ship_dx
		_ship_big.offset_right = _ship_dx
		_ship_big.offset_top = dy
		_ship_big.offset_bottom = dy
		_ship_big.modulate.a = _edge_fade(_ship_dx)
	if _ship_ghost != null:
		_ship_gdx = _wrap_drift(_ship_gdx - SHIP_GHOST_SPEED * delta)
		_ship_ghost.offset_left = _ship_gdx
		_ship_ghost.offset_right = _ship_gdx
		_ship_ghost.modulate.a = _edge_fade(_ship_gdx)

func _wrap_drift(dx: float) -> float:
	var total := SHIP_SLACK * 2.0
	if dx < -SHIP_SLACK:
		return dx + total
	return dx

func _edge_fade(dx: float) -> float:
	# آلفا: ۰ در لبه‌ها، ۱ در میانه — محو شدن نرم قبل از پیچش
	var fin := clampf((SHIP_SLACK - dx) / SHIP_FADE_EDGE, 0.0, 1.0)
	var fout := clampf((dx + SHIP_SLACK - SHIP_FADE_EDGE * 0.5) / SHIP_FADE_EDGE, 0.0, 1.0)
	return minf(fin, fout)

func _on_new_pressed() -> void:
	GameManager.force_unpause()
	PartyManager.reset_run()
	GameManager.quest_stage = 0
	GameManager.active_quest.status = QuestData.QuestStatus.IN_PROGRESS
	SceneManager.pending_spawn_id = ""
	SceneManager.has_pending_position = false
	SceneManager.pending_leader = ""
	SceneManager.change_scene("res://scenes/world/city.tscn")

func _on_continue_pressed() -> void:
	# اول اسلات جدید v3، بعد legacy تکی (سازگاری با سیوهای قبل از اسلات‌ها)
	var data := SaveManager.load_data(0)
	if data.is_empty():
		data = _read_legacy_save()
	if data.is_empty():
		return
	var save_version := int(data.get("version", 1))
	var scene_path := String(data.get("scene", "res://scenes/world/world.tscn"))
	# سیوِ خراب/دستی‌شده با scene خالی — به دنیای اصلی برمی‌گردیم نه مسیر تهی
	if scene_path.is_empty():
		scene_path = "res://scenes/world/world.tscn"
	if save_version < 2 or scene_path.ends_with("test_room.tscn") or scene_path.ends_with("test_room_2.tscn"):
		print("[Menu] Migrating old save to continuous world.")
		var was_east := scene_path.ends_with("test_room_2.tscn")
		scene_path = "res://scenes/world/world.tscn"
		if data.has("player_position"):
			var old_pos: Array = data["player_position"]
			if old_pos.size() >= 2:
				var px := float(old_pos[0])
				if was_east:
					px += 1400.0
				data["player_position"] = [px, float(old_pos[1])]
	PartyManager.reset_run()
	if data.has("rot"):
		var rot_data: Dictionary = data["rot"]
		for key in rot_data.keys():
			PartyManager.set_rot(String(key), bool(rot_data[key]))
	if data.has("gold"):
		PartyManager.gold = int(data["gold"])
	if data.has("xp") and data["xp"] is Dictionary:
		PartyManager.xp = (data["xp"] as Dictionary).duplicate()
	if data.has("levels") and data["levels"] is Dictionary:
		var loaded_levels: Dictionary = data["levels"]
		for key in loaded_levels.keys():
			PartyManager.levels[key] = int(loaded_levels[key])
	if data.has("inventory") and data["inventory"] is Dictionary:
		var loaded_inv: Dictionary = data["inventory"]
		for key in loaded_inv.keys():
			PartyManager.inventory[key] = int(loaded_inv[key])
	if data.has("equipped") and data["equipped"] is Dictionary:
		var loaded_eq: Dictionary = data["equipped"]
		for key in loaded_eq.keys():
			var item := load(String(loaded_eq[key])) as EquipmentData
			if item != null:
				PartyManager.equipped[int(key)] = item
	if data.has("quest_stage"):
		GameManager.quest_stage = int(data["quest_stage"])
		if GameManager.quest_stage >= 2:
			GameManager.active_quest.status = QuestData.QuestStatus.COMPLETED
	if data.has("world_state") and data["world_state"] is Dictionary:
		WorldState.from_save(data["world_state"])
	if data.has("skills_unlocked") and data["skills_unlocked"] is Array:
		for sid in data["skills_unlocked"]:
			var id := str(sid)
			if not SkillLoadout.unlocked_ids.has(id):
				SkillLoadout.unlocked_ids.append(id)
	if data.has("quest_index"):
		QuestManager.current_index = int(data["quest_index"])
	# هاب مشترک: WorldClock/WorldState/SkillLoadout (با تجهیزات)/QuestManager
	# سیوهای قدیمی بدون این کلیدها دست‌نخورده می‌مانند
	SaveManager.apply_global_state(data)
	if data.has("leader"):
		SceneManager.pending_leader = String(data["leader"])
	SceneManager.pending_spawn_id = ""
	if data.has("player_position"):
		var pos: Array = data["player_position"]
		if pos.size() >= 2:
			SceneManager.pending_position = Vector2(float(pos[0]), float(pos[1]))
			SceneManager.has_pending_position = true
	SceneManager.change_scene(scene_path)

func _on_quit_pressed() -> void:
	get_tree().quit()

# ---------------------------------------------------------------- دکمهٔ میوت موسیقی
## دکمهٔ بلندگو در گوشهٔ بالا-راست منو
func _build_music_toggle() -> void:
	_music_btn = TextureButton.new()
	_music_btn.name = "MusicToggle"
	_music_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	_music_btn.ignore_texture_size = true  # هندسهٔ ۴۰×۴۰ باید بر اندازهٔ ۵۰pxی آرت غالب باشد
	_music_btn.custom_minimum_size = Vector2(40, 40)
	_music_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_music_btn.offset_left = -56.0
	_music_btn.offset_right = -16.0
	_music_btn.offset_top = 16.0
	_music_btn.offset_bottom = 56.0
	_music_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_music_btn.tooltip_text = "Toggle music"
	_music_btn.pressed.connect(_on_music_toggle_pressed)
	add_child(_music_btn)
	_refresh_music_toggle()

func _on_music_toggle_pressed() -> void:
	AudioManager.set_music_muted(not AudioManager.music_muted)
	GameManager.save_settings()   # ماندگاریِ فوری — بدون نیاز به بازکردن pause
	_refresh_music_toggle()

func _refresh_music_toggle() -> void:
	if _music_btn == null:
		return
	var muted := AudioManager.music_muted
	_music_btn.texture_normal = AUDIO_OFF_ICON if muted else AUDIO_ON_ICON
	_music_btn.modulate = Color(1, 0.55, 0.45, 0.95) if muted else Color(0.95, 0.85, 0.62, 0.95)

# سیو قدیمی تکی (قبل از اسلات‌ها) — فقط fallback؛ migrate به اسلات ۰ در SaveManager انجام می‌شود
func _read_legacy_save() -> Dictionary:
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		return parsed
	return {}

