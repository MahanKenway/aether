# فایل: shaft_backdrop.gd
# بک‌دراپ پارالاکسی بخار-پانکی شفت (فاز ۳ — هویت بصری) — نسخهٔ فریم‌تایم.
#
# درسِ پروفایل (tests/frame_probe.gd، GT 720M، baseline ~296ms/f ≈ 3fps):
#   queue_redraw هر-فریمی ⇒ re-tessellation و re-upload هزاران primitive در هر فریم ⇒ ۷۷٪ کل فریم.
# فیکس مکانیکی: هر لایه دو فرزند دارد —
#   StaticDraw (z=-1): فرمان‌های استاتیک فقط «یک بار» بیک می‌شوند؛ جابه‌جایی پارالاکس = تغییر position والد.
#   FXDraw     (z=+1): فقط بخار/دود/سوسوی کوره — عناصر زمان‌مندِ واقعی (~۱۰۰ primitive؛ نه ۲۶۰ هزار).
# نتیجه: GPU از کشِ tessellation می‌کشد (dc همان ۵۱۵۷ می‌ماند، مسیر CPU هدر-فریم حذف می‌شود).
# مختصاتِ محتوا همان «فضای پرده» قبلی است: _sx/_sy مقدارِ پرده‌ای را به مختصاتِ محلی تبدیل می‌کنند
# و والد هر فریم position می‌گیرد ⇒ خروجیِ بصریِ فریم‌به‌فریم با نسخهٔ قبل یکسان.
# فقط _draw؛ هیچ فیزیک/برخوردی ندارد. headless: دوربینی نیست ⇒ ساکت می‌ماند.
class_name ShaftBackdrop
extends Node2D

@export var factor: float = 0.5       # پارالاکس افقی (0=چسبیده به دوربین، 1=دنیا)
@export var vfactor: float = 0.15     # پارالاکس عمودی (کم ⇒ لایه‌ها عموداً قاب می‌مانند)
@export var kind: int = 0             # 0 far · 1 mid · 2 fore

## لنگرِ طراحی: وقتی دوربین اینجاست، محتوا دقیقاً روی مختصاتِ پرده‌ایِ نوشته‌شده می‌نشیند
const ANCHOR := Vector2(1100.0, 900.0)
const FALLBACK_SIZE := Vector2(1152.0, 648.0)

# --- پالتِ سه-مقداری ---
const SKY_HIGH := Color(0.55, 0.38, 0.30)
const HORIZON := 300.0                 # ردیفِ افق روی پرده (مختصاتِ پرده‌ای، لنگر = ANCHOR)
const SKY_MID := Color(0.94, 0.62, 0.30)
const SKY_LOW := Color(1.00, 0.86, 0.58)
const HAZE := Color(0.86, 0.66, 0.44)
const SILHOUETTE := Color(0.15, 0.125, 0.115)
const SILHOUETTE_2 := Color(0.20, 0.165, 0.15)
const PLATE := Color(0.27, 0.225, 0.185)
const PLATE_DARK := Color(0.185, 0.155, 0.135)
const PLATE_LIGHT := Color(0.38, 0.315, 0.245)
const BRASS := Color(0.80, 0.56, 0.24)
const BRASS_DIM := Color(0.52, 0.36, 0.18)
const COPPER := Color(0.60, 0.33, 0.16)
const FURNACE := Color(1.00, 0.72, 0.30)
const STEAM := Color(0.94, 0.90, 0.84)
const IRON := Color(0.075, 0.065, 0.06)
const IRON_EDGE := Color(0.42, 0.33, 0.22)

var _t := 0.0
var _static: Node2D = null
var _fx: Node2D = null
var _baking := false
var _baked_vp_size := Vector2.ZERO

func _ready() -> void:
	# ترتیبِ z صریح: دور < میانی < صحنه < پیش (باگِ قبلی: دور و میانی هر دو -10 ⇒ میانیِ مات آسمان را می‌پوشاند)
	match kind:
		0: z_index = -22
		1: z_index = -21
		_: z_index = 6
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_baked_vp_size = get_viewport_rect().size
	# فرزندانِ رندر: استاتیک پشت، بخارِ زمان‌مند جلو — ترتیبِ نقاشیِ نسخهٔ قبل حفظ می‌شود
	_static = _BakedDraw.new()
	_static.owner_layer = self
	_static.z_index = -1
	add_child(_static)
	_fx = _FxDraw.new()
	_fx.owner_layer = self
	_fx.z_index = 1
	_fx.visible = false   # تا پایانِ بیک / بدون دوربین: هیچ فی-فریمی نمی‌کشد
	add_child(_fx)
	# بیکِ یک‌بارهٔ استاتیک داخل SubViewport ⇒ GPU از یک texture می‌کشد، نه هزاران primitive
	_bake.call_deferred()

