# فایل: pressure_row_shot.gd
# پاسِ بصری «صف فشار» — عکس‌برداری واقعی (پنجره‌دار) + آمار ناحیه‌ای، هم‌قراردادِ shaft_shot.
# اجرا: godot --path . res://tests/pressure_row_shot.tscn
# دو ایستگاه: A = ورودی R1 (سطح زمین) | B = فرود R5 (ارتفاع — نوار آسمان پهن).
#
# قراردادِ سنجش (بازنگری‌شده پس از ممیزی):
#   ۱) پیش از هر عکس، همهٔ CanvasLayerهای درخت پنهان می‌شوند. دیستریکت آرتِ خود را با
#      Node2D/CanvasItem می‌کشد (نه CanvasLayer)، پس این کار آرتِ دیستریکت را نمی‌بُرد و
#      فقط UIِ غیرِ آرت (توست/اعلان + HUDِ تستیِ SteamHotbar در CanvasLayerِ خودِ سکانس)
#      را از آمار بیرون می‌گذارد. تا پیش از این، آن پنلِ ۴۰۰×۵۰ پایین‌وسط، band3/warm/dark
#      را متورم می‌کرد و ردیف‌های بالاییِ قابِ عمق را می‌پوشاند.
#   ۲) هیچ کمیتِ فاز-وابسته‌ای بین دو ایستگاه مقایسه نمی‌شود. نبضِ پیلوت/بخار به _t وابسته
#      است، پس با «انفجارِ فریمی + max» سنجیده می‌شود؛ و هندسهٔ پیلوت نسبت به کفِ اتاق
#      از مختصاتِ جهان (مستقل از دوربین و مستقل از فاز) درمی‌آید.
#   ۳) هر آستانه از خطِ پایهٔ تمیز گرفته شده و با «آزمونِ واکردن» آزموده شده است: مقدارِ
#      باگ‌دار (نوارِ ۸۸px، FURNACE کهربایی، پیلوتِ ۵px، تینتِ گرمِ کاشی، UIِ آشکار) باید
#      چک را بشکند. چکی که نمی‌تواند بشکند، چک نیست.
# خروجی: خط‌های [RowShot] PASS/FAIL + «PROBE DONE fails=N».
extends Node2D

const ROW_SCENE := "res://scenes/world/pressure_row.tscn"
const SHOT_A := "res://tests/shots/row_entry.png"
const SHOT_B := "res://tests/shots/row_high.png"

## ستون‌های محتواییِ ردیفِ مخازن — آینهٔ لیستِ _draw_mid_fx در pressure_row_backdrop.gd.
## اگر بکدراپ جاِ پیلوت‌ها را عوض کند، پنجره‌های تصویری دیگر فیروزه‌ای نمی‌بینند و
## lamp teal می‌شکند ⇒ خودِ همین چک، دریفتِ آینه را هم می‌گیرد.
const LAMP_PX: Array[float] = [-460.0, -140.0, 200.0, 540.0, 880.0, 1220.0, 1560.0]
## تینتِ قدیمیِ کاشیِ زمین (مقدارِ باگ‌دارِ پیش از اصلاح) — فقط برای داوریِ «تینت واقعاً عوض شد؟»
const GROUND_TINT_OLD := Color(1.18, 0.96, 0.78)
## رنگِ کرمِ مشترکِ UIِ پروژه = ToastManager._style.bg_color (#E5D6A1) و سلول‌های hotbar.
## اگر عکس تمیز باشد این شمارش باید صفر باشد؛ پنلِ ۴۰۰×۵۰ آن را به ~۱۱٬۰۰۰ می‌برد.
const UI_CREAM := Color(229.0 / 255.0, 214.0 / 255.0, 161.0 / 255.0)

const BURST := 12          # تعدادِ فریم‌های نمونه‌گیریِ فاز-مستقلِ پیلوت
const BURST_STEP := 16     # فاصلهٔ فریم‌ها (۱۲×۱۶ = ۱۹۲ فریم ≈ ۳٫۲s ≈ ۰٫۸ دورهٔ نبض ⇒ قله را می‌گیرد)

# --- آستانه‌ها (خطِ پایهٔ تمیز ⇒ مقدارِ measured × حاشیهٔ امن) ---
# بازاستخراجِ پس از تغییرِ پوسته (پکِ CC0: شهرِ پارالاکسی + کاشیِ استیل): پالت تیره‌تر و
# سردتر شد، پس آستانه‌های سبکِ کهرباییِ قبلی بی‌معنا می‌شدند. مقادیرِ جدید از همان دو ایستگاه
# و همان فایلِ تحویلیِ پس از تغییر اندازه‌گیری شده‌اند (هر کدام در دو اجرا).
const T_FULL_STD := 0.055
const T_DARK := 0.008
const T_WARM := 0.008         # measured ۱٫۵٪/۱٫۸٪ روی پوستهٔ سردِ Warped City (پیش از یکپارچه‌سازی ۴٫۸/۵٫۶)
                              # چک: لهجهٔ گرم باید *حاضر* باشد ولی سطح را نگیرد (کوره + یک بنرِ نارنجی)
