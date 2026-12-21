# فایل: pressure_row_backdrop.gd
# بک‌دراپ پارالاکسی «صف فشار» — ردیف کندانسور (نسخهٔ فریم‌تایم، هم‌معماریِ shaft_backdrop.gd).
#
# همان درسِ پروفایل چاه: هر لایه دو فرزند دارد —
#   StaticDraw (z=-1): فرمان‌های استاتیک فقط «یک بار» بیک می‌شوند (SubViewport → یک texture)؛
#   FXDraw     (z=+1): فقط دود/شعله/چراغِ فیروزه‌ای + روتورهای چرخان (چرخ‌دنده/پرهٔ پنکه)
#                     + میله‌های کوپلینگِ نوسانی + تسمه‌های شوتِ بخار —
#                     عناصر زمان‌مندِ واقعی. _FxDraw هر فریم queue_redraw می‌کند، پس این
#                     لایه واقعاً زنده است؛ ناهم‌فازیِ عمدی (سرعت/جهت/فازِ مستقل) یعنی هیچ
#                     دو روتوری هم‌فاز نمی‌چرخند و چشم «یک ماشینِ واحد» نمی‌بیند.
# مختصاتِ محتوا «فضای پرده» است: _sx/_sy مقدارِ پرده‌ای را به مختصاتِ محلی تبدیل می‌کنند
# و والد هر فریم position می‌گیرد. فقط _draw؛ هیچ فیزیک/برخوردی ندارد.
# headless: بیک fallback به نقاشِ زنده می‌خورد (بدون دوربین ساکت می‌ماند) — مسیرِ تست سالم.
#
# هویتِ دیستریکت (متمایز از چاه، هم‌خانواده): غروبِ سردِ تخته‌سنگی → افقِ کهربایی،
# سیلوئتِ برج‌های کندانسور + گازومتر، دیوارِ ماشین‌آلاتِ مسی، ردیفِ مخازنِ کندانسور،
# و لهجهٔ فیروزه‌ای (چراغ‌های پیلوت/بخار) که با رنگِ تابلوی نقاش یکی است.
class_name PressureRowBackdrop
extends Node2D

@export var factor: float = 0.5       # پارالاکس افقی (0=چسبیده به دوربین، 1=دنیا)
@export var vfactor: float = 0.15     # پارالاکس عمودی (کم ⇒ لایه‌ها عموداً قاب می‌مانند)
@export var kind: int = 0             # 0 far · 1 mid · 2 fore

## لنگرِ طراحی: وقتی دوربین اینجاست، محتوا دقیقاً روی مختصاتِ پرده‌ایِ نوشته‌شده می‌نشیند
const ANCHOR := Vector2(1200.0, 760.0)
const FALLBACK_SIZE := Vector2(1152.0, 648.0)

# --- پوستهٔ پکِ CC0 بیرونی (assets/game/tiles/condenser_row/ ⇒ PROVENANCE.md) ---
# یک خانوادهٔ واحد: Warped City — آسمان، شهرِ دور، شهرِ نزدیک و بافتِ دیوار از همان تایل‌ستِ سطح.
# هیچ گرادیان/برج/پلاکِ دست‌سازی در این فایل نمی‌ماند؛ فقط تینت و جای‌گذاری.
const TEX_DIR := "res://assets/game/tiles/condenser_row/"
const TEX_PAR := TEX_DIR + "parallax/"
## مقیاس‌های عدد صحیح (nearest) — بدونِ بزرگ‌نماییِ اعشاری یا مبهم.
## آسمان ۲× است (گرادیانِ صاف ⇒ بدونِ افتِ جزئیات) تا سقفِ بیک را بپوشاند؛ شهرِ دور ۱×
## (چگالیِ پیکسل برابرِ سطحِ بازی) و شهرِ نزدیک ۲× (نزدیک‌تر = بزرگ‌تر).
const SKY_SCALE := 2.0
const FAR_SCALE := 1.0
## تینتِ سردِ هاله‌ای روی سیلوئتِ دوردست — عمق را می‌سازد بدونِ خروج از پالتِ پک
const TINT_FAR := Color(0.86, 0.90, 0.97)
const NEAR_SCALE := 2.0
## آلفای «نوارِ هوای سرد» روی پلیت‌های پس‌زمینهٔ میانی — L میان‌تن را از ≈۳۵ به ≈۵۰ می‌برد
const MID_AIR := 0.20
## پنجرهٔ برشِ بافتِ دیوار در tiles_warped.png — بزرگ‌ترین بلوکِ کاملاً کدر (col 14..16 × row 6..9).
const WALL_REGION := Rect2i(224, 96, 48, 64)
var _wall_tex: ImageTexture = null
var _tex_cache: Dictionary = {}
var _sky_top_col: Color = Color.BLACK
var _sky_top_ready := false

# --- پالتِ «ردیف کندانسور» — از خودِ پک نمونه‌گیری شده (نه سلیقه‌ای) ---
# آسمانِ پک #190c50، سیلوئتِ دور #050644، شهرِ نزدیک #131739، فلزِ تایل‌ست #082433..#084e61.
# قانونِ خانواده: سردِ نیلی/اسلیت پایه + لهجهٔ فیروزه‌ای و سبزِ نئون؛ تنها گرمِ مجاز
# سرخِ کوره و بنرِ نارنجیِ خودِ پک است (نقطهٔ تمرکز، نه سطح).
const HORIZON := 300.0                       # ردیفِ افق روی پرده (مختصاتِ پرده‌ای، لنگر = ANCHOR)
const SKY_MID := Color(0.098, 0.047, 0.314)  # #190c50 — همان پلیتِ آسمانِ پک (fallback)
const HAZE := Color(0.36, 0.38, 0.78)        # هالهٔ افق: آبی-بنفشِ سرد، نه کهربا
const PLATE := Color(0.106, 0.153, 0.208)    # اسلیتِ نیلی — بدنهٔ دیوارِ ماشین‌آلات
const PLATE_DARK := Color(0.055, 0.086, 0.125)
const PLATE_LIGHT := Color(0.19, 0.26, 0.35)
const BRASS := Color(0.30, 0.72, 0.84)       # تریمِ فیروزه‌ای (جانشینِ برنجِ کهربایی)
const BRASS_DIM := Color(0.13, 0.42, 0.52)
const COPPER := Color(0.10, 0.22, 0.30)      # بدنهٔ لوله — سرد، هم‌خانوادهٔ فلزِ پک
const TEAL := Color(0.45, 0.92, 0.88)       # لهجهٔ فیروزه‌ای — هم‌رنگ تابلوی نقاش
const FURNACE := Color(1.00, 0.46, 0.14)    # تنها گرمِ مجاز (سرخِ کوره) — کنارِ بنرِ نارنجیِ پک
const STEAM := Color(0.88, 0.95, 0.93)
const IRON := Color(0.055, 0.065, 0.085)
const IRON_EDGE := Color(0.32, 0.40, 0.48)
const GEAR_BODY := Color(0.26, 0.34, 0.44)        # روشن‌تر از PLATE تا روتور «برآمدگیِ دیوار» خوانده شود
const GEAR_BODY_WARM := Color(0.19, 0.30, 0.42)   # روتورهای کوچک: کمی تیره‌تر (نه گرم‌تر)
const BLADE := Color(0.24, 0.32, 0.42)
const RECESS := Color(0.055, 0.07, 0.095)

