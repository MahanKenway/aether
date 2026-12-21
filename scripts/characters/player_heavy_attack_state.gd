# فایل: player_heavy_attack_state.gd
# وضعیت حمله سنگین رهبر: ضربه کند و قوی که فشار مصرف می‌کند.
extends State

var elapsed: float = 0.0
var struck: bool = false
var paid: bool = false

func _timings(player: PlayerController) -> Vector2:
	if player.heavy_attack != null:
		return Vector2(player.heavy_attack.duration_sec, player.heavy_attack.strike_at_sec)
	return Vector2(0.5, 0.3)

func enter() -> void:
	elapsed = 0.0
	struck = false
	paid = false
	var player := state_machine.get_parent() as PlayerController
	if player != null:
		paid = player.begin_heavy_attack()
		if not paid:
			if player.input_dir != Vector2.ZERO:
				state_machine.change_state("Move")
			else:
				state_machine.change_state("Idle")

func physics_process(delta: float) -> void:
	var player := state_machine.get_parent() as PlayerController
	if player == null:
		return
	if not paid:
		return
	var timing := _timings(player)
	elapsed += delta
	if player.camera_mode == "side_scroll":
		player.velocity = Vector2(move_toward(player.velocity.x, 0.0, 1000.0 * delta), player._side_scroll_velocity_y)
	else:
		player.velocity = player.velocity.move_toward(Vector2.ZERO, 1000.0 * delta)
	player.move_and_slide()
	if not struck and elapsed >= timing.y:
		struck = true
		player.strike_heavy()
	if elapsed >= timing.x:
		if player.input_dir != Vector2.ZERO:
			state_machine.change_state("Move")
		else:
			state_machine.change_state("Idle")
