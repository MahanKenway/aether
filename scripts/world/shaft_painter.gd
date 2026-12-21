# ÙØ§ÛŒÙ„: shaft_painter.gd
# Ù†Ù‚Ø§Ø´ Ú†Ø§Ù‡ Ø¨Ø®Ø§Ø± (ÙØ§Ø² Û³ â€” specs/001-steam-shaft): Ù‡Ù†Ø¯Ø³Ù‡â€ŒÛŒ Ù‚Ø·Ø¹ÛŒ Ø§ØªØ§Ù‚â€ŒÙ‡Ø§ Ø§Ø² Ø¬Ø¯ÙˆÙ„ Ø«Ø§Ø¨Øªâ€ŒÙ‡Ø§ØŒ
# Ø¨Ø§Ø²ÛŒÚ¯Ø±Ø§Ù† (Ø¯Ø±ÛŒÚ†Ù‡â€ŒÙ‡Ø§/Ù†ÛŒØ²Ù‡â€ŒÙ‡Ø§/Ú†Ø±Ø§Øº Ø§Ù…Ù†/Ú†Ø§Ù‡ Ø±Ø²ÙˆÙ†Ø§Ù†Ø³) Ùˆ Ù…Ù…ÛŒØ²ÛŒ Ø®ÙˆØ¯Ø³Ø§Ø²Ù Ø¯Ø³ØªÙˆØ±Ù Ù‡Ù†Ø¯Ø³Ù‡.
# Ù‚ÙˆØ§Ø¹Ø¯: ØªØ§ÛŒÙ„ Û±Û¶pxØŒ Ø¯ÛŒÙˆØ§Ø± = ØªØ§ÛŒÙ„ Ø¬Ø§Ù…Ø¯ (Ø¨Ø±Ø®ÙˆØ±Ø¯)ØŒ Ú©Ù = Ú©Ù„Ø§Ù‡Ú© WTOPØŒ Ø¨Ø¯Ù†Ù‡ = WFACE.
class_name ShaftPainter
extends Node2D

const TILE := 16
const AtlasPath := "res://assets/game/tiles/pixel_dungeon/PNG/walls_floor.png"
const FL := Vector2i(1, 10)
const WTOP := Vector2i(1, 12)
const WFACE := Vector2i(1, 16)

# --- Ø«Ø§Ø¨Øªâ€ŒÙ‡Ø§ÛŒ Ø­Ø±Ú©ØªÙ Ø§Ù†Ø¯Ø§Ø²Ù‡â€ŒÚ¯ÛŒØ±ÛŒâ€ŒØ´Ø¯Ù‡ (Ù¾Ø°ÛŒØ±Ø´ ÙØ§Ø² Û²Ø› Ù¾Ø±ÙˆØ¨ Ø¯ÙˆØ¨Ø§Ø±Ù‡ Ù…ÛŒâ€ŒØ³Ù†Ø¬Ø¯) ---
const SINGLE_JUMP_CROSS := 146.0  # px Ø§ÙÙ‚ÛŒÙ ÛŒÚ© Ù¾Ø±Ø´ Ú©Ø§Ù…Ù„ (Û°Ù«Û·Û³s Ã— Û²Û°Û°)
const BOOST_CROSS := 290.0        # px Ø§ÙÙ‚ÛŒ Ø¨Ø§ Ø¶Ø±Ø¨Ù‡â€ŒÛŒ Ø¯ÙˆÙ… Boost
const MAX_LEDGE_STEP_PX := 77.0   # Ø¨ÛŒØ´ÛŒÙ†Ù‡â€ŒÛŒ Ù¾Ù„Ù‡â€ŒÛŒ Ø§Ø¬Ø¨Ø§Ø±ÛŒ Ø±Ùˆ Ø¨Ù‡ Ø¨Ø§Ù„Ø§

