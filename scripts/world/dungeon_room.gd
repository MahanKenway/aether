# فایل: dungeon_room.gd
# اتاق دانجن از نقشه رشته‌ای: # دیوار · . کف · W آب · D در · B بشکه · T مشعل · C صندوق · K جعبه
# تایل‌ها از TileSet ساخته‌شده (tools/make_dungeon_tileset.gd) می‌آیند؛ قاعده دیوار:
# کفِ جنوب باز → نمای آجری، بدون همسایه‌ی باز → کلاهک، لبه → نمای تیره.
class_name DungeonRoom
extends Node2D

const TILE := 32
const TILESET := preload("res://assets/game/tiles/pixel_dungeon/clean/dungeon_tileset.tres")
const DOOR_TEX := preload("res://assets/game/tiles/pixel_dungeon/clean/door.png")
const FLAME_SHEET := preload("res://assets/game/fx/fire.png")
const PROP_DIR := "res://assets/game/tiles/pixel_dungeon/tiles/"

# source id ها هم‌ترتیب با tools/make_dungeon_tileset.gd
const FLOOR := 0
const FLOOR_ALT := 1
const FLOOR_STONE := 2
const WALL_TOP := 3
const WALL_FACE := 4
const WALL_FACE2 := 5
const WALL_FILL := 6
const WATER := 7

@export_multiline var map: String = ""

var _rows: PackedStringArray
var _ground: TileMapLayer
var _details: TileMapLayer
var _walls: TileMapLayer
var _decor: Node2D
var _origin := Vector2.ZERO
var _size := Vector2.ZERO

func _ready() -> void:
	_rows = map.strip_edges().split("\n")
	if _rows.is_empty():
		return
	var h := _rows.size()
	var w := 0
	for r in _rows:
		w = maxi(w, r.length())
	_origin = Vector2(-w * TILE * 0.5, -h * TILE * 0.5)
	_size = Vector2(w * TILE, h * TILE)

	_add_backdrop()
	_ground = _make_layer("GroundTiles")
	_details = _make_layer("FloorDetails")
	_walls = _make_layer("WallTiles")
	_decor = Node2D.new()
	_decor.name = "Decor"
	_decor.y_sort_enabled = true
	add_child(_decor)

	for y in h:
		var row: String = _rows[y]
		for x in row.length():
			var ch := row[x]
			var cell := Vector2i(x, y)
			match ch:
				"#":
					_paint_wall(cell)
				".":
					_paint_floor(cell)
				"W":
					_ground.set_cell(cell, WATER, Vector2i.ZERO)
				"D", "B", "T", "C", "K":
					_paint_floor(cell)
					_spawn_prop(ch, cell)

func _make_layer(layer_name: String) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.name = layer_name
	layer.tile_set = TILESET
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	layer.position = _origin
	# تایل ۱۶px با ۲× بزرگ می‌شود تا شبکه‌ی اتاق با TILE=32 و دکور جفت باشد
	layer.scale = Vector2(2, 2)
	add_child(layer)
	return layer

# پس‌زمینه تاریک بیرون اتاق: اتاق از دل تاریکی خوانده می‌شود، نه از آبیِ پیش‌فرض موتور
func _add_backdrop() -> void:
	var pad := TILE * 8.0
	var back := Polygon2D.new()
	back.name = "Backdrop"
	back.color = Color(0.05, 0.055, 0.075)
	back.polygon = PackedVector2Array([
		_origin - Vector2(pad, pad), _origin + Vector2(_size.x + pad, -pad),
		_origin + Vector2(_size.x + pad, _size.y + pad), _origin + Vector2(-pad, _size.y + pad),
	])
	back.z_index = -20
	add_child(back)

func _char_at(cell: Vector2i) -> String:
	if cell.y < 0 or cell.y >= _rows.size():
		return ""
	var row: String = _rows[cell.y]
	if cell.x < 0 or cell.x >= row.length():
		return ""
	return row.substr(cell.x, 1)

# فقط کفِ داخل اتاق «باز» است؛ بیرون نقشه حساب نمی‌شود
func _open(cell: Vector2i) -> bool:
	var ch := _char_at(cell)
	return ch != "" and ch != "#"