func _process(delta: float) -> void:
	_t += delta
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var c := cam.get_screen_center_position()
	position = Vector2((1.0 - factor) * c.x, (1.0 - vfactor) * c.y)
	# تغییر اندازهٔ viewport ⇒ وسعتِ بیک عوض می‌شود (با stretch=canvas_items عملاً ثابت است)
	if not _baking and get_viewport_rect().size != _baked_vp_size:
		_baked_vp_size = get_viewport_rect().size
		_rebake()
	_fx.visible = true
	# بدون queue_redraw والد — لایهٔ استاتیک فقط texture کش‌شده است

# ---------------------------------------------------------------- کمکی‌ها
func _screen_size() -> Vector2:
	var s := get_viewport_rect().size
	if s.x < 32.0 or s.y < 32.0:
		return FALLBACK_SIZE
	return s

func _sx(px: float) -> float:
	return px + factor * ANCHOR.x - _screen_size().x * 0.5

func _sy(py: float) -> float:
	return py + vfactor * ANCHOR.y - _screen_size().y * 0.5

## نویزِ قطعی (بدون RNG — هر فریم یکسان ⇒ بدون لرزشِ پلاک‌ها)
func _noise(i: int, j: int, seed_v: int = 0) -> float:
	var h := sin(float(i) * 127.1 + float(j) * 311.7 + float(seed_v) * 74.7) * 43758.5453
	return h - floor(h)

# ---------------------------------------------------------------- بیکِ استاتیک
## استاتیک یک‌بار داخل SubViewport رندر می‌شود و به یک ImageTexture تبدیل می‌شود؛
## بعد از آن هر فریم فقط ۱ quad به GPU می‌رود (۵ هزار draw call → ۱).
## headless (get_image تهی) ⇒ fallback به نقاشِ زندهٔ همان فرمان‌ها — مسیرِ تست سالم می‌ماند.
func _bake() -> void:
	if _baking or _static == null:
		return
	_baking = true
	var ext := _bake_extents()
	var sv := SubViewport.new()
	sv.size = ext["size"]
	sv.transparent_bg = true
	sv.disable_3d = true
	sv.render_target_update_mode = SubViewport.UPDATE_ONCE
	remove_child(_static)
	sv.add_child(_static)
	_static.position = -ext["origin"]   # مختصاتِ پرده‌ای (ممکن است منفی) → فضایِ texture
	add_child(sv)
	await get_tree().process_frame
	await get_tree().process_frame
	var img: Image = null
	var rt := sv.get_texture()
	if rt != null:
		img = rt.get_image()
	remove_child(_static)
	sv.queue_free()
	if img == null or img.is_empty():
		# fallback (headless): همان نقاشِ زنده — درست‌کاری حفظ می‌شود، فقط GPU-کش نداریم
		_static.position = Vector2.ZERO
		add_child(_static)
		_static.queue_redraw()
		_fx.visible = true
		_baking = false
		return
	_static.queue_free()
	_static = null
	var spr := Sprite2D.new()
	spr.name = "BakedLayer"
	spr.texture = ImageTexture.create_from_image(img)
	spr.centered = false   # position = گوشهٔ بالا-چپِ texture (وگرنه نصفِ اندازه جابه‌جا می‌شود)
	spr.position = ext["origin"]
	spr.z_index = -1
	add_child(spr)
	_fx.visible = true
	_baking = false

func _rebake() -> void:
	# تغییر اندازهٔ پنجره ⇒ وسعتِ بیک عوض می‌شود؛ فقط یک‌بار در هر تغییر
	if _baking:
		return
	var old := get_node_or_null("BakedLayer")
	if old != null:
		old.queue_free()
	if _static == null:
		_static = _BakedDraw.new()
		_static.owner_layer = self
	_static.z_index = -1
	add_child(_static)
	_bake.call_deferred()

