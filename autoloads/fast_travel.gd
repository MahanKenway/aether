# فایل: fast_travel.gd
# سفر سریع بین نقاط امن — الگوی Well Dweller P5 (بعد از اولین بازگشت به شهر).
extends Node

const UNLOCK_FLAG := "fast_travel_unlocked"
var visited: Array[String] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func register_stop(id: String) -> void:
	if not visited.has(id):
		visited.append(id)
		if visited.size() >= 2 and not WorldState.get_flag(UNLOCK_FLAG):
			WorldState.set_flag(UNLOCK_FLAG, true)
			ToastManager.show_message("Fast travel unlocked! Visit a beacon.", "success")

func can_travel() -> bool:
	return WorldState.get_flag(UNLOCK_FLAG) and visited.size() >= 2

func travel_to(id: String, scene_path: String, spawn_id: String) -> void:
	if not can_travel():
		ToastManager.show_message("Fast travel not unlocked yet.", "warning")
		return
	if not visited.has(id):
		ToastManager.show_message("Haven't visited that place yet.", "warning")
		return
	SceneManager.pending_spawn_id = spawn_id
	SceneManager.change_scene(scene_path)
