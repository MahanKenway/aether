extends Node2D

var _city: Node2D = null

var shots := [
	["tour_barman", Vector2(-40, -140)],
	["tour_sella", Vector2(-260, -140)],
	["tour_kitty", Vector2(-300, 330)],
	["tour_house6", Vector2(270, 240)],
	["tour_gallery", Vector2(-620, 280)],
	["tour_plaza", Vector2(330, 60)],
	["tour_market", Vector2(0, -180)],
]

func _ready() -> void:
	var city = load("res://scenes/world/city.tscn").instantiate()
	add_child(city)
	_city = city
	var player = city.get_node("Entities/Player")
	var cam = player.get_node("Camera2D") as Camera2D
	cam.position_smoothing_enabled = false
	cam.zoom = Vector2(2.0, 2.0)
	for n in ["Pip", "Sella", "Barman"]:
		var npc = city.get_node_or_null("Entities/" + n)
		if npc != null:
			var lb := npc.get_node_or_null("NameLabel") as Label
			print("[Tour] ", n, " label offsets: ", lb.offset_left, ",", lb.offset_top, ",", lb.offset_right, ",", lb.offset_bottom, " z=", lb.z_index, " align=", lb.horizontal_alignment, " pos=", lb.position, " size=", lb.size)
	_run(player, cam)

func _run(player: Node2D, cam: Camera2D) -> void:
	_print_walkers("t0")
	for s in shots:
		player.global_position = s[1]
		cam.global_position = s[1]
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("user://%s.png" % s[0])
		print("[Tour] saved ", s[0])
	for i in 300:
		await get_tree().physics_frame
	_print_walkers("t5s")
	get_tree().quit()

func _print_walkers(tag: String) -> void:
	for n in ["Pip", "Joren", "Kitty", "Bracken", "Wisp"]:
		var node := _city.get_node_or_null("Entities/" + n) as Node2D
		if node != null:
			print("[Tour] ", tag, " ", n, " at ", node.global_position)
