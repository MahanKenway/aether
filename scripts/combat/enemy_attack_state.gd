# فایل: enemy_attack_state.gd
# وضعیت حمله دشمن: مکث کوتاه (windup) و سپس ضربه.
extends State

const WINDUP_TIME: float = 0.35

var elapsed: float = 0.0
var struck: bool = false

func enter() -> void:
	elapsed = 0.0
	struck = false

func physics_process(delta: float) -> void:
	var enemy := state_machine.get_parent() as EnemyController
	if enemy == null or not enemy.is_alive():
		return
	if enemy.aether_brain != null:
		return
	if enemy.is_staggered():
		enemy.velocity = enemy.velocity.move_toward(Vector2.ZERO, 1400.0 * delta)
		enemy.move_and_slide()
		return
	elapsed += delta
	enemy.velocity = Vector2.ZERO
	enemy.move_and_slide()
	if enemy.target == null or enemy.enemy_data == null:
		state_machine.change_state("Idle")
		return
	if enemy.enemy_data.is_ranged:
		if enemy.global_position.distance_to(enemy.target.global_position) > enemy.enemy_data.detect_range:
			state_machine.change_state("Chase")
			return
	if not struck and elapsed >= WINDUP_TIME:
		struck = true
		enemy.deal_strike()
	if elapsed >= WINDUP_TIME + 0.3:
		if enemy.attack_cooldown_timer > 0.0:
			state_machine.change_state("Chase")
		elif enemy.global_position.distance_to(enemy.target.global_position) <= enemy.enemy_data.attack_range:
			elapsed = 0.0
			struck = false
		else:
			state_machine.change_state("Chase")