var _t := 0.0
var _static: Node2D = null
var _fx: Node2D = null
var _baking := false
var _baked_vp_size := Vector2.ZERO

func _ready() -> void:
	# ترتیبِ z صریح: دور < میانی < صحنه < پیش
	match kind:
		0: z_index = -22
		1: z_index = -21
		_: z_index = 6
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# کاشی‌شدنِ draw_texture_rect(tile=true) در Godot 4 فقط با repeatِ روشنِ خودِ CanvasItem
	# کار می‌کند؛ پیش‌فرضِ پروژه «disabled» است ⇒ بدونِ این خط، تصاویر کشیده می‌شوند.
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	# بافتِ دیوار یک بار از پنجرهٔ برشِ tiles_warped.png ساخته می‌شود (WALL_REGION → ImageTexture)
	# تا خودِ دیوار با یک draw_texture_rect(tile=true) کشیده شود، نه هزاران فرمانِ کاشی.
	var wall_src: Texture2D = load(TEX_DIR + "tiles_warped.png")
	if wall_src != null:
		var wall_img: Image = wall_src.get_image()
		if wall_img != null and not wall_img.is_empty():
			_wall_tex = ImageTexture.create_from_image(wall_img.get_region(WALL_REGION))
	_baked_vp_size = get_viewport_rect().size
	_static = _BakedDraw.new()
	_static.owner_layer = self
	_static.z_index = -1
	add_child(_static)
	_fx = _FxDraw.new()
	_fx.owner_layer = self
	_fx.z_index = 1
	_fx.visible = false   # تا پایانِ بیک / بدون دوربین: هیچ فی-فریمی نمی‌کشد
	add_child(_fx)
	_bake.call_deferred()

func _process(delta: float) -> void:
	_t += delta
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var c := cam.get_screen_center_position()
	position = Vector2((1.0 - factor) * c.x, (1.0 - vfactor) * c.y)
	if not _baking and get_viewport_rect().size != _baked_vp_size:
		_baked_vp_size = get_viewport_rect().size
		_rebake()
	_fx.visible = true

# ---------------------------------------------------------------- کمکی‌ها
## رنگِ میانگینِ ردیفِ اولِ یک تصویر (برای پرکردگیِ تختِ بالای آسمان)
func _image_top_color(img: Image) -> Color:
	if img == null or img.is_empty():
		return Color.BLACK
	var s := Vector3.ZERO
	var n := 0
	for x in range(0, img.get_width(), 3):
		s += Vector3(img.get_pixel(x, 0).r, img.get_pixel(x, 0).g, img.get_pixel(x, 0).b)
		n += 1
	return Color(s.x / maxf(1.0, float(n)), s.y / maxf(1.0, float(n)), s.z / maxf(1.0, float(n)))

## کاشیِ افقیِ دستی — `draw_texture_rect(tile=true)` به repeatِ تکسچر وابسته است و داخلِ
## بیکِ SubViewport نوارِ سفید می‌کشید؛ این‌جا خودمان تکرار می‌کنیم (چند فرمانِ ساده).
func _tile_x(g: Node2D, tex: Texture2D, x0: float, x1: float, y: float, scale: float, tint: Color) -> void:
	if tex == null:
		return
	var step := float(tex.get_width()) * scale
	if step < 1.0:
		return
	var h := float(tex.get_height()) * scale
	var x := x0 - fposmod(x0, step)
	while x < x1:
		g.draw_texture_rect(tex, Rect2(x, y, step, h), false, tint)
		x += step

## کاشیِ دوبعدی: تکسچر را تا پر شدنِ کلِ مستطیل تکرار می‌کند (برای پلیتِ آسمان).
func _tile_tex(g: Node2D, tex: Texture2D, x0: float, x1: float, y0: float, y1: float, scale: float, tint: Color) -> void:
	if tex == null:
		return
	var vstep := float(tex.get_height()) * scale
	if vstep < 1.0:
		return
	var y := y0 - fposmod(y0, vstep)
	while y < y1:
		_tile_x(g, tex, x0, x1, y, scale, tint)
		y += vstep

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
## استاتیک یک‌بار داخل SubViewport رندر و به ImageTexture تبدیل می‌شود؛
## headless (get_image تهی) ⇒ fallback به نقاشِ زندهٔ همان فرمان‌ها.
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
	_static.position = -ext["origin"]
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
	spr.centered = false
	spr.position = ext["origin"]
	spr.z_index = -1
	add_child(spr)
	_fx.visible = true
	_baking = false

func _rebake() -> void:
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

## وسعتِ بیک — همان فرمول‌های _sx/_syِ خودِ دستورهای نقاشی
func _bake_extents() -> Dictionary:
	var w := _screen_size().x
	var pad := 900.0
	var y_min := -780.0
	var y_max := 840.0
	match kind:
		0:
			pad = 1100.0
			y_min = -780.0
			y_max = 840.0
		1:
			pad = 1700.0
			y_min = -80.0   # رانِ لولهٔ بالایی (py ۳۰) داخل بیک بماند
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
	var owner_layer: PressureRowBackdrop = null

	func _draw() -> void:
		if owner_layer == null:
			return
		match owner_layer.kind:
			0: owner_layer._draw_far_static(self)
			1: owner_layer._draw_mid_static(self)
			_: owner_layer._draw_fore_static(self)

# ---------------------------------------------------------------- پویا (دود/شعله/پیلوت)
class _FxDraw:
	extends Node2D
	var owner_layer: PressureRowBackdrop = null

	## ضربانِ هر فریم: بدون این، لایهٔ FX فقط یک بار رسم می‌شد (فریم‌تایمِ ظاهری).
	func _process(_delta: float) -> void:
		if visible:
			queue_redraw()

	func _draw() -> void:
		if owner_layer == null:
			return
		match owner_layer.kind:
			0: owner_layer._draw_far_fx(self)
			1: owner_layer._draw_mid_fx(self)
			_: pass   # لایهٔ پیش استاتیک است (قابِ عمق)

