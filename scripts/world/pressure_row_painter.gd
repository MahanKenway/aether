# فایل: pressure_row_painter.gd
# نقاش «صف فشار» (دیستریکت پلتفرمر بخار): هندسهٔ اتاق‌ها از جدول ثابت‌ها، بازیگران خودساز،
# و ممیزی مسیر. ستونِ فقرات خلاقانه: ونت‌های بخارِ «انداز» (launcher) بازیکن را به بالا پرتاب می‌کنند —
# هم به‌عنوان فعلِ اجباریِ عبور (دیوار فشار و ارگن بخار) و هم به‌عنوان پاداشِ اکتشافی (طاقچهٔ سکه).
# قرارداد: تایل ۱۶px، دیوار = جامد، کف = کلاهک FL روی لایهٔ زمین، بدنه = WFACE.
# ارتفاع‌سنجی حرکت: پرش تکی ۵۶px | زنجیرهٔ بوست ~۱۲۱px | پرتاب ونت ≥۱۶۰px (تضمینی) — پس:
#   لبهٔ فقط-بوست: ۶۴–۷۷px بالای کفِ پرتاب | لبهٔ فقط-ونت: ۸–۹ تایل (۱۲۸–۱۴۴px) بالای کفِ ونت.
class_name PressureRowPainter
extends Node2D

# پوستهٔ سطح از پکِ CC0 بیرونی می‌آید (assets/game/tiles/condenser_row/، رجوع به PROVENANCE.md):
# Warped City (ansimuz) — تایل‌ستِ ۳۸۴×۲۵۶ روی گریدِ ۱۶px (۲۴×۱۶ کاشی) و همان پالت/چگالیِ
# سه لایهٔ بک‌دراپ ⇒ «جنس» سطح و آسمان یکسان است. نقش‌ها با معیارِ هندسی انتخاب شده‌اند:
#   FL    (15,9): کلاهکِ سازه‌ای — نوارِ روشنِ بالا (T=۱۶۲) و بدنهٔ ساختاریِ تیره (B=۹)
#   WFACE (10,2): پانلِ عمودیِ تیمتر (cov=۱٬۰۰، L=۵۹، T=B) — بدنهٔ جامد
# کلاهک روی لایهٔ *زمین* و روی همان ردیفِ برخورد کشیده می‌شود (نه یک ردیف بالاتر): سطحِ
# راه‌رفتن دقیقاً روی خطِ پا می‌نشیند و بدنهٔ پانل از میانِ بخشِ خاکستریِ کلاهک دیده می‌شود.
const TILE := 16
const AtlasPath := "res://assets/game/tiles/condenser_row/tiles_warped.png"
const FL := Vector2i(15, 9)
const WFACE := Vector2i(10, 2)

# --- ثابت‌های حرکتِ اندازه‌گیری‌شده (فاز ۲) ---
const SINGLE_JUMP_CROSS := 146.0  # px افقیِ یک پرش کامل
const BOOST_CROSS := 290.0        # px افقی با ضربهٔ دوم Boost
const MAX_LEDGE_STEP_PX := 77.0   # بیشینهٔ پلهٔ اجباری رو به بالا

# --- چیدمان اتاق‌ها (تایل؛ y به پایین؛ floor_y = ردیف جامدِ سطح راه‌رفتن) ---
# kind: "floor" → نسبت فضای آزاد ۰٫۷۰–۰٫۸۵ | "corridor" → عبور عمودی ۳–۵ تایل
# R2: کف غربی ۴۴ (درب ورودی هم‌سطح → بازگشت آزاد)، دیوار فشار ستون ۴۶ (۱۲۸px > زنجیرهٔ بوست ۱۲۱px)
#     → عبور شرقی فقط با پرتابِ ونت V2 روی راهروی فلزی ردیف ۴۱.
# R4 «ارگن بخار»: سه ونتِ روی هم (۵۸→۵۰→۴۲→۳۴) — هر پرش ۱۲۸px، زنجیرهٔ صعودِ امضای دیستریکت.
# R5/R6: سراشیبی کندانسور تا دروازهٔ خط ونت در شرق.
const ROOMS := [
	{"id": "R1", "kind": "floor", "x0": 0, "x1": 26, "ceil": 26, "floor_y": 44,
		"segs": [[1, 25, 44]], "plats": [[6, 8, 41]]},
	{"id": "R2", "kind": "floor", "x0": 27, "x1": 56, "ceil": 32, "floor_y": 50,
		"segs": [[27, 33, 47], [34, 55, 50]], "plats": []},
	{"id": "R3", "kind": "floor", "x0": 57, "x1": 84, "ceil": 38, "floor_y": 54,
		"segs": [[57, 63, 51], [64, 70, 54], [71, 77, 54], [78, 83, 54]], "plats": [[61, 62, 48]]},
	{"id": "R4", "kind": "floor", "x0": 85, "x1": 112, "ceil": 26, "floor_y": 58,
		"segs": [[85, 111, 58]], "plats": []},
	{"id": "R5", "kind": "floor", "x0": 113, "x1": 130, "ceil": 36, "floor_y": 44,
		"segs": [[113, 118, 36], [119, 124, 40], [125, 129, 44]],
		"ceils": [[113, 118, 30], [119, 124, 32], [125, 130, 34]]},
	{"id": "R6", "kind": "corridor", "x0": 131, "x1": 148, "ceil": 44, "floor_y": 48,
		"segs": [[131, 147, 48]], "plats": []},
]

# دیوارهای جداکننده: [ستون، ردیف‌بالا، ردیف‌پایین] — حفرهٔ در از این حذف می‌شود
const WALLS := [[0, 26, 47], [26, 26, 47], [56, 34, 57], [84, 38, 61],
	[112, 26, 39], [130, 30, 51], [148, 44, 51]]
