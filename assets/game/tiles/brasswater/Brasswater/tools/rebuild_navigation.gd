@tool
extends EditorScript
## Open Brasswater.tscn, open this script, then File > Run in the script editor.
## Saves the navigation grid after moving or resizing scene footprints.
func _run() -> void:
    var root: Node = get_scene()
    if root == null or not root.has_node("Actors"):
        push_error("Open the Brasswater scene first.")
        return
    var rectangles: Array[Rect2] = []
    var polygons: Array[PackedVector2Array] = []
    var city: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/game/tiles/brasswater/Brasswater/assets/data/city_layout.json"))
    for actor in root.get_node("Actors").get_children():
        if actor.has_node("Footprint/Shape"):
            var shape_node: CollisionShape2D = actor.get_node("Footprint/Shape")
            if shape_node.shape is RectangleShape2D:
                var size: Vector2 = shape_node.shape.size * shape_node.global_scale.abs()
                rectangles.append(Rect2(shape_node.global_position - size * 0.5, size).grow(7.0))
        var prefix: String = str(actor.name).get_slice("_", 0)
        if prefix.is_valid_int():
            var index: int = int(prefix)
            if index < city.placements.size():
                city.placements[index].x = actor.position.x
                city.placements[index].y = actor.position.y
    for child in root.get_node("WaterBoundary").get_children():
        if child is CollisionPolygon2D:
            var poly: PackedVector2Array = PackedVector2Array()
            for p in child.polygon:
                poly.append(child.to_global(p))
            for expanded in Geometry2D.offset_polygon(poly, 7.0):
                polygons.append(expanded)
    var blocked: Array = []
    for y in range(168):
        for x in range(224):
            var point: Vector2 = Vector2(x * 16 + 8, y * 16 + 8)
            var solid: bool = x == 0 or y == 0 or x == 223 or y == 167
            if not solid:
                for rect in rectangles:
                    if rect.has_point(point):
                        solid = true
                        break
            if not solid:
                for poly in polygons:
                    if Geometry2D.is_point_in_polygon(point, poly):
                        solid = true
                        break
            if solid:
                blocked.append([x, y])
    var nav_file: FileAccess = FileAccess.open("res://assets/game/tiles/brasswater/Brasswater/assets/data/navigation_grid.json", FileAccess.WRITE)
    nav_file.store_string(JSON.stringify({"cell_size": 16, "width": 224, "height": 168, "blocked": blocked}))
    var layout_file: FileAccess = FileAccess.open("res://assets/game/tiles/brasswater/Brasswater/assets/data/city_layout.json", FileAccess.WRITE)
    layout_file.store_string(JSON.stringify(city, "  "))
    print("Brasswater navigation rebuilt. Save the scene before running.")
