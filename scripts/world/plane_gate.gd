# فایل: plane_gate.gd
# دروازه‌ی صفحه (فاز ۴ — specs/002-plane-gate): فعلِ ترنزیشنِ دی‌ژتیک.
# یک Area2D خودنقاش (قفس آسانسور یا هچ دیوار) که با ورودِ رهبر، فوری به
# صحنه‌ی مقصد می‌رود — فیدِ سریع ≤۰٫۳s و چرخش دوربین در مقصد (تشخیص تنبل پروفایل).
# قاعده: دروازه مبلم است — روی زمین می‌ایستد، هرگز شناور نیست.
class_name PlaneGate
extends Area2D

@export var target_scene: String = ""
@export var target_spawn: String = ""
@export var gate_name: String = "Gate"
# چرخش دوربین مقصد را تشخیص تنبلِ پروفایل انجام می‌دهد؛ این فلگ برای
# دروازه‌های آینده‌ای است که نباید مود دوربین را عوض کنند.
@export var flip_camera: bool = true
# "lift" → قفس آسانسور با کابل | "hatch" → دریچه‌ی فشار روی دیوار
@export var style: String = "lift"
# true → ورود به باند کافی نیست؛ ایست نزدیک + E لازم است (الگوی safe_point).
# برای گیت‌های مجاور مسیر اصلی الزامی است تا عبورِ تصادفی (پرش/راه‌رفتن) سفر آغاز نکند.
@export var require_interact: bool = false

var _used: bool = false

const BRASS := Color(0.72, 0.55, 0.25)
const BRASS_DARK := Color(0.45, 0.33, 0.13)
const STEAM_GLASS := Color(0.85, 0.88, 0.92, 0.22)
const LABEL_COLOR := Color(0.95, 0.9, 0.7)

func _ready() -> void:
	add_to_group("plane_gates")
	collision_layer = 0
	collision_mask = 1
	var shape := CollisionShape2D.new()
	shape.name = "Trigger"
	var circle := CircleShape2D.new()
	circle.radius = 24.0 if style == "lift" else 20.0
	shape.shape = circle
	add_child(shape)
	# حالت تعاملی: گیت خودش روی لایهٔ تعامل (۲) می‌نشیند تا پرتوی E بازیکن بگیردش —
	# تریگر تماسی (لایهٔ ۰) فقط برای گیت‌های دور از مسیر اصلی است
	if require_interact:
		collision_layer = 2
	_paint_prop()
	_add_label()
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if _used or require_interact:
		return
	if not body.is_in_group("leader"):
		return
	interact()

## فعل عبور: تماسی (پیش‌فرض) یا با E (require_interact — پرتو تعامل بازیکن)
func interact() -> void:
	if _used:
		return
	if target_scene.is_empty():
		return
	# لوپ: مقصد همین صحنه‌ی فعلی است → هیچ
	if target_scene == get_tree().current_scene.scene_file_path:
		return
	_used = true
	AudioManager.play_synth("door")
	print("[PlaneGate] ", gate_name, " -> ", target_scene)
	# مسیر سفر واحد: فقط فید سریع‌تر (FR-003)
	SceneManager.change_scene(target_scene, target_spawn, true)

# --- پراپ دی‌ژتیک (مبدأ نود = سطح زمین) ---

func _paint_prop() -> void:
	if style == "hatch":
		_paint_hatch()
	else:
		_paint_lift()

func _rect(p: Polygon2D, x: float, y: float, w: float, h: float, color: Color) -> void:
	p.color = color
	p.polygon = PackedVector2Array([
		Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h),
	])

# قفس آسانسور: پایه + قاب برنجی + شیشه‌ی بخار + کابل تا سقف چاه
func _paint_lift() -> void:
	var base := Polygon2D.new()
	_rect(base, -26, -4, 52, 4, BRASS_DARK)
	add_child(base)
	var glass := Polygon2D.new()
	_rect(glass, -15, -50, 30, 46, STEAM_GLASS)
	add_child(glass)
	for bar_x in [-22.0, 16.0]:
		var bar := Polygon2D.new()
		_rect(bar, bar_x, -56, 6, 56, BRASS)
		add_child(bar)
	var top := Polygon2D.new()
	_rect(top, -22, -56, 44, 6, BRASS)
	add_child(top)
	for bar_y in [-40.0, -22.0]:
		var cross := Polygon2D.new()
		_rect(cross, -16, bar_y, 32, 3, BRASS_DARK)
		add_child(cross)
	var cable := Line2D.new()
	cable.width = 3.0
	cable.default_color = BRASS_DARK
	cable.points = PackedVector2Array([Vector2(0, -54), Vector2(0, -96)])
	add_child(cable)

# دریچه‌ی فشار روی دیوار: قاب تیره + درِ برنجی + پیچ‌ها
func _paint_hatch() -> void:
	var frame := Polygon2D.new()
	_rect(frame, -14, -42, 28, 38, BRASS_DARK)
	add_child(frame)
	var door := Polygon2D.new()
	_rect(door, -10, -38, 20, 30, BRASS)
	add_child(door)
	for rivet in [Vector2(-12, -40), Vector2(10, -40), Vector2(-12, -10), Vector2(10, -10)]:
		var r := Polygon2D.new()
		_rect(r, rivet.x, rivet.y, 2, 2, STEAM_GLASS)
		add_child(r)

func _add_label() -> void:
	var label := Label.new()
	label.text = gate_name
	label.position = Vector2(-70, -96) if style == "lift" else Vector2(-70, -74)
	label.size = Vector2(140, 16)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", LABEL_COLOR)
	add_child(label)
