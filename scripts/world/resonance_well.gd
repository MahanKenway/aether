# فایل: resonance_well.gd
# چاه رزونانس (FR-010 — specs/001-steam-shaft): منبع درون‌صحنه‌ی رزونانس
# برای انصاف گپ بوست. نزدیک‌شدن → شارژ کامل یک‌باره در هر ورود به صحنه.
class_name ResonanceWell
extends Area2D

const SHARD_TEX := "res://assets/game/fx/fire.png"
const REFILL_COOLDOWN_SEC := 15.0   # FR-010: مرگ بعد از مصرف → برگرد، دوباره شارژ کن

var _cooldown: float = 0.0
var _player_inside: bool = false
var _pulse_t: float = 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	add_to_group("resonance_wells")
	z_index = 2
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 44.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body)
	body_exited.connect(_on_body_out)
	# هاله‌ی دنباله‌دار: دور کریستال پالس ملایم — از دور دیده می‌شود (جذب چشم F2)
	var halo := Polygon2D.new()
	halo.name = "Halo"
	halo.color = Color(0.35, 0.95, 1.0, 0.28)
	halo.polygon = PackedVector2Array([0, -30, 22, 0, 0, 30, -22, 0])
	add_child(halo)
	var visual := Polygon2D.new()
	visual.color = Color(0.35, 0.95, 1.0, 0.85)
	visual.polygon = PackedVector2Array([0, -16, 12, 0, 0, 16, -12, 0])
	visual.name = "Visual"
	add_child(visual)
	var label := Label.new()
	label.text = "Aether Well"
	label.position = Vector2(-30, -52)
	add_child(label)
	var hint := Label.new()
	hint.text = "walk close to refill"
	hint.position = Vector2(-44, -36)
	hint.modulate = Color(1, 1, 1, 0.75)
	add_child(hint)

func _process(delta: float) -> void:
	# پالس دنباله‌دار: هاله بزرگ/کوچک می‌شود؛ خاموشی = کول‌داون شارژ
	_pulse_t += delta
	var halo := get_node_or_null("Halo") as Polygon2D
	if halo == null:
		return
	if _cooldown > 0.0:
		halo.modulate.a = 0.15
		return
	var pulse := 0.5 + 0.5 * sin(_pulse_t * 3.2)
	halo.scale = Vector2.ONE * (1.0 + pulse * 0.25)
	halo.modulate.a = 0.22 + pulse * 0.25

func _on_body(body: Node) -> void:
	if body is PlayerController:
		_player_inside = true

func _on_body_out(body: Node) -> void:
	if body is PlayerController:
		_player_inside = false

func _physics_process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown -= delta
		if _cooldown <= 0.0:
			var visual := get_node_or_null("Visual") as Polygon2D
			if visual != null:
				visual.modulate = Color.WHITE
	if _cooldown > 0.0 or not _player_inside:
		return
	var leader := get_tree().get_first_node_in_group("leader") as PlayerController
	if leader == null or leader.runtime == null or leader.runtime.resonance == null:
		return
	leader.runtime.resonance.add(100)
	EventBus.resonance_changed.emit(
		leader.runtime.resonance.value, leader.runtime.resonance.max_value)
	_cooldown = REFILL_COOLDOWN_SEC
	AudioManager.play_synth("levelup")
	var visual := get_node_or_null("Visual") as Polygon2D
	if visual != null:
		visual.modulate = Color(0.6, 0.6, 0.7, 0.4)
	print("[Shaft] Resonance well refilled the leader (FR-010).")