# --- Ú†ÛŒØ¯Ù…Ø§Ù† Ø§ØªØ§Ù‚â€ŒÙ‡Ø§ (ØªÛŒÙ„Ø› y Ø¨Ù‡ Ù¾Ø§ÛŒÛŒÙ†Ø› floor_y = Ø±Ø¯ÛŒÙ Ø¬Ø§Ù…Ø¯Ù Ø³Ø·Ø­ Ø±Ø§Ù‡â€ŒØ±ÙØªÙ†) ---
# kind: "floor" â†’ Ù†Ø³Ø¨Øª ÙØ¶Ø§ÛŒ Ø¢Ø²Ø§Ø¯ Û°Ù«Û·Û°â€“Û°Ù«Û¸Ûµ | "corridor" â†’ Ø¹Ø¨ÙˆØ± Ø¹Ù…ÙˆØ¯ÛŒ Û³â€“Ûµ ØªØ§ÛŒÙ„
# Ù‡Ø± seg Ø¯Ù‚ÛŒÙ‚Ø§Ù‹ Ø§Ø² Ø¯ÛŒÙˆØ§Ø± Ø´Ø±ÙˆØ¹/Ù¾Ø§ÛŒØ§Ù† Ù…ÛŒâ€ŒØ´ÙˆØ¯ ØªØ§ Ø³ØªÙˆÙ† Ø®Ø§Ù„ÛŒ Ø²ÛŒØ± Ø¯Ø± Ù†Ø¨Ø§Ø´Ø¯.
const ROOMS := [
	{"id": "R1", "kind": "floor", "x0": 0, "x1": 24, "ceil": 30, "floor_y": 44,
		"segs": [[1, 23, 44]], "plats": [[5, 7, 41], [9, 11, 38]]},
	# Ø³Ù‚ÙÙ Ø¨Ø§Ù„Ø§ÛŒ Ú¯Ù¾ Ø¨Ø§Ù„Ø§ØªØ± Ø§Ø³Øª (Ø±Ø¯ÛŒÙ Û³Û³): Ù‚ÙˆØ³ Ù¾Ø±Ø´ + Boost Ù†Ø¨Ø§ÛŒØ¯ Ø¨Ù‡ Ø³Ù‚Ù Ø¨Ø®ÙˆØ±Ø¯ (FR-003)
	{"id": "R2", "kind": "floor", "x0": 25, "x1": 52, "ceil": 38, "floor_y": 47,
		"segs": [[25, 31, 47], [44, 51, 47]], "gap": [32, 43], "plats": [[29, 31, 43], [37, 43, 38]],
		"ceils": [[25, 31, 38], [32, 43, 33], [44, 52, 38]]},
	{"id": "R3", "kind": "floor", "x0": 53, "x1": 76, "ceil": 46, "floor_y": 63,
		"segs": [[53, 58, 51], [59, 66, 55], [67, 73, 59], [74, 75, 63]], "plats": []},
	{"id": "R4", "kind": "floor", "x0": 77, "x1": 92, "ceil": 52, "floor_y": 67,
		"segs": [[77, 91, 67]], "plats": []},
	# Ú¯Ø°Ø±Ú¯Ø§Ù‡â€ŒÙ‡Ø§: Ø³Ù‚Ù ÛŒÚ©Ù¾Ø§Ø±Ú†Ù‡Ù” Ø¨Ù„Ù†Ø¯ (Ø¨Ø¯ÙˆÙ† ceils Ú†Ø³Ø¨ÛŒØ¯Ù‡ Ø¨Ù‡ Ù¾Ù„Ù‡â€ŒÙ‡Ø§) â€” Ø³Ù‚ÙÙ ØªÙ†Ú¯ Ø¯Ø± Ø§Ø±ØªÙØ§Ø¹
	# Ø¨Ø¯Ù†Ù Ø¨Ø§Ø²ÛŒÚ©Ù†Ù Ø±ÙˆÛŒ Ú©Ù Ø¨Ø§Ù„Ø§ØŒ Ú¯Ø°Ø±Ù Ø§ÙØªâ€ŒÙ‡Ø§ Ùˆ Ø¢Ø³ØªØ§Ù†Ù‡Ù” Ø¯Ø±Ù‡Ø§ Ø±Ø§ Ù…ÛŒâ€ŒØ¨Ù†Ø¯Ø¯ (Ø¨Ø§Ú¯ Ú†ÛŒØ¯Ù…Ø§Ù† Ù…Ø³ÛŒØ±).
	# Ø¹Ø¨ÙˆØ± Ø¹Ù…ÙˆØ¯ÛŒ Ø­Ø§ØµÙ„: R5=Û´ØŒ R6=Û´ØŒ R7=Û³ ØªØ§ÛŒÙ„ â€” Ù‡Ù…Ù‡ Ø¯Ø± Ø¨Ø§Ø²Ù‡Ù” Ù…Ø¬Ø§Ø² [Û³ØŒÛµ].
	{"id": "R5", "kind": "corridor", "x0": 93, "x1": 110, "ceil": 62, "floor_y": 71,
		"segs": [[93, 99, 67], [100, 109, 71]], "plats": []},
	# R6: Ø³Ù‚Ù Û¶Û¸ â€” Ù‡Ù†Ú¯Ø§Ù… Ú¯Ø°Ø± Ø§Ø² Ø¯Ø± Û±Û±Û° (Ú©Ù ØºØ±Ø¨ÛŒ Ø±Ø¯ÛŒÙ Û·Û±ØŒ Ø¨Ø¯Ù† Ø±Ø¯ÛŒÙâ€ŒÙ‡Ø§ÛŒ Û¶Û¹-Û·Û°)
	# Ø¯Ùˆ Ø±Ø¯ÛŒÙ Ø¨Ø¯Ù† Ø¨Ø§ÛŒØ¯ Ø¯Ø± Ø³ØªÙˆÙ† Û±Û±Û± Ø¨Ø§Ø² Ø¨Ù…Ø§Ù†Ø¯Ø› Ø³Ù‚ÙÙ Û¶Û¹ Ø³Ø±Ù Ø¹Ø¨ÙˆØ±Ú©Ù†Ù†Ø¯Ù‡ Ø±Ø§ Ù…ÛŒâ€ŒÚ¯Ø±ÙØª
	{"id": "R6", "kind": "corridor", "x0": 111, "x1": 128, "ceil": 68, "floor_y": 82,
		"segs": [[111, 117, 73], [118, 127, 77]], "plats": []},
	{"id": "R7", "kind": "corridor", "x0": 129, "x1": 148, "ceil": 81, "floor_y": 87,
		"segs": [[129, 134, 85], [135, 147, 87]], "plats": []},
]

# Ø¯ÛŒÙˆØ§Ø±Ù‡Ø§ÛŒ Ø¬Ø¯Ø§Ú©Ù†Ù†Ø¯Ù‡: [Ø³ØªÙˆÙ†ØŒ Ø±Ø¯ÛŒÙâ€ŒØ¨Ø§Ù„Ø§ØŒ Ø±Ø¯ÛŒÙâ€ŒÙ¾Ø§ÛŒÛŒÙ†] â€” Ø­ÙØ±Ù‡â€ŒÛŒ Ø¯Ø± Ø§Ø² DOORS Ø­Ø°Ù Ù…ÛŒâ€ŒØ´ÙˆØ¯
const WALLS := [[0, 30, 47], [24, 30, 47], [52, 38, 67], [76, 46, 67],
	[92, 54, 67], [110, 62, 77], [128, 72, 87], [148, 74, 90]]
# Ø¯Ø±Ù‡Ø§: [Ø³ØªÙˆÙ†ØŒ Ø±Ø¯ÛŒÙâ€ŒØ¨Ø§Ù„Ø§ØŒ Ø±Ø¯ÛŒÙâ€ŒÙ¾Ø§ÛŒÛŒÙ†ØŒ Ú©Ù ØºØ±Ø¨ÛŒØŒ Ú©Ù Ø´Ø±Ù‚ÛŒ]
# Ø­ÙØ±Ù‡ Ø§Ø² Ø±Ø¯ÛŒÙÙ Ø§ÛŒØ³ØªØ§Ø¯Ù†Ù Ú©Ù Ø¨Ø§Ù„Ø§ØªØ± ØªØ§ Ø±Ø¯ÛŒÙÙ Ø§ÛŒØ³ØªØ§Ø¯Ù†Ù Ú©Ù Ù¾Ø§ÛŒÛŒÙ†â€ŒØªØ± â€” Ø¹Ø¨ÙˆØ±Ù Ù¾ÛŒØ§Ø¯Ù‡ Ø§Ø² Ù‡Ø± Ø¯Ùˆ Ø·Ø±Ù
const DOORS := [[24, 43, 46, 44, 47], [52, 46, 50, 47, 51], [76, 62, 66, 63, 67],
	[92, 64, 66, 67, 67], [110, 70, 72, 71, 73], [128, 76, 84, 77, 85]]

