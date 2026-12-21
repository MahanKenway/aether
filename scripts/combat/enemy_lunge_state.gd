# فایل: enemy_lunge_state.gd
# وضعیت یورش دشمن: جهش سریع در جهت قفل‌شده با آسیب تماسی.
extends State

const LUNGE_TIME: float = 0.28

var elapsed: float = 0.0
var struck: bool = false

func enter() -> void:
	elapsed = 0.0
	struck = false

func physics_process(delta: float) -> void:
	var enemy := state_machine.get_parent() as EnemyController
	if enemy == null or not enemy.is_alive() or enemy.enemy_data == null:
		return
	if enemy.aether_brain != null:
		return
	if enemy.is_staggered():
		enemy.velocity = enemy.velocity.move_toward(Vector2.ZERO, 1400.0 * delta)
		enemy.move_and_slide()
		return
	elapsed += delta
	enemy.velocity = enemy.lunge_direction * enemy.enemy_data.lunge_speed
	enemy.move_and_slide()
	if not struck and enemy.target != null:
		if enemy.global_position.distance_to(enemy.target.global_position) <= 30.0:
			struck = true
			enemy.deal_strike()
	if elapsed >= LUNGE_TIME:
		state_machine.change_state("Chase")
