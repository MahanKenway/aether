# فایل: player_dash_state.gd
# وضعیت دش رهبر: حرکت سریع کوتاه با مصونیت.
extends State

const DASH_TIME: float = 0.18

var elapsed: float = 0.0
var trail_timer: float = 0.0

func enter() -> void:
	elapsed = 0.0
	trail_timer = 0.0
	var player := state_machine.get_parent() as PlayerController
	if player != null:
		player.begin_dash()
		AetherWorld.report_dodge(player)
		var visual := player.get_node_or_null("Visual") as CanvasItem
		if visual != null:
			visual.modulate = Color(1.0, 0.9, 0.4)

func physics_process(delta: float) -> void:
	var player := state_machine.get_parent() as PlayerController
	if player == null:
		return
	elapsed += delta
	trail_timer += delta
	if trail_timer >= 0.045:
		trail_timer = 0.0
		player.spawn_afterimage()
		player.spawn_sparks(player.global_position, Color(0.7, 0.7, 0.75, 0.7), 2, 70.0)
	# دش هوایی: سقوطِ نرم (الهام Celeste) — گرانشِ اصلی دستِ کنترلر است؛
	# اینجا فقط حین دش سقوط را نرم می‌کنیم تا دش افقی خوانا بماند
	if player.camera_mode == "side_scroll" and not player.is_on_floor():
		player._side_scroll_velocity_y = minf(player._side_scroll_velocity_y, 380.0)  # سقف سقوط حین دش
	player.velocity = Vector2(player.dash_direction.x * player.dash_speed(), player._side_scroll_velocity_y)
	player.move_and_slide()
	if elapsed >= DASH_TIME:
		var visual := player.get_node_or_null("Visual") as CanvasItem
		if visual != null:
			visual.modulate = Color(1, 1, 1)
		if player.input_dir != Vector2.ZERO:
			state_machine.change_state("Move")
		else:
			state_machine.change_state("Idle")