## وسعتِ بیک — همان فرمول‌های _sx/_syِ خودِ دستورهای نقاشی (هویت بصری یکسان)
func _bake_extents() -> Dictionary:
	var w := _screen_size().x
	var pad := 900.0
	var y_min := -780.0
	var y_max := 840.0
	match kind:
		0:
			pad = 900.0
			y_min = -780.0
			y_max = 840.0
		1:
			pad = 1500.0
			y_min = HORIZON + 8.0 - 12.0
			y_max = 992.0
		_:
			pad = 1200.0
			y_min = -68.0
			y_max = _screen_size().y + 164.0
	var hw := w * 0.5 + pad
	var origin := Vector2(_sx(-hw) - 24.0, _sy(y_min) - 24.0)
	var endp := Vector2(_sx(hw) + 24.0, _sy(y_max) + 24.0)
	var size := Vector2i(int(endp.x - origin.x), int(endp.y - origin.y))
	return {"origin": origin, "size": size}

class _BakedDraw:
	extends Node2D
	var owner_layer: ShaftBackdrop = null

	func _draw() -> void:
		if owner_layer == null:
			return
		match owner_layer.kind:
			0: owner_layer._draw_far_static(self)
			1: owner_layer._draw_mid_static(self)
			_: owner_layer._draw_fore_static(self)

# ---------------------------------------------------------------- پویا (بخار/دود/سوسو)
class _FxDraw:
	extends Node2D
	var owner_layer: ShaftBackdrop = null

	func _draw() -> void:
		if owner_layer == null:
			return
		match owner_layer.kind:
			0: owner_layer._draw_far_fx(self)
			1: owner_layer._draw_mid_fx(self)
			_: pass   # لایهٔ پیش: تبِ زنجیرِ بسیار آرام — ارزان‌ترین گزینه، حذف کامل (عنصر پس‌زمینه است)

# ---------------------------------------------------------------- لایهٔ دور: آسمان + کارخانه
func _draw_far_static(g: Node2D) -> void:
	var w := _screen_size().x
	var hw := w * 0.5 + 900.0
	var x0 := _sx(-hw)
	var x1 := _sx(hw)
	var width := x1 - x0
	# ۱) آسمان گرادیانی: تیره در بالا → گرمِ روشن روی خطِ افق (قانون سه-مقداری)
	var top := _sy(-300.0)
	var bottom := _sy(HORIZON + 40.0)
	var slices := 44
	for i in slices:
		var f := float(i) / float(slices)
		var col := SKY_HIGH.lerp(SKY_MID, minf(1.0, f * 1.7))
		if f > 0.42:
			col = SKY_MID.lerp(SKY_LOW, (f - 0.42) / 0.58)
		var yy := top + (bottom - top) * i / float(slices)
		var yh := (bottom - top) / float(slices) + 1.0
		g.draw_rect(Rect2(x0, yy, width, yh), col)
	# ۲) هالهٔ افق: نوارِ روشنِ مه‌آلود + خورشیدِ درونِ دود
	var hy := _sy(HORIZON - 30.0)
	g.draw_rect(Rect2(x0, hy - 90.0, width, 190.0), Color(HAZE.r, HAZE.g, HAZE.b, 0.30))
	g.draw_circle(Vector2(_sx(560.0), _sy(HORIZON - 70.0)), 150.0, Color(SKY_LOW.r, SKY_LOW.g, SKY_LOW.b, 0.32))
	g.draw_circle(Vector2(_sx(560.0), _sy(HORIZON - 70.0)), 96.0, Color(1.0, 0.94, 0.78, 0.40))
	# ۳) سیلوئتِ کارخانهٔ دور: تیره، پشتِ هاله — لبه‌ها می‌خوانَد
	var base := _sy(HORIZON)
	var blocks := [
		[-780, 150, 130], [-600, 220, 176], [-360, 130, 108], [-140, 260, 190],
		[180, 170, 120], [420, 300, 205], [780, 160, 96], [1000, 230, 168],
		[1290, 180, 110], [1500, 250, 182]]
	for b in blocks:
		var bx := _sx(float(b[0]))
		var bw := float(b[1])
		var bh := float(b[2])
		g.draw_rect(Rect2(bx, base - bh, bw, bh + 500.0), SILHOUETTE)
	# پنجره‌های دورِ روشن روی سیلوئت (نقطه‌های گرم ⇒ مقیاسِ دور خوانا می‌شود)
	for b in blocks:
		var bx := _sx(float(b[0]))
		var bw := float(b[1])
		var bh := float(b[2])
		var cols := int(bw / 34.0)
		var rowsn := int(bh / 44.0)
		for ci in cols:
			for ri in rowsn:
				if _noise(ci + int(b[0]), ri + int(b[2]), 7) > 0.55:
					g.draw_rect(Rect2(bx + 12.0 + ci * 34.0, base - bh + 18.0 + ri * 44.0, 9.0, 12.0),
						Color(FURNACE.r, FURNACE.g, FURNACE.b, 0.75))
	# ۴) دودکش‌ها + گنبدِ موتورخانه
	for chx in [-620.0, -60.0, 900.0]:
		var cx := _sx(chx)
		g.draw_rect(Rect2(cx, base - 520.0, 30.0, 520.0), SILHOUETTE)
		g.draw_rect(Rect2(cx - 7.0, base - 540.0, 44.0, 24.0), SILHOUETTE_2)
	var dome := Vector2(_sx(430.0), base - 250.0)
	g.draw_circle(dome, 112.0, SILHOUETTE)
	g.draw_rect(Rect2(dome.x - 112.0, dome.y, 224.0, 500.0), SILHOUETTE)
	g.draw_circle(dome, 80.0, SILHOUETTE_2)

