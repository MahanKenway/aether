# فایل: companion_attack_state.gd
# وضعیت حمله خودکار همراه به نزدیک‌ترین دشمن.
extends State

func physics_process(_delta: float) -> void:
	var companion := state_machine.get_parent() as CompanionController
	if companion == null or not companion.is_alive():
		return
	var reach := 75.0
	if companion.character_data != null:
		reach = companion.character_data.light_attack_range + 20.0
	var enemy := companion.nearest_enemy(reach)
	if enemy == null:
		# دشمن از دسترس خارج شد ولی هنوز نزدیک است: تعقیب کن، نه بازگشت به Follow
		var chased := companion.nearest_enemy(companion.aggro_range)
		var leader := companion.get_leader()
		if chased != null and (leader == null or chased.global_position.distance_to(leader.global_position) <= companion.aggro_range * 1.5):
			var to: Vector2 = chased.global_position - companion.global_position
			if to.length() > 4.0:
				var speed := 190.0
				if companion.character_data != null:
					speed = companion.character_data.move_speed
				companion.velocity = to.normalized() * speed
				companion.facing_direction = to.normalized()
			else:
				companion.velocity = Vector2.ZERO
			companion.move_and_slide()
			return
		state_machine.change_state("Follow")
		return
	# بین ضربه‌ها: اگر هدف از برد خارج شد تعقیب کن، وگرنه موضع را حفظ کن
	var to_enemy: Vector2 = enemy.global_position - companion.global_position
	var in_reach := to_enemy.length() <= reach
	if not in_reach and to_enemy.length() > 4.0:
		var speed := 190.0
		if companion.character_data != null:
			speed = companion.character_data.move_speed
		companion.velocity = to_enemy.normalized() * speed
		companion.facing_direction = to_enemy.normalized()
	else:
		companion.velocity = Vector2.ZERO
	companion.move_and_slide()
	if companion.attack_cooldown_timer <= 0.0 and in_reach:
		companion.strike(enemy)
