# فایل: heat_zone.gd
# ناحیهٔ گرمای مرده (فاز ۵ — SLICE_PLAN: «Vent-gated hot room»).
# فیلتر زمینِ خوانا: بازیکنی که در ناحیه می‌ماند، از مسیر واقعی نبرد (add_pressure)
# فشار می‌گیرد؛ اگر اورهیت کند خودش آسیب می‌بیند (بدون آسیب مستقیم از این ناحیه).
class_name HeatZone
extends Area2D

## فشار بر ثانیه در داخل ناحیه (Q=100 ⇒ ~0.83s تا اورهیت)
@export var pressure_per_sec: float = 120.0

var _inside := {}

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1   # فقط بدن بازیکن/دشمن‌های لایهٔ ۱
	monitoring = true
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _physics_process(delta: float) -> void:
	for n in _inside.keys():
		if not is_instance_valid(n) or not n.has_method("get_runtime"):
			continue
		# فقط رهبر: وایسپ روح است و اگر در گرما بمیرد، گیت رزونانس (بورست زندهٔ همراه) قفل می‌شود
		if not n.is_in_group("leader"):
			continue
		var rt = n.call("get_runtime")
		if rt == null or not rt.is_alive():
			continue
		# همان مسیر واقعی فشار در نبرد (add_pressure ⇒ overheat_armed خودکار؛
		# دشمن‌های بدون مخزن فشار (max_pressure=0) خودکار مستثنا می‌شوند)
		var amt := int(ceil(pressure_per_sec * delta))
		if amt > 0:
			rt.add_pressure(amt)

func _on_body_entered(b: Node) -> void:
	if b.has_method("get_runtime") and b.is_in_group("leader"):
		_inside[b] = true

func _on_body_exited(b: Node) -> void:
	_inside.erase(b)