# درها: [ستون، ردیف‌بالا، ردیف‌پایین، کف غربی، کف شرقی]
# بازگشت به غرب همیشه پله‌ای ≤۳ تایل (۴۸px < پرش ۵۶px) — اصول backtrack؛
# (R3→R2 و R4→R3 در مسیر شرقی فقط-پایین‌اند، پس بازگشتِ آن‌ها پلهٔ کوچک/سقوطِ آزاد است)
const DOORS := [[26, 42, 46, 44, 47], [56, 46, 50, 50, 51], [84, 51, 57, 54, 58],
	[112, 31, 35, 34, 36], [130, 41, 47, 44, 48]]

# پنجره‌های سقفی (اسکای‌لایت): [x0، x1، ردیف سقف] — سقفِ باز ⇒ آسمان/سیلوئتِ بک‌دراپ
# از داخل اتاق‌ها خوانا می‌شود (ترازِ بصری با پاسِ چاه بخار). در ستونِ ونت‌ها و مسیرها
# بی‌اثر است: حذفِ سلولِ جامد فقط «بازتر» می‌کند و نسبت‌های ممیزی در بازه می‌مانند.
const SKYLIGHTS := [[10, 16, 26], [38, 44, 32], [91, 98, 26], [114, 118, 30]]

# --- ونت‌های انداز: [ستون، ردیف کف، سکون (s)، [x0، x1، ردیف لبهٔ فرود]] ---
# قانون طراحی: صعودِ هدف ۱۲۸–۱۴۴px (بیش از زنجیرهٔ بوست ۱۲۱px ⇒ فقط-ونت)، ستونِ بالای ونت کاملاً باز،
# و لبهٔ فرود — بجز ستونِ خودِ ونت — همسایهٔ ونت نیست (پرش در ستون آزاد انجام می‌شود، بعد رانش افقی روی لبه؛
# ستونِ ونت عمداً تا لبه باز است تا رانشِ صفر هم روی لبه فرود بیاید).
const LAUNCH_VENTS := [
	[13, 44, 2.0, [15, 21, 35]],    # V1 — آموزشِ اختیاری: طاقچهٔ سکه بالای تالار عقربه‌ها
	[40, 50, 2.6, [43, 49, 41]],    # V2 — عبور اجباری از دیوار فشار (راهروی فلزی ردیف ۴۱)
	[99, 58, 2.0, [92, 97, 50]],    # V3 — ارگن، پلهٔ ۱ (کف → طبقهٔ ۱)
	[96, 50, 2.4, [100, 107, 42]],  # V4 — ارگن، پلهٔ ۲ (طبقهٔ ۱ → طبقهٔ ۲)
	[104, 42, 2.8, [109, 111, 34]], # V5 — ارگن، پلهٔ ۳ (طبقهٔ ۲ → طاقچهٔ خروج)
]
const VENT_MIN_HEADROOM_TILES := 13  # حداقل فضای سر (۲۰۸px — اوج اندازه‌گیری‌شده ۲۱۱px با پینِ جت)
const VENT_MIN_RISE_PX := 128.0      # ≥ زنجیرهٔ بوست ۱۲۱px ⇒ لبه فقط با ونت
const VENT_MAX_RISE_PX := 144.0      # ≤ سقفِ تضمینی پرتاب (۱۶۰px) منهای حاشیه

# لبهٔ فقط-بوست: [x0، x1، ردیف لبه، ردیف کفِ پرتاب] — دقیقاً ۴ تایل = ۶۴px (> پرش ۵۶، < بوستِ از کف)
const BOOST_LEDGES := [[74, 75, 50, 54]]

const SPIKES := [[60, 51], [68, 54], [91, 58], [106, 58]]  # [ستون، ردیف کف]
const SAFE_CELLS := [Vector2i(52, 49), Vector2i(114, 33)]  # چراغ‌های امن (چک‌پوینت)
const SHARDS := [[18, 34], [45, 40], [105, 41], [122, 39]] # تکه‌های رزونانس — پاداش فقط-ونت
const LEDGE_COINS := [[16, 34], [17, 34], [19, 34], [20, 34]]     # سکه‌های طاقچهٔ V1
const BOOST_COINS := [[74, 48], [75, 48]]                          # سکه‌های لبهٔ فقط-بوست
const WELL_CELL := Vector2i(77, 54)        # چاه رزونانس پیش از لبهٔ فقط-بوست
const ROW_SPAWN := Vector2(120, 700)       # ورودِ همیشگی (۸۰px شرقِ گیتِ غربی)
const ENTRY_CELL := Vector2i(2, 43)        # سلول ایستادن BFS ورود
const EXIT_MIN_X := 140                    # شرقِ این ستون = فرودِ پایانی (کنار گیت خط ونت)
const LANTERNS := [[1, 43], [24, 43], [52, 49], [80, 53], [86, 57], [110, 57], [114, 35], [140, 47]]
const PIPES := [[2, 30, 5], [25, 30, 6], [57, 40, 5], [85, 30, 7], [113, 31, 4], [132, 42, 3]]
const DEATH_FLOOR_Y := 66 * TILE           # زیر همه‌ی توده‌ها (قرارداد ۶)

var audit: Dictionary = {}          # پروب این را می‌خواند
var _solid: Dictionary = {}         # Vector2i → true — مرجع برخورد
var _ground: TileMapLayer
var _walls: TileMapLayer

@onready var _vent_scene: PackedScene = preload("res://scenes/world/steam_vent.tscn")
@onready var _spike_scene: PackedScene = preload("res://scenes/world/spike_strip.tscn")
@onready var _safe_scene: PackedScene = preload("res://scenes/world/safe_point.tscn")
@onready var _pickup_scene: PackedScene = preload("res://scenes/world/pickup.tscn")
@onready var _shard_data: Resource = preload("res://data/item_resonance_shard.tres")

