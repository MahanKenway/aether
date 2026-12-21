# فایل: city_spawn.gd
# قرار دادن رهبر در نقطه ورود درخواستی SceneManager (شهر پاییزی).
extends Node2D

func _ready() -> void:
	call_deferred("_place")
	_dress_props()

# دکور صحنه: هر شیءِ برچسب‌خوردهٔ «swayable» تکونِ ملایم می‌گیرد (دکور، نه گیم‌پلی).
# idempotent است — دوبار صدا زدن نودِ اضافه نمی‌سازد.
func _dress_props() -> void:
	for node in get_tree().get_nodes_in_group("swayable"):
		if node is Node2D:
			AmbientSway.attach(node as Node2D)

func _place() -> void:
	var player := get_tree().get_first_node_in_group("leader") as Node2D
	if player == null:
		return
	if SceneManager.has_pending_position:
		SceneManager.has_pending_position = false
		player.global_position = SceneManager.pending_position
		return
	var spawn_id := SceneManager.pending_spawn_id
	if spawn_id.is_empty():
		return
	SceneManager.pending_spawn_id = ""
	var marker := find_child("Spawn_" + spawn_id, true, false) as Node2D
	if marker != null:
		player.global_position = marker.global_position