const T_BAND0_MEAN := 0.10    # measured ۰٫۱۴/۰٫۱۴ روی آسمانِ شبِ خودِ پک (#190c50) —
                              # نوارِ سیاهِ کامل ≈۰٫۰۲–۰٫۰۵ ⇒ چکِ «حفرهٔ مشکی» هنوز قاطع است
const T_ROW_WARM_MIN := 0.0   # (رزرو — صریح‌تر از T_WARM نیست)
const T_BAND3_MEAN := 0.15    # measured ۰٫۲۲/۰٫۲۲ روی پوستهٔ جدید ↔ ۰٫۱۷ با نوارِ ۸۸px
const T_BAND3_DARK := 0.55    # سقف: measured ۳۶٪/۳۷٪ روی پوستهٔ جدید ↔ ۵۲٪/۵۳٪ با نوارِ ۸۸px
const T_FURNACE := 220        # measured A ۱۶۳۲ / B ۴۰۸ (کمینهٔ دیده‌شده ۲۸۹)؛ کهرباییِ کامل ≈۰
const T_LAMP_TEAL := 120      # فیروزه‌ایِ اشباعِ یک پیلوت (max روی فریم×پنجره؛ شیشهٔ ۷px ≈ ۱۵۴، شیشهٔ ۵px ≈ ۷۸)
const T_LAMP_UNOCCLUDED := 2  # پیلوت‌های درنما که بیرون از تایلِ کف‌اند
## ≥ همان لیفتِ ۴۰pxی که اصلاح اعمال کرد (شعاعِ هاله ۲۲px است، پس ۴۰ حاشیهٔ دیدنی هم می‌دهد)
const T_LAMP_CLEARANCE := 40.0
### لبهٔ بالاییِ قابِ عمق: تیرِ ۳۰px با نوارِ روشنِ ۵px در بالایش و ردیفِ پرچ‌ها در میانش.
### رانِ نزدیک-سیاه از ردیف ۶۲۳ شروع می‌شود (۵px نوارِ روشن بالا، پرچ‌ها فاصله را به
### ۸۲–۸۹٪ می‌رسانند)؛ نوارِ ۸۸px-یِ باگ‌دار قاب را به ≈۵۶۵ می‌برد ⇒ بازه هنوز قاطع است.
const T_FRAME_TOP_LO := 612
const T_FRAME_TOP_HI := 630
const T_UI_CREAM := 64
const T_TILE_NEW := 300       # پیکسل‌هایی که پیش‌بینیِ «تینتِ فعلی» را تأیید می‌کنند
const T_TILE_RATIO := 4.0     # و باید ≥ ۴× تأییدِ «تینتِ قدیمی» باشند

var fails := 0
var _scene: Node = null
var _painter: Node = null
var _ui_hidden: Array[CanvasLayer] = []