# ---------------------------------------------------------------- لایهٔ دور: غروب + ردیف کندانسور
# ---------------------------------------------------------------- لایهٔ دور: آسمان + سیلوئتِ دوردستِ پک
func _draw_far_static(g: Node2D) -> void:
	var w := _screen_size().x
	var hw := w * 0.5 + 1100.0
	var x0 := _sx(-hw)
	var x1 := _sx(hw)
	var width := x1 - x0
	# ۱) آسمان: پلیتِ گرادیانیِ خودِ پک («bg») به‌صورت کاشیِ افقی — جای گرادیانِ دست‌ساز
	var sky := _img_tex(TEX_PAR + "w1_sky.png")
	var sky_top := _sy(-780.0)
	var sky_base := _sy(HORIZON + 40.0)
	if sky != null:
		var sh := float(sky.get_height()) * SKY_SCALE
		_tile_x(g, sky, x0, x1, sky_base - sh, SKY_SCALE, Color.WHITE)
		# بالای پلیتِ آسمان: یک پرکردگیِ تخت با رنگِ ردیفِ اولِ خودِ پک (بدون کاشیِ عمودیِ
		# گرادیان که نوارِ تکرارشونده می‌ساخت).
		if not _sky_top_ready:
			_sky_top_col = _image_top_color(sky.get_image())
			_sky_top_ready = true
		if sky_base - sh > sky_top:
			g.draw_rect(Rect2(x0, sky_top, width, (sky_base - sh) - sky_top), _sky_top_col)
	else:
		g.draw_rect(Rect2(x0, sky_top, width, sky_base - sky_top), SKY_MID)
	# ۲) سیلوئتِ دوردستِ شهر («w2_far») روی خطِ افق — رجیستریِ عمق ۱
	var far_city := _img_tex(TEX_PAR + "w2_far.png")
	if far_city != null:
		_tile_x(g, far_city, x0, x1, _sy(HORIZON + 30.0) - far_city.get_height() * FAR_SCALE, FAR_SCALE, TINT_FAR)
	# ۳) هالهٔ افق: لبهٔ روشنِ پشتِ سیلوئت‌ها (قانون سه‌مقداری حفظ می‌شود)
	var hy := _sy(HORIZON - 30.0)
	g.draw_rect(Rect2(x0, hy - 90.0, width, 200.0), Color(HAZE.r, HAZE.g, HAZE.b, 0.22))

## بافتِ پک را از دیسک می‌خواند؛ اگر ایمپورت نشده باشد null برمی‌گردد و فراخوان
## مسیرِ fallback (رنگِ تخت) را می‌رود — بدونِ crash.
func _tex(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D

## بافتِ زمان‌اجرا از خودِ تصویر — نه CompressedTexture2D. در مسیرِ بیکِ SubViewport،
## تکسچرهای ایمپورت‌شده سفید کشیده می‌شدند (ImageTexture این مشکل را ندارد؛ بافتِ دیوار
## هم از همین مسیر می‌آید و درست است). نتیجه یک بار ساخته و کش می‌شود.
func _img_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path]
	var src := _tex(path)
	var out: Texture2D = src
	if src != null:
		var im: Image = src.get_image()
		if im != null and not im.is_empty():
			im.convert(Image.FORMAT_RGBA8)
			out = ImageTexture.create_from_image(im)
	_tex_cache[path] = out
	return out
## دودِ دودکش‌ها — تنها عنصرِ واقعاً زمان‌مندِ لایهٔ دور
func _draw_far_fx(g: Node2D) -> void:
	var base := _sy(HORIZON)
	for chx in [-640.0, 660.0, 1520.0]:
		var cx := _sx(chx)
		for i in 6:
			var ph := fmod(_t * 15.0 + float(i) * 76.0 + chx, 440.0)
			var a := 0.18 * (1.0 - ph / 440.0)
			var sr := 13.0 + ph * 0.10
			g.draw_circle(Vector2(cx + 14.0 + ph * 0.42, base - 520.0 - ph), sr,
				Color(STEAM.r, STEAM.g, STEAM.b, a))

# ---------------------------------------------------------------- لایهٔ میانی: دیوارِ ماشین‌آلاتِ مسی
# روتورهای چرخان (بیک نمی‌شوند): [px، py، شعاع، دندانه/پره، سرعت رادیان/ثانیه، جهت]
# سرعت‌ها ناهم‌سان و جهت‌ها متضادند تا یک ماشینِ واحد خوانده نشود.
## ردیفِ مخازنِ کندانسور — سر و پای استوانه در مختصاتِ پرده. «یک» منبعِ حقیقت:
## _draw_mid_static بدنه را می‌کشد و _draw_mid_fx پیلوت را روی کلاهک می‌نشاند.
## قبلاً عددِ ۳۰۰ در هر دو جا تکرار شده بود ⇒ هر جابه‌جایی یکی از دو را جا می‌گذاشت.
## ۴۰px بالا آمده: کف و سقفِ اتاق‌ها ۴ ردیف تایل‌اند و پیلوت‌های ایستگاه B پشتِ کف می‌افتادند.
const TANK_TOP_PY := 260.0
const TANK_BOT_PY := 537.0

const MID_GEARS := [
	[360.0, 230.0, 150.0, 12, 0.26, 1.0],
	[1350.0, 260.0, 128.0, 11, -0.19, 1.0],
	[-250.0, 380.0, 90.0, 9, 0.34, 1.0],
]
const MID_FANS := [
	[700.0, 300.0, 96.0, 6, 1.15, 1.0],
	[1650.0, 400.0, 74.0, 5, -0.88, 1.0],
]
# میله‌های کوپلینگِ نوسانی: [اندیس چرخ‌دنده، شعاعِ لنگه (eccentric)، x پایهٔ راهنما، y پایهٔ راهنما]
# لنگه روی چرخ‌دندهٔ زنده می‌چرخد (هم‌فاز با دندانهٔ نشانه‌دار) و سرِ دیگرِ میله در شیارِ عمودیِ
# راهنما بالا-پایین می‌لغزد. طولِ میله ثابت است (قیدِ صلبِ واقعی، نه کششِ ظاهری) ولی زاویه‌اش
# تاب می‌خورد ⇒ نوسانِ خوانا. پایه‌ها و شیار در _draw_mid_static بیک می‌شوند؛ نوسان در FX.
const MID_RODS := [
	[0, 62.0, 300.0, 540.0],
	[1, 56.0, 1420.0, 555.0],
	[2, 46.0, -330.0, 560.0],
]
# تسمه‌های شوتِ بخار: [px قرقرهٔ اول، py، طولِ افقی، شعاعِ قرقره، سرعتِ خطی (px/s)، جهت]
# حلقهٔ بسته روی دو قرقره؛ تیغه‌های روی تسمه با همان سرعتِ خطی می‌لغزند و نازلِ ثابتِ
# پرتاب، هم‌فاز با عبورِ هر تیغه، جهشِ بخار می‌دهد. سرعت‌ها ناهم‌سان و جهت‌ها متضاد.
const MID_BELTS := [
	[-380.0, 445.0, 150.0, 24.0, 74.0, 1.0],
	[285.0, 470.0, 180.0, 24.0, -62.0, 1.0],
	[960.0, 425.0, 170.0, 27.0, 88.0, 1.0],
	[1295.0, 480.0, 170.0, 23.0, -70.0, 1.0],
]

