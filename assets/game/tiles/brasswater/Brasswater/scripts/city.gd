extends Node2D
## The scene contains editable art/collision nodes; JSON supplies navigation and descriptions.
var city: Dictionary
var navigation: AStarGrid2D = AStarGrid2D.new()
var night: bool = false
var map_open: bool = false
var roofs_visible: bool = true
var saved_zoom: Vector2 = Vector2(1.7, 1.7)
var hud_timer: float = 0.0
var message_timer: float = 0.0
@onready var player = $Actors/Player
@onready var camera: Camera2D = $Actors/Player/Camera
@onready var hud: Label = $HUD/Panel/Text
@onready var notice: Label = $HUD/Notice

func _ready() -> void:
    city = JSON.parse_string(FileAccess.get_file_as_string("res://assets/game/tiles/brasswater/Brasswater/data/city_layout.json"))
    var nav_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/game/tiles/brasswater/Brasswater/data/navigation_grid.json"))
    navigation.region = Rect2i(0, 0, int(nav_data.width), int(nav_data.height))
    navigation.cell_size = Vector2(16, 16)
    navigation.offset = Vector2(8, 8)
    navigation.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    navigation.update()
    for cell in nav_data.blocked:
        navigation.set_point_solid(Vector2i(int(cell[0]), int(cell[1])))
    $Ambience.finished.connect(_on_ambience_finished)
    show_notice("Right-click clear ground to pathfind. E inspects nearby buildings.")

func _on_ambience_finished() -> void:
    $Ambience.play()

func _process(delta: float) -> void:
    hud_timer -= delta
    message_timer -= delta
    if message_timer <= 0.0:
        notice.text = ""
    if hud_timer > 0.0:
        return
    hud_timer = 0.15
    var district: String = "Canal Promenade"
    for d in city.districts:
        var r: Array = d.rect
        var bounds: Rect2 = Rect2(float(r[0]), float(r[1]), float(r[2])-float(r[0]), float(r[3])-float(r[1]))
        if bounds.has_point(player.global_position):
            district = str(d.name)
            break
    hud.text = "BRASSWATER  |  " + district + ("  |  NIGHT" if night else "") + "\nWASD / Arrows: walk   Shift: run   Right-click: navigate   Tab: map\nWheel: zoom   N: night   R: roofs   E: inspect   M: mute"
    $RoutePreview.points = player.route

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        match event.physical_keycode:
            KEY_TAB:
                toggle_map()
            KEY_N:
                night = not night
                $CanvasModulate.color = Color(0.44, 0.53, 0.68) if night else Color.WHITE
                for light in get_tree().get_nodes_in_group("night_lights"):
                    light.enabled = night
            KEY_R:
                roofs_visible = not roofs_visible
                for roof in get_tree().get_nodes_in_group("roofs"):
                    roof.visible = roofs_visible
                show_notice("Roof overlay on" if roofs_visible else "Roof overlay off: reconstruction slabs, not furnished interiors")
            KEY_E:
                inspect_nearby()
            KEY_M:
                $Ambience.volume_db = -80.0 if $Ambience.volume_db > -70.0 else -15.0
            KEY_ESCAPE:
                if map_open:
                    toggle_map()
                player.route.clear()
    if event is InputEventMouseButton and event.pressed:
        if event.button_index == MOUSE_BUTTON_RIGHT and not map_open:
            navigate_to(get_global_mouse_position())
        if not map_open:
            if event.button_index == MOUSE_BUTTON_WHEEL_UP:
                camera.zoom = Vector2.ONE * clampf(camera.zoom.x * 1.15, 0.5, 3.0)
            elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
                camera.zoom = Vector2.ONE * clampf(camera.zoom.x / 1.15, 0.5, 3.0)

func toggle_map() -> void:
    map_open = not map_open
    player.overview = map_open
    camera.position_smoothing_enabled = not map_open
    if map_open:
        saved_zoom = camera.zoom
        camera.top_level = true
        camera.global_position = Vector2(1792, 1344)
        var view_size: Vector2 = get_viewport_rect().size
        var fit: float = minf(view_size.x / 3584.0, view_size.y / 2688.0)
        camera.zoom = Vector2.ONE * fit
    else:
        camera.top_level = false
        camera.position = Vector2.ZERO
        camera.zoom = saved_zoom
    camera.reset_smoothing()

func cell_at(point: Vector2) -> Vector2i:
    return Vector2i(floori(point.x / 16.0), floori(point.y / 16.0))

func navigate_to(target: Vector2) -> void:
    var start: Vector2i = cell_at(player.global_position)
    var end: Vector2i = cell_at(target)
    if not navigation.is_in_boundsv(end) or navigation.is_point_solid(end):
        show_notice("Choose clear pavement or a bridge deck.")
        return
    if not navigation.is_in_boundsv(start) or navigation.is_point_solid(start):
        show_notice("Step away from the obstacle, then try navigation again.")
        return
    player.route = navigation.get_point_path(start, end)
    if player.route.is_empty():
        show_notice("No connected walking route to that point.")

func inspect_nearby() -> void:
    var best: float = 110.0
    var found: String = ""
    for item in city.placements:
        if str(item.kind) != "building":
            continue
        var point: Vector2 = Vector2(float(item.x), float(item.y))
        var distance: float = player.global_position.distance_to(point)
        if distance < best:
            best = distance
            found = str(item.label)
    if found.is_empty():
        show_notice("Walk near a building entrance to inspect it.")
    else:
        show_notice(found + "  |  Exterior prototype; interior scene not built.")

func show_notice(message: String) -> void:
    notice.text = message
    message_timer = 5.0
