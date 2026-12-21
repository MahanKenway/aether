# فایل: player_parry_state.gd
# وضعیت پری رهبر: ایستادن کوتاه با پنجره دفع در ابتدایش.
extends State

const DURATION: float = 0.25

var elapsed: float = 0.0

func enter() -> void:
	elapsed = 0.0
	var player := state_machine.get_parent() as PlayerController
	if player != null:
		if not player.can_parry():
			state_machine.change_state("Move" if player.input_dir != Vector2.ZERO else "Idle")
			return
		player.begin_parry()
		AetherWorld.report_parry(player)

func physics_process(delta: float) -> void:
	var player := state_machine.get_parent() as PlayerController
	if player == null:
		return
	elapsed += delta
	if player.camera_mode == "side_scroll":
		# پری در هوا هم سقوط دارد؛ گرانش را کنترلر اعمال کرده، اینجا فقط می‌خوانیم
		player.velocity = Vector2(0.0, player._side_scroll_velocity_y)
	else:
		player.velocity = Vector2.ZERO
	player.move_and_slide()
	if elapsed >= DURATION:
		if player.input_dir != Vector2.ZERO:
			state_machine.change_state("Move")
		else:
			state_machine.change_state("Idle")
