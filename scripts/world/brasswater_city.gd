# فایل: brasswater_city.gd
# پوشه Brasswater را بارگذاری می‌کند، بازیکن/همراه Aether را جایگزین می‌کند
# و در ایستگاه قطار بخار، در بازگشت به شهر پاییزی می‌گذارد.
extends Node2D

const BrasswaterScene := preload("res://assets/game/tiles/brasswater/Brasswater/scenes/Brasswater.tscn")
const PlayerScene := preload("res://scenes/characters/player.tscn")
const CompanionScene := preload("res://scenes/characters/companion.tscn")
const PauseScene := preload("res://scenes/ui/pause_panel.tscn")
const DialogueScene := preload("res://scenes/world/dialogue_panel.tscn")
const QuestScene := preload("res://scenes/world/quest_panel.tscn")
const ExitDoorScene := preload("res://scenes/world/exit_door.tscn")
const NpcScene := preload("res://scenes/world/npc.tscn")
const MerchantScene := preload("res://scenes/world/merchant.tscn")
const SafeScene := preload("res://scenes/world/safe_point.tscn")
const PatrolScript := preload("res://scripts/world/patrol_npc.gd")
const WalkerTex := preload("res://assets/game/characters/victorian_walk.png")
const NavGridPath := "res://assets/game/tiles/brasswater/Brasswater/data/navigation_grid.json"
const WispData := preload("res://data/character_aether_wisp.tres")
const SteamTex := preload("res://assets/game/tiles/brasswater/Brasswater/assets/props/steam_locomotive.png")
const LocomotiveScene := preload("res://assets/game/tiles/brasswater/Brasswater/scenes/prefabs/steam_locomotive.tscn")

# محل ایستگاه قطار (کنار ترمینال بزرگ)
const TRAIN_POS := Vector2(2860, 224)
const AUTUMN_CITY := "res://scenes/world/city.tscn"
const STEAM_SHAFT := "res://scenes/world/steam_shaft.tscn"
const PRESSURE_ROW := "res://scenes/world/pressure_row.tscn"

var _city: Node2D = null
var _pack_player: Node2D = null
var _aether_player: Node2D = null

func _process(_delta: float) -> void:
	# موقعیت بازیکن Aether را روی نود پک قرار می‌دهیم تا HUD ناحیه و افکت‌ها درست بمانند
	if _pack_player != null and is_instance_valid(_pack_player) and _aether_player != null and is_instance_valid(_aether_player):
		_pack_player.global_position = _aether_player.global_position

func _ready() -> void:
	# ورود با قطار به براس‌واتر = گام اول کوئست و مرحله‌ی اول دیالوگ‌ها
	WorldState.set_flag("brasswater_intro")
	_city = BrasswaterScene.instantiate()
	add_child(_city)
	_pack_player = _city.get_node_or_null("Actors/Player") as Node2D
	if _pack_player != null:
		_pack_player.visible = false
		_pack_player.set_physics_process(false)
		_pack_player.set_process(false)
		_pack_player.collision_layer = 0
		_pack_player.collision_mask = 0
		var pack_cam := _pack_player.get_node_or_null("Camera") as Camera2D
		if pack_cam != null:
			pack_cam.enabled = false
	_spawn_aether_party()
	_spawn_travel_ui()
	_spawn_station_sign()
	_spawn_city_life()
	_spawn_patrollers()
	# living city / east dressing فعلاً خاموش — شهر پک سالم بماند
	_spawn_systems_ui()
	_place_at_pending_spawn()

func _exit_tree() -> void:
	AetherWorld.npc_life_enabled = false

func _spawn_systems_ui() -> void:
	var skills := load("res://scenes/ui/skill_panel.tscn") as PackedScene
	if skills != null:
		add_child(skills.instantiate())
	# یادآوری کوئست فعال
	if not get_tree().get_nodes_in_group("quest_panel").is_empty():
		pass