func _ready() -> void:
	_build_tiles()
	_paint_catwalk_lips()
	_spawn_actors()
	_paint_machinery()
	_paint_boilers()
	_paint_belts()
	_paint_row_props()
	_setup_party_and_camera()
	call_deferred("_run_audit")

# ------------------------------------------------------------------ هندسه
func _build_tiles() -> void:
	var atlas: Texture2D = load(AtlasPath)
	if atlas == null:
		push_error("PressureRowPainter: atlas missing: " + AtlasPath)
		return
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	var src := TileSetAtlasSource.new()
	src.texture = atlas
	src.texture_region_size = Vector2i(TILE, TILE)
	for c in [FL, WFACE]:
		src.create_tile(c)
	ts.add_source(src, 0)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)
	for c in [WFACE]:
		var td := src.get_tile_data(c, 0)
		if td == null:
			continue
		td.add_collision_polygon(0)
		td.set_collision_polygon_points(0, 0, PackedVector2Array([
			Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)]))

	_ground = TileMapLayer.new()
	_walls = TileMapLayer.new()
	_ground.name = "GroundTiles"
	_walls.name = "WallTiles"
	_ground.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_walls.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# تینتِ استیل: کاشی‌های پکِ جدید خاکستریِ سردند، پس گرمیِ دیستریکت را از تینت نمی‌گیریم
	# و نمی‌خواهیم بگیریم — لهجهٔ گرم (برنج/کوره/کندانسورها) در بک‌دراپ و پراپ‌ها می‌ماند.
	# فِیس کمی سرد و کف تقریباً بی‌تینت است تا سکو از دیوار جدا خوانده شود.
	_ground.modulate = Color(1.00, 0.99, 0.96)
	_walls.modulate = Color(0.90, 0.93, 0.98)
	_ground.tile_set = ts
	_walls.tile_set = ts
	add_child(_walls)
	add_child(_ground)

	# جامدها: کف‌ها + سقف‌ها + دیوارها + طاقچهٔ V1 و راهروی V2 و طبقه‌های ارگن
	for room in ROOMS:
		for seg in room["segs"]:
			for x in range(seg[0], seg[1] + 1):
				for y in range(seg[2], seg[2] + 4):
					_solid[Vector2i(x, y)] = true
		for plat in room.get("plats", []):
			for x in range(plat[0], plat[1] + 1):
				_solid[Vector2i(x, plat[2])] = true
		var ceils: Array = room.get("ceils", [[room["x0"], room["x1"], room["ceil"]]])
		for c in ceils:
			for x in range(c[0], c[1] + 1):
				_solid[Vector2i(x, c[2])] = true
	# لبه‌های پرتاب: طاقچهٔ V1 + راهروی V2 + طبقه‌های ارگن + طاقچهٔ خروج
	for v in LAUNCH_VENTS:
		var tgt: Array = v[3]
		for x in range(tgt[0], tgt[1] + 1):
			_solid[Vector2i(x, tgt[2])] = true
	# ضخیم‌کردن طاقچهٔ خروج (۲ ردیف) — فرودِ درِ ۱۱۲ به تکیه‌گاه ۲ ردیفی نیاز دارد
	for x in range(109, 112):
		_solid[Vector2i(x, 35)] = true
	# لبهٔ فقط-بوست
	for b in BOOST_LEDGES:
		for x in range(b[0], b[1] + 1):
			_solid[Vector2i(x, b[2])] = true
	for w in WALLS:
		for y in range(w[1], w[2] + 1):
			_solid[Vector2i(w[0], y)] = true
	for d in DOORS:
		for y in range(d[1] - 1, d[2] + 1):
			_solid.erase(Vector2i(d[0], y))
		# آستانهٔ زیر در: ستون در تا کف اتاق پایین‌تر پر شود — هیچ شکافِ ته‌ته‌ای
		for y in range(d[2] + 1, maxi(d[3], d[4]) + 2):
			_solid[Vector2i(d[0], y)] = true
	# اسکای‌لایت‌ها: آخرین مرحلهٔ حفر — سقفِ باز زیر نور
	for sk in SKYLIGHTS:
		for x in range(sk[0], sk[1] + 1):
			_solid.erase(Vector2i(x, sk[2]))

	# رنگ‌آمیزی: همهٔ جامدها بدنه؛ ردیفِ سطحِ هر ستون کلاهک می‌گیرد — روی همان سلولِ جامد
	# (لایهٔ زمین روی دیوار می‌افتد)، پس لبهٔ بالاییِ کلاهک = خطِ برخورد = خطِ پای بازیکن.
	for cell: Vector2i in _solid.keys():
		_walls.set_cell(cell, 0, WFACE)
		if not _solid.has(cell + Vector2i.UP):
			_ground.set_cell(cell, 0, FL)

func _world(col: float, row: float) -> Vector2:
	return Vector2(col * TILE, row * TILE)