func _draw_mid_static(g: Node2D) -> void:
	var w := _screen_size().x
	var hw := w * 0.5 + 1700.0
	var x0 := _sx(-hw)
	var x1 := _sx(hw)
	var width := x1 - x0
	# دیوار از «خطِ افقِ ماشین» تا پایین — بالای آن سیلوئت/آسمان می‌ماند
	# خطِ گردنهٔ افق: بالای آن خطِ شهرِ پک، پایینِ آن دیوارِ بافت‌دارِ ماشین‌آلات
	var skyline := _sy(HORIZON + 8.0)
	var bottom := _sy(980.0)
	# خطِ افقِ شهرِ پک («w3_near») — بلوکِ شهرِ نزدیک روی گردنه می‌نشیند (رجیستریِ عمق ۲)
	var city := _img_tex(TEX_PAR + "w3_near.png")
	if city != null:
		_tile_x(g, city, x0, x1, skyline - city.get_height() * NEAR_SCALE, NEAR_SCALE, Color.WHITE)
	# دیوارِ ماشین‌آلات: بافتِ پک (تاریکِ صنعتی، ۱۲۸×۹۶) در ردیف‌های عمودی — جای پلاک/ستونِ دست‌ساز
	if _wall_tex != null:
		var step := float(_wall_tex.get_height())
		var y := skyline
		while y < bottom:
			_tile_x(g, _wall_tex, x0, x1, y, 1.0, Color.WHITE)
			y += step
	else:
		g.draw_rect(Rect2(x0, skyline, width, bottom - skyline), PLATE_DARK)
	# نوارِ هوای سرد («شبنشینیِ نیلی»): تایل‌ستِ پک در پس‌زمینه‌های تاریکش L≈۳۵ دارد و بدون
	# این لایه، نیمهٔ پایینِ قاب به یک تودهٔ نزدیک-مشکی می‌رفت (dark=۶۵٪). یک واشِ نیمه‌شفافِ
	# اسلیت‌آبی روی *پلیتهای پس‌زمینه* (نه روی پراپ‌ها/مخازن) میان‌تن را بالا می‌آورد و
	# همان هوای سردی را می‌سازد که آسمانِ پک دارد.
	g.draw_rect(Rect2(x0, skyline, width, bottom - skyline), Color(0.30, 0.44, 0.66, MID_AIR))
	# جایِ روتورها: حفره + رینگِ مهارکننده + پیچ‌ها (بیک می‌شود؛ خودِ چرخش در FX است)
	for gd in MID_GEARS:
		var gc := Vector2(_sx(gd[0]), _sy(gd[1]))
		_rotor_housing(g, gc, float(gd[2]) * 1.18)
	for fd in MID_FANS:
		var fc := Vector2(_sx(fd[0]), _sy(fd[1]))
		_rotor_housing(g, fc, float(fd[2]) * 1.24)
		# کانالِ هوای پشت پنکه — پنکه در یک مجرای واقعی سوار است، نه شناور
		g.draw_rect(Rect2(fc.x - 18.0, fc.y - 12.0, 36.0, 24.0), PLATE_DARK)
		g.draw_rect(Rect2(fc.x - 22.0, fc.y - 4.0, 44.0, 8.0), Color(IRON_EDGE.r, IRON_EDGE.g, IRON_EDGE.b, 0.30))
	# ردیفِ مخازنِ کندانسور: استوانه + باندهای برنجی + پیچ + گیج — امضای میانی
	for tx in [-460.0, -140.0, 200.0, 540.0, 880.0, 1220.0, 1560.0]:
		var cx := _sx(tx)
		var ty := _sy(TANK_TOP_PY)
		var th := _sy(TANK_BOT_PY) - ty
		g.draw_rect(Rect2(cx - 54.0, ty, 108.0, th), PLATE.darkened(0.12))
		g.draw_circle(Vector2(cx, ty), 54.0, PLATE)
		g.draw_rect(Rect2(cx - 54.0, ty, 12.0, th), Color(PLATE_LIGHT.r, PLATE_LIGHT.g, PLATE_LIGHT.b, 0.30))
		for by in [0.22, 0.52, 0.82]:
			g.draw_rect(Rect2(cx - 56.0, ty + th * by, 112.0, 9.0), BRASS_DIM)
			g.draw_rect(Rect2(cx - 56.0, ty + th * by + 2.0, 112.0, 3.0), Color(BRASS.r, BRASS.g, BRASS.b, 0.8))
		for bx in [cx - 42.0, cx + 38.0]:
			g.draw_circle(Vector2(bx, ty + th * 0.10), 3.0, Color(0.12, 0.10, 0.09))
			g.draw_circle(Vector2(bx, ty + th * 0.70), 3.0, Color(0.12, 0.10, 0.09))
		g.draw_circle(Vector2(cx, ty + th * 0.36), 13.0, Color(0.13, 0.11, 0.10))
		g.draw_line(Vector2(cx, ty + th * 0.36), Vector2(cx + 8.0, ty + th * 0.36 - 6.0),
			Color(BRASS.r, BRASS.g, BRASS.b, 0.9), 2.0)
	# سه رانِ لولهٔ فشار قوی: بدنهٔ تیره + لبهٔ برنجی + فلنج + شیر قطره‌ای
	for py in [30.0, 170.0, 610.0]:
		var ry := _sy(py)
		g.draw_rect(Rect2(x0, ry, width, 16.0), Color(COPPER.r * 0.55, COPPER.g * 0.55, COPPER.b * 0.55))
		g.draw_rect(Rect2(x0, ry + 2.0, width, 5.0), Color(BRASS.r, BRASS.g, BRASS.b, 0.85))
		g.draw_rect(Rect2(x0, ry + 16.0, width, 4.0), Color(0.13, 0.11, 0.10))
		for fx in range(int(x0 / 210.0), int(x1 / 210.0) + 2):
			g.draw_rect(Rect2(float(fx) * 210.0, ry - 6.0, 13.0, 28.0), BRASS_DIM)
			g.draw_circle(Vector2(float(fx) * 210.0 + 6.0, ry - 6.0), 3.0, Color(BRASS.r, BRASS.g, BRASS.b, 0.9))
	# پایه‌های راهنمای میلهٔ کوپلینگ: جایِ لنگه روی چرخ‌دنده + شیارِ عمودی (بیک؛ نوسان در FX)
	for rd in MID_RODS:
		_rod_support(g, rd)
	# جایِ تسمه‌های شوت: پانلِ فرورفته + فلنجِ قرقره + نازلِ پرتاب با رایزرِ لوله (بیک؛ لغزش در FX)
	for bd in MID_BELTS:
		_belt_support(g, bd)
	# قابِ پنجره‌های کوره — شعلهٔ سوسوزن در FX است
	for wi in [[-180, 176], [140, 150], [860, 206], [1180, 168], [1520, 188], [1880, 158]]:
		var fx2 := _sx(float(wi[0]))
		var fy2 := _sy(float(wi[1]))
		g.draw_rect(Rect2(fx2 - 2.0, fy2 - 2.0, 26.0, 4.0), Color(0.14, 0.12, 0.105))

