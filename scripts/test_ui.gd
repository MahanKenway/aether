# فایل: test_ui.gd
# رابط کاربری تست: دکمه‌های ذخیره، بارگذاری و تغییر صحنه.
# برای اثبات کارکرد SaveManager و SceneManager استفاده می‌شود.
extends Control

func _ready() -> void:
	# پنجره دیباگ به‌صورت پیش‌فرض باز است؛ با F3 بسته/باز می‌شود
	visible = true
	_wire("%SaveButton", _on_save_pressed)
	_wire("%LoadButton", _on_load_pressed)
	_wire("%SavePositionButton", _on_save_position_pressed)
	_wire("%SceneButton", _on_scene_pressed)
	# دکمه خودآزمایی AI به‌صورت برنامه‌ای ساخته می‌شود تا همه صحنه‌ها بدون ویرایش صحنه داشته باشندش
	var ai_btn := Button.new()
	ai_btn.name = "AiTestButton"
	ai_btn.text = "AI Test"
	ai_btn.position = Vector2(10, 80)
	ai_btn.size = Vector2(140, 30)
	ai_btn.pressed.connect(_on_ai_test_pressed)
	add_child(ai_btn)
	_build_steam_hud()
	_build_side_scroll_hints()

func _wire(unique_name: String, method: Callable) -> void:
	var btn := get_node_or_null(unique_name) as Button
	if btn != null and not btn.pressed.is_connected(method):
		btn.pressed.connect(method)

# --- Steam UI: تم CraftPix استیم‌پانکی + گیج‌های چوبی + هات‌بار حرفه‌ای ---
# همه صحنه‌های رزمی (که test_ui را embed دارند) بدون ویرایش صحنه پوسته می‌گیرند.
func _build_steam_hud() -> void:
	var steam_theme: Theme = load("res://assets/game/ui/steam/theme.tres")
	if steam_theme == null:
		return
	# تم روی کل HUD: همه دکمه‌های دیباگ و ابیلیتی پوسته استیمی می‌گیرند
	theme = steam_theme
	_skin_gauges(steam_theme)
	_build_hotbar()

func _skin_gauges(steam_theme: Theme) -> void:
	var fills := {
		"HUD_HP": "hud_fill_hp",
		"HUD_Pressure": "hud_fill_pressure",
		"HUD_Resonance": "hud_fill_resonance",
	}
	for bar_name in fills.keys():
		var bar := get_node_or_null("%" + bar_name) as ProgressBar
		if bar == null:
			continue
		bar.add_theme_stylebox_override("background", steam_theme.get_stylebox("hud_bar_bg", "steam"))
		bar.add_theme_stylebox_override("fill", steam_theme.get_stylebox(fills[bar_name], "steam"))
		_add_rivet_ends(bar)
	# پالت متن HUD: طلایی برنجی برای طلا، پوست کاغذی برای بقیه
	var label_colors := {
		"HUD_HPText": Color(0.933, 0.784, 0.478),
		"HUD_PressureText": Color(0.933, 0.784, 0.478),
		"HUD_ResonanceLabel": Color(0.573, 0.831, 0.749),
		"HUD_Burst": Color(0.933, 0.784, 0.478),
		"GoldLabel": Color(0.933, 0.784, 0.478),
		"CombatMessage": Color(0.925, 0.898, 0.784),
		"QuestLabel": Color(0.925, 0.898, 0.784),
	}
	for label_name in label_colors.keys():
		var lbl := get_node_or_null("%" + label_name) as Label
		if lbl != null:
			lbl.add_theme_color_override("font_color", label_colors[label_name])

