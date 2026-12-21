# ÙØ§ÛŒÙ„: pause_panel.gd
# Ù…Ù†ÙˆÛŒ ØªÙˆÙ‚Ù (Esc): Ø§Ø¯Ø§Ù…Ù‡ØŒ ØªØ§Ú¯Ù„ Ù„Ø±Ø²Ø´ Ø¯ÙˆØ±Ø¨ÛŒÙ†ØŒ ÙˆÙ„ÙˆÙ…â€ŒÙ‡Ø§ØŒ Ø®Ø±ÙˆØ¬ Ø¨Ù‡ Ù…Ù†Ùˆ.
class_name PausePanel
extends CanvasLayer

func _ready() -> void:
	add_to_group("pause_panel")
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	$Panel/ResumeButton.pressed.connect(close_panel)
	$Panel/ShakeButton.pressed.connect(_on_shake_pressed)
	$Panel/MusicDownButton.pressed.connect(func() -> void: _step_volume(true, -2.0))
	$Panel/MusicUpButton.pressed.connect(func() -> void: _step_volume(true, 2.0))
	$Panel/SfxDownButton.pressed.connect(func() -> void: _step_volume(false, -2.0))
	$Panel/SfxUpButton.pressed.connect(func() -> void: _step_volume(false, 2.0))
	$Panel/QuitButton.pressed.connect(_on_quit_to_menu)
	_refresh_labels()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("quest_log"):
		# M = نقشه جهت‌یابی (P1)
		var map := get_tree().get_first_node_in_group("orientation_map")
		if map != null and map.has_method("toggle"):
			map.call("toggle")
			get_viewport().set_input_as_handled()
		return
	if not event.is_action_pressed("pause_menu"):
		return
	get_viewport().set_input_as_handled()
	if visible:
		close_panel()
	elif not get_tree().paused:
		open_panel()

func open_panel() -> void:
	_refresh_labels()
	visible = true
	GameManager.request_pause("pause")
	GameManager.change_state(GameManager.GameState.MENU)

func close_panel() -> void:
	visible = false
	GameManager.release_pause("pause")
	GameManager.change_state(GameManager.GameState.EXPLORATION)

func _on_shake_pressed() -> void:
	GameManager.shake_enabled = not GameManager.shake_enabled
	GameManager.save_settings()
	_refresh_labels()

func _step_volume(music: bool, delta_db: float) -> void:
	if music:
		AudioManager.music_volume_db = clampf(AudioManager.music_volume_db + delta_db, -24.0, 0.0)
	else:
		AudioManager.sfx_volume_db = clampf(AudioManager.sfx_volume_db + delta_db, -24.0, 0.0)
	AudioManager.apply_volumes()
	GameManager.save_settings()
	_refresh_labels()

func _refresh_labels() -> void:
	($Panel/ShakeButton as Button).text = "Shake: ON" if GameManager.shake_enabled else "Shake: OFF"
	($Panel/MusicLabel as Label).text = "Music: %d dB" % int(AudioManager.music_volume_db)
	($Panel/SfxLabel as Label).text = "SFX: %d dB" % int(AudioManager.sfx_volume_db)

func _on_quit_to_menu() -> void:
	GameManager.force_unpause()
	GameManager.change_state(GameManager.GameState.MENU)
	SceneManager.change_scene("res://scenes/ui/main_menu.tscn")

