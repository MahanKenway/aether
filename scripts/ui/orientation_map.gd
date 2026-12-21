# فایل: orientation_map.gd
# نقشه گرید ساده در پنل مکث — الگوی Well Dweller P1/P3.
# سلول‌ها: بازدیدشده=سفید، دروازه‌دار=طلایی، قفل=خاکستری.
extends CanvasLayer

@export var cells_x: int = 20
@export var cells_y: int = 12
@export var cell_size: int = 14
var _map: Control
var _player_marker: Control
var _visited: Dictionary = {}  # Vector2i → true
var _gates: Dictionary = {}    # Vector2i → String (gate name)
var _player: Node2D = null

func _ready() -> void:
	layer = 16
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	EventBus.scene_transition_finished.connect(func(_p): _record_player_cell())

func toggle() -> void:
	visible = not visible
	if visible:
		_record_player_cell()

func _build() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(cells_x * cell_size + 24, cells_y * cell_size + 48)
	add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	var title := Label.new()
	title.text = "MAP"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 16)
	box.add_child(title)
	_map = Control.new()
	_map.custom_minimum_size = Vector2(cells_x * cell_size, cells_y * cell_size)
	box.add_child(_map)
	_redraw()

func _redraw() -> void:
	if _map == null:
		return
	for c in _map.get_children():
		c.queue_free()
	for y in cells_y:
		for x in cells_x:
			var cell := ColorRect.new()
			cell.size = Vector2(cell_size - 1, cell_size - 1)
			cell.position = Vector2(x * cell_size, y * cell_size)
			var key := Vector2i(x, y)
			if _gates.has(key):
				cell.color = Color(0.95, 0.75, 0.2, 0.9)  # دروازه = طلایی
			elif _visited.has(key):
				cell.color = Color(0.85, 0.82, 0.7, 0.8)  # بازدیدشده = روشن
			else:
				cell.color = Color(0.25, 0.22, 0.28, 0.6)  # ناشناخته = تیره
			_map.add_child(cell)
	# نشانگر بازیکن
	_player_marker = ColorRect.new()
	_player_marker.color = Color(0.3, 0.9, 1.0)
	_player_marker.size = Vector2(cell_size, cell_size)
	_map.add_child(_player_marker)

func _record_player_cell() -> void:
	_player = get_tree().get_first_node_in_group("leader") as Node2D
	if _player == null:
		return
	var cx: int = int(_player.global_position.x / 32.0) % cells_x
	var cy: int = int(_player.global_position.y / 32.0) % cells_y
	_visited[Vector2i(cx, cy)] = true
	if _player_marker != null:
		_player_marker.position = Vector2(cx * cell_size, cy * cell_size)
	_redraw()

func add_gate(gx: int, gy: int, gate_name: String) -> void:
	_gates[Vector2i(gx, gy)] = gate_name
	_redraw()