# ------------------------------------------------------------------ بازیگران
func _spawn_actors() -> void:
	# ونت‌های انداز: launcher=true — فوران به‌جای آسیب، پرتاب به بالا (یک‌بار در هر چرخه)
	for v in LAUNCH_VENTS:
		var vent := _vent_scene.instantiate()
		vent.position = _world(v[0], v[1]) + Vector2(8, 0)
		vent.launcher = true
		vent.idle_sec = v[2]  # فاز ثابت per-instance — ریتم قابل‌یادگیری
		add_child(vent)
	for s in SPIKES:
		var spike := _spike_scene.instantiate()
		spike.position = _world(s[0], s[1]) + Vector2(8, 0)
		add_child(spike)

	for sc in SAFE_CELLS:
		var safe := _safe_scene.instantiate()
		safe.position = _world(sc.x, sc.y) + Vector2(8, 0)
		add_child(safe)

	for sh in SHARDS:
		var pickup := _pickup_scene.instantiate()
		pickup.item_data = _shard_data
		pickup.position = _world(sh[0], sh[1]) + Vector2(8, -12)
		add_child(pickup)
	var coin_data := load("res://data/item_coin.tres")
	for c in LEDGE_COINS + BOOST_COINS:
		var coin := _pickup_scene.instantiate()
		coin.item_data = coin_data
		coin.position = _world(c[0], c[1]) + Vector2(8, -12)
		add_child(coin)
	var well := preload("res://scripts/world/resonance_well.gd").new()
	well.position = _world(WELL_CELL.x, WELL_CELL.y) + Vector2(8, -8)
	add_child(well)

	# تابلوی آموزش کنار V1: در محل استفاده، نه منو (الگوی خوانایی)
	var sign_label := Label.new()
	sign_label.text = "Ride the steam — vents erupt sky-high!"
	sign_label.position = _world(9, 42) + Vector2(4, 0)
	sign_label.modulate = Color(0.6, 1.0, 0.95, 0.9)
	add_child(sign_label)
	var arrow := Polygon2D.new()
	arrow.color = Color(0.6, 1.0, 0.95, 0.55)
	var ap := _world(11, 43) + Vector2(6, 6)
	arrow.polygon = PackedVector2Array([ap, ap + Vector2(16, 8), ap + Vector2(16, -8)])
	add_child(arrow)

	# کف مرگ: هر سقوطِ زیر محدوده → بازگشت به آخرین لنگر (قرارداد ۶)
	var death := Area2D.new()
	death.name = "DeathFloor"
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(2600, 300)
	shape.shape = rect
	death.add_child(shape)
	death.position = Vector2(1200, DEATH_FLOOR_Y + 150)
	death.body_entered.connect(_on_death_floor)
	add_child(death)

	# تزئین دیوار: چراغ برنجی + لوله (فقط روی جامد — prop شناور ممنوع)
	var fire: Texture2D = load("res://assets/game/tiles/pixel_dungeon/v2/fire_a.png")
	for l in LANTERNS:
		var lamp := Node2D.new()
		lamp.position = _world(l[0], l[1]) + Vector2(8, -26)
		var cap := Polygon2D.new()
		cap.color = Color(0.16, 0.21, 0.27)
		cap.polygon = PackedVector2Array([
			Vector2(-9, -9), Vector2(9, -9), Vector2(7, -5), Vector2(-7, -5)])
		lamp.add_child(cap)
		var housing := Polygon2D.new()
		housing.color = Color(0.24, 0.31, 0.40)
		housing.polygon = PackedVector2Array([
			Vector2(-7, -5), Vector2(7, -5), Vector2(5, 12), Vector2(-5, 12)])
		lamp.add_child(housing)
		var glass := Polygon2D.new()
		glass.color = Color(0.45, 0.92, 1.00, 0.95)
		glass.polygon = PackedVector2Array([
			Vector2(-4, -2), Vector2(4, -2), Vector2(3, 10), Vector2(-3, 10)])
		lamp.add_child(glass)
		add_child(lamp)
		if fire != null:
			var glow := Sprite2D.new()
			glow.texture = fire
			glow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			glow.position = Vector2(0, 5)
			glow.scale = Vector2(0.4, 0.4)
			glow.modulate = Color(0.55, 0.95, 1.00, 0.85)
			lamp.add_child(glow)
	for p in PIPES:
		var pipe := Polygon2D.new()
		pipe.color = Color(0.35, 0.4, 0.46)
		var px := _world(p[0], p[1])
		pipe.polygon = PackedVector2Array([px, px + Vector2(10, 0), px + Vector2(10, p[2] * TILE), px + Vector2(0, p[2] * TILE)])
		add_child(pipe)
		var wheel := Polygon2D.new()
		wheel.color = Color(0.42, 0.52, 0.62)
		wheel.polygon = _circle_poly(px + Vector2(5, 7), 7.0)
		add_child(wheel)
		var hub := Polygon2D.new()
		hub.color = Color(0.09, 0.11, 0.14)
		hub.polygon = _circle_poly(px + Vector2(5, 7), 2.6)
		add_child(hub)

func _on_death_floor(body: Node) -> void:
	if body is PlayerController:
		body.take_damage(9999, false)
	elif body is CompanionController:
		var leader := get_tree().get_first_node_in_group("leader") as Node2D
		if leader != null:
			body.global_position = leader.global_position + Vector2(-20, -8)