func _spawn_city_life() -> void:
	# فعال‌سازی رفتار NPC (نفس/پلاک/گشت)
	AetherWorld.npc_life_enabled = true
	# --- Grand Terminal ---
	# NPC با گشت کم — فقط برای زنده بودن، نه شلوغی
	_spawn_npc("Station Master Ivo", Vector2(2584, 232),
		["All aboard for the autumn town — or the crypt, if you're mad."],
		"npc_rep_bald", 0.0)
	_spawn_npc("Traveler Nia", Vector2(2920, 420),
		["The train still runs on aether. Makes my teeth itch."],
		"npc_rep_pink", 20.0, 8.0)
	var shop := MerchantScene.instantiate() as Merchant
	# اکسپرت‌ها/موقعیت قبل از add_child (همان قانون init-order مثل _spawn_npc)
	shop.global_position = Vector2(1420, 1180)
	shop.sells_potion = true
	shop.sells_sword = true
	shop.sells_claws = false
	add_child(shop)
	var shop_label := Label.new()
	shop_label.name = "NameLabel"
	shop_label.text = "Quartermaster Brass"
	shop_label.add_theme_font_size_override("font_size", 11)
	shop_label.add_theme_color_override("font_color", Color(0.95, 0.88, 0.7))
	shop_label.position = Vector2(-64, -86)
	shop_label.size = Vector2(128, 14)
	shop_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shop.add_child(shop_label)
	_spawn_npc("Market Crier", Vector2(1280, 1260),
		["Steel, steam, and secrets — all for sale in Meridian!"],
		"npc_rep_orange", 15.0, 10.0)
	_spawn_npc("Ironmonger Brak", Vector2(2780, 1020),
		["Shift change at the pump house. Don't stand under the pipes."],
		"npc_rep_green", 0.0)
	_spawn_npc("Guard Rook", Vector2(3180, 1240),
		["Sunken Crypt's open again. Bones don't stay buried."],
		"npc_rep_knight", 0.0)
	_spawn_npc("Dockhand Vess", Vector2(2500, 2100),
		["Steam tugs don't sleep. Neither do we."],
		"npc_rep_blonde", 0.0)
	_spawn_npc("Acolyte Pneuma", Vector2(600, 840),
		["Pressure is prayer. Release is grace."],
		"npc_rep_purple", 0.0)
	_spawn_npc("Worker Pipkin", Vector2(720, 1980),
		["Crescent row's full of families. Keep the noise down after dusk."],
		"npc_rep_pink", 0.0)
	var safe := SafeScene.instantiate() as SafePoint
	add_child(safe)
	safe.global_position = TRAIN_POS + Vector2(-276, 8)  # پیاده‌روی آزاد کنار ترمینال

func _spawn_patrollers() -> void:
	_spawn_city_walker()
	# شهروندهای ویکتوریایی که واقعاً در پیاده‌روها راه می‌روند (شیت 8 فریمه walk)
	_spawn_patroller("Gentleman Locke", Vector2(2440, 584), [
		Vector2(0, 0), Vector2(220, 40), Vector2(380, 0), Vector2(160, -40)],
		["The 8:15 to Meridian runs on aether and punctuality.", "Mind the gears, madam."])
	_spawn_patroller("Lady Wren", Vector2(1300, 1200), [
		Vector2(0, 0), Vector2(-160, 60), Vector2(-320, 10), Vector2(-140, -50)],
		["They say the crypt breathes steam at night.", "I only walk where the lamps reach."])
	_spawn_patroller("Chief Stoker Bann", Vector2(2800, 1080), [
		Vector2(0, 0), Vector2(140, 80), Vector2(300, 30)],
		["Pump house hisses when the pressure's good."])

func _spawn_city_walker() -> void:
	# توریست شهر: یک دور کامل براس‌واتر — ایستگاه تا اسکله — از روی گرید
	# ناوبری واقعی پک (خیابان‌ها، گوشه‌ها و هر دو پل کانال رعایت می‌شود)
	var grid := _nav_grid()
	var stations: Array[Vector2] = [
		Vector2(2536, 584),   # میدان ایستگاه (پیاده‌روی آزاد جلوی ترمینال)
		Vector2(2780, 1020),  # پمپ‌خانه
		Vector2(3130, 1130),  # دروازه‌ی سانکتوم
		Vector2(1950, 1500),  # میدان فواره
		Vector2(1420, 1180),  # بازار مریدین
		Vector2(1180, 1330),  # کناره‌ی شرقی کانال
		Vector2(760, 1050),   # معبد اتر — عبور از پل شمالی
		Vector2(760, 1880),   # ردیف هلالی — کرانه‌ی غربی
		Vector2(2376, 2328),  # اسکله‌ها — عبور از پل جنوبی (سکوی اسکله بیرون از پیاده‌رو است)
	]
	var waypoints: Array[Vector2] = [stations[0]]
	var stations_idx: Array[int] = [0]
	var cursor := stations[0]
	for i in range(1, stations.size()):
		for p in _route_between(grid, cursor, stations[i]):
			var wp := Vector2(p.x, p.y)
			if waypoints[waypoints.size() - 1].distance_to(wp) > 8.0:
				waypoints.append(wp)
		stations_idx.append(waypoints.size() - 1)
		cursor = stations[i]
	var npc := CharacterBody2D.new()
	npc.set_script(PatrolScript)
	npc.speaker_name = "Pilgrim Odell"
	npc.lines = [
		"One full circuit of Brasswater before vespers — station to docks and back.",
		"The bridges hum at dusk. Feel the pressure shift under your boots.",
		"Walk the whole city clockwise, they say, and the crypt lets you rest."]
	npc.npc_texture = WalkerTex
	npc.visual_scale = 2.6
	var pts: Array[Vector2] = []
	for p in waypoints:
		pts.append(p - stations[0])  # نقاط گشت نسبی به اسپان هستند
	npc.patrol_points = pts
	npc.pause_at = stations_idx  # فقط در ایستگاه‌های اصلی مکث، نه هر گوشه
	npc.walk_speed = 34.0
	npc.pause_sec = 4.5
	npc.global_position = stations[0]
	add_child(npc)
	print("[Brasswater] city walker: ", waypoints.size(), " waypoints, ", stations_idx.size(), " stations")