## شعلهٔ کوره‌ها + چراغ‌های پیلوتِ فیروزه‌ای + بخارِ دریچه‌ها + روتورها + کوپلینگ + تسمه
func _draw_mid_fx(g: Node2D) -> void:
	# ترتیبِ عمقِ درونِ لایه: تسمه‌ها پشتِ میله‌ها، هر دو پشتِ چرخ‌دنده‌ها؛ لنگهٔ برنجی آخر
	# از همه روی چرخ‌دنده می‌نشیند تا لنگه و میله یک قطعه خوانده شوند.
	for bd in MID_BELTS:
		_steam_belt(g, bd)
	for rd in MID_RODS:
		_coupling_rod(g, rd)
	# روتورها روی دیوار می‌نشینند و شعله‌ها/پیلوت‌ها روی آن‌ها
	for i in MID_GEARS.size():
		var gd: Array = MID_GEARS[i]
		var ang := _t * float(gd[4]) * float(gd[5]) + _phase_of(i, 3)
		_gear(g, Vector2(_sx(gd[0]), _sy(gd[1])), float(gd[2]), int(gd[3]), ang,
			GEAR_BODY_WARM if float(gd[2]) < 100.0 else GEAR_BODY)
	for i in MID_FANS.size():
		var fd: Array = MID_FANS[i]
		var ang2 := _t * float(fd[4]) * float(fd[5]) + _phase_of(i + 7, 11)
		_fan(g, Vector2(_sx(fd[0]), _sy(fd[1])), float(fd[2]), int(fd[3]), ang2)
	# حلقهٔ برنجیِ لنگه، پس از چرخ‌دنده تا روی دندانهٔ نشانه‌دار بنشیند
	for rd in MID_RODS:
		_crank_pin(g, rd)
	for wi in [[-180, 176], [140, 150], [860, 206], [1180, 168], [1520, 188], [1880, 158]]:
		var fx2 := _sx(float(wi[0]))
		var fy2 := _sy(float(wi[1]))
		var flick := 0.78 + 0.22 * sin(_t * (2.4 + fmod(float(wi[0]), 3.0)) + float(wi[0]))
		g.draw_circle(Vector2(fx2 + 11.0, fy2 + 15.0), 30.0, Color(FURNACE.r, FURNACE.g, FURNACE.b, 0.16 * flick))
		g.draw_rect(Rect2(fx2, fy2, 22.0, 30.0), Color(FURNACE.r, FURNACE.g, FURNACE.b, 0.92 * flick))
	# پیلوت‌های فیروزه‌ای روی مخازن — نبضِ کند و ناهم‌فاز
	var tk := 0
	for tx in [-460.0, -140.0, 200.0, 540.0, 880.0, 1220.0, 1560.0]:
		var px := _sx(tx)
		var py := _sy(TANK_TOP_PY)
		var pulse := 0.55 + 0.45 * sin(_t * 1.6 + float(tk) * 1.9)
		# لهجهٔ فیروزه‌ای باید در هر دو ایستگاه زنده بماند: قبلاً ۵px بود و با یک ردیفِ
		# کفِ اتاق کامل ناپدید می‌شد (فیروزهٔ A=۱۳۰۵ ↔ B=۳۸۶).
		g.draw_circle(Vector2(px, py - 6.0), 22.0, Color(TEAL.r, TEAL.g, TEAL.b, 0.18 * pulse))
		g.draw_circle(Vector2(px, py - 6.0), 7.0, Color(TEAL.r, TEAL.g, TEAL.b, 0.85 * pulse))
		tk += 1
	for vx in [-520.0, 760.0, 1660.0]:
		for i in 5:
			var ph := fmod(_t * 22.0 + float(i) * 96.0 + vx, 420.0)
			var a := 0.24 * (1.0 - ph / 420.0)
			g.draw_circle(Vector2(_sx(vx) + ph * 0.25, _sy(320.0) - ph), 20.0 + ph * 0.09,
				Color(TEAL.r * 0.6 + 0.4, TEAL.g * 0.6 + 0.4, TEAL.b * 0.6 + 0.4, a))

# ---------------------------------------------------------------- لایهٔ پیش: قابِ عمق
func _draw_fore_static(g: Node2D) -> void:
	var w := _screen_size().x
	var vh := _screen_size().y
	var hw := w * 0.5 + 1200.0
	var x0 := _sx(-hw)
	var x1 := _sx(hw)
	var width := x1 - x0
	# بک‌دراپِ پیش: بنرهای نئونِ خودِ پک از تیرِ بالا آویزان — خانوادهٔ اسلیتِ آبی (نه نارنجی).
	# فقط یک بنرِ نارنجی و یک بنرِ اسکرولِ فیروزه‌ای به‌عنوان لهجهٔ رنگی می‌ماند.
	# ۳ بنرِ نارنجیِ ۳× که پیش‌تر این‌جا بود، نیمهٔ بالای قاب را کهربایی می‌کرد و با آسمانِ نیلیِ پک
	# دو خانوادهٔ رنگیِ جدا می‌ساخت.
	var neon: Array[Texture2D] = []
	for ni in [1, 2, 3, 4]:
		var ntex := _img_tex(TEX_DIR + "props/banner-neon-%d.png" % ni)
		if ntex != null:
			neon.append(ntex)
	var scroll := _img_tex(TEX_DIR + "props/banner-scroll-1.png")
	var orange := _img_tex(TEX_DIR + "props/banner-open.png")
	var hang := _sy(-40.0) + 44.0
	var bs := 2.5
	var slots := [[-820.0, 0], [-180.0, 1], [420.0, 3], [980.0, 2], [1560.0, 0]]
	for slot in slots:
		if neon.is_empty():
			break
		var btex: Texture2D = neon[int(slot[1]) % neon.size()]
		g.draw_texture_rect(btex, Rect2(_sx(float(slot[0])), hang,
			float(btex.get_width()) * bs, float(btex.get_height()) * bs), false, Color.WHITE)
	if scroll != null:
		g.draw_texture_rect(scroll, Rect2(_sx(700.0), hang, 39.0, 141.0), false, Color.WHITE)
	if orange != null:
		g.draw_texture_rect(orange, Rect2(_sx(-480.0), hang, 42.0, 132.0), false, Color.WHITE)
	# قابِ عمق: تیرِ باریکِ بالا (پنجره‌های آسمان نباید پوشیده شوند) + تیرِ پایین
	g.draw_rect(Rect2(x0, _sy(-40.0), width, 44.0), IRON)
	g.draw_rect(Rect2(x0, _sy(2.0), width, 4.0), Color(IRON_EDGE.r, IRON_EDGE.g, IRON_EDGE.b, 0.55))
	# تیرِ پایین ۳۰px است، نه ۸۸px: این لایه z=6 است و نوارِ ۸۸پیکسلی ~۱۰۱هزار پیکسلِ
	# خودِ بازی را می‌پوشاند (دروازه z=4، بازیکن، پراپ‌ها) — یک دیوارِ سیاه بود، نه قابِ عمق.
	g.draw_rect(Rect2(x0, _sy(vh - 30.0), width, 220.0), IRON)
	g.draw_rect(Rect2(x0, _sy(vh - 30.0), width, 5.0), Color(IRON_EDGE.r, IRON_EDGE.g, IRON_EDGE.b, 0.45))
	for rx in range(int(x0 / 96.0), int(x1 / 96.0) + 2):
		g.draw_circle(Vector2(float(rx) * 96.0, _sy(0.0)), 4.5, Color(0.20, 0.17, 0.13))
		g.draw_circle(Vector2(float(rx) * 96.0, _sy(vh - 15.0)), 5.0, Color(0.20, 0.17, 0.13))
	# دو چراغِ فیروزه‌ایِ آویزان (استاتیک) — لهجهٔ رنگیِ قاب
	for lp in [[-260.0, 96.0], [1060.0, 116.0]]:
		var lp_pos := Vector2(_sx(float(lp[0])), _sy(float(lp[1])))
		g.draw_rect(Rect2(lp_pos.x - 1.5, lp_pos.y - 40.0, 3.0, 40.0), IRON_EDGE)
		g.draw_circle(lp_pos, 42.0, Color(TEAL.r, TEAL.g, TEAL.b, 0.09))
		g.draw_circle(lp_pos, 9.0, Color(0.10, 0.09, 0.08))
		g.draw_circle(lp_pos, 5.5, Color(TEAL.r, TEAL.g, TEAL.b, 0.90))

