# فایل: companion_follow_state.gd
# وضعیت دنبال کردن رهبر توسط همراه.
extends State

# --- AI Brain v1: فاصله نگه‌داشتن بر اساس فشار رهبر (opt-in) ---
## فشار بالا → جای امن‌تر عقب‌تر؛ فشار صفر → چسبیده به اسلات فرمیشن
func _offset(companion: CompanionController) -> Vector2:
	if companion.ai_brain == null:
		return companion.follow_offset
	var leader := companion.get_leader()
	if leader == null or not ("runtime" in leader) or leader.get("runtime") == null:
		return companion.follow_offset
	var rt: Variant = leader.get("runtime")
	var ratio := float(rt.current_pressure) / float(maxi(1, rt.max_pressure))
	# زیر ۳۰٪ فشار: پایه؛ بالای ۷۰٪: تا ۴۰px عقب‌تر (خطر انفجار اورهیت)
	var back := clampf((ratio - 0.3) / 0.4, 0.0, 1.0) * 40.0
	return companion.follow_offset + Vector2(0, back)

func physics_process(_delta: float) -> void:
	var companion := state_machine.get_parent() as CompanionController
	if companion == null or not companion.is_alive():
		return
	# ساید-اسکرول: حرکت را hover معلقِ کنترلر انجام می‌دهد؛ AI زمینی اینجا خاموش است
	var leader := companion.get_leader()
	if leader != null and "camera_mode" in leader and leader.get("camera_mode") == "side_scroll":
		companion.velocity = Vector2.ZERO
		return
	var enemy := companion.nearest_enemy(companion.aggro_range)
	var reach := 55.0
	if companion.character_data != null:
		reach = companion.character_data.light_attack_range
	# درگیری: اگر دشمن نزدیک رهبر است، تعقیبش کن (نه قدم‌زدن بی‌هدف)
	if enemy != null:
		if companion.aether_idle != null:
			companion.aether_idle.reset()
		var d_enemy := companion.global_position.distance_to(enemy.global_position)
		var leashed := true
		if leader != null:
			leashed = enemy.global_position.distance_to(leader.global_position) <= companion.aggro_range * 1.5
		if d_enemy <= reach:
			state_machine.change_state("Attack")
			return
		if leashed:
			_chase(companion, enemy.global_position)
			return
	if leader == null:
		companion.velocity = Vector2.ZERO
		companion.move_and_slide()
		return
	if companion.aether_idle != null:
		var speed := companion.character_data.move_speed if companion.character_data != null else 190.0
		companion.aether_idle.follow(leader, speed)
		return
	var goal: Vector2 = leader.global_position + _offset(companion)
	var to_goal: Vector2 = goal - companion.global_position
	if to_goal.length() > 14.0:
		var speed := 190.0
		if companion.character_data != null:
			speed = companion.character_data.move_speed
		companion.velocity = to_goal.normalized() * speed
		companion.facing_direction = to_goal.normalized()
	else:
		companion.velocity = Vector2.ZERO
		# در سکون هم‌جهت با رهبر بایستد (انسجام تیم و واکنش بصری)
		if leader != null and "facing_direction" in leader:
			companion.facing_direction = leader.get("facing_direction")
	companion.move_and_slide()

# حرکت به سمت هدف با سرعت همراه
func _chase(companion: CompanionController, target: Vector2) -> void:
	var to: Vector2 = target - companion.global_position
	if to.length() < 4.0:
		companion.velocity = Vector2.ZERO
	else:
		var speed := 190.0
		if companion.character_data != null:
			speed = companion.character_data.move_speed
		companion.velocity = to.normalized() * speed
		companion.facing_direction = to.normalized()
	companion.move_and_slide()