# ------------------------------------------------------------------ تیم/دوربین/چک‌پوینت
func _setup_party_and_camera() -> void:
	# بوتِ ران‌تایمِ تیم (همان الگوی combat_area.refresh_party — بدون تغییر اسکریپت‌های موجود)
	var leader := get_tree().get_first_node_in_group("player") as PlayerController
	if leader != null and leader.runtime == null and leader.character_data != null:
		var meter := ResonanceMeter.new()
		leader.runtime = CombatantRuntimeState.create(
			leader.character_data.display_name, leader.character_data.max_hp,
			leader.character_data.max_pressure, meter)
		leader.runtime.aether_rot = PartyManager.has_rot(leader.runtime.combatant_id)
	for node in get_tree().get_nodes_in_group("companions"):
		var comp := node as CompanionController
		if comp != null and comp.runtime == null and comp.character_data != null:
			var rt: CombatantRuntimeState = leader.runtime if leader != null else null
			if rt != null and rt.resonance != null:
				comp.runtime = CombatantRuntimeState.create(
					comp.character_data.display_name, comp.character_data.max_hp, 0, rt.resonance)
	var marker := get_tree().get_first_node_in_group("row_entry") as Node2D
	if leader != null and marker != null:
		leader.global_position = marker.global_position
		leader.spawn_position = marker.global_position
	if leader != null and leader.get_node_or_null("Camera2D") == null:
		var cam := Camera2D.new()
		cam.name = "Camera2D"
		cam.position_smoothing_enabled = true
		cam.position_smoothing_speed = 8.0
		cam.limit_left = 0
		cam.limit_right = 149 * TILE
		cam.limit_top = 18 * TILE  # بالاتر از خط سقف‌ها — پنجره‌های آسمان از ارتفاع خوانا می‌شوند
		cam.limit_bottom = DEATH_FLOOR_Y + 80
		leader.add_child(cam)
	# چک‌پوینت: تعامل با چراغ امن → لنگر respawn همان‌جا
	EventBus.interacted.connect(_on_interacted)
	# دروازه‌های صفحه بالای تایل‌ها رندر شوند
	for gate in get_tree().get_nodes_in_group("plane_gates"):
		gate.z_index = 4
	# بک‌دراپ اختصاصی «ردیف کندانسور» (هم‌معماریِ فریم‌تایمِ چاه، هویتِ مستقل)
	for cfg in [[0, 0.25, 0.10], [1, 0.55, 0.28], [2, 1.18, 0.0]]:
		var bd: Node2D = preload("res://scripts/world/pressure_row_backdrop.gd").new()
		bd.set("kind", cfg[0])
		bd.set("factor", cfg[1])
		bd.set("vfactor", cfg[2])
		add_child(bd)
	# پلاک برنجی شمارهٔ اتاق‌ها — لندمارکِ خوانا (الگوی WD)
	for room in ROOMS:
		if room["kind"] != "floor":
			continue
		var plate := Polygon2D.new()
		plate.color = Color(0.13, 0.19, 0.26, 0.85)
		var pp := _world(room["x0"] + 1, room["ceil"] + 1) + Vector2(0, 2)
		plate.polygon = PackedVector2Array([pp, pp + Vector2(40, 0), pp + Vector2(40, 18), pp + Vector2(0, 18)])
		add_child(plate)
		var num := Label.new()
		num.text = str(room["id"])
		num.position = pp + Vector2(6, -1)
		num.add_theme_font_size_override("font_size", 13)
		num.modulate = Color(0.72, 0.95, 1.00, 0.95)
		add_child(num)

func _on_interacted(target: Node) -> void:
	if target == null or not (target is SafePoint):
		return
	var leader := get_tree().get_first_node_in_group("leader") as PlayerController
	if leader != null:
		leader.spawn_position = leader.global_position
		print("[Row] Checkpoint anchor set at ", leader.global_position)

# ------------------------------------------------------------------ ماشین‌آلات دیجتیک
func _paint_machinery() -> void:
	# سنجه‌های برنجی — خوانایی فشار جهانی (F1 قاعدهٔ ۲)
	for g in [[5, 43], [30, 49], [60, 53], [90, 57], [118, 35], [140, 47]]:
		var c := _world(g[0], g[1]) + Vector2(8, -8)
		var dial := Polygon2D.new()
		dial.color = Color(0.07, 0.09, 0.12)
		dial.polygon = _circle_poly(c, 6.0)
		add_child(dial)
		var needle := Line2D.new()
		needle.width = 1.5
		needle.default_color = Color(0.55, 0.95, 1.00, 0.9)
		needle.points = PackedVector2Array([c, c + Vector2(3.0, -3.0)])
		add_child(needle)
	# چرخ‌دنده‌های نیم‌فرو — هنر واقعی cog.png
	var cog_tex: Texture2D = load("res://assets/game/props/cog.png")
	var cog_spots := [[10, 42], [36, 48], [66, 52], [95, 56], [121, 34], [137, 47]]
	for gi in cog_spots.size():
		var gpos: Array = cog_spots[gi]
		var spr := Sprite2D.new()
		spr.texture = cog_tex
		spr.hframes = 4
		spr.frame = gi % 4
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = _world(gpos[0], gpos[1]) + Vector2(8, -30)
		spr.scale = Vector2(0.55, 0.55)
		add_child(spr)
		var tw := create_tween().set_loops()
		tw.tween_interval(0.22)
		tw.tween_callback(func() -> void: spr.frame = (spr.frame + 1) % 4)
	# رگه‌های بخار زنده روی دهانهٔ ونت‌ها — اشاره‌گرِ فعلِ پرتاب
	for sp in [[13, 43], [40, 49], [99, 57], [96, 49], [104, 41], [74, 53]]:
		var steam := CPUParticles2D.new()
		steam.position = _world(sp[0], sp[1]) + Vector2(8, -4)
		steam.amount = 6
		steam.lifetime = 1.7
		steam.direction = Vector2(0, -1)
		steam.spread = 14.0
		steam.gravity = Vector2(0, -26)
		steam.initial_velocity_min = 8.0
		steam.initial_velocity_max = 18.0
		steam.scale_amount_min = 1.5
		steam.scale_amount_max = 3.0
		steam.color = Color(0.88, 0.93, 0.98, 0.22)
		add_child(steam)

