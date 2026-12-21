# فایل: enemy_chase_state.gd
# وضعیت تعقیب دشمن: حرکت به سمت نزدیک‌ترین هدف + فاصله از هم‌نوعان.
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
	if enemy.target == null or enemy.enemy_data == null:
		state_machine.change_state("Idle")
		return
	if not AetherWorld.fight_active:
		AetherWorld.begin_fight()
	var to_target: Vector2 = enemy.target.global_position - enemy.global_position
	var dist := to_target.length()
	if dist > enemy.enemy_data.detect_range * 1.5:
		state_machine.change_state("Idle")
		return
	# اول transition: استagger نباید حمله را برای همیشه قفل کند
	if enemy.enemy_data.is_ranged:
		if dist <= enemy.enemy_data.attack_range + 60.0 and enemy.attack_cooldown_timer <= 0.0:
			state_machine.change_state("Attack")
			return
	elif dist <= enemy.enemy_data.attack_range:
		state_machine.change_state("Attack")
		return
	# یورش در فاصله میانی
	if enemy.enemy_data.has_lunge and dist > enemy.enemy_data.attack_range + 10.0 and dist < 230.0:
		if enemy.try_lunge():
			return
	if enemy.knockback_timer > 0.0:
		enemy.knockback_timer -= _delta
		enemy.velocity = enemy.knockback
		enemy.knockback = enemy.knockback.move_toward(Vector2.ZERO, 1400.0 * _delta)
		enemy.move_and_slide()
		return
	if enemy.enemy_data.is_ranged:
		_ranged_move(enemy, to_target, dist)
		return
	var push := _separation(enemy)
	var direction: Vector2 = (to_target.normalized() + push).normalized()
	enemy.velocity = direction * enemy.enemy_data.move_speed
	enemy.move_and_slide()

# رفتار دوربرد: حفظ فاصله مطلوب، عقب‌نشینی اگر نزدیک شود
# (ورود به Attack بالاتر انجام می‌شود تا استagger قفلش نکند)
func _ranged_move(enemy: EnemyController, to_target: Vector2, dist: float) -> void:
	var data := enemy.enemy_data
	var move_dir := Vector2.ZERO
	if dist > data.preferred_range + 40.0:
		move_dir = to_target.normalized()
	elif dist < data.preferred_range - 60.0:
		move_dir = -to_target.normalized()
	if move_dir != Vector2.ZERO:
		var push := _separation(enemy)
		enemy.velocity = (move_dir + push * 0.5).normalized() * data.move_speed
	else:
		enemy.velocity = Vector2.ZERO
	enemy.move_and_slide()

# فاصله گرفتن از دشمنان دیگر تا روی هم انباشته نشوند
func _separation(enemy: EnemyController) -> Vector2:
	var push := Vector2.ZERO
	for node in enemy.get_tree().get_nodes_in_group("enemies"):
		if node == enemy or not (node is EnemyController):
			continue
		var other := node as EnemyController
		if not other.is_alive():
			continue
		var offset: Vector2 = enemy.global_position - other.global_position
		var dist := offset.length()
		if dist > 0.01 and dist < 36.0:
			push += offset.normalized() * (1.0 - dist / 36.0)
	return push * 1.5
