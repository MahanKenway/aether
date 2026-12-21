# فایل: game_manager.gd
# مدیریت وضعیت کلی بازی و پیشرفت کوئست فعال.
# فقط وضعیت را نگه می‌دارد و سیگنال پخش می‌کند؛ منطق بازی اینجا نیست.
extends Node

enum GameState { MENU, EXPLORATION, BATTLE, DIALOGUE, CUTSCENE }

var active_quest: QuestData = preload("res://data/quest_first.tres")

var current_state: int = GameState.EXPLORATION
# مرحله فعلی کوئست (اندیس objectives)
var quest_stage: int = 0
# تنظیمات (ماندگار در settings.json)
var shake_enabled: bool = true

const SETTINGS_PATH := "user://settings.json"

func _ready() -> void:
	EventBus.game_state_changed.connect(_on_game_state_changed)
	load_settings()

func load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		shake_enabled = bool(parsed.get("shake", true))
		AudioManager.music_volume_db = float(parsed.get("music_db", -8.0))
		AudioManager.sfx_volume_db = float(parsed.get("sfx_db", -4.0))
		AudioManager.set_music_muted(bool(parsed.get("music_muted", false)))
		AudioManager.apply_volumes()

func save_settings() -> void:
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify({
		"shake": shake_enabled,
		"music_db": AudioManager.music_volume_db,
		"sfx_db": AudioManager.sfx_volume_db,
		"music_muted": AudioManager.music_muted,
	}))
	file.close()

# --- مدیریت متمرکز pause: چند پنل می‌توانند همزمان pause بخواهند ---
var pause_holders: Array[String] = []

func request_pause(holder: String) -> void:
	if not pause_holders.has(holder):
		pause_holders.append(holder)
	get_tree().paused = true

func release_pause(holder: String) -> void:
	pause_holders.erase(holder)
	if pause_holders.is_empty():
		get_tree().paused = false

func force_unpause() -> void:
	pause_holders.clear()
	get_tree().paused = false

# تغییر وضعیت بازی و اطلاع‌رسانی از طریق EventBus
func change_state(new_state: int) -> void:
	if new_state == current_state:
		return
	current_state = new_state
	EventBus.game_state_changed.emit(current_state)

func _on_game_state_changed(new_state: int) -> void:
	print("[GameManager] وضعیت بازی تغییر کرد: ", GameState.keys()[new_state])

# پیشرفت کوئست: پاک‌سازی کف کارخانه (دنیای پیوسته)
func on_room_cleared(scene_path: String) -> void:
	if quest_stage == 0 and (scene_path.ends_with("world.tscn") or scene_path.ends_with("test_room.tscn")):
		quest_stage = 1
		print("[GameManager] Quest advanced: stage 1")

# پیشرفت کوئست: شکست باس
func on_warden_defeated() -> void:
	# پرچم جهانی برای زنجیره QuestManager (گام slay_warden)
	WorldState.set_flag("warden_defeated")
	if quest_stage <= 1:
		quest_stage = 2
		active_quest.status = QuestData.QuestStatus.COMPLETED
		print("[GameManager] Quest COMPLETED!")
