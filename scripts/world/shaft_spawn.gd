# فایل: shaft_spawn.gd
# قرار دادن رهبر در نقطه ورود درخواستی SceneManager (چاه بخار — فاز ۴).
extends Node2D

func _ready() -> void:
	call_deferred("_place")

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
	# مارکرها فرزند ریشه‌ی صحنه‌اند — از ریشه جستجو کن، نه از خودِ این نود
	var scene := get_tree().current_scene
	var marker := scene.find_child("Spawn_" + spawn_id, true, false) as Node2D
	if marker != null:
		player.global_position = marker.global_position
