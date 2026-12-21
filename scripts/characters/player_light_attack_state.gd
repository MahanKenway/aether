# فایل: player_light_attack_state.gd
# وضعیت حمله سبک: بعد از اصابت قابل کنسل به ضربه بعدی (اسپم/combo).
extends State

var elapsed: float = 0.0
var struck: bool = false

# پنجره کنسل: بعد از strike + این مقدار می‌توانی دوباره light بزنی
const CANCEL_AFTER_STRIKE := 0.05
# حداقل فاصله بین دو ضربه پشت‌سرهم
const MIN_SWING_GAP := 0.12

func enter() -> void:
	elapsed = 0.0
	struck = false
	var player := state_machine.get_parent() as PlayerController
	if player != null:
		player.begin_light_attack()

func _timings(player: PlayerController) -> Vector2:
	if player.light_attack != null:
		return Vector2(player.light_attack.duration_sec, player.light_attack.strike_at_sec)
	return Vector2(0.28, 0.12)

func physics_process(delta: float) -> void:
	var player := state_machine.get_parent() as PlayerController
	if player == null:
		return
	var timing := _timings(player)
	elapsed += delta
	if player.camera_mode == "side_scroll":
		# ضربه در هوا: جهش افقی میرا می‌شود اما سقوط می‌ماند (خواندن از کنترلر)
		player.velocity = Vector2(move_toward(player.velocity.x, 0.0, 1400.0 * delta), player._side_scroll_velocity_y)
	else:
		player.velocity = player.velocity.move_toward(Vector2.ZERO, 1400.0 * delta)
	player.move_and_slide()
	if not struck and elapsed >= timing.y:
		struck = true
		player.strike_light()
	# کنسل به ضربه بعدی بعد از اصابت (اسپم لایت)
	if struck and player.want_light and elapsed >= timing.y + CANCEL_AFTER_STRIKE and elapsed >= MIN_SWING_GAP:
		state_machine.change_state_ex("LightAttack", true)
		return
	if elapsed >= timing.x:
		# اگر ورودی light در بافر مانده، همین الان زنجیره کن
		if player.want_light:
			state_machine.change_state_ex("LightAttack", true)
			return
		if player.input_dir != Vector2.ZERO:
			state_machine.change_state("Move")
		else:
			state_machine.change_state("Idle")