func _paint_floor(cell: Vector2i) -> void:
	_ground.set_cell(cell, FLOOR, Vector2i.ZERO)
	# تنوع آرام کف روی لایه‌ی دکور تا تایل‌های نیمه‌شفاف نشتی نداشته باشند
	var h := absi((cell.x * 73856093) ^ (cell.y * 19349663)) % 100
	if h < 7:
		_details.set_cell(cell, FLOOR_STONE, Vector2i.ZERO)
	elif h < 18:
		_details.set_cell(cell, FLOOR_ALT, Vector2i.ZERO)

func _paint_wall(cell: Vector2i) -> void:
	var h := absi((cell.x * 83492791) ^ (cell.y * 29846721)) % 100
	var source := WALL_FILL
	if _open(Vector2i(cell.x, cell.y + 1)):
		source = WALL_FACE2 if h < 25 else WALL_FACE
	elif _open(Vector2i(cell.x - 1, cell.y)) or _open(Vector2i(cell.x + 1, cell.y)):
		source = WALL_FACE2
	elif _open(Vector2i(cell.x, cell.y - 1)):
		source = WALL_TOP
	_walls.set_cell(cell, source, Vector2i.ZERO)

# --- دکور: همه چیز به دیوار چسبیده، نه شناور وسط زمین ---

func _nearest_wall(cell: Vector2i) -> Vector2i:
	for dir in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
		if _char_at(cell + dir) == "#":
			return dir
	return Vector2i.ZERO

func _cell_center(cell: Vector2i) -> Vector2:
	return _origin + Vector2(cell.x * TILE + TILE * 0.5, cell.y * TILE + TILE * 0.5)

func _prop(texture: Texture2D, pos: Vector2, z: int = 1) -> Node2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2(2, 2)
	sprite.position = pos
	sprite.z_index = z
	_decor.add_child(sprite)
	return sprite

func _spawn_prop(ch: String, cell: Vector2i) -> void:
	match ch:
		"T":
			# مشعل روی دیوار: از سلول تا سه خانه بالا
			var wall_cell := cell
			for i in 3:
				if _char_at(wall_cell) == "#":
					break
				wall_cell += Vector2i.UP
			if _char_at(wall_cell) == "#":
				_add_torch(_origin + Vector2(cell.x * TILE + TILE * 0.5, (wall_cell.y + 1) * TILE))
		"D":
			var door_cell := cell + _nearest_wall(cell)
			if _char_at(door_cell) == "#":
				_prop(DOOR_TEX, _cell_center(door_cell), 1)
		"B", "K", "C":
			var file := "barrel0.png" if ch == "B" else "crate0.png" if ch == "K" else "chest0.png"
			var tex: Texture2D = load(PROP_DIR + file)
			if tex == null:
				return
			# چسبیدن به دیوار نزدیک؛ موقعیت داخل اتاق قفل می‌شود تا از دیوار بیرون نزند
			var inside := Rect2(_origin + Vector2(TILE, TILE), _size - Vector2(TILE * 2, TILE * 2))
			var pos := _cell_center(cell) - Vector2(0, 8) + Vector2(_nearest_wall(cell)) * 7.0
			_prop(tex, Vector2(
				clampf(pos.x, inside.position.x, inside.end.x),
				clampf(pos.y, inside.position.y, inside.end.y)
			))

func _add_torch(base: Vector2) -> void:
	var holder := Node2D.new()
	holder.position = base
	holder.z_index = 2
	_decor.add_child(holder)
	var bracket := Polygon2D.new()
	bracket.color = Color(0.30, 0.22, 0.16)
	bracket.polygon = PackedVector2Array([Vector2(-4, -14), Vector2(4, -14), Vector2(3, 2), Vector2(-3, 2)])
	holder.add_child(bracket)
	var band := Polygon2D.new()
	band.color = Color(0.52, 0.44, 0.34)
	band.polygon = PackedVector2Array([Vector2(-4, -5), Vector2(4, -5), Vector2(4, -3), Vector2(-4, -3)])
	holder.add_child(band)
	var flame := AnimatedDecor.new()
	flame.sheet = FLAME_SHEET
	flame.frame_count = 4
	flame.frame_size = Vector2(32, 32)
	flame.fps = 9.0
	flame.position = Vector2(0, -28)
	flame.scale = Vector2(1.3, 1.3)
	holder.add_child(flame)