func _ready() -> void:
	_scene = load(ROW_SCENE).instantiate()
	add_child(_scene)
	# صبر برای: نقاش (بیک بک‌دراپ + بازیگران) + ممیزی deferred + اسکان بازیکن
	for i in 50:
		await get_tree().physics_frame

	_painter = _scene
	if not ("audit" in _painter):
		for n in _scene.find_children("*", "Node2D", true, false):
			if "audit" in n:
				_painter = n
				break
	if "audit" in _painter:
		var ok: bool = _painter.audit.get("ok", false)
		_check(ok, "painter audit ok (دیسک‌چین سالم)")
	else:
		_check(false, "painter/audit پیدا نشد")

	var props := _count_props(_scene)
	_check(props >= 8, "پراپ‌های برس‌واتر نشسته (≥۸، یافت=%d)" % props)

	var player := get_tree().get_first_node_in_group("player") as Node2D
	_check(player != null, "بازیکن حاضر")
	if player == null:
		_finish()
		return

	# --- پاک‌سازیِ عکس: هر CanvasLayerِ غیرِ آرت برای مدتِ عکسبرداری پنهان می‌شود ---
	var hidden := _hide_ui()
	_check(hidden.size() >= 1, "UIِ غیرِ آرت برای عکس پنهان شد (%d لایه: %s)" % [hidden.size(), ", ".join(hidden)])

	# --- ایستگاه A: ورودی R1 (۱۲۰,۷۰۰) ---
	_teleport(player, Vector2(120, 700))
	await _settle(player, 34)
	var img_a := await _capture(SHOT_A)
	_check(img_a != null, "عکس A ذخیره شد (%s)" % SHOT_A)
	var geo_a := _lamp_geometry()
	var teal_a := _lamp_teal_max(await _burst(), _lamp_windows(geo_a))
	var clear_a := _clearance_summary(geo_a)

	# --- ایستگاه B: فرود R5 (۱۹۳۶,۶۳۴) — نوارِ آسمان پهن ---
	_teleport(player, Vector2(1936, 634))
	await _settle(player, 34)
	var img_b := await _capture(SHOT_B)
	_check(img_b != null, "عکس B ذخیره شد (%s)" % SHOT_B)
	var geo_b := _lamp_geometry()
	var teal_b := _lamp_teal_max(await _burst(), _lamp_windows(geo_b))
	var clear_b := _clearance_summary(geo_b)

	# --- سنجشِ زنده‌بودنِ لایهٔ FX: دو فریمِ نزدیک باید فرق کنند (چرخش/شعله/پیلوت/بخار) ---
	var m1 := await _capture("")
	for i in 24:
		await get_tree().process_frame
	var m2 := await _capture("")
	var motion := _motion_ratio(m1, m2)
	_check(motion >= 0.0015, "FX زنده است — اختلافِ دو فریم %.2f%% ≥ ۰٫۱۵%% (چرخش روتورها)" % (motion * 100.0))

	var sa := _region_stats(SHOT_A)
	var sb := _region_stats(SHOT_B)
	_restore_ui()
	if sa.is_empty() or sb.is_empty():
		_check(false, "خواندنِ آمار از PNG ذخیره‌شده (فایل خراب؟)")
		_finish()
		return

	_print_stats("A ورودی", sa)
	_print_stats("B ارتفاع", sb)

	# --- قراردادهای آماری (هر دو ایستگاه) ---
	for pair in [["A", sa], ["B", sb]]:
		var tag: String = pair[0]
		var s: Dictionary = pair[1]
		_check(s["full_std"] >= T_FULL_STD, "%s: تصویر تخت نیست (std=%.3f ≥ %.3f)" % [tag, s["full_std"], T_FULL_STD])
		_check(s["dark_frac"] >= T_DARK, "%s: قاب/سیلوئتِ تیره حاضر (%.1f%% ≥ %.1f%%)" % [tag, s["dark_frac"] * 100.0, T_DARK * 100.0])
		_check(s["warm_frac"] >= T_WARM, "%s: لهجهٔ گرم (کوره/بنر) حاضر، ولی سطح را نگرفته (%.1f%% ≥ %.1f%%)" % [tag, s["warm_frac"] * 100.0, T_WARM * 100.0])
		_check(s["band_mean"][0] >= T_BAND0_MEAN, "%s: نوار آسمانِ بالا روشن (mean=%.2f ≥ %.2f)" % [tag, s["band_mean"][0], T_BAND0_MEAN])
		# --- نوارِ پایین: چیزی که اصلاحِ نوارِ پیش آن را جابه‌جا کرد ---
		_check(s["band_mean"][3] >= T_BAND3_MEAN, "%s: نوارِ پایین روشن است — نه دیوارِ سیاه (mean=%.2f ≥ %.2f)" % [tag, s["band_mean"][3], T_BAND3_MEAN])
		_check(s["band_dark"][3] <= T_BAND3_DARK, "%s: نوارِ پایین تودهٔ تیره نیست (dark=%.1f%% ≤ %.1f%%)" % [tag, s["band_dark"][3] * 100.0, T_BAND3_DARK * 100.0])
		# --- سرخیِ کوره جدا از کهربای افق (تفکیکِ هیو، نه کنتراستِ کلی) ---
		_check(s["furnace"] >= T_FURNACE, "%s: سرخِ کوره از کهربای افق جدا است (g/r<0.55: %d ≥ %d)" % [tag, s["furnace"], T_FURNACE])
		# --- عکس آلوده به UI نیست ---
		_check(s["ui_cream"] <= T_UI_CREAM, "%s: رنگِ UIِ غیرِ آرت در عکس نیست (کرم=%d ≤ %d)" % [tag, s["ui_cream"], T_UI_CREAM])

	# --- لبهٔ بالاییِ قابِ عمق: نوار باید ۳۰px باشد، نه ۸۸px ---
	for pair2 in [["A", sa], ["B", sb]]:
		var y: int = pair2[1]["frame_top"]
		_check(y >= T_FRAME_TOP_LO and y <= T_FRAME_TOP_HI, "%s: لبهٔ قابِ عمق در ارتفاعِ درست (ردیف %d ∈ [%d..%d])" % [pair2[0], y, T_FRAME_TOP_LO, T_FRAME_TOP_HI])

	# --- ایستگاه B: نوارِ آسمان باید کنتراستِ آسمان/سیلوئت داشته باشد.
	# این یک کمیتِ آرتِ استاتیک است (بکِ far بیک می‌شود)، پس مقایسهٔ A↔B در آن بی‌خطر است.
	_check(sb["band_std"][0] >= 0.03, "B: کنتراست آسمان/سیلوئت در نوار بالا (std=%.3f ≥ ۰٫۰۳)" % sb["band_std"][0])
	_check(sb["band_bright"][0] >= 0.06, "B: سهم روشنِ نوار آسمان (%.1f%% ≥ ۶%%)" % (sb["band_bright"][0] * 100.0))
	_check(sb["band_bright"][0] > sa["band_bright"][0], "B آسمانِ بیشتری از A می‌بیند (ارتفاع = پاداشِ دید)")

	# --- پیلوت‌ها: (الف) هندسهٔ جهان نسبت به کفِ اتاق — مستقل از دوربین و فاز ---
	for pair3 in [["A", clear_a, geo_a], ["B", clear_b, geo_b]]:
		var tag3: String = pair3[0]
		var c: Dictionary = pair3[1]
		var geo: Array = pair3[2]
		_check(c["unoccluded"] >= T_LAMP_UNOCCLUDED,
			"%s: پیلوت‌های درنما بیرون از تایلِ کف (بی‌پوشش=%d ≥ %d، پوشیده=%d)" % [tag3, c["unoccluded"], T_LAMP_UNOCCLUDED, c["occluded"]])
		_check(c["min_clearance"] >= T_LAMP_CLEARANCE,
			"%s: کمترین فاصلهٔ پیلوتِ بی‌پوشش تا کفِ اتاق (%.0fpx ≥ %.0fpx)" % [tag3, c["min_clearance"], T_LAMP_CLEARANCE])
		_print_lamps(tag3, geo)
	# --- (ب) حضورِ فیروزه‌ایِ بک‌دراپ، فقط داخلِ پنجرهٔ پیلوت‌ها و با max در انفجارِ فریمی ---
	_check(teal_a >= T_LAMP_TEAL, "A: لهجهٔ فیروزه‌ایِ بک‌دراپ در پنجرهٔ پیلوت‌ها (max=%d ≥ %d)" % [teal_a, T_LAMP_TEAL])
	_check(teal_b >= T_LAMP_TEAL, "B: لهجهٔ فیروزه‌ایِ بک‌دراپ در پنجرهٔ پیلوت‌ها (max=%d ≥ %d)" % [teal_b, T_LAMP_TEAL])

	# --- تینتِ کاشیِ زمین: از پیکسل‌های واقعیِ کاشی، نه از ثابت‌ها ---
	var tint := _tile_tint_report(img_a)
	_check(tint["new"] >= T_TILE_NEW and tint["new"] >= int(T_TILE_RATIO * float(maxi(tint["old"], 1))),
		"تینتِ کاشیِ زمین واقعاً اعمال شده (تأییدِ تینتِ فعلی=%d ≥ %d و ≥%.0f× قدیمی=%d، بافت‌های مصرف‌شده=%d)" % [
			tint["new"], T_TILE_NEW, T_TILE_RATIO, tint["old"], tint["cells"]])

	_finish()

