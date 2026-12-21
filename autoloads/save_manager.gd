# فایل: save_manager.gd
# ذخیره v3: چند اسلات + نسخه + نوشتن امن (tmp→rename)
extends Node

const SAVE_DIR := "user://saves"
const SAVE_VERSION := 3
const LEGACY_PATH := "user://savegame.json"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)

func slot_path(slot: int) -> String:
	return "%s/slot_%d.json" % [SAVE_DIR, clampi(slot, 0, 2)]

func save_data(data: Dictionary, slot: int = 0) -> bool:
	var payload := data.duplicate(true)
	payload["version"] = SAVE_VERSION
	payload["saved_at"] = Time.get_datetime_string_from_system()
	var path := slot_path(slot)
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		push_error("[SaveManager] cannot write: " + tmp)
		return false
	file.store_string(JSON.stringify(payload))
	file.close()
	# atomic-ish replace
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	var ok := DirAccess.rename_absolute(tmp, path) == OK
	if not ok:
		push_error("[SaveManager] rename failed: " + path)
		return false
	print("[SaveManager] saved slot %d" % slot)
	return true

func load_data(slot: int = 0) -> Dictionary:
	var path := slot_path(slot)
	if not FileAccess.file_exists(path):
		# migrate legacy single save once
		if slot == 0 and FileAccess.file_exists(LEGACY_PATH):
			var legacy := _read_json(LEGACY_PATH)
			if not legacy.is_empty():
				save_data(legacy, 0)
				return legacy
		return {}
	return _read_json(path)

func _read_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		var ver := int(parsed.get("version", 1))
		if ver > SAVE_VERSION:
			push_warning("[SaveManager] newer save version %d" % ver)
		return parsed
	return {}

func has_save(slot: int = 0) -> bool:
	return FileAccess.file_exists(slot_path(slot))

func delete_save(slot: int = 0) -> void:
	var path := slot_path(slot)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

# --- هاب ذخیره/بازیابی سیستم‌های گلوبال (WorldClock/WorldState/SkillLoadout/QuestManager) ---
# یک‌جا جمع می‌شود تا هیچ صحنه‌ای بخشی را جا نیندازد؛ لود فقط وقتی کلید هست (سیوهای قدیمی سالم می‌مانند)
func global_state_to_save() -> Dictionary:
	return {
		"world_clock": WorldClock.to_save(),
		"world_state": WorldState.to_save(),
		"skill_loadout": SkillLoadout.to_save(),
		"quest_manager": QuestManager.to_save(),
	}

func apply_global_state(data: Dictionary) -> void:
	if data.has("world_clock") and data["world_clock"] is Dictionary:
		WorldClock.from_save(data["world_clock"])
	if data.has("world_state") and data["world_state"] is Dictionary:
		WorldState.from_save(data["world_state"])
	if data.has("skill_loadout") and data["skill_loadout"] is Dictionary:
		SkillLoadout.from_save(data["skill_loadout"])
	if data.has("quest_manager") and data["quest_manager"] is Dictionary:
		QuestManager.from_save(data["quest_manager"])