## فازِ ناهم‌فازِ هر روتور: از ترتیب و نویزِ قطعی می‌آید (تکرارپذیر، ولی نه مساوی)
func _phase_of(index: int, salt: int) -> float:
	return float(index) * 1.37 + _noise(index, salt, 11) * 2.4

## حفره + رینگِ مهارکننده + پیچ — بخشِ بیک‌شدهٔ هر روتور.
## حفره ۱۸٪ بزرگ‌تر از پرهٔ چرخ‌دنده است ⇒ یک رینگِ تیرهٔ کامل دورِ روتور می‌ماند؛
## بدون آن، چرخ‌دنده روی دیوارِ هم‌رنگ یک برآمدگی خوانده می‌شد (هر دو روی یک رَمپِ گرم).
func _rotor_housing(g: Node2D, c: Vector2, r_out: float) -> void:
	g.draw_circle(c, r_out * 0.94, RECESS)
	g.draw_arc(c, r_out * 0.97, 0.0, TAU, 40, Color(0.14, 0.12, 0.105), 10.0)
	g.draw_arc(c, r_out * 1.06, 0.0, TAU, 44, IRON_EDGE, 4.0)
	for k in 4:
		var a := TAU * float(k) / 4.0 + 0.4
		var d := Vector2(cos(a), sin(a))
		g.draw_circle(c + d * r_out * 1.02, 4.0, Color(0.16, 0.14, 0.12))
		g.draw_circle(c + d * r_out * 1.02 - Vector2(0.6, 0.6), 2.4, Color(BRASS.r, BRASS.g, BRASS.b, 0.8))

## چرخ‌دندهٔ چرخان: دندانه‌ها + پره‌ها + یک دندانهٔ رنگ‌شده (بدون آن، تقارنِ دندانه‌ها
## چرخش را نامرئی می‌کند) — هر فریم بازکشیده می‌شود.
func _gear(g: Node2D, c: Vector2, r: float, teeth: int, ang: float, color: Color) -> void:
	var pts := PackedVector2Array()
	var n := teeth * 4
	for i in n:
		var a := ang + TAU * float(i) / float(n)
		var rr := r if i % 4 < 2 else r * 0.80
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	g.draw_colored_polygon(pts, color)
	g.draw_circle(c, r * 0.62, Color(color.r * 1.45, color.g * 1.45, color.b * 1.45))
	# پره‌های چرخان — نامتقارنیِ محسوس
	for k in 5:
		var sa := ang + TAU * float(k) / 5.0
		var sd := Vector2(cos(sa), sin(sa))
		g.draw_line(c + sd * (r * 0.26), c + sd * (r * 0.60), Color(0.24, 0.18, 0.12), maxf(2.0, r * 0.035))
	# دندانهٔ نشانه‌دار (رنگِ برنج) — خوانندهٔ زاویه
	var md := Vector2(cos(ang), sin(ang))
	var mt := Vector2(-md.y, md.x)
	g.draw_colored_polygon(PackedVector2Array([
		c + md * (r * 0.64) - mt * (r * 0.08),
		c + md * (r * 0.99) - mt * (r * 0.05),
		c + md * (r * 0.99) + mt * (r * 0.05),
		c + md * (r * 0.64) + mt * (r * 0.08)]), BRASS)
	g.draw_circle(c, r * 0.26, Color(0.055, 0.048, 0.042))
	g.draw_circle(c, r * 0.30, Color(BRASS.r, BRASS.g, BRASS.b, 0.35))
	for k in teeth:
		var a2 := ang + TAU * float(k) / float(teeth)
		var p := c + Vector2(cos(a2), sin(a2)) * (r * 0.42)
		g.draw_circle(p, maxf(2.0, r * 0.045), Color(0.10, 0.085, 0.075))

## پره‌های پنکهٔ چرخان: هر پره یک چهارضلعیِ مورب (pitch) — حسِ تاب‌آورِ هوا می‌دهد
func _fan(g: Node2D, c: Vector2, r: float, blades: int, ang: float) -> void:
	for i in blades:
		var a0 := ang + TAU * float(i) / float(blades)
		var d := Vector2(cos(a0), sin(a0))
		var tg := Vector2(-d.y, d.x)
		g.draw_colored_polygon(PackedVector2Array([
			c + d * (r * 0.20) - tg * (r * 0.10),
			c + d * (r * 0.94) - tg * (r * 0.26),
			c + d * (r * 0.94) + tg * (r * 0.10),
			c + d * (r * 0.20) + tg * (r * 0.16)]), BLADE)
		# لبهٔ تیرهٔ پره — جدا کردن پره‌ها از هم در سرعتِ بالا
		g.draw_line(c + d * (r * 0.94) - tg * (r * 0.26), c + d * (r * 0.20) + tg * (r * 0.16),
			Color(0.14, 0.11, 0.09, 0.9), 2.0)
	g.draw_circle(c, r * 0.22, Color(0.30, 0.235, 0.175))
	g.draw_circle(c, r * 0.10, Color(0.055, 0.048, 0.042))
	g.draw_circle(c, r * 0.13, Color(BRASS.r, BRASS.g, BRASS.b, 0.45))

## ---------------------------------------------------------------- کوپلینگ و تسمه
## زاویهٔ لنگه = همان زاویهٔ چرخ‌دنده (دقیقاً، نه یک زمان‌بندیِ موازی) ⇒ لنگه هرگز از
## دندانهٔ نشانه‌دار جدا نمی‌افتد و نوسانِ میله با چرخش هم‌فاز است.
func _rod_ang(rd: Array) -> float:
	var gd: Array = MID_GEARS[int(rd[0])]
	return _t * float(gd[4]) * float(gd[5]) + _phase_of(int(rd[0]), 3)

## لنگهٔ خارج‌از‌مرکز روی چرخ‌دنده
func _rod_pin(rd: Array, th: float) -> Vector2:
	var gd: Array = MID_GEARS[int(rd[0])]
	var a := Vector2(_sx(float(gd[0])), _sy(float(gd[1])))
	return a + Vector2(cos(th), sin(th)) * float(rd[1])

## طولِ ثابتِ میله — از فاصلهٔ مرکزِ چرخ‌دنده تا پایهٔ راهنما (مختصاتِ محتوا)
func _rod_len(rd: Array) -> float:
	var gd: Array = MID_GEARS[int(rd[0])]
	return Vector2(float(rd[2]) - float(gd[0]), float(rd[3]) - float(gd[1])).length()

