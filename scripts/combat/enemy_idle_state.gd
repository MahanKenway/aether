# فایل: enemy_idle_state.gd
# وضعیت بیکار دشمن: انتظار تا ورود هدف به برد شناسایی.
extends State

func physics_process(_delta: float) -> void:
	var enemy := state_machine.get_parent() as EnemyController
	if enemy == null or not enemy.is_alive():
		return
	if enemy.aether_brain != null:
		return
	if enemy.is_staggered():
		enemy.velocity = enemy.velocity.move_toward(Vector2.ZERO, 1400.0 * _delta)
		enemy.move_and_slide()
		return
	enemy.velocity = Vector2.ZERO
	enemy.move_and_slide()
	if enemy.target == null or enemy.enemy_data == null:
		return
	if enemy.global_position.distance_to(enemy.target.global_position) <= enemy.enemy_data.detect_range:
		state_machine.change_state("Chase")
