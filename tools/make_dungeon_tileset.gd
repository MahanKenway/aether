extends SceneTree
# ساخت TileSet دانجن از تایل‌های ۱۶px «clean» — یک‌بار اجرا می‌شود و خروجی در ریپو می‌ماند.
# godot --headless --path . --script res://tools/make_dungeon_tileset.gd

const SRC_DIR := "res://assets/game/tiles/pixel_dungeon/clean/"
const OUT := "res://assets/game/tiles/pixel_dungeon/clean/dungeon_tileset.tres"
# ترتیب = source id؛ DungeonRoom با همین شماره‌ها set_cell می‌کند
const NAMES := [
	"floor", "floor2", "floor_stone",
	"wall_top", "wall_face", "wall_face2", "wall_fill",
	"water_4_4",
]
const FIRST_WALL := 3
const WATER_ID := 7

func _initialize() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)
	for i in NAMES.size():
		var tex: Texture2D = load(SRC_DIR + NAMES[i] + ".png")
		if tex == null:
			printerr("missing tile: ", NAMES[i])
			quit(1)
			return
		var src := TileSetAtlasSource.new()
		src.texture = tex
		src.texture_region_size = Vector2i(16, 16)
		src.create_tile(Vector2i.ZERO)
		ts.add_source(src, i)
		if i >= FIRST_WALL and i != WATER_ID:
			var td := src.get_tile_data(Vector2i.ZERO, 0)
			td.add_collision_polygon(0)
			td.set_collision_polygon_points(0, 0, PackedVector2Array([
				Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)
			]))
	var err := ResourceSaver.save(ts, OUT)
	print("tileset: ", OUT, " err=", err, " tiles=", NAMES.size())
	quit(0 if err == OK else 1)