# --- Ø¨Ø§Ø²ÛŒÚ¯Ø±Ø§Ù† (Ù¾ÛŒÚ©Ø³Ù„ Ø¬Ù‡Ø§Ù†ÛŒ Ø§Ø² ØªØ§ÛŒÙ„ Ø³Ø§Ø®ØªÙ‡ Ù…ÛŒâ€ŒØ´ÙˆØ¯) ---
const SPAWN_CELL := Vector2i(3, 43)          # R1 â€” Ø±ÙˆÛŒ Ú©Ù (Ø³Ø·Ø­ Û´Û³)
const MINI_CHECKPOINT := Vector2i(55, 50)    # R3 â€” Ù‚Ø¨Ù„ Ø§Ø² ØµØ¹ÙˆØ¯ (FR-011)
const SAFE_ROOM_CHECKPOINT := Vector2i(84, 66)  # R4 â€” Ø§ØªØ§Ù‚ Ø§Ù…Ù† (FR-004)
const VENTS := [[63, 55, 3.0], [70, 59, 2.0]]   # [col, floor_y, idle_sec] â€” ÙØ§Ø² Ø«Ø§Ø¨Øª (FR-005)
const SPIKES := [[105, 71], [122, 77]]          # [col, floor_y] â€” Ø¶Ø±Ø¨Ø§Ù† Û°Ù«Û¸s
const SHARDS := [[28, 47], [30, 47], [10, 38], [30, 42], [22, 44], [38, 39], [42, 39]]  # ØªÛŒÚ©Ù‡â€ŒÙ‡Ø§ÛŒ Ø±Ø²ÙˆÙ†Ø§Ù†Ø³ + Û² ØªÛŒÚ©Ù‡Ù” Ù‚ÙØ³Ù‡Ù” Boost (payload Ø¨Ø§Ø²Ú¯Ø´Øª â€” ÙÙ‚Ø· Ø¨Ø§ Boost+Dash)
# Ù¾Ø§Ø¯Ø§Ø´ Ù‚ÙØ³Ù‡: Ø³Ú©Ù‡â€ŒÙ‡Ø§ÛŒ ÙˆØ§Ù‚Ø¹ÛŒ â€” ÙÙ‚Ø· Ø¨Ø§ Ø²Ù†Ø¬ÛŒØ±Ù‡Ù” Boost+Dash (Ø§Ù„Ú¯ÙˆÛŒ P3/P4: Ø¯ÛŒØ¯Ù Ù‚Ø¨Ù„Ø§Ù‹-Ù†Ø§Ù…Ù…Ú©Ù†)
const SHELF_COINS := [[39, 37], [40, 37], [41, 37]]
# --- لبه‌های اختیاری فقط-بوست (بازگشت طراحی‌شده — الگوی P3/P4) ---
# هر لبه دقیقاً ۴ تایل بالاتر از کفِ پرتابش (۶۴px > ۵۶px پرش تکی ⇒ فقط با Boost)
# و ۳+ تایل بالاتر از سرِ راه‌رونده‌ها تا مسیر اجباری مسدود نشود (درس دیباگ R6):
#   لبهٔ ۱: بالای سکوی R1 (ردیف ۳۸) · لبهٔ ۲: بالای کف بالایی R3 (ردیف ۵۵) · لبهٔ ۳: بالای کف پایینی R3 (ردیف ۵۹)
const BONUS_LEDGES := [[9, 10, 34], [62, 63, 51], [70, 71, 55]]
const BONUS_COINS := [[9, 32], [10, 32], [62, 49], [63, 49], [70, 53], [71, 53]]
const WELL_CELL := Vector2i(26, 47)          # Ú†Ø§Ù‡ Ø±Ø²ÙˆÙ†Ø§Ù†Ø³ Ù‚Ø¨Ù„ Ø§Ø² Ú¯Ù¾ (FR-010)
const GAP_CROSS_ROW := 46                    # Ø±Ø¯ÛŒÙÙ Ø§ÛŒØ³ØªØ§Ø¯Ù† Ù„Ø¨Ù‡â€ŒÛŒ Ú¯Ù¾
const BOOST_EDGE_FROM := Vector2i(31, GAP_CROSS_ROW)
const BOOST_EDGE_TO := Vector2i(44, GAP_CROSS_ROW)
const LANTERNS := [[1, 42], [23, 42], [51, 45], [77, 64], [91, 64], [129, 84], [147, 84]]
const PIPES := [[1, 34, 4], [24, 32, 6], [51, 40, 6], [76, 48, 5], [93, 56, 3],
	[110, 64, 6], [128, 74, 5], [147, 78, 5]]  # [col, row, height]
const DEATH_FLOOR_Y := 92 * TILE             # Ø²ÛŒØ± Ù‡Ù…Ù‡â€ŒÛŒ ØªÙˆØ¯Ù‡â€ŒÙ‡Ø§ (Ù‚Ø±Ø§Ø±Ø¯Ø§Ø¯ Û¶ data-model)

var audit: Dictionary = {}          # Ù¾Ø±ÙˆØ¨ Ø§ÛŒÙ† Ø±Ø§ Ù…ÛŒâ€ŒØ®ÙˆØ§Ù†Ø¯
var _solid: Dictionary = {}         # Vector2i â†’ true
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
	_setup_party_and_camera()
	call_deferred("_run_audit")