# پرچ برنجی دو سر هر گیج — هویت ماشین‌آلات (موقعیت صریح؛ ProgressBar کانتینر نیست)
func _add_rivet_ends(bar: Control) -> void:
	var rivet_tex := load("res://assets/game/ui/steam/rivet.png") as Texture2D
	if rivet_tex == null:
		return
	var w := bar.offset_right - bar.offset_left
	var h := bar.offset_bottom - bar.offset_top
	for side in [0, 1]:
		var rivet := TextureRect.new()
		rivet.name = "RivetL" if side == 0 else "RivetR"
		rivet.texture = rivet_tex
		rivet.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rivet.position = Vector2(2.0, h * 0.5 - 3.0) if side == 0 else Vector2(w - 8.0, h * 0.5 - 3.0)
		rivet.size = Vector2(6, 6)
		bar.add_child(rivet)

func _build_hotbar() -> void:
	if get_node_or_null("SteamHotbar") != null:
		return
	# اسلات چوبی/کاغذی CraftPix — از res مستقیم می‌خوانیم تا نالِ گت‌استایل‌باکس، سلول‌ها را سفید نکند
	var slot_style: StyleBox = load("res://assets/game/ui/steam/slot_tex.tres") as StyleBox
	if slot_style == null:
		var steam_theme: Theme = theme
		if steam_theme != null:
			slot_style = steam_theme.get_stylebox("slot", "steam")
	if slot_style == null:
		return
	var hotbar := HBoxContainer.new()
	hotbar.name = "SteamHotbar"
	hotbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hotbar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hotbar.offset_top = -64.0
	hotbar.offset_bottom = -14.0
	hotbar.offset_left = -206.0
	hotbar.offset_right = 206.0
	hotbar.add_theme_constant_override("separation", 6)
	hotbar.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(hotbar)
	for spec in [["J", "Light"], ["K", "Heavy"], ["SPC", "Parry"], ["SHF", "Dash"], ["L", "Burst"], ["E", "Ally"], ["Q", "Potion"]]:
		var cell := PanelContainer.new()
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.custom_minimum_size = Vector2(52, 50)
		cell.add_theme_stylebox_override("panel", slot_style)
		cell.size_flags_vertical = Control.SIZE_SHRINK_END
		var stack := VBoxContainer.new()
		stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stack.add_theme_constant_override("separation", 2)
		stack.alignment = BoxContainer.ALIGNMENT_CENTER
		cell.add_child(stack)
		var key := Label.new()
		key.text = spec[0]
		key.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		key.add_theme_font_override("font", load("res://assets/game/fonts/PressStart2P-Regular.ttf"))
		key.add_theme_font_size_override("font_size", 8)
		key.add_theme_color_override("font_color", Color(0.933, 0.784, 0.478))
		key.add_theme_color_override("font_shadow_color", Color(0.14, 0.09, 0.03, 0.9))
		key.add_theme_constant_override("shadow_offset_x", 1)
		key.add_theme_constant_override("shadow_offset_y", 1)
		stack.add_child(key)
		var cap := Label.new()
		cap.text = spec[1]
		cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cap.add_theme_font_size_override("font_size", 10)
		cap.add_theme_color_override("font_color", Color(0.208, 0.141, 0.075))
		stack.add_child(cap)
		hotbar.add_child(cell)

# --- راهنمای کنترل ساید-اسکرول: فقط در صحنه‌هایی که پروفایل ساید-اسکرول دارند ---
# (پروفایل با تأخیر اعمال می‌شود؛ چند فریم صبر می‌کنیم، حدس نمی‌زنیم)
func _build_side_scroll_hints() -> void:
	var p: Node2D = null
	for i in 30:
		await get_tree().process_frame
		p = _get_player()
		if p != null and "camera_mode" in p and p.get("camera_mode") == "side_scroll":
			break
		if p == null:
			return
	if p == null or p.get("camera_mode") != "side_scroll":
		return
	var panel := VBoxContainer.new()
	panel.name = "SideScrollHints"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.position = Vector2(10, 116)
	panel.add_theme_constant_override("separation", 3)
	var font := load("res://assets/game/fonts/PressStart2P-Regular.ttf")
	var lines := [
		"W / SPACE  jump (hold = higher)",
		"F mid-air  Wisp Boost",
		"F recharges on landing",
	]
	for line in lines:
		var lbl := Label.new()
		lbl.text = line
		lbl.add_theme_font_override("font", font)
		lbl.add_theme_font_size_override("font_size", 8)
		lbl.add_theme_color_override("font_color", Color(0.573, 0.831, 0.749))
		lbl.add_theme_color_override("font_shadow_color", Color(0.14, 0.09, 0.03, 0.9))
		lbl.add_theme_constant_override("shadow_offset_x", 1)
		lbl.add_theme_constant_override("shadow_offset_y", 1)
		panel.add_child(lbl)
	add_child(panel)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).physical_keycode == KEY_F3:
			visible = not visible
			get_viewport().set_input_as_handled()

