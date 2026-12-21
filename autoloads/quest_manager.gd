# فایل: quest_manager.gd
# گراف کوئست: زنجیره گام‌ها + بررسی تکمیل + پاداش.
extends Node

const QuestStepScript := preload("res://resources/quest_step.gd")

var steps: Array = []
var current_index: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_default_chain()

func _build_default_chain() -> void:
	var q1: Resource = QuestStepScript.new()
	q1.set("id", "enter_brasswater")
	q1.set("title", "Steam Line")
	q1.set("description", "Ride the train into Brasswater.")
	q1.set("required_flag", "brasswater_intro")
	q1.set("reward_xp", 20)
	q1.set("reward_gold", 10)
	q1.set("unlocks_flag", "brasswater_intro")
	steps.append(q1)

	var q2: Resource = QuestStepScript.new()
	q2.set("id", "find_crypt")
	q2.set("title", "Bones Below")
	q2.set("description", "Discover the Sunken Crypt in Ironreach.")
	q2.set("required_flag", "crypt_discovered")
	q2.set("reward_xp", 40)
	q2.set("reward_gold", 15)
	steps.append(q2)

	var q3: Resource = QuestStepScript.new()
	q3.set("id", "clear_crypt")
	q3.set("title", "Quiet the Dead")
	q3.set("description", "Clear the undercroft of skeletons.")
	q3.set("required_flag", "crypt_cleared")
	q3.set("reward_xp", 80)
	q3.set("reward_gold", 40)
	steps.append(q3)

	var q4: Resource = QuestStepScript.new()
	q4.set("id", "slay_warden")
	q4.set("title", "Foundry Warden")
	q4.set("description", "Defeat the Warden on the foundry floor.")
	q4.set("required_flag", "warden_defeated")
	q4.set("reward_xp", 150)
	q4.set("reward_gold", 80)
	steps.append(q4)

func current() -> Resource:
	if current_index < 0 or current_index >= steps.size():
		return null
	return steps[current_index] as Resource

func _process(_delta: float) -> void:
	var step := current()
	if step == null:
		return
	# روی منوی اصلی ارزیابی نمی‌کنیم — پیشرفت در صحنه‌ی بازی ثبت می‌شود
	var scene := get_tree().current_scene
	if scene != null and scene.scene_file_path.ends_with("main_menu.tscn"):
		return
	if bool(step.call("is_complete")):
		step.call("grant")
		ToastManager.show_message("Quest complete: %s" % step.get("title"), "success")
		current_index += 1

func active_title() -> String:
	var step := current()
	return str(step.get("title")) if step != null else "All quests done"

func active_desc() -> String:
	var step := current()
	return str(step.get("description")) if step != null else ""

# --- چرخهٔ ذخیره/بازیابی (SaveManager) ---
func to_save() -> Dictionary:
	return {"current_index": current_index}

func from_save(data: Dictionary) -> void:
	if data.has("current_index"):
		current_index = clampi(int(data["current_index"]), 0, steps.size())
