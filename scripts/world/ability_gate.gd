# فایل: ability_gate.gd
# گیت مهارتی (فاز ۵ — SLICE_PLAN): دیوار فیزیکی که فقط با مهارتِ تعیین‌شده باز می‌شود.
# الگوی زنجیره: pickup مهارت (غرب) → گیت مهارتی → گیت رزونانس (شرق کرپت).
class_name AbilityGate
extends StaticBody2D

signal gate_opened

## شناسهٔ مهارت موردنیاز (id داخل SkillData)
@export var required_skill_id: String = "ghost_step"
## متن رُون روی دیوار
@export var rune_label: String = "sealed: needs a dash-step skill"

var _open: bool = false

@onready var _rune: Label = get_node_or_null("RuneLabel")

func _ready() -> void:
	add_to_group("ability_gates")
	# تزریق فیزیک از داخل — اسکریپت مستقل از بلاگفریزی tscn کار می‌کند
	var shape := CollisionShape2D.new()
	shape.name = "GateShape"
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(16, 432)
	shape.position = Vector2.ZERO
	add_child(shape)
	if _rune != null:
		_rune.text = rune_label
	_rune_flash()
	_open = SkillLoadout.is_unlocked_id(required_skill_id)
	if _open:
		_become_porous()
	else:
		# اگر بازیکن حین بازی مهارت را گرفت، گیت همان‌جا باز شود
		SkillLoadout.skill_unlocked.connect(_on_skill_unlocked)

func _exit_tree() -> void:
	if SkillLoadout.skill_unlocked.is_connected(_on_skill_unlocked):
		SkillLoadout.skill_unlocked.disconnect(_on_skill_unlocked)

func is_open() -> bool:
	return _open

func _on_skill_unlocked(_id: String) -> void:
	if _open:
		return
	if SkillLoadout.is_unlocked_id(required_skill_id):
		_open = true
		_become_porous()
		gate_opened.emit()

# دیوار «متخلخل» می‌شود: شکل برخورد جمع می‌شود (نود می‌ماند تا سیگنال/رُون زنده باشد)
func _become_porous() -> void:
	var shape := get_node_or_null("GateShape") as CollisionShape2D
	if shape != null:
		shape.set_deferred("disabled", true)
	if _rune != null:
		_rune.text = "✦ the wall remembers your step — pass"
		_rune.modulate = Color(0.5, 1.0, 0.9)

func _rune_flash() -> void:
	if _rune == null:
		return
	var tween := create_tween().set_loops()
	tween.tween_property(_rune, "modulate:a", 0.45, 0.9).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_rune, "modulate:a", 1.0, 0.9).set_trans(Tween.TRANS_SINE)
