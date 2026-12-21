extends Node2D

var frame := 0
var mode := 0
# 0 = dungeon boss, 1 = dungeon entry, 2 = brasswater

func _ready() -> void:
	_load_dungeon()

func _load_dungeon() -> void:
	var packed := load("res://scenes/world/east_dungeon.tscn") as PackedScene
	add_child(packed.instantiate())
	await get_tree().process_frame
	await get_tree().process_frame
	_snap_player(Vector2(900, 0))

func _load_brasswater() -> void:
	for c in get_children():
		c.queue_free()
	await get_tree().process_frame
	var packed := load("res://scenes/world/brasswater_city.tscn") as PackedScene
	add_child(packed.instantiate())
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	_snap_player(Vector2(2800, 300))

func _snap_player(pos: Vector2) -> void:
	var player := get_tree().get_first_node_in_group("leader") as Node2D
	if player == null:
		return
	player.global_position = pos
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		camera.position_smoothing_enabled = false
		camera.reset_smoothing()
		camera.make_current()

func _process(_delta: float) -> void:
	frame += 1
	if frame == 90 and mode == 0:
		_shot("dungeon_boss.png")
	elif frame == 140 and mode == 0:
		_snap_player(Vector2(-700, 0))
	elif frame == 190 and mode == 0:
		_shot("dungeon_entry.png")
		mode = 1
		frame = 0
		_load_brasswater()
	elif frame == 90 and mode == 1:
		_shot("brasswater_terminal.png")
	elif frame == 140 and mode == 1:
		_snap_player(Vector2(3200, 1100))
	elif frame == 190 and mode == 1:
		_shot("brasswater_east.png")
		get_tree().quit()

func _shot(name: String) -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png("C:/Users/IHC/Documents/aether/tests/" + name)
	print("[Shot] ", name)
