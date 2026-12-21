# فایل: skill_loadout.gd
# تجهیز مهارت‌ها + اعمال روی PlayerController هنگام مبارزه.
extends Node

# سیگنال آزادشدن مهارت — گیت‌های مهارتی جهان به آن گوش می‌دهند (فاز ۵)
signal skill_unlocked(skill_id: String)

const SkillDataScript := preload("res://resources/skill_data.gd")

var equipped: Dictionary = {}
var unlocked_ids: Array[String] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func unlock(skill: Resource) -> void:
	if skill == null:
		return
	var id := str(skill.get("id"))
	if id != "" and not unlocked_ids.has(id):
		unlocked_ids.append(id)
		skill_unlocked.emit(id)

func is_unlocked(skill: Resource) -> bool:
	if skill == null:
		return false
	return unlocked_ids.has(str(skill.get("id")))

# چک مستقیم با شناسه — برای گیت‌ها بدون نیاز به Resource
func is_unlocked_id(skill_id: String) -> bool:
	return unlocked_ids.has(skill_id)

func equip(skill: Resource) -> void:
	if skill == null or not is_unlocked(skill):
		return
	equipped[int(skill.get("slot"))] = skill
	_apply_to_leader()

func get_skill(slot: int) -> Resource:
	return equipped.get(slot) as Resource

# --- چرخهٔ ذخیره/بازیابی (SaveManager) ---
# مسیر فایل‌های .tres — لود با load() تا id بدون ریسورس لاک نشود
const SKILL_PATHS := {
	"swift_slash": "res://data/skill_swift_slash.tres",
	"steam_cleave": "res://data/skill_steam_cleave.tres",
	"ghost_step": "res://data/skill_ghost_step.tres",
}

func to_save() -> Dictionary:
	var equipped_paths: Array = []
	for slot_key in equipped.keys():
		var skill := equipped[slot_key] as Resource
		if skill != null and skill.get("id") != null and str(skill.get("id")) != "":
			equipped_paths.append({"slot": int(slot_key), "id": str(skill.get("id"))})
	return {
		"unlocked": unlocked_ids.duplicate(),
		"equipped": equipped_paths,
	}

func from_save(data: Dictionary) -> void:
	unlocked_ids.clear()
	equipped.clear()
	if data.has("unlocked") and data["unlocked"] is Array:
		for sid in data["unlocked"]:
			var id := str(sid)
			if id != "" and not unlocked_ids.has(id):
				unlocked_ids.append(id)
	if data.has("equipped") and data["equipped"] is Array:
		for entry_v in data["equipped"]:
			if not (entry_v is Dictionary):
				continue
			var entry: Dictionary = entry_v
			var slot := int(entry.get("slot", -1))
			var id := str(entry.get("id", ""))
			var path := str(SKILL_PATHS.get(id, ""))
			if path.is_empty():
				continue
			var skill := load(path) as Resource
			if skill != null:
				equipped[slot] = skill
	_apply_to_leader()

func _apply_to_leader() -> void:
	var leader := get_tree().get_first_node_in_group("leader")
	if leader == null:
		return
	var light := get_skill(0)
	var heavy := get_skill(1)
	var dash := get_skill(2)
	leader.set_meta("skill_light_mult", float(light.get("power_mult")) if light != null else 1.0)
	leader.set_meta("skill_heavy_mult", float(heavy.get("power_mult")) if heavy != null else 1.0)
	leader.set_meta("skill_dash_iframes", float(dash.get("extra_iframes")) if dash != null else 0.0)