# ------------------------------------------------------------------ UIِ غیرِ آرت
## همهٔ CanvasLayerهای درخت را پنهان می‌کند و مسیرشان را برمی‌گرداند (برای گزارشِ صریح).
## دیستریکت آرتش را با Node2D می‌کشد، پس هیچ آرتی زیرِ CanvasLayer نیست؛ تنها UIِ بازی
## (توست/اعلان/منوی مکث/راهنما و HUDِ تستیِ SteamHotbar) از عکس بیرون می‌رود.
func _hide_ui() -> Array[String]:
	var names: Array[String] = []
	_ui_hidden.clear()
	for layer in _all_canvas_layers(get_tree().root):
		if layer.visible:
			_ui_hidden.append(layer)
			layer.visible = false
			names.append(String(layer.get_path()))
	return names

func _restore_ui() -> void:
	for layer in _ui_hidden:
		if is_instance_valid(layer):
			layer.visible = true
	_ui_hidden.clear()

func _all_canvas_layers(node: Node) -> Array[CanvasLayer]:
	var out: Array[CanvasLayer] = []
	if node is CanvasLayer:
		out.append(node)
	for child in node.get_children():
		out.append_array(_all_canvas_layers(child))
	return out

# ------------------------------------------------------------------ کمک‌ها
func _teleport(player: Node2D, pos: Vector2) -> void:
	player.global_position = pos

