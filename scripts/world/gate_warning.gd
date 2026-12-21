# فایل: gate_warning.gd
# هشدار یک‌بارمصرف نقطه بی‌بازگشت جلوی در باس.
class_name GateWarning
extends Area2D

var _spent: bool = false

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if _spent:
		return
	if not body.is_in_group("leader"):
		return
	_spent = true
	AudioManager.play_synth("door")
	ToastManager.show_message("The Foundry Gate. The Warden waits. No turning back.", "warning")
	var area := get_tree().get_first_node_in_group("combat_area")
	if area != null:
		if area.has_method("shake_camera"):
			area.call("shake_camera", 0.5)
	# اتصال قرارداد boss_intro: نزدیک‌ترین باس زنده معرفی می‌شود (روار + قفل درها)
	var boss: Node2D = null
	var best_dist := INF
	for node in get_tree().get_nodes_in_group("boss"):
		if not (node is EnemyController):
			continue
		var foe := node as EnemyController
		if not foe.is_alive():
			continue
		var dist := global_position.distance_to(foe.global_position)
		if dist < best_dist:
			best_dist = dist
			boss = foe
	if boss != null:
		AetherWorld.boss_intro(boss)
	print("[Gate] Point of no return reached.")
