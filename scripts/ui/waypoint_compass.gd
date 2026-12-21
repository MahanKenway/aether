# فایل: waypoint_compass.gd
# قطب‌نما/نشانگر مقصد — الگوی Well Dweller P2 (بازیکن همیشه می‌داند کجاست).
# یک Label ساده بالای HUD: جهت + فاصله تا نزدیک‌ترین دروازه/هدف.
extends CanvasLayer

@export var targets: Array[NodePath] = []
var _label: Label
var _player: Node2D = null

func _ready() -> void:
	layer = 15
	process_mode = Node.PROCESS_MODE_ALWAYS
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 11)
	_label.add_theme_color_override("font_color", Color(0.95, 0.88, 0.7, 0.85))
	_label.position = Vector2(16, 48)
	add_child(_label)
	call_deferred("_find_player")

func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("leader") as Node2D

func _process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_find_player()
		return
	if targets.is_empty():
		_label.text = ""
		return
	var best: Node2D = null
	var best_dist := INF
	for path in targets:
		var node := get_node_or_null(path) as Node2D
		if node != null:
			var d: float = _player.global_position.distance_to(node.global_position)
			if d < best_dist:
				best_dist = d
				best = node
	if best == null:
		_label.text = ""
		return
	var dir: Vector2 = (best.global_position - _player.global_position).normalized()
	var arrow := ""
	if dir.x > 0.3:
		arrow = "→"
	elif dir.x < -0.3:
		arrow = "←"
	if dir.y > 0.3:
		arrow += "↓"
	elif dir.y < -0.3:
		arrow += "↑"
	_label.text = "%s %dm  %s" % [arrow, int(best_dist / 16.0), best.name]