# ------------------------------------------------------------------ Ù‡Ù†Ø¯Ø³Ù‡
func _build_tiles() -> void:
	var atlas: Texture2D = load(AtlasPath)
	if atlas == null:
		push_error("ShaftPainter: atlas missing: " + AtlasPath)
		return
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	var src := TileSetAtlasSource.new()
	src.texture = atlas
	src.texture_region_size = Vector2i(TILE, TILE)
	for c in [FL, WTOP, WFACE]:
		src.create_tile(c)
	ts.add_source(src, 0)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)
	for c in [WTOP, WFACE]:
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
	# وارم‌تینت استیم‌پانکی روی کاشی‌های خنثی (بنفش→برنجی/زنگار): دوسومِ هویت از رنگ پالت می‌آید
	_ground.modulate = Color(1.18, 0.96, 0.78)
	_walls.modulate = Color(1.10, 0.86, 0.68)
	_ground.tile_set = ts
	_walls.tile_set = ts
	add_child(_walls)
	add_child(_ground)

	# Ø¬Ø§Ù…Ø¯Ù‡Ø§: Ú©Ùâ€ŒÙ‡Ø§ + Ø³Ù‚Ùâ€ŒÙ‡Ø§ + Ø¯ÛŒÙˆØ§Ø±Ù‡Ø§ + Ø³Ú©ÙˆÙ‡Ø§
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
	# لبه‌های اختیاری: سکوهای تک‌ردیفی فقط-بوست (خارج مسیر اجباری)
	for b in BONUS_LEDGES:
		for x in range(b[0], b[1] + 1):
			_solid[Vector2i(x, b[2])] = true
	for w in WALLS:
		for y in range(w[1], w[2] + 1):
			_solid[Vector2i(w[0], y)] = true
	for d in DOORS:
		for y in range(d[1] - 1, d[2] + 1):
			_solid.erase(Vector2i(d[0], y))
		# Ø¢Ø³ØªØ§Ù†Ù‡â€ŒÛŒ Ø²ÛŒØ± Ø¯Ø±: Ø³ØªÙˆÙ† Ø¯ÛŒÙˆØ§Ø± ØªØ§ Ú©Ù Ø§ØªØ§Ù‚ Ù¾Ø§ÛŒÛŒÙ†â€ŒØªØ± Ù¾Ø± Ø´ÙˆØ¯ â€” Ù‡ÛŒÚ† Ø´Ú©Ø§ÙÙ ØªÙ‡â€ŒØªÙ‡ÛŒ Ø¨ÛŒÙ† Ø§ØªØ§Ù‚â€ŒÙ‡Ø§
		for y in range(d[2] + 1, maxi(d[3], d[4]) + 2):
			_solid[Vector2i(d[0], y)] = true

	# Ø±Ù†Ú¯â€ŒØ¢Ù…ÛŒØ²ÛŒ: Ø¬Ø§Ù…Ø¯ Ø¨Ø§ Ù‡ÙˆØ§ÛŒ Ø¨Ø§Ù„Ø§ = Ú©Ù„Ø§Ù‡Ú©ØŒ Ø¨Ù‚ÛŒÙ‡ = Ø¨Ø¯Ù†Ù‡Ø› Ø±Ø¯ÛŒÙ Ø¨Ø§Ù„Ø§ÛŒ Ú©Ù = ØªØ§ÛŒÙ„ ØªØ²Ø¦ÛŒÙ†ÛŒ
	for cell: Vector2i in _solid.keys():
		var coords := WTOP if not _solid.has(cell + Vector2i.UP) else WFACE
		_walls.set_cell(cell, 0, coords)
		if not _solid.has(cell + Vector2i.UP):
			_ground.set_cell(cell + Vector2i.UP, 0, FL)

func _world(col: float, row: float) -> Vector2:
	return Vector2(col * TILE, row * TILE)

# ------------------------------------------------------------------ Ø¨Ø§Ø²ÛŒÚ¯Ø±Ø§Ù†
func _spawn_actors() -> void:
	for v in VENTS:
		var vent := _vent_scene.instantiate()
		vent.position = _world(v[0], v[1]) + Vector2(8, 0)
		vent.idle_sec = v[2]  # ÙØ§Ø² Ø«Ø§Ø¨Øª per-instance â€” Ø±ÛŒØªÙ… Ù‚Ø§Ø¨Ù„â€ŒÛŒØ§Ø¯Ú¯ÛŒØ±ÛŒ (FR-005)
		add_child(vent)
	for s in SPIKES:
		var spike := _spike_scene.instantiate()
		spike.position = _world(s[0], s[1]) + Vector2(8, 0)
		add_child(spike)

	var mini := _safe_scene.instantiate()
	mini.position = _world(MINI_CHECKPOINT.x, MINI_CHECKPOINT.y) + Vector2(8, 0)
	add_child(mini)
	var safe := _safe_scene.instantiate()
	safe.position = _world(SAFE_ROOM_CHECKPOINT.x, SAFE_ROOM_CHECKPOINT.y) + Vector2(8, 0)
	add_child(safe)

	for sh in SHARDS:
		var pickup := _pickup_scene.instantiate()
		pickup.item_data = _shard_data
		pickup.position = _world(sh[0], sh[1]) + Vector2(8, -12)
		add_child(pickup)
	# Ø³Ú©Ù‡â€ŒÙ‡Ø§ÛŒ Ù‚ÙØ³Ù‡Ù” Boost (Ù¾Ø§Ø¯Ø§Ø´ Ø¨Ø§Ø²Ú¯Ø´Øª/Ø§Ú©ØªØ´Ø§Ù Ø¹Ù…ÙˆØ¯ÛŒ)
	var coin_data := load("res://data/item_coin.tres")
	for c in SHELF_COINS:
		var coin := _pickup_scene.instantiate()
		coin.item_data = coin_data
		coin.position = _world(c[0], c[1]) + Vector2(8, -12)
		add_child(coin)
	# پاداش لبه‌های اختیاری: سکه‌های واقعی فقط-بوست
	for bc in BONUS_COINS:
		var bonus := _pickup_scene.instantiate()
		bonus.item_data = coin_data
		bonus.position = _world(bc[0], bc[1]) + Vector2(8, -12)
		add_child(bonus)
	var well := preload("res://scripts/world/resonance_well.gd").new()
	well.position = _world(WELL_CELL.x, WELL_CELL.y) + Vector2(8, -8)
	add_child(well)

	# ØªØ§Ø¨Ù„Ùˆ Ø¢Ù…ÙˆØ²Ø´ Ú©Ù†Ø§Ø± Ú¯Ù¾: ÙˆØ±ÙˆØ¯ÛŒ F Ø¯Ø± Ù‡ÙˆØ§ (Ø§Ù„Ú¯ÙˆÛŒ Ø®ÙˆØ§Ù†Ø§ÛŒÛŒ â€” Ø¯Ø± Ù…Ø­Ù„ Ø§Ø³ØªÙØ§Ø¯Ù‡ØŒ Ù†Ù‡ Ù…Ù†Ùˆ)
	var sign_label := Label.new()
	sign_label.text = "Wisp Boost: press F mid-air!"
	sign_label.position = _world(28, 42) + Vector2(4, 0)
	sign_label.modulate = Color(0.6, 1.0, 0.95, 0.9)
	add_child(sign_label)
	var arrow := Polygon2D.new()
	arrow.color = Color(0.6, 1.0, 0.95, 0.55)
	var ap := _world(31, 43) + Vector2(6, 6)
	arrow.polygon = PackedVector2Array([ap, ap + Vector2(16, 8), ap + Vector2(16, -8)])
	add_child(arrow)

	# Ú©Ù Ù…Ø±Ú¯: Ù‡Ø± Ø³Ù‚ÙˆØ·Ù Ø²ÛŒØ± Ù…Ø­Ø¯ÙˆØ¯Ù‡ â†’ Ø¨Ø§Ø²Ú¯Ø´Øª Ø¨Ù‡ Ø¢Ø®Ø±ÛŒÙ† Ù„Ù†Ú¯Ø± (Ù‚Ø±Ø§Ø±Ø¯Ø§Ø¯ Û¶)
	var death := Area2D.new()
	death.name = "DeathFloor"
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(2400, 300)
	shape.shape = rect
	death.add_child(shape)
	death.position = Vector2(1192, DEATH_FLOOR_Y + 150)
	death.body_entered.connect(_on_death_floor)
	add_child(death)

	# ØªØ²Ø¦ÛŒÙ† Ø¯ÛŒÙˆØ§Ø±: Ù…Ø´Ø¹Ù„ + Ù„ÙˆÙ„Ù‡ (ÙÙ‚Ø· Ø±ÙˆÛŒ Ø¬Ø§Ù…Ø¯ â€” prop Ø´Ù†Ø§ÙˆØ± Ù…Ù…Ù†ÙˆØ¹)
	var fire: Texture2D = load("res://assets/game/tiles/pixel_dungeon/v2/fire_a.png")
	# چراغ دیواری برنجی — پروسدورال (فریمِ شیتِ steam_sprites اشتباه بود: آن ناحیه آبیِ سرد است، نه فانوس)
	for l in LANTERNS:
		var lamp := Node2D.new()
		lamp.position = _world(l[0], l[1]) + Vector2(8, -26)
		var cap := Polygon2D.new()
		cap.color = Color(0.30, 0.21, 0.11)
		cap.polygon = PackedVector2Array([
			Vector2(-9, -9), Vector2(9, -9), Vector2(7, -5), Vector2(-7, -5)])
		lamp.add_child(cap)
		var housing := Polygon2D.new()
		housing.color = Color(0.46, 0.32, 0.16)
		housing.polygon = PackedVector2Array([
			Vector2(-7, -5), Vector2(7, -5), Vector2(5, 12), Vector2(-5, 12)])
		lamp.add_child(housing)
		var glass := Polygon2D.new()
		glass.color = Color(1.0, 0.80, 0.42, 0.95)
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
			glow.modulate = Color(1.0, 0.80, 0.48, 0.85)
			lamp.add_child(glow)
	for p in PIPES:
		var pipe := Polygon2D.new()
		pipe.color = Color(0.35, 0.4, 0.46)
		var px := _world(p[0], p[1])
		pipe.polygon = PackedVector2Array([px, px + Vector2(10, 0), px + Vector2(10, p[2] * TILE), px + Vector2(0, p[2] * TILE)])
		add_child(pipe)
		# فلکهٔ برنجی روی لوله — جزئیاتِ صنعتیِ ارزان
		var wheel := Polygon2D.new()
		wheel.color = Color(0.74, 0.52, 0.24)
		wheel.polygon = _circle_poly(px + Vector2(5, 7), 7.0)
		add_child(wheel)
		var hub := Polygon2D.new()
		hub.color = Color(0.16, 0.13, 0.11)
		hub.polygon = _circle_poly(px + Vector2(5, 7), 2.6)
		add_child(hub)

