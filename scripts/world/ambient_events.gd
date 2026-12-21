# فایل: ambient_events.gd
# رویدادهای محیطی سبک: گاری عبوری صوتی/بصری — بدون تأثیر گیم‌پلی.
extends Node2D

const MinSec := 30.0
const MaxSec := 90.0

var _timer: float = 45.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	_timer = _rng.randf_range(MinSec, MaxSec)

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = _rng.randf_range(MinSec, MaxSec)
	_spawn_cart()

func _spawn_cart() -> void:
	var player := get_tree().get_first_node_in_group("leader") as Node2D
	if player == null:
		return
	var cart := Sprite2D.new()
	cart.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tex: Texture2D = load("res://assets/game/tiles/brasswater/Brasswater/assets/props/cargo_cart.png")
	if tex != null:
		cart.texture = tex
		cart.scale = Vector2(1.5, 1.5)
	var y: float = player.global_position.y + _rng.randf_range(-80, 80)
	var from_left: bool = _rng.randf() < 0.5
	var x0: float = player.global_position.x - 420.0
	var x1: float = player.global_position.x + 420.0
	if not from_left:
		var t := x0
		x0 = x1
		x1 = t
	cart.global_position = Vector2(x0, y)
	get_parent().add_child(cart)
	var tween := create_tween()
	tween.tween_property(cart, "global_position:x", x1, 4.5).set_trans(Tween.TRANS_LINEAR)
	tween.tween_callback(cart.queue_free)
	AudioManager.play_synth("door")
	# دود سبک
	var smoke := Sprite2D.new()
	smoke.texture = load("res://assets/game/tiles/brasswater/Brasswater/assets/animations/steam_sheet.png")
	smoke.region_enabled = true
	smoke.region_rect = Rect2(0, 0, 32, 32)
	smoke.global_position = cart.global_position + Vector2(-20, -10)
	get_parent().add_child(smoke)
	var st := create_tween()
	st.tween_property(smoke, "modulate:a", 0.0, 1.2)
	st.tween_callback(smoke.queue_free)
