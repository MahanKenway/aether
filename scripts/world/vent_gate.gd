# فایل: vent_gate.gd
# گیت بخار (فاز ۵ — SLICE_PLAN: «Vent-gated hot room → Resonance gate»).
# دیوار بخارِ زنده: فیلتر زمینِ خوانا (F1-قاعدهٔ ۲) — هشدار می‌دهد که فشار باید تخلیه شود.
# بازشدن فقط از مسیر واقعی Vent: EventBus.vent_used (منتشرشده از _vent_overheat).
class_name VentGate
extends StaticBody2D

signal gate_opened

@export var warning_text: String = "scalding vapor seals the way — release the pressure (F)"

var _open := false
var _cd := 0.0

@onready var _warn: Label = get_node_or_null("WarnLabel")

func _ready() -> void:
	add_to_group("vent_gates")
	# فیزیک تزریقی — مستقل از بلاگفریزی tscn
	var shape := CollisionShape2D.new()
	shape.name = "GateShape"
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(16, 432)
	add_child(shape)
	if _warn != null:
		_warn.text = warning_text
	_pulse()
	EventBus.vent_used.connect(_on_vent)

func _exit_tree() -> void:
	if EventBus.vent_used.is_connected(_on_vent):
		EventBus.vent_used.disconnect(_on_vent)

func _process(delta: float) -> void:
	if _cd > 0.0:
		_cd -= delta

func is_open() -> bool:
	return _open

func _on_vent(_id: String) -> void:
	if _open:
		return
	_open = true
	_vapor_release()

# دیوار بخار «رها می‌شود»: شکل برخورد جمع می‌شود (نود زنده می‌ماند تا بخار/سیگنال کار کند)
func _vapor_release() -> void:
	var shape := get_node_or_null("GateShape") as CollisionShape2D
	if shape != null:
		shape.set_deferred("disabled", true)
	if _warn != null:
		_warn.text = "✦ the vapor thins where you vented — pass"
		_warn.modulate = Color(0.7, 1.0, 0.95)
	AudioManager.play_sfx("res://audio/sfx/burst.ogg")
	gate_opened.emit()

func _pulse() -> void:
	if _warn == null:
		return
	var tween := create_tween().set_loops()
	tween.tween_property(_warn, "modulate:a", 0.5, 1.0).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_warn, "modulate:a", 1.0, 1.0).set_trans(Tween.TRANS_SINE)
