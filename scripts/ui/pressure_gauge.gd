# فایل: pressure_gauge.gd
# گیج فشار/رزونانس — قلب یک‌گیجی طراحی (GAMEPLAY_GOAL).
# گوش می‌دهد به EventBus.pressure_changed و resonance_changed که در کل combat stack
# از قبل emit می‌شوند. استایل: چوب + برنج + شیشه (هم‌خانواده با استیم‌UI).
# بدون هیچ تصویری — همه با draw (کریستال‌کلیر در رزولوشن‌های مختلف).
extends Control

# استایل
const WOOD_DARK := Color(0.24, 0.15, 0.09)
const WOOD_LIGHT := Color(0.45, 0.3, 0.16)
const BRASS := Color(0.72, 0.55, 0.25)
const BRASS_LIT := Color(0.9, 0.74, 0.4)
const GLASS := Color(0.75, 0.82, 0.85, 0.25)
const P_COOL := Color(0.35, 0.62, 0.72)   # فشار آرام: آبی‌فیروزه‌ای
const P_WARM := Color(0.85, 0.45, 0.2)    # فشار داغ: نارنجی مسی
const P_OVER := Color(0.92, 0.2, 0.15)    # داغی: قرمز چراغ
const R_TEAL := Color(0.31, 0.84, 0.78)   # رزونانس: اتر فیروزه‌ای

var pressure_frac: float = 0.0
var resonance_frac: float = 0.0
var overheat: bool = false
var _pulse: float = 0.0
var _leader_id: String = ""

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# گوشه‌ی بالا-راست (چپ جای پنل اطلاعات HUD است)
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	anchor_left = 1.0
	anchor_right = 1.0
	offset_left = -244.0
	offset_right = -16.0
	offset_top = 16.0
	offset_bottom = 80.0
	custom_minimum_size = Vector2(228, 64)
	size = Vector2(228, 64)
	EventBus.pressure_changed.connect(_on_pressure)
	EventBus.resonance_changed.connect(_on_resonance)

func _on_pressure(combatant_id: String, value: int, max_value: int) -> void:
	# فقط فشار رهبر را نشان بده (دشمن‌ها هم emit می‌کنند)
	if _leader_id.is_empty():
		var leader := get_tree().get_first_node_in_group("leader")
		if leader != null and "runtime" in leader and leader.get("runtime") != null:
			_leader_id = str(leader.get("runtime").combatant_id)
	if not _leader_id.is_empty() and combatant_id != _leader_id:
		return
	pressure_frac = float(value) / float(maxi(1, max_value))
	overheat = value >= max_value and max_value > 0
	queue_redraw()

func _on_resonance(value: int, max_value: int) -> void:
	resonance_frac = float(value) / float(maxi(1, max_value))
	queue_redraw()

func _process(delta: float) -> void:
	_pulse += delta * (6.0 if overheat else 2.0)
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	# --- بدنه چوبی ---
	draw_rect(Rect2(0, 0, w, h), WOOD_DARK)
	draw_rect(Rect2(2, 2, w - 4, h - 4), WOOD_LIGHT)
	# رگه‌های چوب
	for i in range(3):
		var yy := 8.0 + float(i) * (h - 16.0) * 0.5
		draw_line(Vector2(6, yy), Vector2(w - 6, yy), WOOD_DARK.lerp(WOOD_LIGHT, 0.3), 1.0)
	# قاب برنجی
	draw_rect(Rect2(0, 0, w, h), BRASS, false, 3.0)
	# پیچ‌های برنجی چهار گوشه
	for corner in [Vector2(7, 7), Vector2(w - 7, 7), Vector2(7, h - 7), Vector2(w - 7, h - 7)]:
		draw_circle(corner, 3.0, BRASS_LIT)
	# --- نیمه بالا: گیج فشار (سنجاق‌سوزی نیم‌دایره‌ای) ---
	# پس‌زمینه سنجاق
	var cx := w * 0.30
	var cy := h * 0.52
	var radius := h * 0.34
	draw_circle(Vector2(cx, cy), radius + 4.0, WOOD_DARK)
	# کمان فشار: از -۱۸۰° تا ۰°
	var arc_center := Vector2(cx, cy)
	var sweep := pressure_frac * PI
	var col := P_COOL.lerp(P_WARM, pressure_frac)
	if overheat:
		col = P_OVER.lerp(Color(1, 0.6, 0.1), 0.5 + 0.5 * sin(_pulse))
	var steps := 24
	for i in range(steps):
		var a0 := -PI + sweep * float(i) / float(steps)
		var a1 := -PI + sweep * float(i + 1) / float(steps)
		draw_line(arc_center + Vector2(cos(a0), sin(a0)) * radius,
			arc_center + Vector2(cos(a1), sin(a1)) * radius, col, 5.0)
	# سوزن
	var needle := -PI + sweep
	draw_line(arc_center, arc_center + Vector2(cos(needle), sin(needle)) * (radius - 3.0), Color(0.95, 0.92, 0.85), 2.0)
	draw_circle(arc_center, 3.5, BRASS_LIT)
	# هشدار داغی
	if overheat:
		var blink := 0.5 + 0.5 * sin(_pulse * 2.0)
		draw_circle(Vector2(cx + radius + 12.0, cy - radius * 0.6), 4.0 + blink * 2.0, Color(1, 0.25, 0.1, 0.5 + blink * 0.5))
	# --- نیمه پایین: نوار رزونانس (اتر فیروزه‌ای) ---
	var bar_x := w * 0.46
	var bar_w := w * 0.48
	var bar_y := h * 0.62
	draw_rect(Rect2(bar_x, bar_y, bar_w, 12), WOOD_DARK)
	var fill := bar_w * resonance_frac
	var glow := 0.75 + 0.25 * sin(_pulse)
	draw_rect(Rect2(bar_x + 2, bar_y + 2, maxf(0.0, fill - 4.0), 8), Color(R_TEAL.r * glow, R_TEAL.g * glow, R_TEAL.b * glow))
	# درخشش سر نوار
	if resonance_frac > 0.01:
		draw_circle(Vector2(bar_x + 2 + fill - 4.0, bar_y + 6), 3.0, Color(1, 1, 1, 0.5))
	# برچسب‌ها حک‌شده
	var f := get_theme_default_font()
	if f != null:
		draw_string(f, Vector2(cx - radius, 12), "PRESSURE", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, BRASS)
		draw_string(f, Vector2(bar_x, bar_y - 4), "RESONANCE", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, BRASS)