func _on_death_floor(body: Node) -> void:
	if body is PlayerController:
		# Ù…Ø±Ú¯Ù Ù…Ù†ØªØ³Ø¨ Ø¨Ù‡ Ø®Ø·Ø±Ù Ù…Ø¬Ø§Ø²Ø´Ø¯Ù‡ (Ø³Ù‚ÙˆØ· Ø¯Ø± Ú¯Ù¾) â€” Ø¬Ø±ÛŒØ§Ù† respawn Ù…ÙˆØ¬ÙˆØ¯
		body.take_damage(9999, false)
	elif body is CompanionController:
		var leader := get_tree().get_first_node_in_group("leader") as Node2D
		if leader != null:
			body.global_position = leader.global_position + Vector2(-20, -8)

# ------------------------------------------------------------------ ØªÛŒÙ…/Ø¯ÙˆØ±Ø¨ÛŒÙ†/Ú†Ú©â€ŒÙ¾ÙˆÛŒÙ†Øª
func _setup_party_and_camera() -> void:
	# Ø´ÙØª Ù…Ø³ØªÙ‚ÛŒÙ…Ø§Ù‹ Ø¨ÙˆØª Ù…ÛŒâ€ŒØ´ÙˆØ¯ (FR-009) â†’ runtime ØªÛŒÙ… Ø±Ø§ Ø®ÙˆØ¯Ø´ Ù…ÛŒâ€ŒØ³Ø§Ø²Ø¯
	# (Ù‡Ù…Ø§Ù† Ø§Ù„Ú¯ÙˆÛŒ combat_area.refresh_party â€” Ø¨Ø¯ÙˆÙ† ØªØºÛŒÛŒØ± Ø§Ø³Ú©Ø±ÛŒÙ¾Øªâ€ŒÙ‡Ø§ÛŒ Ù…ÙˆØ¬ÙˆØ¯)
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
	var marker := get_tree().get_first_node_in_group("shaft_entry") as Node2D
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
		cam.limit_top = 28 * TILE
		cam.limit_bottom = DEATH_FLOOR_Y + 80
		leader.add_child(cam)
	# Ú†Ú©â€ŒÙ¾ÙˆÛŒÙ†Øª: ØªØ¹Ø§Ù…Ù„ Ø¨Ø§ Ú†Ø±Ø§Øº Ø§Ù…Ù† â†’ Ù„Ù†Ú¯Ø± respawn Ù‡Ù…Ø§Ù†â€ŒØ¬Ø§ (FR-004/011)
	EventBus.interacted.connect(_on_interacted)
	# Ø¯Ø±ÙˆØ§Ø²Ù‡â€ŒÙ‡Ø§ÛŒ ØµÙØ­Ù‡ (ÙØ§Ø² Û´) Ø¨Ø§Ù„Ø§ÛŒ ØªØ§ÛŒÙ„â€ŒÙ‡Ø§ Ø±Ù†Ø¯Ø± Ø´ÙˆÙ†Ø¯
	for gate in get_tree().get_nodes_in_group("plane_gates"):
		gate.z_index = 4
	# پارالاکس استیم‌پانکی سه‌لایه (پروسدورال — بدون بافت جدید)
	for cfg in [[0, 0.25, 0.10], [1, 0.55, 0.28], [2, 1.18, 0.0]]:
		var bd: Node2D = preload("res://scripts/world/shaft_backdrop.gd").new()
		bd.set("kind", cfg[0])
		bd.set("factor", cfg[1])
		bd.set("vfactor", cfg[2])
		add_child(bd)
	# شمارهٔ اتاق‌ها: پلاک برنجی + حکاکی — لندمارکِ خوانا (الگوی WD)
	for room in ROOMS:
		if room["kind"] != "floor":
			continue
		var plate := Polygon2D.new()
		plate.color = Color(0.30, 0.22, 0.12, 0.85)
		var pp := _world(room["x0"] + 1, room["ceil"] + 1) + Vector2(0, 2)
		plate.polygon = PackedVector2Array([pp, pp + Vector2(40, 0), pp + Vector2(40, 18), pp + Vector2(0, 18)])
		add_child(plate)
		var num := Label.new()
		num.text = str(room["id"])
		num.position = pp + Vector2(6, -1)
		num.add_theme_font_size_override("font_size", 13)
		num.modulate = Color(0.92, 0.74, 0.42, 0.95)
		add_child(num)