func _nav_grid() -> AStarGrid2D:
	var grid := AStarGrid2D.new()
	var nav_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(NavGridPath))
	grid.region = Rect2i(0, 0, int(nav_data.width), int(nav_data.height))
	grid.cell_size = Vector2(16, 16)
	grid.offset = Vector2(8, 8)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for cell in nav_data.blocked:
		grid.set_point_solid(Vector2i(int(cell[0]), int(cell[1])))
	return grid

func _free_cell(grid: AStarGrid2D, cell: Vector2i) -> Vector2i:
	# اگر ایستگاه روی دیوار افتاد، نزدیک‌ترین سلول آزاد را پیدا کن (شعاع ۲۰ سلول = ۳۲۰px)
	if grid.is_in_boundsv(cell) and not grid.is_point_solid(cell):
		return cell
	for r in range(1, 21):
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var c := cell + Vector2i(dx, dy)
				if grid.is_in_boundsv(c) and not grid.is_point_solid(c):
					return c
	return cell

func _route_between(grid: AStarGrid2D, from_w: Vector2, to_w: Vector2) -> PackedVector2Array:
	var start := _free_cell(grid, Vector2i(int(from_w.x / 16.0), int(from_w.y / 16.0)))
	var end := _free_cell(grid, Vector2i(int(to_w.x / 16.0), int(to_w.y / 16.0)))
	return grid.get_point_path(start, end)

func _spawn_patroller(npc_name: String, pos: Vector2, points: Array, text: Array) -> void:
	var npc := CharacterBody2D.new()
	npc.set_script(PatrolScript)
	# اکسپورت‌ها قبل از add_child — تا _ready با تکستور/نقاط پرشده اجرا شود
	npc.speaker_name = npc_name
	npc.lines = text
	npc.npc_texture = WalkerTex
	npc.visual_scale = 2.6  # فریم 97px → نمایش ~63px، هم‌قد NPCهای 60px شهر
	var pts: Array[Vector2] = []
	for p in points:
		pts.append(p as Vector2)
	npc.patrol_points = pts
	npc.walk_speed = 38.0 + randf() * 14.0
	npc.pause_sec = 1.8 + randf() * 1.6
	# موقعیت قبل از add_child — چون _ready نقاط گشت را از global_position قفل می‌کند
	npc.global_position = pos
	add_child(npc)

func _spawn_npc(npc_name: String, pos: Vector2, text: Array[String], tex_name: String,
		wander: float = 0.0, wander_wait: float = 2.5) -> void:
	var npc := NpcScene.instantiate() as Npc
	# اکسپرت‌ها قبل از add_child — NpcLife در _ready خانهٔ گشت و npc_id را از همین‌ها قفل می‌کند؛
	# ست‌کردن بعد از add_child یعنی خانهٔ گشت = (0,0) → NPC به مبدأ می‌خزد و گیر می‌کند
	npc.speaker_name = npc_name
	npc.lines = text
	npc.visual_scale = 2.5
	npc.wander_radius = wander
	npc.wander_wait = wander_wait
	npc.breath_rate = 1.4 + randf() * 0.6
	npc.life_enabled = true
	npc.npc_id = "bw_" + npc_name.replace(" ", "_").to_lower()
	npc.global_position = pos
	add_child(npc)
	var tex := load("res://assets/game/chars/%s.png" % tex_name) as Texture2D
	if tex != null:
		npc.npc_texture = tex
	var name_label := Label.new()
	name_label.name = "NameLabel"
	name_label.text = npc_name
	name_label.add_theme_font_size_override("font_size", 11)
	name_label.add_theme_color_override("font_color", Color(0.95, 0.88, 0.7))
	name_label.position = Vector2(-48, -70)
	name_label.size = Vector2(96, 14)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	npc.add_child(name_label)