## لبِ برنجیِ گربه‌رو — پلتفرم را «فلزی» می‌کند نه آجری
func _paint_catwalk_lips() -> void:
	var runs: Dictionary = {}
	for cell: Vector2i in _solid.keys():
		if _solid.has(cell + Vector2i.UP):
			continue
		var row: Array = runs.get(cell.y, [])
		row.append(cell.x)
		runs[cell.y] = row
	var rows: Array = runs.keys()
	rows.sort()
	for r in rows:
		var xs: Array = runs[r]
		xs.sort()
		var start := int(xs[0])
		var prev := int(xs[0])
		for i in range(1, xs.size() + 1):
			var cur: int = int(xs[i]) if i < xs.size() else -9999
			if cur != prev + 1:
				var y := float(r) * TILE
				var x0 := float(start) * TILE
				var len_px := float(prev - start + 1) * TILE
				var lip := Line2D.new()
				lip.width = 3.0
				lip.default_color = Color(0.35, 0.78, 0.90)
				lip.z_index = 1
				lip.points = PackedVector2Array([Vector2(x0 + 1.0, y - 1.5), Vector2(x0 + len_px - 1.0, y - 1.5)])
				add_child(lip)
				var shade := Line2D.new()
				shade.width = 3.0
				shade.default_color = Color(0.06, 0.08, 0.105)
				shade.z_index = 1
				shade.points = PackedVector2Array([Vector2(x0 + 1.0, y + 1.5), Vector2(x0 + len_px - 1.0, y + 1.5)])
				add_child(shade)
				start = cur
			prev = cur

## دیگ/کورهٔ بخار — هنر واقعی crucible.png
func _paint_boilers() -> void:
	var tex: Texture2D = load("res://assets/game/props/crucible.png")
	if tex == null:
		return
	var spots := [[3, 44], [31, 50], [59, 54], [88, 58], [116, 36], [139, 48]]
	for i in spots.size():
		var sp: Array = spots[i]
		var boiler := Sprite2D.new()
		boiler.texture = tex
		boiler.hframes = 12
		boiler.frame = i % 12
		boiler.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		boiler.modulate = Color(0.92, 0.97, 1.00)
		boiler.z_index = -1
		boiler.position = _world(sp[0], sp[1]) + Vector2(8, -32)
		add_child(boiler)
		var tw := create_tween().set_loops()
		tw.tween_interval(0.12)
		tw.tween_callback(func() -> void: boiler.frame = (boiler.frame + 1) % 12)

## نوار نقاله — هنر واقعی conveyor.png روی سکوهای ثابت
func _paint_belts() -> void:
	var tex: Texture2D = load("res://assets/game/props/conveyor.png")
	if tex == null:
		return
	var runs := [[48, 50, 2], [120, 40, 2]]
	for r in runs:
		var col: int = r[0]
		var row: int = r[1]
		var count: int = r[2]
		for k in count:
			var belt := Sprite2D.new()
			belt.texture = tex
			belt.hframes = 6
			belt.frame = k % 6
			belt.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			belt.z_index = -1
			belt.position = _world(col, row) + Vector2(16 + 32 * k, 3)
			add_child(belt)
			var tw := create_tween().set_loops()
			tw.tween_interval(0.10)
			tw.tween_callback(func() -> void: belt.frame = (belt.frame + 1) % 6)