## سرِ آزادِ میله: روی خطِ عمودیِ پایه، به فاصلهٔ L ثابت از لنگه. یعنی میله واقعاً صلب
## است و سرش در شیار می‌لغزد — کشیده/کوتاه شدنِ میله دیده نمی‌شود.
func _rod_tip(rd: Array, th: float) -> Vector2:
	var l := _rod_len(rd)
	var pin := _rod_pin(rd, th)
	var gx := _sx(float(rd[2]))
	var dx := gx - pin.x
	return Vector2(gx, pin.y + sqrt(maxf(l * l - dx * dx, 9.0)))

## بازهٔ لغزشِ سرِ میله (نمونه‌برداریِ ۴۹تایی) — فقط در نقاشِ استاتیک صدا زده می‌شود
func _rod_slot(rd: Array) -> Vector2:
	var lo := 1.0e9
	var hi := -1.0e9
	for i in 97:
		var y := _rod_tip(rd, TAU * float(i) / 96.0).y
		lo = minf(lo, y)
		hi = maxf(hi, y)
	return Vector2((lo + hi) * 0.5, (hi - lo) * 0.5 + 18.0)

## میلهٔ کوپلینگِ نوسانی: چهارضلعیِ باریک با دو سرِ پهن + خطِ براق + سایه روی دیوار
func _coupling_rod(g: Node2D, rd: Array) -> void:
	var th := _rod_ang(rd)
	var pin := _rod_pin(rd, th)
	var tip := _rod_tip(rd, th)
	var d := tip - pin
	if d.length() < 1.0:
		return
	var u := d.normalized()
	var n := Vector2(-u.y, u.x)
	# سایهٔ افتاده روی پلاک — بدون آن میله روی دیوار شناور می‌خواند
	g.draw_line(pin + Vector2(5.0, 8.0), tip + Vector2(5.0, 8.0), Color(0.08, 0.068, 0.060, 0.50), 9.0)
	# بدنهٔ آهنیِ تیره — عمداً تیره‌تر از PLATE (۰٫۲۹) تا میله از دیوار جدا شود،
	# وگرنه میله هم‌رنگِ پلاک می‌شود و فقط خطِ براقش دیده می‌شود
	g.draw_colored_polygon(PackedVector2Array([
		pin - n * 12.0, tip - n * 7.0, tip + n * 7.0, pin + n * 12.0]),
		Color(0.145, 0.125, 0.105))
	g.draw_line(pin - n * 6.0, tip - n * 3.5, Color(0.66, 0.59, 0.47, 1.0), 3.0)
	g.draw_line(pin + n * 8.0, tip + n * 4.5, Color(0.075, 0.065, 0.058, 0.95), 2.0)
	# سرِ کوچک (روی شیار) + یقهٔ برنجی
	g.draw_circle(tip, 9.0, Color(0.255, 0.21, 0.155))
	g.draw_arc(tip, 9.0, 0.0, TAU, 22, BRASS_DIM, 3.0)
	g.draw_circle(tip, 3.0, Color(0.055, 0.048, 0.042))

## حلقهٔ لنگه — پس از چرخ‌دنده کشیده می‌شود تا روی بدنه بنشیند
func _crank_pin(g: Node2D, rd: Array) -> void:
	var pin := _rod_pin(rd, _rod_ang(rd))
	g.draw_circle(pin, 15.0, Color(0.155, 0.13, 0.105))
	g.draw_arc(pin, 15.0, 0.0, TAU, 22, BRASS, 3.0)
	g.draw_circle(pin - Vector2(1.2, 1.2), 9.0, Color(BRASS.r, BRASS.g, BRASS.b, 0.35))
	g.draw_circle(pin, 5.0, Color(0.055, 0.048, 0.042))

## نقطهٔ روی حلقهٔ تسمه در فاصلهٔ s از ابتدا — هندسهٔ دقیقِ استادیوم (نه تقریبِ کاشی)
func _belt_point(a: Vector2, b: Vector2, r: float, s: float) -> Vector2:
	var u := b - a
	var l := u.length()
	if l < 1.0:
		return a
	u /= l
	var n := Vector2(-u.y, u.x)
	s = fposmod(s, 2.0 * l + TAU * r)
	if s < l:
		return a - n * r + u * s
	s -= l
	if s < PI * r:
		return b + Vector2(cos(-PI * 0.5 + s / r), sin(-PI * 0.5 + s / r)) * r
	s -= PI * r
	if s < l:
		return b + n * r - u * s
	s -= l
	return a + Vector2(cos(PI * 0.5 + s / r), sin(PI * 0.5 + s / r)) * r

## تسمهٔ شوتِ بخار: بدنهٔ حلقه + تیغه‌های لغزان + قرقره‌های چرخان (ω = v/r) + پرتابِ بخار
func _steam_belt(g: Node2D, bd: Array) -> void:
	var a := Vector2(_sx(float(bd[0])), _sy(float(bd[1])))
	var l := float(bd[2])
	var r := float(bd[3])
	var v := float(bd[4]) * float(bd[5])   # سرعتِ خطیِ تسمه روی محیط
	var b := a + Vector2(l, 0.0)
	var u := Vector2(1.0, 0.0)
	var n := Vector2(0.0, 1.0)
	var t := 12.0
	var pitch := (2.0 * l + TAU * r) / 16.0
	var band := Color(0.175, 0.15, 0.125)
	# بدنهٔ تسمه: دو نوارِ مستقیم + دو نیم‌دایرهٔ پیچیده
	g.draw_rect(Rect2(a.x, a.y - r - t * 0.5, l, t), band)
	g.draw_rect(Rect2(a.x, a.y + r - t * 0.5, l, t), band)
	g.draw_arc(b, r, -PI * 0.5, PI * 0.5, 26, band, t)
	g.draw_arc(a, r, PI * 0.5, PI * 1.5, 26, band, t)
	g.draw_line(a - n * (r + t * 0.5), b - n * (r + t * 0.5), Color(0.34, 0.29, 0.22, 0.75), 2.0)
	# تیغه‌های روی تسمه — علامتِ حرکت؛ بدون این‌ها حلقه ساکن می‌خواند
	for k in 16:
		var s := -v * _t + float(k) * pitch
		var p := _belt_point(a, b, r, s)
		var tg := (_belt_point(a, b, r, s + 1.5) - p).normalized()
		var pc := Vector2(-tg.y, tg.x)
		g.draw_line(p - pc * (t * 0.5 + 1.5), p + pc * (t * 0.5 + 1.5), BRASS_DIM, 3.0)
	# قرقره‌ها: پره‌های چرخان با همان سرعتِ خطی
	for ci in 2:
		var c := a if ci == 0 else b
		g.draw_circle(c, r - 5.0, Color(0.235, 0.19, 0.145))
		g.draw_arc(c, r - 5.0, 0.0, TAU, 30, IRON_EDGE, 2.0)
		for k in 5:
			var sa := v / r * _t + TAU * float(k) / 5.0
			g.draw_line(c, c + Vector2(cos(sa), sin(sa)) * (r - 7.0), Color(0.14, 0.115, 0.09), 4.0)
		g.draw_circle(c, 6.0, BRASS)
		g.draw_circle(c, 2.5, Color(0.055, 0.048, 0.042))
	# پرتابِ بخار از نازلِ ثابت — هر تیغه که از نازل می‌گذرد یک جهشِ تازه می‌دهد
	var noz := a + u * (l * 0.55) - n * (r + t)
	var since := fposmod(-v * _t - l * 0.55, pitch) / maxf(absf(v), 1.0)
	var kick := exp(-since / 0.20)
	var dir := u * (1.0 if v >= 0.0 else -1.0)
	g.draw_rect(Rect2(noz.x - 9.0, noz.y - 4.0, 18.0, 7.0), BRASS_DIM)
	for i in 7:
		var f := float(i) / 6.0
		var rr := 7.0 + f * (30.0 + 28.0 * kick)
		g.draw_circle(noz + dir * f * (52.0 + 44.0 * kick) - Vector2(0.0, f * 15.0), rr,
			Color(STEAM.r, STEAM.g, STEAM.b, (0.30 - f * 0.20) * (0.32 + 0.68 * kick)))

