# فایل: player_move_state.gd
# وضعیت حرکت رهبر.
extends State

func physics_process(_delta: float) -> void:
	var player := state_machine.get_parent() as PlayerController
	if player == null:
		return
	if player.want_dash and player.can_dash():
		state_machine.change_state("Dash")
		return
	if player.want_light:
		player.want_light = false
		state_machine.change_state("LightAttack")
		return
	if player.want_heavy:
		state_machine.change_state("HeavyAttack")
		return
	if player.want_parry and player.can_parry():
		state_machine.change_state("Parry")
		return
	player.want_dash = false
	player.want_heavy = false
	player.want_parry = false
	if player.input_dir == Vector2.ZERO:
		state_machine.change_state("Idle")
		return
	var speed := 180.0
	if player.character_data != null:
		speed = player.character_data.move_speed
	if player.camera_mode == "side_scroll":
		# ساید-اسکرول: فقط افقی را از ورودی بگیر؛ عمودی دستِ گرانش/پرش است
		player.velocity = Vector2(player.input_dir.x * speed, player._side_scroll_velocity_y)
	else:
		player.velocity = player.input_dir * speed
	player.move_and_slide()