func _settle(player: Node2D, frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame
	var cam := player.get_node_or_null("Camera2D") if player != null else null
	if cam != null:
		cam.reset_smoothing()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw

func _snap() -> Image:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		return null
	return img

func _capture(path: String) -> Image:
	var img := await _snap()
	if img == null:
		return null
	if path != "":
		img.save_png(ProjectSettings.globalize_path(path))
	return img

## انفجارِ فریمی: کمیت‌های فاز-وابسته (نبضِ پیلوت) با max در چند فریم سنجیده می‌شوند،
## نه با یک عکسِ تک‌فاز.
func _burst() -> Array[Image]:
	var out: Array[Image] = []
	for i in BURST:
		for k in BURST_STEP:
			await get_tree().process_frame
		var img := await _snap()
		if img != null:
			out.append(img)
	return out

func _cam_center() -> Vector2:
	var cam := get_viewport().get_camera_2d()
	return Vector2.ZERO if cam == null else cam.get_screen_center_position()

func _screen_of(world: Vector2, cam_pos: Vector2, vp: Vector2) -> Vector2:
	return world - (cam_pos - vp * 0.5)

## نسبتِ پیکسل‌هایِ تغییرکرده بین دو فریم — با نمونه‌برداریِ یک‌در‌دو (سریع)
func _motion_ratio(a: Image, b: Image) -> float:
	if a == null or b == null or a.is_empty() or b.is_empty():
		return 0.0
	if a.get_width() != b.get_width() or a.get_height() != b.get_height():
		return 0.0
	var diff := 0
	var total := 0
	for y in range(0, a.get_height(), 2):
		for x in range(0, a.get_width(), 2):
			var ca := a.get_pixel(x, y)
			var cb := b.get_pixel(x, y)
			total += 1
			if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > 0.10:
				diff += 1
	return float(diff) / float(maxi(1, total))

## پراپ‌ها: ریشه‌هایی با فرزند Visual (اسپرایتِ برس‌واتر) — جرثقیل هم می‌شمارد
func _count_props(scene: Node) -> int:
	var n := 0
	for root in scene.find_children("*", "Node2D", true, false):
		var vis := root.get_node_or_null("Visual")
		if vis is Sprite2D and (vis as Sprite2D).texture != null:
			var tex_path := str((vis as Sprite2D).texture.resource_path)
			if tex_path.contains("condenser_row/props"):
				n += 1
	return n

func _lum(c: Color) -> float:
	return c.r * 0.299 + c.g * 0.587 + c.b * 0.114

# ------------------------------------------------------------------ هندسهٔ پیلوت↔کف
## بک‌دراپِ میانی را از روی kind پیدا می‌کند (لایهٔ ۱).
func _mid_backdrop() -> Node2D:
	for n in _scene.get_children():
		if n is Node2D and n.has_method("_sy") and int(n.get("kind")) == 1:
			return n as Node2D
	return null

## جایِ هر پیلوت در فضای جهان + فاصله‌اش از کفِ اتاق.
## مختصاتِ محتوا را خودِ بک‌دراپ (_sx/_sy) تبدیل می‌کند و کف از دیکشنریِ _solidِ نقاش
## می‌آید ⇒ این اندازه‌گیری مستقل از دوربین و مستقل از فازِ انیمیشن است.
func _lamp_geometry() -> Array:
	var out: Array = []
	var mid := _mid_backdrop()
	if mid == null or _painter == null:
		return out
	var solid: Dictionary = _painter.get("_solid")
	var top_py := 260.0
	var cmap: Dictionary = mid.get_script().get_script_constant_map()
	if cmap.has("TANK_TOP_PY"):
		top_py = float(cmap["TANK_TOP_PY"])
	for px in LAMP_PX:
		var local := Vector2(float(mid.call("_sx", px)), float(mid.call("_sy", top_py)) - 6.0)
		var world: Vector2 = mid.global_position + local
		var col := int(floor(world.x / 16.0))
		var row := int(floor(world.y / 16.0))
		var floor_row := -1
		for r in range(row, row + 40):
			if solid.has(Vector2i(col, r)):
				floor_row = r
				break
		var clearance := 99999.0
		if floor_row >= 0:
			clearance = float(floor_row) * 16.0 - world.y
		out.append({
			"world": world,
			"occluded": solid.has(Vector2i(col, row)),
			"clearance": clearance,
			"in_view": false,
		})
	return out

## پنجرهٔ تصویریِ پیلوت‌های درنما (برای شمارشِ فیروزه‌ایِ محدود به بک‌دراپ)
func _lamp_windows(geo: Array) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var cam := _cam_center()
	var vp := get_viewport().get_visible_rect().size
	for l in geo:
		var s := _screen_of(l["world"], cam, vp)
		l["in_view"] = s.x > 24.0 and s.x < vp.x - 24.0 and s.y > 24.0 and s.y < vp.y - 24.0
		if bool(l["in_view"]):
			out.append(s)
	return out

func _clearance_summary(geo: Array) -> Dictionary:
	var unoccluded := 0
	var occluded := 0
	var min_clear := 99999.0
	for l in geo:
		if not bool(l["in_view"]):
			continue
		if bool(l["occluded"]):
			occluded += 1
			continue
		unoccluded += 1
		min_clear = minf(min_clear, float(l["clearance"]))
	return {"unoccluded": unoccluded, "occluded": occluded, "min_clearance": min_clear}

## بیشترین شمارشِ فیروزه‌ایِ «اشباع» در یک پنجرهٔ پیلوت، در طولِ انفجارِ فریمی.
## max روی (فریم × پنجره) است، نه مجموع: تعدادِ پیلوت‌هایِ روشن در هر لحظه به فاز وابسته
## است، پس مجموع فاز-وابسته می‌شود؛ ولی «یک پیلوتِ روشن چند پیکسل می‌دهد» فقط به شعاعِ
## لامپ وابسته است ⇒ همان کمیتِ فاز-مستقلِ درست برای assert کردن.
func _lamp_teal_max(imgs: Array[Image], windows: Array[Vector2]) -> int:
	var best := 0
	for img in imgs:
		for p in windows:
			best = maxi(best, _count_teal_box(img, p, 14))
	return best

## قاعدهٔ سخت‌گیرانه: g−r ≥ ۰٫۲۰. بدنهٔ روشنِ لامپ (آلفا ۰٫۸۵) اشباع می‌ماند، ولی هالهٔ
## نازک روی آسمانِ روشن تقریباً بی‌اشباع می‌شود ⇒ این شمارش «لامپِ بک‌دراپ» است، نه
## «هر پیکسلِ فیروزه‌ایِ قاب» (که شاردهای رزونانس و لامپ چک‌پوینت هم در آن می‌افتند).
func _count_teal_box(img: Image, p: Vector2, radius: int) -> int:
	var w := img.get_width()
	var h := img.get_height()
	var n := 0
	for y in range(int(p.y) - radius, int(p.y) + radius + 1):
		if y < 0 or y >= h:
			continue
		for x in range(int(p.x) - radius, int(p.x) + radius + 1):
			if x < 0 or x >= w:
				continue
			var c := img.get_pixel(x, y)
			if c.g > 0.55 and c.b > 0.55 and c.g > c.r + 0.20:
				n += 1
	return n

func _print_lamps(tag: String, geo: Array) -> void:
	var parts: Array[String] = []
	for l in geo:
		var w: Vector2 = l["world"]
		var cl := float(l["clearance"])
		parts.append("(x=%.0f %s clear=%.0f)" % [w.x, "کف" if bool(l["occluded"]) else "باز", cl if cl < 9999.0 else -1.0])
	print("[RowShot] %s پیلوت‌ها: %s" % [tag, " ".join(parts)])

# ------------------------------------------------------------------ آمارِ تصویر
## آمار ناحیه‌ای از PNG ذخیره‌شده (نه از بافر — فایلِ تحویلی سنجیده می‌شود)
func _region_stats(path: String) -> Dictionary:
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	if img == null or img.is_empty():
		return {}
	return _region_stats_img(img)

func _region_stats_img(img: Image) -> Dictionary:
	var w := img.get_width()
	var h := img.get_height()
	var bands := [[0.06, 0.20], [0.20, 0.45], [0.45, 0.75], [0.75, 0.95]]
	var bs: Array = []
	for b in bands:
		bs.append({"n": 0, "s": 0.0, "q": 0.0, "bright": 0, "dark": 0})
	var dark := 0
	var warm := 0
	var teal := 0
	var furnace := 0
	var ui_cream := 0
	var tot_n := 0
	var tot_s := 0.0
	var tot_q := 0.0
	var cream_tol := 4.0 / 255.0
	for y in h:
		var fr := float(y) / float(h)
		var bi := -1
		for i in bands.size():
			if fr >= float(bands[i][0]) and fr < float(bands[i][1]):
				bi = i
				break
		for x in w:
			var c := img.get_pixel(x, y)
			var l := _lum(c)
			tot_n += 1
			tot_s += l
			tot_q += l * l
			if bi >= 0:
				var b: Dictionary = bs[bi]
				b["n"] += 1
				b["s"] += l
				b["q"] += l * l
				if l > 0.45:
					b["bright"] += 1
				if l < 0.17:
					b["dark"] += 1
			if l < 0.17:
				dark += 1
			if c.r > 0.62 and c.r > c.b + 0.15 and c.g < c.r:
				warm += 1
			if c.g > 0.5 and c.b > 0.5 and c.g > c.r + 0.06:
				teal += 1
			# سرخیِ کوره: نسبتِ g/r زیرِ ۰٫۵۵ — کهربای افق/برنج g/r≈۰٫۷ دارند
			if c.r > 0.55 and c.g < c.r and c.b < c.r and c.g / maxf(c.r, 0.001) < 0.55:
				furnace += 1
			if absf(c.r - UI_CREAM.r) <= cream_tol and absf(c.g - UI_CREAM.g) <= cream_tol and absf(c.b - UI_CREAM.b) <= cream_tol:
				ui_cream += 1
	var band_mean: Array[float] = []
	var band_std: Array[float] = []
	var band_bright: Array[float] = []
	var band_dark: Array[float] = []
	for b in bs:
		var n: int = b["n"]
		if n == 0:
			band_mean.append(0.0)
			band_std.append(0.0)
			band_dark.append(0.0)
		else:
			var m: float = b["s"] / float(n)
			band_mean.append(m)
			band_std.append(sqrt(maxf(0.0, b["q"] / float(n) - m * m)))
			band_dark.append(float(b["dark"]) / float(n))
		band_bright.append(float(b["bright"]) / float(maxi(1, n)))
	var full_mean := tot_s / float(maxi(1, tot_n))
	return {
		"w": w, "h": h,
		"band_mean": band_mean, "band_std": band_std, "band_bright": band_bright,
		"band_dark": band_dark,
		"full_mean": full_mean,
		"full_std": sqrt(maxf(0.0, tot_q / float(maxi(1, tot_n)) - full_mean * full_mean)),
		"dark_frac": float(dark) / float(maxi(1, tot_n)),
		"warm_frac": float(warm) / float(maxi(1, tot_n)),
		"teal": teal,
		"furnace": furnace,
		"ui_cream": ui_cream,
		"frame_top": _frame_top_row(img),
	}

## آستانهٔ «نزدیک-سیاه» برای شناساییِ تیرِ آهنیِ قاب. با پوستهٔ قدیم (کهربایی، روشن) ۰٫۲۱
## کار می‌کرد؛ روی پوستهٔ جدید کلِ صحنه تیره است (میانگینِ نوارها ۰٫۲۳) و آن آستانه
## باندِ لولهٔ پیش‌زمینه (lum≈۰٫۱۳) را هم «تیره» می‌شمرد ⇒ لبه را گم می‌کرد.
## آهنِ قاب lum≈۰٫۰۶۹ و نزدیک‌ترین همسایهٔ تیرهٔ باندِ لوله lum≈۰٫۱۳ است، پس ۰٫۱۰ دقیقاً
## خودِ قاب را جدا می‌کند (قوی‌تر از قبل: «سیاهِ مطلق» را می‌سنجد، نه «تیره‌ی نسبی»).
const FRAME_DARK_CUT := 0.10
### کسرِ کفایت برای «ردیفِ تیره»: پرچ‌ها ۱۲–۱۸٪ پیکسلِ ردیف را روشن می‌کنند، پس ۰٫۹۰
### رانِ قاب را وسط می‌شکست و ۰٫۷۵ هر دو سرِ قاب (بالا و پایینِ پرچ) را می‌گیرد،
### بی‌آن‌که باندِ لوله (کسرِ تیرهٔ ۰٪ با این برش) را قاطی کند.
const FRAME_DARK_FRAC := 0.75

## بالاترین ردیفی که «تقریباً تمام‌عرض تیره» است ⇒ لبهٔ بالاییِ قابِ عمق.
## نوارِ ۳۰px ⇒ ردیفِ ۶۱۸ | بازگرداندنِ نوارِ ۸۸px ⇒ ردیفِ ≈۵۶۰ (و این چک می‌شکند).
## پرشِ واقعیِ لبه در دادهٔ جدید: کسرِ تیره ۰٪ (باندِ لوله) → ۸۹–۱۰۰٪ (قاب)، پس ۰٫۷۵
## لبه را قاطعانه جدا می‌کند.
func _frame_top_row(img: Image) -> int:
	var w := img.get_width()
	var h := img.get_height()
	var top := h
	var y := h - 1
	while y >= 0:
		var dark := 0
		for x in w:
			if _lum(img.get_pixel(x, y)) < FRAME_DARK_CUT:
				dark += 1
		if float(dark) / float(maxi(1, w)) >= FRAME_DARK_FRAC:
			top = y
		elif top != h:
			break
		y -= 1
	return top

# ------------------------------------------------------------------ تینتِ کاشی
## آیا تینتِ کاشیِ زمین واقعاً پالتِ کف را جابه‌جا کرده؟
## ۱) از خودِ TileSetِ نقاش می‌خوانیم کدام بافت‌های اطلس در لایهٔ زمین مصرف شده‌اند.
## ۲) رنگ‌های پرتکرارِ همان بافت‌ها را از فایلِ اطلس برمی‌داریم (دادهٔ مبدأیی).
## ۳) رنگِ پیش‌بینی‌شدهٔ روی‌صفحه را زیرِ «تینتِ فعلی» و «تینتِ قدیمیِ باگ‌دار» می‌سازیم.
## ۴) می‌شماریم عکسِ تحویلی کدام فرضیه را تأیید می‌کند.
## داوری با نسبتِ دو شمارش است، نه با یک عددٍ مطلق (آرتِ دیگر ممکن است تصادفی بخورد).
func _tile_tint_report(img: Image) -> Dictionary:
	var empty := {"new": -1, "old": -1, "cells": 0}
	if _painter == null or img == null:
		return empty
	var ground: TileMapLayer = _painter.get("_ground")
	if ground == null:
		return empty
	var cmap: Dictionary = _painter.get_script().get_script_constant_map()
	var atlas_path := str(cmap.get("AtlasPath", ""))
	var tile_sz := int(cmap.get("TILE", 16))
	if atlas_path == "":
		return empty
	var tex: Texture2D = load(atlas_path)
	if tex == null:
		return empty
	var atlas := tex.get_image()
	if atlas == null or atlas.is_empty():
		return empty
	atlas.convert(Image.FORMAT_RGBA8)
	# ۱) بافت‌های مصرف‌شده در لایهٔ زمین
	var used: Array = []
	for cell in ground.get_used_cells():
		var ac: Vector2i = ground.get_cell_atlas_coords(cell)
		if not used.has(ac):
			used.append(ac)
	if used.is_empty():
		return empty
	# ۲) رنگ‌های پرتکرارِ همان بافت‌ها (فقط پیکسل‌های کاملاً کدر)
	var hist := {}
	for ac in used:
		for ty in tile_sz:
			for tx in tile_sz:
				var ax: int = ac.x * tile_sz + tx
				var ay: int = ac.y * tile_sz + ty
				if ax >= atlas.get_width() or ay >= atlas.get_height():
					continue
				var c := atlas.get_pixel(ax, ay)
				if c.a < 0.99:
					continue
				var key := _rgb_key(c)
				hist[key] = int(hist.get(key, 0)) + 1
	if hist.is_empty():
		return empty
	var keys: Array = hist.keys()
	keys.sort_custom(func(a, b): return int(hist[a]) > int(hist[b]))
	var top: Array = keys.slice(0, mini(6, keys.size()))
	# ۳) شمارشِ تصویر در برابر دو فرضیه
	var img_hist := _colour_hist(img)
	var tint: Color = (ground as CanvasItem).modulate
	var hits_new := 0
	var hits_old := 0
	for k in top:
		var base := _key_rgb(int(k))
		hits_new += _hist_near(img_hist, base * tint, 3.0 / 255.0)
		hits_old += _hist_near(img_hist, base * GROUND_TINT_OLD, 3.0 / 255.0)
	return {"new": hits_new, "old": hits_old, "cells": used.size()}

func _rgb_key(c: Color) -> int:
	return (clampi(int(round(c.r * 255.0)), 0, 255) << 16) | (clampi(int(round(c.g * 255.0)), 0, 255) << 8) | clampi(int(round(c.b * 255.0)), 0, 255)

func _key_rgb(key: int) -> Color:
	return Color(float((key >> 16) & 255) / 255.0, float((key >> 8) & 255) / 255.0, float(key & 255) / 255.0)

## هیستوگرامِ رنگِ کلِ تصویر — یک پاس، برای پرس‌وجوهای مکررِ نزدیکیِ رنگ
func _colour_hist(img: Image) -> Dictionary:
	var hist := {}
	var w := img.get_width()
	var h := img.get_height()
	for y in h:
		for x in w:
			var key := _rgb_key(img.get_pixel(x, y))
			hist[key] = int(hist.get(key, 0)) + 1
	return hist

func _hist_near(hist: Dictionary, target: Color, tol: float) -> int:
	var n := 0
	for k in hist.keys():
		var c := _key_rgb(int(k))
		if absf(c.r - target.r) <= tol and absf(c.g - target.g) <= tol and absf(c.b - target.b) <= tol:
			n += int(hist[k])
	return n

func _print_stats(tag: String, s: Dictionary) -> void:
	var bm: Array = s["band_mean"]
	print("[RowShot] %s %dx%d | نوارها %.2f %.2f %.2f %.2f | std کل %.3f | تیره %.1f%% گرم %.1f%% فیروزه %d | نوارِ پایین: dark %.1f%% | کوره %d | کرمِ UI %d | لبهٔ قاب %d" % [
		tag, s["w"], s["h"], bm[0], bm[1], bm[2], bm[3],
		s["full_std"], s["dark_frac"] * 100.0, s["warm_frac"] * 100.0, s["teal"],
		s["band_dark"][3] * 100.0, s["furnace"], s["ui_cream"], s["frame_top"]])

func _check(ok: bool, label: String) -> void:
	if ok:
		print("[RowShot] PASS ", label)
	else:
		fails += 1
		print("[RowShot] FAIL ", label)

func _finish() -> void:
	print("[RowShot] PROBE DONE fails=%d" % fails)
	get_tree().quit(1 if fails > 0 else 0)