func _place_at_pending_spawn() -> void:
	if _aether_player == null:
		return
	# بازگشت از دانجن یا آمدن از هچ شفت (فاز ۴): پیاده‌روی شرقی —
	# ۸۰px شرقِ رایزر (۳۲۰۰,۱۱۴۴) → بیرون از تریگر ۲۰px، بدون پینگ‌پنگ
	if SceneManager.pending_spawn_id == "CryptExit" or SceneManager.pending_spawn_id == "ShaftGate" or SceneManager.pending_spawn_id == "RowEntry":
		SceneManager.pending_spawn_id = ""
		_aether_player.global_position = Vector2(3280, 1160)
		_aether_player.spawn_position = _aether_player.global_position
		return
	SceneManager.pending_spawn_id = ""

func _spawn_aether_party() -> void:
	var player := PlayerScene.instantiate() as PlayerController
	add_child(player)
	_aether_player = player
	player.global_position = Vector2(2504, 232)  # پیاده‌روی شمالی ترمینال — خارج از پیکره‌ی ساختمان
	player.spawn_position = player.global_position
	var cam := Camera2D.new()
	cam.name = "Camera2D"
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 8.0
	player.add_child(cam)
	cam.make_current()

	var companion := CompanionScene.instantiate() as CompanionController
	add_child(companion)
	companion.character_data = WispData
	companion.global_position = player.global_position + Vector2(50, 40)

func _spawn_travel_ui() -> void:
	add_child(PauseScene.instantiate())
	add_child(DialogueScene.instantiate())
	add_child(QuestScene.instantiate())

	var door := ExitDoorScene.instantiate() as ExitDoor
	add_child(door)
	door.global_position = TRAIN_POS + Vector2(90, 40)
	door.target_scene = AUTUMN_CITY
	door.target_spawn = "TramStation"
	door.door_name = "Steam Train — Autumn Town"
	door.set_meta("is_train", true)

	var label := Label.new()
	label.text = "< Train to Autumn Town"
	label.position = door.global_position + Vector2(-70, -50)
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color(0.95, 0.9, 0.7))
	add_child(label)

	# دروازه‌ی صفحه‌ی شرق (فاز ۴): رایزر بخار → چاه بخار (مسیر اسلایس).
	# خودش برچسب می‌کشد (plane_gate._add_label) — برچسب جدا لازم نیست.
	var riser := PlaneGate.new()
	riser.target_scene = STEAM_SHAFT
	riser.target_spawn = "ShaftEntry"
	riser.gate_name = "East Steam Shaft >"
	riser.style = "hatch"
	add_child(riser)
	riser.global_position = Vector2(3200, 1144)  # جلوی دروازه، نه داخل پیکره‌ی انبار

	# دروازه‌ی «صف فشار» — دیستریکت پلتفرمرِ ونت-انداز (شرق رایزر، خارج از تریگر ۲۰px):
	# ۸۰px شرقِ نقطه‌ی بازگشت هچ (۳۳۲۰+۲۰) تا بازگشت از چاه بخار، سفرِ تصادفی آغاز نکند.
	var row_gate := PlaneGate.new()
	row_gate.target_scene = PRESSURE_ROW
	row_gate.target_spawn = "RowEntry"
	row_gate.gate_name = "Pressure Row >"
	row_gate.style = "hatch"
	row_gate.require_interact = true
	add_child(row_gate)
	row_gate.global_position = Vector2(3400, 1144)

	# دخالت دانجن اسکلتی (Ironreach) — رایزر جدا، چند قدم غرب‌تر (تصمیم Q3)
	var crypt := ExitDoorScene.instantiate() as ExitDoor
	add_child(crypt)
	crypt.global_position = Vector2(3060, 1144)
	crypt.target_scene = "res://scenes/world/east_dungeon.tscn"
	crypt.target_spawn = "Entry"
	crypt.door_name = "Sunken Crypt"
	var crypt_label := Label.new()
	crypt_label.text = "Sunken Crypt >"
	crypt_label.position = crypt.global_position + Vector2(-40, -50)
	crypt_label.add_theme_font_size_override("font_size", 12)
	crypt_label.add_theme_color_override("font_color", Color(0.85, 0.75, 0.95))
	add_child(crypt_label)

	# نشان سنگی کنار دختر
	var stone := Label.new()
	stone.text = "Bones rattle below.\nBring a lantern."
	stone.position = crypt.global_position + Vector2(-50, 20)
	stone.add_theme_font_size_override("font_size", 11)
	stone.add_theme_color_override("font_color", Color(0.7, 0.65, 0.55))
	add_child(stone)

func _spawn_station_sign() -> void:
	var sign_label := Label.new()
	sign_label.text = "BRASSWATER GRAND TERMINAL"
	sign_label.position = TRAIN_POS + Vector2(-90, -120)
	sign_label.add_theme_font_size_override("font_size", 16)
	sign_label.add_theme_color_override("font_color", Color(0.95, 0.88, 0.65))
	add_child(sign_label)
