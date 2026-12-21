# فایل: world_state.gd
# وضعیت داستانی/جهان بازی — پرچم‌ها، آمار، دستاوردها (الگوی AAA save-state).
extends Node

# پرچم‌های داستانی
var flags: Dictionary = {
	"train_unlocked": true,
	"crypt_discovered": false,
	"crypt_cleared": false,
	"warden_defeated": false,
	"brasswater_intro": false,
	"undercroft_cleared": false,
}

# آمار جلسه/اجرا
var stats: Dictionary = {
	"kills": 0,
	"deaths": 0,
	"rooms_cleared": 0,
	"parries": 0,
	"clean_combos": 0,
	"play_time_sec": 0.0,
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EventBus.enemy_defeated.connect(_on_kill)
	EventBus.combat_area_cleared.connect(_on_room)

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	stats["play_time_sec"] = float(stats["play_time_sec"]) + delta

func set_flag(key: String, value: bool = true) -> void:
	flags[key] = value

func get_flag(key: String) -> bool:
	return bool(flags.get(key, false))

func bump(stat: String, amount: int = 1) -> void:
	stats[stat] = int(stats.get(stat, 0)) + amount

func _on_kill(_id: String, _xp: int, _gold: int) -> void:
	bump("kills")

func _on_room() -> void:
	bump("rooms_cleared")
	if not get_flag("crypt_discovered"):
		set_flag("crypt_discovered")

func to_save() -> Dictionary:
	return {"flags": flags.duplicate(), "stats": stats.duplicate()}

func from_save(data: Dictionary) -> void:
	if data.has("flags"):
		for k in data["flags"]:
			flags[k] = data["flags"][k]
		# پرچم‌هایی که بعد از این نسخه سیو اضافه شدند: سیوی که کلید را ندارد یعنی
		# بازیکن پیش از تعریف پرچم پیشرفت کرده — پیش‌فرضِ منطقی اعمال می‌شود
		if not (data["flags"] as Dictionary).has("brasswater_intro"):
			flags["brasswater_intro"] = true
	if data.has("stats"):
		for k in data["stats"]:
			stats[k] = data["stats"][k]
