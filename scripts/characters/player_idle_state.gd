# فایل: player_idle_state.gd
# وضعیت ایستادن رهبر.
extends State

func enter() -> void:
	var player := state_machine.get_parent() as PlayerController
	if player != null:
		player.velocity = Vector2.ZERO

func physics_process(_delta: float) -> void:
	var player := state_machine.get_parent() as PlayerController
	if player == null:
		return
	if player.input_dir != Vector2.ZERO:
		state_machine.change_state("Move")
		return
	_consume_actions(player)
	if player.camera_mode == "side_scroll":
		# ساید-اسکرول: گرانش/سقوط باید در سکون هم کار کند (روی سکو = vy صفر از _apply_gravity)
		player.velocity = Vector2(0.0, player._side_scroll_velocity_y)
	else:
		player.velocity = Vector2.ZERO
	player.move_and_slide()

func _consume_actions(player: PlayerController) -> void:
	if player.want_dash and player.can_dash():
		state_machine.change_state("Dash")
	elif player.want_light:
		player.want_light = false
		state_machine.change_state("LightAttack")
	elif player.want_heavy:
		state_machine.change_state("HeavyAttack")
	elif player.want_parry and player.can_parry():
		state_machine.change_state("Parry")
	else:
		player.want_dash = false
		player.want_heavy = false
		player.want_parry = false