func _on_interacted(target: Node) -> void:
	if target == null or not (target is SafePoint):
		return
	var leader := get_tree().get_first_node_in_group("leader") as PlayerController
	if leader != null:
		leader.spawn_position = leader.global_position
		print("[Shaft] Checkpoint anchor set at ", leader.global_position)

# ------------------------------------------------------------------ Ù…Ù…ÛŒØ²ÛŒ Ø®ÙˆØ¯Ø³Ø§Ø² (SC-006)
func _run_audit() -> void:
	audit = {"ok": true, "floor_rooms": {}, "corridors": {}, "landings": {}, "notes": []}
	var ok := true
	# Û±) Ù†Ø³Ø¨Øª ÙØ¶Ø§ÛŒ Ø¢Ø²Ø§Ø¯ Ø§ØªØ§Ù‚â€ŒÙ‡Ø§ÛŒ Ú©Ùâ€ŒØ¯Ø§Ø± âˆˆ [0.70, 0.85]
	for room in ROOMS:
		if room["kind"] != "floor":
			continue
		var cols: int = room["x1"] - room["x0"] - 1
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
			push_error("[Shaft] room %s walkable ratio %.3f outside [0.70,0.85]" % [room["id"], ratio])
	# Û²) Ø¹Ø¨ÙˆØ± Ø¹Ù…ÙˆØ¯ÛŒ Ø±Ø§Ù‡Ø±ÙˆÙ‡Ø§ âˆˆ [3, 5] ØªØ§ÛŒÙ„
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
			push_error("[Shaft] corridor %s clearance %d outside [3,5]" % [room["id"], mn])
	# Û³) Ø³Ú©ÙˆÛŒ Ø¯Ø±Ù‡Ø§ â‰¥ Û² ØªØ§ÛŒÙ„ Ø¯Ø± Ù‡Ø± Ø·Ø±Ù â€” Ù‡Ø± Ø·Ø±Ù Ø¨Ø§ Ú©Ù Ø§ØªØ§Ù‚ Ø®ÙˆØ¯Ø´
	for d in DOORS:
		var depth_l := _landing_depth(d[0] - 1, d[3], -1)
		var depth_r := _landing_depth(d[0] + 1, d[4], +1)
		audit["landings"]["x%d" % d[0]] = [depth_l, depth_r]
		if depth_l < 2 or depth_r < 2:
			ok = false
			push_error("[Shaft] door at x=%d landing too shallow (L%d R%d)" % [d[0], depth_l, depth_r])
	# Û´) Ø­Ø§Ø´ÛŒÙ‡â€ŒÛŒ Ú¯Ù¾ Ø¨ÙˆØ³Øª (SC-002 â€” ØªØ£Ù„ÛŒÙØ› Ù¾Ø±ÙˆØ¨ Ø§Ø¹Ø¯Ø§Ø¯ ÙˆØ§Ù‚Ø¹ÛŒ Ø±Ø§ Ù…ÛŒâ€ŒØ³Ù†Ø¬Ø¯)
	var gap_w := (BOOST_EDGE_TO.x - BOOST_EDGE_FROM.x) * TILE
	var m_single := (gap_w - SINGLE_JUMP_CROSS) / gap_w
	var m_boost := (BOOST_CROSS - gap_w) / BOOST_CROSS
	audit["gap_width"] = gap_w
	audit["gap_margin_single"] = snappedf(m_single, 0.001)
	audit["gap_margin_boost"] = snappedf(m_boost, 0.001)
	if m_single < 0.10 or m_boost < 0.10:
		ok = false
		push_error("[Shaft] gap margins < 10%%: single %.2f boost %.2f" % [m_single, m_boost])
	# Ûµ) Ù¾Ù„Ù‡â€ŒÙ‡Ø§ÛŒ Ø±Ùˆ Ø¨Ù‡ Ø¨Ø§Ù„Ø§ â‰¤ Û·Û·px (Ø¨Ù‡â€ŒØ¬Ø² Ú¯Ù¾ Ùˆ Ø³Ú©ÙˆÛŒ Ø§Ø®ØªÛŒØ§Ø±ÛŒ)
	var max_step := _max_mandatory_upstep()
	audit["max_ledge_step"] = max_step
	if max_step > MAX_LEDGE_STEP_PX:
		ok = false
		push_error("[Shaft] mandatory up-step %dpx > %dpx" % [max_step, int(MAX_LEDGE_STEP_PX)])
	# Û¶) Ù¾Ø§Ú©â€ŒØ¨ÙˆØ¯Ù† Ø´Ø¹Ø§Ø¹ Ú†Ú©â€ŒÙ¾ÙˆÛŒÙ†Øªâ€ŒÙ‡Ø§ Ø§Ø² Ø®Ø·Ø± (Ù‚Ø±Ø§Ø±Ø¯Ø§Ø¯ Ûµ)
	for cp in [MINI_CHECKPOINT, SAFE_ROOM_CHECKPOINT]:
		var cp_pos := _world(cp.x, cp.y)
		for v in VENTS:
			if cp_pos.distance_to(_world(v[0], v[1])) < 60.0 + 40.0:
				ok = false
				push_error("[Shaft] checkpoint near vent at %s" % str(cp))
		for s in SPIKES:
			if cp_pos.distance_to(_world(s[0], s[1])) < 40.0 + 40.0:
				ok = false
				push_error("[Shaft] checkpoint near spike at %s" % str(cp))
	# Û·) Ø§ØªØµØ§Ù„ Ù…Ø³ÛŒØ±: BFS Ø§Ø² ÙˆØ±ÙˆØ¯ ØªØ§ ÙØ±ÙˆØ¯ Ù¾Ø§ÛŒØ§Ù†ÛŒØ› Ùˆ Ø¨Ø¯ÙˆÙ† Ø¨ÙˆØ³Øª Ø§Ø² Ú†Ú©â€ŒÙ¾ÙˆÛŒÙ†Øª mini
	var reach_full := _bfs(BOOST_EDGE_FROM + Vector2i(-28, -3), true)
	var reach_noboost := _bfs(MINI_CHECKPOINT, false)
	var full_ok := reach_full.has(BOOST_EDGE_TO)
	var entry_ok := false
	var noboost_ok := false
	for c: Vector2i in reach_full.keys():
		if c.x >= 136:   # Ø³Ú¯Ù…Ù†Øª Ø¯ÙˆÙ… R7 = ÙØ±ÙˆØ¯ Ù¾Ø§ÛŒØ§Ù†ÛŒ ÙˆØ§Ù‚Ø¹ÛŒ
			entry_ok = true
			break
	for c: Vector2i in reach_noboost.keys():
		if c.x >= 131:
			noboost_ok = true
			break
	audit["route_from_entry"] = full_ok and entry_ok
	audit["route_noboost_from_mini"] = noboost_ok
	if not (full_ok and entry_ok):
		ok = false
		push_error("[Shaft] BFS: route from entry does not reach the bottom landing")
	if not noboost_ok:
		ok = false
		push_error("[Shaft] BFS: post-checkpoint route needs Boost (must not)")
	audit["ok"] = ok
	if ok:
		print("[Shaft][AUDIT] PASS ", JSON.stringify(audit))
	else:
		print("[Shaft][AUDIT] FAIL ", JSON.stringify(audit))