## پایهٔ راهنمای میله (بیک): شیارِ عمودی + پایهٔ پیچ‌شده + تیرِ اتصال به بدنهٔ چرخ‌دنده
func _rod_support(g: Node2D, rd: Array) -> void:
	var gd: Array = MID_GEARS[int(rd[0])]
	var ac := Vector2(_sx(float(gd[0])), _sy(float(gd[1])))
	var gp := Vector2(_sx(float(rd[2])), _sy(float(rd[3])))
	var slot := _rod_slot(rd)
	# شیار: زمینهٔ تیره + دو ریلِ راهنما + دو سرپوشِ برنجی
	g.draw_rect(Rect2(gp.x - 22.0, gp.y - slot.y, 44.0, slot.y * 2.0), Color(0.115, 0.10, 0.088))
	for k in 2:
		g.draw_rect(Rect2(gp.x - 22.0 + 34.0 * float(k), gp.y - slot.y, 10.0, slot.y * 2.0), IRON_EDGE)
	g.draw_rect(Rect2(gp.x - 26.0, gp.y - slot.y - 10.0, 52.0, 12.0), BRASS_DIM)
	g.draw_rect(Rect2(gp.x - 26.0, gp.y - slot.y - 10.0, 52.0, 3.0), BRASS)
	g.draw_rect(Rect2(gp.x - 26.0, gp.y + slot.y - 2.0, 52.0, 12.0), BRASS_DIM)
	g.draw_rect(Rect2(gp.x - 26.0, gp.y + slot.y - 2.0, 52.0, 3.0), BRASS)
	# پایهٔ پیچ‌شده تا دیوار
	g.draw_rect(Rect2(gp.x - 24.0, gp.y + slot.y + 8.0, 48.0, 62.0), Color(0.145, 0.122, 0.104))
	g.draw_rect(Rect2(gp.x - 24.0, gp.y + slot.y + 8.0, 48.0, 3.0), Color(0.34, 0.28, 0.21, 0.7))
	for k in 3:
		g.draw_circle(Vector2(gp.x - 16.0 + 16.0 * float(k), gp.y + slot.y + 56.0), 3.0, Color(0.16, 0.14, 0.12))
	# تیرِ اتصالِ لنگه به دیوار + بوشِ محور — تا میله از هیچ‌جا آغاز نشود
	var ty := ac.lerp(gp, 0.40).y + 30.0
	g.draw_rect(Rect2(minf(ac.x, gp.x), ty, absf(gp.x - ac.x), 9.0), Color(0.16, 0.135, 0.115))
	for k in 3:
		g.draw_circle(Vector2(ac.lerp(gp, 0.22 + 0.26 * float(k)).x, ty + 4.5), 2.6, Color(0.20, 0.17, 0.14))
	g.draw_circle(ac, float(rd[1]) * 0.62, Color(0.13, 0.112, 0.096))

## جایِ تسمه (بیک): پانلِ فرورفته + فلنجِ قرقره + نازلِ پرتاب و رایزرِ لوله
func _belt_support(g: Node2D, bd: Array) -> void:
	var a := Vector2(_sx(float(bd[0])), _sy(float(bd[1])))
	var l := float(bd[2])
	var r := float(bd[3])
	# پانلِ فرورفته تا تسمه روی زمینهٔ تیره بنشیند، نه روی پلاکِ نو
	g.draw_rect(Rect2(a.x - r - 18.0, a.y - r - 46.0, l + 2.0 * r + 36.0, 2.0 * r + 78.0),
		Color(0.135, 0.115, 0.10, 0.66))
	g.draw_rect(Rect2(a.x - r - 18.0, a.y - r - 46.0, l + 2.0 * r + 36.0, 3.0),
		Color(0.32, 0.26, 0.20, 0.55))
	for k in 4:
		var bx := a.x - r - 6.0 + float(k) * (l + 2.0 * r + 12.0) / 3.0
		g.draw_circle(Vector2(bx, a.y - r - 36.0), 3.0, Color(0.16, 0.14, 0.12))
		g.draw_circle(Vector2(bx, a.y + r + 22.0), 3.0, Color(0.16, 0.14, 0.12))
	# فلنجِ قرقره‌ها
	for ci in 2:
		var c := a + Vector2(l * float(ci), 0.0)
		g.draw_circle(c, r * 0.55, Color(0.115, 0.10, 0.088))
		g.draw_arc(c, r * 0.80, 0.0, TAU, 30, IRON_EDGE, 4.0)
		for k in 6:
			var sa := TAU * float(k) / 6.0 + 0.3
			g.draw_circle(c + Vector2(cos(sa), sin(sa)) * r * 0.80, 3.0, Color(0.17, 0.145, 0.12))
	# نازلِ پرتابِ بخار + رایزرِ لوله از رانِ فشارِ پایین: تسمه از بخارِ همان ران تغذیه می‌شود
	var nx := a.x + l * 0.55
	var ny := a.y - r - 12.0
	g.draw_rect(Rect2(nx - 5.0, ny, 10.0, _sy(610.0) - ny), Color(COPPER.r * 0.5, COPPER.g * 0.5, COPPER.b * 0.5))
	g.draw_rect(Rect2(nx - 5.0, ny, 3.0, _sy(610.0) - ny), Color(BRASS.r, BRASS.g, BRASS.b, 0.35))
	g.draw_rect(Rect2(nx - 9.0, ny + (_sy(610.0) - ny) * 0.55, 18.0, 7.0), BRASS_DIM)
	g.draw_colored_polygon(PackedVector2Array([
		Vector2(nx - 13.0, ny - 13.0), Vector2(nx + 13.0, ny - 13.0),
		Vector2(nx + 5.0, ny), Vector2(nx - 5.0, ny)]), BRASS_DIM)
	g.draw_rect(Rect2(nx - 13.0, ny - 13.0, 26.0, 3.0), BRASS)
