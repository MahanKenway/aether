# فایل: quest_panel.gd
# پنل لاگ کوئست: نمایش نام و هدف فعلی، باز/بسته با کلید، توقف درخت.
class_name QuestPanel
extends CanvasLayer

func _ready() -> void:
	add_to_group("quest_panel")
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS

func toggle() -> void:
	if visible:
		close_panel()
	else:
		open_panel()

func open_panel() -> void:
	_refresh_text()
	visible = true
	GameManager.request_pause("quest")
	GameManager.change_state(GameManager.GameState.DIALOGUE)

func close_panel() -> void:
	visible = false
	GameManager.release_pause("quest")
	GameManager.change_state(GameManager.GameState.EXPLORATION)

func _refresh_text() -> void:
	var quest: QuestData = GameManager.active_quest
	(%"QuestTitle" as Label).text = quest.quest_name
	var stage: int = GameManager.quest_stage
	if stage >= quest.objectives.size():
		(%"QuestObjective" as Label).text = "Complete!"
	else:
		(%"QuestObjective" as Label).text = "- " + quest.objectives[stage] + "\n\n[C: close]"

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("quest_log") or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		close_panel()