# ------------------------------------------------ ماشین‌آلات دیجتیک (سنجه/چرخ‌دنده/بخار)
func _paint_machinery() -> void:
	# سنجه‌های برنجی روی دیوار — خوانایی فشار جهانی (F1 قاعدهٔ ۲)
	for g in [[8, 43], [28, 46], [56, 50], [85, 66], [113, 72], [140, 86]]:
		var c := _world(g[0], g[1]) + Vector2(8, -8)
		var dial := Polygon2D.new()
		dial.color = Color(0.13, 0.11, 0.10)
		dial.polygon = _circle_poly(c, 6.0)
		add_child(dial)
		var needle := Line2D.new()
		needle.width = 1.5
		needle.default_color = Color(0.92, 0.6, 0.24, 0.9)
		needle.points = PackedVector2Array([c, c + Vector2(3.0, -3.0)])
		add_child(needle)
	# چرخ‌دنده‌های نیم‌فرو: هنر واقعی cog.png (۴ فریم ۸۰×۶۴، انیمیشن چرخش)
	var cog_tex: Texture2D = load("res://assets/game/props/cog.png")
	var cog_spots := [[7, 41], [22, 44], [53, 50], [66, 52], [101, 70], [118, 74], [136, 86]]
	for gi in cog_spots.size():
		var gpos: Array = cog_spots[gi]
		var spr := Sprite2D.new()
		spr.texture = cog_tex
		spr.hframes = 4
		spr.frame = gi % 4
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = _world(gpos[0], gpos[1]) + Vector2(8, -30)  # نیم‌فرو: لب بالایی در دیوار
		spr.scale = Vector2(0.55, 0.55)  # 80px → ~44px
		add_child(spr)
		var tw := create_tween().set_loops()
		tw.tween_interval(0.22)
		tw.tween_callback(func() -> void: spr.frame = (spr.frame + 1) % 4)
	# رگه‌های بخار زنده در لبه‌های گپ و راهروها (فیلتر زمینِ خوانا)
	for sp in [[30, 46], [44, 46], [78, 66], [111, 72]]:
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
		steam.color = Color(0.9, 0.88, 0.84, 0.22)
		add_child(steam)

## لبِ برنجیِ گربه‌رو (سکوهای صنعتی): نور بالا، سایه زیر — پلتفرم را «فلزی» می‌کند نه آجری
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
				lip.default_color = Color(0.84, 0.60, 0.26)
				lip.z_index = 1
				lip.points = PackedVector2Array([Vector2(x0 + 1.0, y - 1.5), Vector2(x0 + len_px - 1.0, y - 1.5)])
				add_child(lip)
				var shade := Line2D.new()
				shade.width = 3.0
				shade.default_color = Color(0.15, 0.12, 0.10)
				shade.z_index = 1
				shade.points = PackedVector2Array([Vector2(x0 + 1.0, y + 1.5), Vector2(x0 + len_px - 1.0, y + 1.5)])
				add_child(shade)
				start = cur
			prev = cur

## دیگ/کورهٔ بخار — هنر واقعی crucible.png (۱۲ فریم ۳۲×۶۴، درخششِ متحرک)
func _paint_boilers() -> void:
	var tex: Texture2D = load("res://assets/game/props/crucible.png")
	if tex == null:
		return
	var spots := [[3, 44], [21, 44], [26, 47], [54, 51], [79, 67], [94, 67], [113, 73], [130, 85], [140, 87]]
	for i in spots.size():
		var sp: Array = spots[i]
		var boiler := Sprite2D.new()
		boiler.texture = tex
		boiler.hframes = 12
		boiler.frame = i % 12
		boiler.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		boiler.modulate = Color(1.0, 0.94, 0.84)
		boiler.z_index = -1
		boiler.position = _world(sp[0], sp[1]) + Vector2(8, -32)
		add_child(boiler)
		var tw := create_tween().set_loops()
		tw.tween_interval(0.12)
		tw.tween_callback(func() -> void: boiler.frame = (boiler.frame + 1) % 12)