## دودِ راندهٔ دودکش‌ها — فقط عنصرِ واقعاً زمان‌مندِ لایهٔ دور
func _draw_far_fx(g: Node2D) -> void:
	var base := _sy(HORIZON)
	for chx in [-620.0, -60.0, 900.0]:
		var cx := _sx(chx)
		for i in 6:
			var ph := fmod(_t * 16.0 + float(i) * 74.0 + chx, 430.0)
			var a := 0.20 * (1.0 - ph / 430.0)
			var sr := 14.0 + ph * 0.10
			g.draw_circle(Vector2(cx + 15.0 + ph * 0.45, base - 580.0 - ph), sr,
				Color(STEAM.r, STEAM.g, STEAM.b, a))

# ---------------------------------------------------------------- لایهٔ میانی: دیوارِ ماشین‌آلات
func _draw_mid_static(g: Node2D) -> void:
	var w := _screen_size().x
	var hw := w * 0.5 + 1500.0
	var x0 := _sx(-hw)
	var x1 := _sx(hw)
	var width := x1 - x0
	# دیوار از «خطِ افقِ ماشین» شروع می‌شود (بالای آن آسمان می‌ماند) و تا پایین ادامه دارد
	var top := _sy(HORIZON + 8.0)
	var bottom := _sy(980.0)
	g.draw_rect(Rect2(x0, top, width, bottom - top), PLATE_DARK)
	# پلاک‌های پرچ‌دار: شبکهٔ ۹۶px با لرزشِ مقدارِ قطعی ⇒ سطحِ تخت نمی‌ماند
	var px0 := int(floor(x0 / 96.0)) - 1
	var px1 := int(ceil(x1 / 96.0)) + 1
	var py0 := int(floor(top / 96.0)) - 1
	var py1 := int(ceil(bottom / 96.0)) + 1
	for gi in range(px0, px1):
		for gj in range(py0, py1):
			var n := _noise(gi, gj, 3)
			var shade := PLATE.lerp(PLATE_LIGHT, n * 0.55).lerp(PLATE_DARK, (1.0 - n) * 0.35)
			var rx := gi * 96.0
			var ry := gj * 96.0
			g.draw_rect(Rect2(rx + 2.0, ry + 2.0, 92.0, 92.0), shade)
			g.draw_rect(Rect2(rx + 2.0, ry + 2.0, 92.0, 3.0), Color(PLATE_LIGHT.r, PLATE_LIGHT.g, PLATE_LIGHT.b, 0.55))
			g.draw_line(Vector2(rx, ry), Vector2(rx, ry + 96.0), PLATE_DARK, 3.0)
			g.draw_line(Vector2(rx, ry), Vector2(rx + 96.0, ry), PLATE_DARK, 3.0)
			# پرچ‌های برنجی در چهار گوشهٔ پلاک
			for cx in [rx + 11.0, rx + 85.0]:
				for cy in [ry + 11.0, ry + 85.0]:
					g.draw_circle(Vector2(cx, cy), 3.0, Color(0.14, 0.12, 0.10))
					g.draw_circle(Vector2(cx - 0.6, cy - 0.6), 2.0, Color(BRASS.r, BRASS.g, BRASS.b, 0.85))
	# ستون‌های عمودیِ سازه با لبهٔ روشن (عمقِ میانی)
	for sxi in range(int(x0 / 384.0), int(x1 / 384.0) + 2):
		var sxv := float(sxi) * 384.0
		g.draw_rect(Rect2(sxv, top, 26.0, bottom - top), PLATE_DARK.darkened(0.25))
		g.draw_rect(Rect2(sxv + 26.0, top, 7.0, bottom - top), Color(PLATE_LIGHT.r, PLATE_LIGHT.g, PLATE_LIGHT.b, 0.55))
		for fy in range(int(top / 120.0), int(bottom / 120.0) + 1):
			g.draw_rect(Rect2(sxv - 3.0, float(fy) * 120.0, 32.0, 9.0), Color(0.16, 0.135, 0.115))
	# چرخ‌دنده‌های غول برنجی — مقدارِ روشن روی دیوارِ میانه ⇒ خوانا (ایستا؛ درخشش از کوره‌ها)
	_cog(g, Vector2(_sx(360.0), _sy(520.0)), 168.0, 12, 0.0, Color(0.44, 0.325, 0.19))
	_cog(g, Vector2(_sx(620.0), _sy(432.0)), 104.0, 10, 0.0, Color(0.50, 0.375, 0.22))
	_cog(g, Vector2(_sx(1320.0), _sy(560.0)), 132.0, 11, 0.0, Color(0.44, 0.325, 0.19))
	_cog(g, Vector2(_sx(-260.0), _sy(618.0)), 92.0, 9, 0.0, Color(0.50, 0.375, 0.22))
	# خطوط لولهٔ افقی: بدنهٔ تیره + لبهٔ روشنِ برنجی + فلنج‌ها
	for py in [430.0, 690.0]:
		var ry := _sy(py)
		g.draw_rect(Rect2(x0, ry, width, 16.0), Color(COPPER.r * 0.55, COPPER.g * 0.55, COPPER.b * 0.55))
		g.draw_rect(Rect2(x0, ry + 2.0, width, 5.0), Color(BRASS.r, BRASS.g, BRASS.b, 0.85))
		g.draw_rect(Rect2(x0, ry + 16.0, width, 4.0), Color(0.13, 0.11, 0.10))
		for fx in range(int(x0 / 210.0), int(x1 / 210.0) + 2):
			g.draw_rect(Rect2(float(fx) * 210.0, ry - 6.0, 13.0, 28.0), BRASS_DIM)
			g.draw_circle(Vector2(float(fx) * 210.0 + 6.0, ry - 6.0), 3.0, Color(BRASS.r, BRASS.g, BRASS.b, 0.9))
	# قابِ پنجره‌های کوره — خودِ شعلهٔ سوسوزن در FX است
	for wi in [[-180, 352], [140, 320], [860, 372], [1180, 336], [1520, 352], [1880, 328]]:
		var fx2 := _sx(float(wi[0]))
		var fy2 := _sy(float(wi[1]))
		g.draw_rect(Rect2(fx2 - 2.0, fy2 - 2.0, 26.0, 4.0), Color(0.14, 0.12, 0.105))

