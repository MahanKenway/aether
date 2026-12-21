# فایل: player_hurt_state.gd
# وضعیت ضربه خوردن رهبر: سکته کوتاه با چشمک قرمز.
extends State

const DURATION: float = 0.25

var elapsed: float = 0.0

func enter() -> void:
	elapsed = 0.0
	var player := state_machine.get_parent() as PlayerController
	if player != null:
		var visual := player.get_node_or_null("Visual") as CanvasItem
		if visual != null:
			visual.modulate = Color(1.0, 0.3, 0.3)

func physics_process(delta: float) -> void:
	var player := state_machine.get_parent() as PlayerController
	if player == null:
		return
	elapsed += delta
	if player.camera_mode == "side_scroll":
		# ضربه در هوا نباید سقوط را بکُشد؛ گرانش را کنترلر اعمال کرده، استت فقط می‌خواند
		var kb := player.velocity.move_toward(Vector2.ZERO, 600.0 * delta)
		player.velocity = Vector2(kb.x, player._side_scroll_velocity_y)
	else:
		# کاهش تدریجی سرعت پس‌زدگی
		player.velocity = player.velocity.move_toward(Vector2.ZERO, 600.0 * delta)
	player.move_and_slide()
	if elapsed >= DURATION:
		var visual := player.get_node_or_null("Visual") as CanvasItem
		if visual != null:
			visual.modulate = Color(1, 1, 1)
		if player.input_dir != Vector2.ZERO:
			state_machine.change_state("Move")
		else:
			state_machine.change_state("Idle")