func _get_player() -> Node2D:
	return get_tree().get_first_node_in_group("player") as Node2D

func _on_save_pressed() -> void:
	var player := _get_player()
	if player == null:
		return
	var data := {"player_position": [player.global_position.x, player.global_position.y]}
	var ok: bool = SaveManager.save_data(data)
	EventBus.save_completed.emit(ok)

func _on_load_pressed() -> void:
	var data := SaveManager.load_data()
	if data.has("player_position"):
		var player: Variant = _player_pos_from_save(data)
		var node := _get_player()
		if player != null and node != null:
			node.global_position = player
			print("[TestUI] Player position loaded.")
	EventBus.load_completed.emit(not data.is_empty())

# موقعیت را فقط از آرایه معتبر می‌خواند (سیوهای قدیمی رشته‌اند)
func _player_pos_from_save(data: Dictionary) -> Variant:
	var raw: Variant = data["player_position"]
	if raw is Array and (raw as Array).size() >= 2:
		return Vector2(float((raw as Array)[0]), float((raw as Array)[1]))
	return null

func _on_save_position_pressed() -> void:
	var player := _get_player()
	if player == null:
		return
	var data := {"player_position": [player.global_position.x, player.global_position.y]}
	SaveManager.save_data(data)
	print("[TestUI] Player position saved: ", player.global_position)

# --- AI Brain v1: خودآزمایی برنامه‌ریز GOAP + گزدن دیالوگ‌ها (برای دیباگ) ---
func _on_ai_test_pressed() -> void:
	# ۱) تست برنامه‌ریز GOAP (سناریوهای معتبر/ناموفق)
	var report := AiPlanner.self_test()
	print("[AISelfTest]\n", report)
	# ۲) تست لودر دیالوگ داستانی: یک خط از هر ایستگاه
	NpcDialogues.reload()
	var sample := NpcDialogues.story_lines("Elder Maren")
	print("[AI self-test] Maren stage lines: ", sample.size(), " (expect 3)")
	var bark := NpcDialogues.bark_for("Joren", "near")
	print("[AI self-test] Joren near bark: ", bark)
	var ok := report.contains("SELF_TEST_PASS") and sample.size() == 3 and not bark.is_empty()
	ToastManager.show_message("AI self-test: %s" % ("PASS" if ok else "FAIL"), "success" if ok else "warning", 3.0)

func _on_scene_pressed() -> void:
	var current := get_tree().current_scene.scene_file_path
	if current.ends_with("city.tscn"):
		SceneManager.change_scene("res://scenes/world/world.tscn", "WestEntry")
	elif current.ends_with("test_room_2.tscn"):
		SceneManager.change_scene("res://scenes/world/test_room.tscn")
	elif current.ends_with("world.tscn"):
		# در دنیای پیوسته، دکمه جابجایی سریع بین دو زون است
		var player := _get_player()
		if player != null:
			if player.global_position.x < 700.0:
				player.global_position = Vector2(1100, 0)
			else:
				player.global_position = Vector2(0, 0)
	else:
		SceneManager.change_scene("res://scenes/world/test_room_2.tscn")
