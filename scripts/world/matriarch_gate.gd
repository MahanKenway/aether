# فایل: matriarch_gate.gd
# گیت رزونانس همراه (فاز ۵ — SLICE_PLAN): پیشروی شرقِ کرپت فقط با انفجار رزونانس
# باز می‌شود — همان مکانیزم جنگی قهرمان+وایسپ، این‌بار به‌عنوان کلید جهان.
# الگوی HK: ابزار جنگی وقتی به ابزار عبور تبدیل می‌شود، خودش را معرفی می‌کند.
class_name MatriarchGate
extends StaticBody2D

signal gate_opened

@export var hint_text: String = "the seal drinks resonance — stand close with your wisp and burst"

var _open: bool = false
var _cooldown := 0.0

@onready var _hint: Label = get_node_or_null("HintLabel")

func _ready() -> void:
	add_to_group("matriarch_gates")
	# تزریق فیزیک از داخل — اسکریپت مستقل از بلاگفریزی tscn کار می‌کند
	var shape := CollisionShape2D.new()
	shape.name = "GateShape"
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(16, 432)
	shape.position = Vector2.ZERO
	add_child(shape)
	if _hint != null:
		_hint.text = hint_text
		_pulse()
	EventBus.resonance_burst_used.connect(_on_burst)

func _exit_tree() -> void:
	if EventBus.resonance_burst_used.is_connected(_on_burst):
		EventBus.resonance_burst_used.disconnect(_on_burst)

func _process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown -= delta

func is_open() -> bool:
	return _open

# انفجار رزونانس هرجا زده شود گیت را باز می‌کند (قرارداد فاز ۵؛ فرمول: نزدیکی به گیت)
func _on_burst(leader_id: String, companion_id: String) -> void:
	if _open:
		return
	var leader := get_tree().get_first_node_in_group("leader") as Node2D
	if leader == null:
		return
	# combatant_id روی runtime زندگی می‌کند، نه روی نود
	if leader.has_method("get_runtime"):
		var rt = leader.call("get_runtime")
		if rt != null and str(rt.get("combatant_id")) != leader_id:
			return
	if global_position.distance_to(leader.global_position) > 96.0:
		# دور از گیت: یک راهنما که این ابزار کلیدِ اینجا هم هست
		if _hint != null and _cooldown <= 0.0:
			_cooldown = 4.0
			_hint.text = "the seal stirs at your burst... come closer"
		return
	_open = true
	_shatter()

func _shatter() -> void:
	var shape := get_node_or_null("GateShape") as CollisionShape2D
	if shape != null:
		shape.set_deferred("disabled", true)
	if _hint != null:
		_hint.text = "✦ the seal shatters — the deep hall opens"
		_hint.modulate = Color(0.5, 1.0, 0.9)
	AudioManager.play_sfx("res://audio/sfx/burst.ogg")
	gate_opened.emit()

func _pulse() -> void:
	if _hint == null:
		return
	var tween := create_tween().set_loops()
	tween.tween_property(_hint, "modulate:a", 0.5, 1.1).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_hint, "modulate:a", 1.0, 1.1).set_trans(Tween.TRANS_SINE)