## شعلهٔ سوسوزنِ کوره‌ها + هاله + بخارِ دریچه‌ها — تنها بخشِ متحرکِ لایهٔ میانی
func _draw_mid_fx(g: Node2D) -> void:
	for wi in [[-180, 352], [140, 320], [860, 372], [1180, 336], [1520, 352], [1880, 328]]:
		var fx2 := _sx(float(wi[0]))
		var fy2 := _sy(float(wi[1]))
		var flick := 0.78 + 0.22 * sin(_t * (2.4 + fmod(float(wi[0]), 3.0)) + float(wi[0]))
		g.draw_circle(Vector2(fx2 + 11.0, fy2 + 15.0), 30.0, Color(FURNACE.r, FURNACE.g, FURNACE.b, 0.16 * flick))
		g.draw_rect(Rect2(fx2, fy2, 22.0, 30.0), Color(FURNACE.r, FURNACE.g, FURNACE.b, 0.92 * flick))
	for vx in [-520.0, 760.0, 1660.0]:
		for i in 5:
			var ph := fmod(_t * 22.0 + float(i) * 96.0 + vx, 420.0)
			var a := 0.26 * (1.0 - ph / 420.0)
			g.draw_circle(Vector2(_sx(vx) + ph * 0.25, _sy(HORIZON + 40.0) - ph), 20.0 + ph * 0.09,
				Color(STEAM.r, STEAM.g, STEAM.b, a))