func _circle_poly(center: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 16:
		var ang := TAU * i / 16
		pts.append(center + Vector2(cos(ang), sin(ang)) * r)
	return pts

func _landing_depth(start_x: int, floor_row: int, dir: int) -> int:
	var depth := 0
	var x := start_x
	while depth < 8:
		if not _solid.has(Vector2i(x, floor_row)) or not _solid.has(Vector2i(x, floor_row + 1)):
			break
		depth += 1
		x += dir
	return depth

func _max_mandatory_upstep() -> int:
	# بلندترین پلهٔ اجباری در گرافِ با-ونت (یال‌های پرتاب پله نیستند و شمرده نمی‌شوند)
	var reach := _bfs(ENTRY_CELL, false, true)
	var mx := 0
	for c: Vector2i in reach.keys():
		for dy in range(1, 6):
			if reach.has(c + Vector2i(1, -dy)) or reach.has(c + Vector2i(-1, -dy)):
				mx = maxi(mx, dy * TILE)
				break
	return mx

# ------------------------------------------------------------------ ممیزی خودساز
func _run_audit() -> void:
	audit = {"ok": true, "floor_rooms": {}, "corridors": {}, "landings": {}, "launch_vents": {},
		"boost_ledges": {}, "notes": []}
	var ok := true
	# ۱) نسبت فضای آزاد اتاق‌های کف‌دار ∈ [0.70, 0.85]
	for room in ROOMS:
		if room["kind"] != "floor":
			continue
		var top: int = room["ceil"] if not room.has("ceils") else room["ceils"][0][2]
		var bottom: int = room["floor_y"] + 3
		var box := 0
		var air := 0
		for x in range(room["x0"] + 1, room["x1"]):
			for y in range(top, bottom + 1):
				box += 1
				if not _solid.has(Vector2i(x, y)):
					air += 1
		var ratio := float(air) / float(maxi(1, box))
		audit["floor_rooms"][room["id"]] = snappedf(ratio, 0.001)
		if ratio < 0.70 or ratio > 0.85:
			ok = false
			push_error("[Row] room %s walkable ratio %.3f outside [0.70,0.85]" % [room["id"], ratio])
	# ۲) عبور عمودی راهروها ∈ [3, 5] تایل
	for room in ROOMS:
		if room["kind"] != "corridor":
			continue
		var widths: Array[int] = []
		for seg in room["segs"]:
			var clear := 0
			var y: int = seg[2] - 1
			while y > room["ceil"] - 2 and not _solid.has(Vector2i(seg[0], y)):
				clear += 1
				y -= 1
			widths.append(clear)
		var mn: int = widths.min()
		audit["corridors"][room["id"]] = mn
		if mn < 3 or mn > 5:
			ok = false
			push_error("[Row] corridor %s clearance %d outside [3,5]" % [room["id"], mn])
	# ۳) سکوی درها ≥ ۲ تایل در هر طرف
	for d in DOORS:
		var depth_l := _landing_depth(d[0] - 1, d[3], -1)
		var depth_r := _landing_depth(d[0] + 1, d[4], +1)
		audit["landings"]["x%d" % d[0]] = [depth_l, depth_r]
		if depth_l < 2 or depth_r < 2:
			ok = false
			push_error("[Row] door at x=%d landing too shallow (L%d R%d)" % [d[0], depth_l, depth_r])
	# ۴) ونت‌های انداز: فضای سر، بازهٔ صعود (فقط-ونت)، و ستونِ بازِ پرتاب
	for v in LAUNCH_VENTS:
		var col: int = v[0]
		var floor_row: int = v[1]
		var tgt: Array = v[3]
		# فضای سر: از دو ردیف بالای کف تا اولین جامد در ستون ونت
		var headroom := 0
		var y := floor_row - 2
		while y > 0 and not _solid.has(Vector2i(col, y)):
			headroom += 1
			y -= 1
		var rise := float(floor_row - tgt[2]) * TILE
		# ستونِ پرتاب: از دو ردیف بالای کف تا اولین جامد؛ ردیفِ لبهٔ فرود (اگر در ستون ونت باشد)
		# «خروجیِ» پرتاب است نه مانعِ آن — از شمارش معاف می‌شود.
		var clear_col := true
		for k in range(2, 12):
			if floor_row - k == int(tgt[2]):
				continue
			if _solid.has(Vector2i(col, floor_row - k)):
				clear_col = false
				break
		audit["launch_vents"]["x%d" % col] = {"headroom": headroom, "rise": rise, "clear_col": clear_col}
		if headroom < VENT_MIN_HEADROOM_TILES:
			ok = false
			push_error("[Row] vent x=%d headroom %d tiles < %d" % [col, headroom, VENT_MIN_HEADROOM_TILES])
		if rise < VENT_MIN_RISE_PX or rise > VENT_MAX_RISE_PX:
			ok = false
			push_error("[Row] vent x=%d rise %.0fpx outside [%0.f,%0.f] (must beat boost, lose to apex)" % [col, rise, VENT_MIN_RISE_PX, VENT_MAX_RISE_PX])
		if not clear_col:
			ok = false
			push_error("[Row] vent x=%d launch column blocked" % col)
	# ۵) لبه‌های فقط-بوست: پنجرهٔ ۶۴–۷۷px
	for b in BOOST_LEDGES:
		var rise_b := float(b[3] - b[2]) * TILE
		audit["boost_ledges"]["x%d" % b[0]] = rise_b
		if rise_b < 64.0 or rise_b > 77.0:
			ok = false
			push_error("[Row] boost ledge x=%d rise %.0fpx outside [64,77]" % [b[0], rise_b])
	# ۶) پله‌های اجباری ≤ ۷۷px
	var max_step := _max_mandatory_upstep()
	audit["max_ledge_step"] = max_step
	if max_step > MAX_LEDGE_STEP_PX:
		ok = false
		push_error("[Row] mandatory up-step %dpx > %dpx" % [max_step, int(MAX_LEDGE_STEP_PX)])
	# ۷) پاکی رادیال چک‌پوینت‌ها از تیغه‌ها (≥۱۰۰px)
	for cp in SAFE_CELLS:
		var cp_pos := _world(cp.x, cp.y)
		for s in SPIKES:
			if cp_pos.distance_to(_world(s[0], s[1])) < 40.0 + 60.0:
				ok = false
				push_error("[Row] checkpoint near spike at %s" % str(cp))
	# ۸) مسیر: با ونت‌ها (بدون بوست) ورود → فرود شرقی | بدون ونت: گپِ دیوار فشار باید مسدود بماند
	var reach_v := _bfs(ENTRY_CELL, false, true)
	var reach_nov := _bfs(ENTRY_CELL, false, false)
	var route_ok := false
	for c: Vector2i in reach_v.keys():
		if c.x >= EXIT_MIN_X:
			route_ok = true
			break
	var novent_leaks := false
	for c: Vector2i in reach_nov.keys():
		if c.x >= EXIT_MIN_X:
			novent_leaks = true
			break
	var cp_route_ok := false
	var reach_cp := _bfs(SAFE_CELLS[0], false, true)
	for c: Vector2i in reach_cp.keys():
		if c.x >= EXIT_MIN_X:
			cp_route_ok = true
			break
	audit["route_with_vents"] = route_ok
	audit["route_novent_blocked"] = not novent_leaks
	audit["route_from_checkpoint"] = cp_route_ok
	if not route_ok:
		ok = false
		push_error("[Row] BFS: vent-route from entry does not reach the east landing")
	if novent_leaks:
		ok = false
		push_error("[Row] BFS: no-vent route crosses the pressure wall (vent gate leaks)")
	if not cp_route_ok:
		ok = false
		push_error("[Row] BFS: route from first checkpoint does not reach the east landing")
	audit["ok"] = ok
	if ok:
		print("[Row][AUDIT] PASS ", JSON.stringify(audit))
	else:
		print("[Row][AUDIT] FAIL ", JSON.stringify(audit))

# BFS ایستگاه‌های ایستادن: قدم/پرش‌بالا ≤۴ / سقوط / پرش افقی ≤۹ تایل
# with_vents: یالِ «پرتاب ونت» از سلولِ ایستادنِ کنار ونت به سلول‌های ایستادنِ لبهٔ فرود
func _bfs(start: Vector2i, with_boost: bool, with_vents: bool = false) -> Dictionary:
	var start_cell := start
	if not _standable(start_cell):
		for dy in range(0, 4):
			if _standable(start_cell + Vector2i(0, -dy)):
				start_cell += Vector2i(0, -dy)
				break
	var seen := {start_cell: true}
	var queue: Array[Vector2i] = [start_cell]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		for n in _neighbors(c, with_boost, with_vents):
			if not seen.has(n):
				seen[n] = true
				queue.append(n)
	return seen

func _standable(c: Vector2i) -> bool:
	return not _solid.has(c) and _solid.has(c + Vector2i.DOWN)

func _neighbors(c: Vector2i, with_boost: bool, with_vents: bool = false) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for dx in [-1, 1]:
		var n := c + Vector2i(dx, 0)
		if _standable(n):
			out.append(n)
			continue
		# سقوط: پایین‌رفتن تا ۸ تایل با حرکت افقی (گودال‌های داخلی مسیر)
		if not _solid.has(c + Vector2i(dx, 0)):
			for dy in range(1, 9):
				var drop := c + Vector2i(dx, dy)
				if _solid.has(drop):
					break
				if _standable(drop):
					out.append(drop)
					break
		# پرش رو به بالا: ستون مبدأ باز + فضای سر بالای فرود
		for dy in range(1, 5):
			var up := c + Vector2i(dx, -dy)
			var clear := true
			for k in range(1, dy + 1):
				if _solid.has(c + Vector2i(0, -k)):
					clear = false
					break
			if clear and _standable(up):
				if not _solid.has(up + Vector2i(0, -1)) and not _solid.has(up + Vector2i(0, -2)):
					out.append(up)
		# پرش افقی روی هم‌سطح: تا ۹ تایل (۱۴۴px اندازه‌گیری‌شده)
		for dx2 in range(2, 10):
			var far := c + Vector2i(dx * dx2, 0)
			var path_clear := true
			for k in range(1, dx2 + 1):
				if _solid.has(c + Vector2i(dx * k, 0)) or _solid.has(c + Vector2i(dx * k, -1)):
					path_clear = false
					break
			if path_clear and _standable(far):
				out.append(far)
	# یال پرتاب-ونت: از سلول ایستادنِ روی کفِ ونت (±۱ ستون) به لبهٔ فرود
	if with_vents:
		for v in LAUNCH_VENTS:
			var floor_row: int = v[1]
			if c.y == floor_row - 1 and absi(c.x - int(v[0])) <= 1:
				var tgt: Array = v[3]
				for x in range(int(tgt[0]), int(tgt[1]) + 1):
					var cell := Vector2i(x, int(tgt[2]) - 1)
					if _standable(cell):
						out.append(cell)
	return out

# ---------------------------------------------------------- پراپ‌های پک برس‌واتر + سایهٔ پا
const BW_PROPS_DIR := "res://assets/game/tiles/condenser_row/props/"
## بکَشِ شفاف پایین لازم نیست: پراپ‌های این پک از پایین لنگر شده‌اند (bbox = محتوا).
const BOTTOM_PAD_ROWS := {}
# [فایل، ستون، ردیف کف، مقیاس، تیرگی] — همه روی کف‌های واقعیِ ROOMS نشسته‌اند
const ROW_PROPS := [
	["control-box-1.png", 6, 44, 1.0, 0.0], ["control-box-2.png", 9, 44, 1.0, 0.05],
	["antenna.png", 20, 44, 1.0, 0.10],
	["control-box-3.png", 36, 50, 1.0, 0.0],
	["monitor-face-1.png", 72, 54, 1.0, 0.06], ["control-box-2.png", 74, 54, 1.0, 0.12],
	["antenna.png", 86, 58, 1.15, 0.24],
	["control-box-3.png", 121, 40, 1.0, 0.06], ["control-box-1.png", 123, 40, 1.0, 0.0],
	["monitor-face-1.png", 137, 48, 1.0, 0.08],
]

## پراپ‌های صنعتی برس‌واتر: ریشه روی نقطهٔ تماسِ کف ⇒ هم سایهٔ پا (GroundShadow)
## و هم تکونِ حولِ پایه (AmbientSway با pivot=0 برای Node2D) جا می‌افتند.
func _paint_row_props() -> void:
	for p in ROW_PROPS:
		var tex: Texture2D = load(BW_PROPS_DIR + str(p[0]))
		if tex == null:
			continue
		var f := float(p[3])
		var root := Node2D.new()
		root.position = Vector2(float(p[1]) * TILE + 8.0, float(p[2]) * TILE)
		var spr := Sprite2D.new()
		spr.name = "Visual"
		spr.texture = tex
		spr.centered = false
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(f, f)
		# تیرگیِ تدریجی برای نشستنِ پراپ در عمق — تینتِ خنکِ خانوادهٔ Warped City
		var shade := 1.0 - float(p[4])
		spr.modulate = Color(shade, shade * 0.97, shade * 1.04)
		# pivot = سقفِ bbox؛ پس ردیف‌های شفافِ پایین باید از ارتفاع کم شوند (نقطهٔ تماس)
		var pad: float = BOTTOM_PAD_ROWS.get(str(p[0]), 0.0)
		spr.position = Vector2(-tex.get_width() * f * 0.5, -(tex.get_height() - pad) * f)
		root.add_child(spr)
		if str(p[0]) == "antenna.png":
			root.z_index = -2  # جرثقیل = سیلوئتِ پس‌زمینه (بدون تکونِ نسیمی)
		add_child(root)
		if str(p[0]) != "antenna.png":
			root.add_to_group("swayable")
			AmbientSway.attach(root)
		# هر پراپی که روی کف نشسته سایهٔ تماس می‌گیرد — جرثقیل هم (تنها پراپِ بی‌سایه بود)
		GroundShadow.attach(root)
