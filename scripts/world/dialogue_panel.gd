# فایل: dialogue_panel.gd
# پنل دیالوگ ساده: نمایش خط‌به‌خط، پیشروی با Enter، توقف درخت هنگام باز بودن.
class_name DialoguePanel
extends CanvasLayer

var lines: Array[String] = []
var index: int = 0

func _ready() -> void:
	add_to_group("dialogue_panel")
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS

func open(speaker: String, speaker_lines: Array[String], portrait_tex: Texture2D = null) -> void:
	lines = speaker_lines.duplicate()
	index = 0
	(%"SpeakerLabel" as Label).text = speaker
	var port := %"Portrait" as TextureRect
	if portrait_tex != null:
		port.texture = portrait_tex
		port.visible = true
	else:
		port.visible = false
	_show_current()
	visible = true
	GameManager.request_pause("dialogue")
	GameManager.change_state(GameManager.GameState.DIALOGUE)

func _show_current() -> void:
	if index < lines.size():
		(%"DialogueText" as Label).text = lines[index] + "\n\n[Enter: continue]"

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		index += 1
		if index >= lines.size():
			close_panel()
		else:
			_show_current()

func close_panel() -> void:
	visible = false
	GameManager.release_pause("dialogue")
	GameManager.change_state(GameManager.GameState.EXPLORATION)