## نوار نقاله — هنر واقعی conveyor.png (۶ فریم ۳۲×۱۶) روی سکوهای ثابت
func _paint_belts() -> void:
	var tex: Texture2D = load("res://assets/game/props/conveyor.png")
	if tex == null:
		return
	var runs := [[37, 38, 3], [86, 67, 3], [113, 73, 2]]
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
		# Ø§ÛŒØ³ØªÚ¯Ø§Ù‡: Ú©ÙÙ ØªØ®ØªÙ Ù¾ÛŒÙˆØ³ØªÙ‡ (Ø¬Ø§Ù…Ø¯ Ø¯Ø± Ø±Ø¯ÛŒÙ Ú©Ù Ùˆ Ø²ÛŒØ±Ø´)
		if not _solid.has(Vector2i(x, floor_row)) or not _solid.has(Vector2i(x, floor_row + 1)):
			break
		depth += 1
		x += dir
	return depth

func _max_mandatory_upstep() -> int:
	# Ø¨Ù„Ù†Ø¯ØªØ±ÛŒÙ† Ù¾Ù„Ù‡â€ŒÛŒ Ø±Ùˆ Ø¨Ù‡ Ø¨Ø§Ù„Ø§ Ø¯Ø± Ú¯Ø±Ø§Ù BFS Ø¨Ø¯ÙˆÙ† ÛŒØ§Ù„ Ø¨ÙˆØ³ØªØŒ Ø§Ø² ÙˆØ±ÙˆØ¯ ØªØ§ R3
	var reach := _bfs(BOOST_EDGE_FROM + Vector2i(-28, -3), false)
	var mx := 0
	for c: Vector2i in reach.keys():
		for dy in range(1, 6):
			if reach.has(c + Vector2i(1, -dy)) or reach.has(c + Vector2i(-1, -dy)):
				mx = maxi(mx, dy * TILE)
				break
	return mx

# BFS Ø§ÛŒØ³ØªÚ¯Ø§Ù‡â€ŒÙ‡Ø§ÛŒ Ø§ÛŒØ³ØªØ§Ø¯Ù†: Ù‚Ø¯Ù…/Ù¾Ø±Ø´â€ŒØ¨Ø§Ù„Ø§ â‰¤Û´/Ø³Ù‚ÙˆØ·/Ù¾Ø±Ø´ Ø§ÙÙ‚ÛŒ â‰¤Û¹ ØªØ§ÛŒÙ„ (+ÛŒØ§Ù„ Ø¨ÙˆØ³Øª Ø§Ø®ØªÛŒØ§Ø±ÛŒ)
func _bfs(start: Vector2i, with_boost: bool) -> Dictionary:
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
		for n in _neighbors(c, with_boost):
			if not seen.has(n):
				seen[n] = true
				queue.append(n)
	return seen

func _standable(c: Vector2i) -> bool:
	return not _solid.has(c) and _solid.has(c + Vector2i.DOWN)

func _neighbors(c: Vector2i, with_boost: bool) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for dx in [-1, 1]:
		var n := c + Vector2i(dx, 0)
		if _standable(n):
			out.append(n)
			continue
		# Ø³Ù‚ÙˆØ·: Ù¾Ø§ÛŒÛŒÙ†â€Œ Ø±ÙØªÙ† ØªØ§ Û¸ ØªØ§ÛŒÙ„ Ø¨Ø§ Ø­Ø±Ú©Øª Ø§ÙÙ‚ÛŒ (Ú¯ÙˆØ¯Ø§Ù„â€ŒÙ‡Ø§ÛŒ Ø¯Ø§Ø®Ù„ÛŒ Ù…Ø³ÛŒØ±)
		# Ø³Ù„ÙˆÙ„Ù Ù‡Ù…â€ŒØ±Ø¯ÛŒÙ Ù…Ø¨Ø¯Ø£ Ù‡Ù… Ø¨Ø§ÛŒØ¯ Ø¨Ø§Ø² Ø¨Ø§Ø´Ø¯Ø› ÙˆÚ¯Ø±Ù†Ù‡ Â«Ù„Ø¨Ù‡Â» Ø§Ø³Øª Ù†Ù‡ Ø³Ù‚ÙˆØ· (Ø§ØµÙ„Ø§Ø­ BFS Ø®ÙˆØ´â€ŒØ¨ÛŒÙ†)
		if not _solid.has(c + Vector2i(dx, 0)):
			for dy in range(1, 9):
				var drop := c + Vector2i(dx, dy)
				if _solid.has(drop):
					break
				if _standable(drop):
					out.append(drop)
					break
	# Ù¾Ø±Ø´ Ø±Ùˆ Ø¨Ù‡ Ø¨Ø§Ù„Ø§: Ø³ØªÙˆÙ† Ù…Ø¨Ø¯Ø£ Ø¨Ø§Ø² + ÙØ¶Ø§ÛŒ Ø³Ø± Ø¨Ø§Ù„Ø§ÛŒ ÙØ±ÙˆØ¯ (Ù…Ø¯Ù„ Â«Ø¨Ù¾Ø±ØŒ Ø¨Ø¹Ø¯ Ø¬Ø§Ø¨Ù‡â€ŒØ¬Ø§ Ø´ÙˆÂ»)
		for dy in range(1, 5):
			var up := c + Vector2i(dx, -dy)
			var clear := true
			for k in range(1, dy + 1):
				if _solid.has(c + Vector2i(0, -k)):
					clear = false
					break
			if clear and _standable(up):
				# ÙØ¶Ø§ÛŒ Ø³Ø±: Ø¯Ùˆ Ø³Ù„ÙˆÙ„ Ø¨Ø§Ù„Ø§ÛŒ ÙØ±ÙˆØ¯ Ø¨Ø§ÛŒØ¯ Ø¨Ø§Ø² Ø¨Ø§Ø´Ø¯
				if not _solid.has(up + Vector2i(0, -1)) and not _solid.has(up + Vector2i(0, -2)):
					out.append(up)
		# Ù¾Ø±Ø´ Ø§ÙÙ‚ÛŒ Ø±ÙˆÛŒ Ù‡Ù…â€ŒØ³Ø·Ø­: ØªØ§ Û¹ ØªØ§ÛŒÙ„ (Û±Û´Û´px Ø§Ù†Ø¯Ø§Ø²Ù‡â€ŒÚ¯ÛŒØ±ÛŒâ€ŒØ´Ø¯Ù‡)
		for dx2 in range(2, 10):
			var far := c + Vector2i(dx * dx2, 0)
			var path_clear := true
			for k in range(1, dx2 + 1):
				if _solid.has(c + Vector2i(dx * k, 0)) or _solid.has(c + Vector2i(dx * k, -1)):
					path_clear = false
					break
			if path_clear and _standable(far):
				out.append(far)
	if with_boost and c == BOOST_EDGE_FROM:
		out.append(BOOST_EDGE_TO)
	return out