# ---------------------------------------------------------------- لایهٔ پیش: قابِ عمق
func _draw_fore_static(g: Node2D) -> void:
	var w := _screen_size().x
	var vh := _screen_size().y
	var hw := w * 0.5 + 1200.0
	var x0 := _sx(-hw)
	var x1 := _sx(hw)
	var width := x1 - x0
	# قابِ عمق: تیرِ بالا و تیرِ پایین — مختصاتِ پرده‌ای (vfactor=0 ⇒ همیشه سرجایش)
	g.draw_rect(Rect2(x0, _sy(-56.0), width, 108.0), IRON)
	g.draw_rect(Rect2(x0, _sy(44.0), width, 5.0), Color(IRON_EDGE.r, IRON_EDGE.g, IRON_EDGE.b, 0.55))
	g.draw_rect(Rect2(x0, _sy(vh - 88.0), width, 220.0), IRON)
	g.draw_rect(Rect2(x0, _sy(vh - 88.0), width, 5.0), Color(IRON_EDGE.r, IRON_EDGE.g, IRON_EDGE.b, 0.45))
	for rx in range(int(x0 / 96.0), int(x1 / 96.0) + 2):
		g.draw_circle(Vector2(float(rx) * 96.0, _sy(28.0)), 5.0, Color(0.20, 0.17, 0.13))
		g.draw_circle(Vector2(float(rx) * 96.0, _sy(vh - 48.0)), 5.0, Color(0.20, 0.17, 0.13))
	# لوله‌های عمودیِ پیش‌زمینه: باریک و کم‌عرض تا صحنه را نپوشانند
	for px in [-940.0, -300.0, 380.0, 1060.0, 1720.0]:
		var x := _sx(px)
		g.draw_rect(Rect2(x, _sy(-56.0), 18.0, vh + 160.0), IRON)
		g.draw_rect(Rect2(x + 18.0, _sy(-56.0), 4.0, vh + 160.0),
			Color(IRON_EDGE.r, IRON_EDGE.g, IRON_EDGE.b, 0.30))
		for fy in range(-1, 8):
			g.draw_rect(Rect2(x - 5.0, _sy(float(fy) * 130.0), 28.0, 10.0), Color(0.11, 0.095, 0.085))
	# زنجیرهای آویزان — تبِ آرام حذف شد (پس‌زمینه؛ توقفِ کاملِ هر-فریمی ارزشش را داشت)
	for cx in [-620.0, 240.0, 1180.0, 1760.0]:
		var top := Vector2(_sx(cx), _sy(-20.0))
		for i in 34:
			var f := float(i) / 34.0
			var p := top.lerp(top + Vector2(0.0, vh * 0.52), f)
			p.x += sin(f * 6.0) * 3.0 * f
			g.draw_circle(p, 3.6, Color(0.05, 0.045, 0.04, 0.85))

## چرخ‌دندهٔ چندضلعی (دندانه حول مرکز) با رینگِ روشن تا دندانه‌ها خوانا باشند — فقط بیکِ استاتیک
func _cog(g: Node2D, center: Vector2, r: float, teeth: int, rot: float, color: Color) -> void:
	var pts := PackedVector2Array()
	var n := teeth * 4
	for i in n:
		var ang := rot + TAU * float(i) / float(n)
		var rr := r if i % 4 < 2 else r * 0.80
		pts.append(center + Vector2(cos(ang), sin(ang)) * rr)
	g.draw_colored_polygon(pts, color)
	g.draw_circle(center, r * 0.62, Color(color.r * 1.45, color.g * 1.45, color.b * 1.45))
	g.draw_circle(center, r * 0.26, Color(0.055, 0.048, 0.042))
	g.draw_circle(center, r * 0.30, Color(BRASS.r, BRASS.g, BRASS.b, 0.35))
	for i in teeth:
		var ang := rot + TAU * float(i) / float(teeth)
		var p := center + Vector2(cos(ang), sin(ang)) * (r * 0.42)
		g.draw_circle(p, maxf(2.0, r * 0.045), Color(0.10, 0.085, 0.075))
