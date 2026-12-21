# فایل: steam_vent.gd
# دریچه بخار: چرخه سکون → هشدار → فوران.
# حالت پیش‌فرض: به همه (خودی و دشمن) در شعاع آسیب می‌زند — خطر.
# حالت انداز (launcher=true): فوران بازیکن را به بالا پرتاب می‌کند (فعل پیمایش — Pressure Row).
# قانون انداز: بازیکن و همراه هنگام پرتاب آسیب نمی‌گیرند؛ دشمن در شعاع همچنان داغ می‌شود.
class_name SteamVent
extends Node2D

@export var damage: int = 15
@export var idle_sec: float = 2.4
@export var warn_sec: float = 0.8
@export var erupt_sec: float = 0.6
@export var effect_radius: float = 60.0
# حالت انداز: فوران به جای آسیب، ضربه‌ی عمودی به بالا می‌دهد (فعل پیمایش جدید)
@export var launcher: bool = false
@export var launch_impulse_y: float = -560.0

var _timer: float = 0.0
var _phase: int = 0
var _hit_done: Dictionary = {}

const FireTex := preload("res://assets/game/fx/fire.png")

func _ready() -> void:
	add_to_group("vents")
	if launcher:
		add_to_group("launch_vents")
	var flames := get_node_or_null("Flames") as AnimatedSprite2D
	if flames != null:
		flames.sprite_frames = SpriteAnimBuilder.build_strip(FireTex, 4, Vector2(32, 32), 8.0)
		flames.play("default")

func _physics_process(delta: float) -> void:
	_timer += delta
	var visual := get_node_or_null("Visual") as Polygon2D
	match _phase:
		0:
			_set_flames(false)
			if _timer >= idle_sec:
				_phase = 1
				_timer = 0.0
				if visual != null:
					visual.color = Color(1.0, 0.85, 0.2)
		1:
			_set_flames(true)
			if _timer >= warn_sec:
				_phase = 2
				_timer = 0.0
				_hit_done.clear()
				_erupt_fx_played = false
				if visual != null:
					visual.color = Color(1.0, 0.3, 0.1)
		2:
			_set_flames(true)
			_erupt_hit()
			_erupt_fx()
			if _timer >= erupt_sec:
				_phase = 0
				_timer = 0.0
				if visual != null:
					visual.color = Color(0.45, 0.5, 0.55)

func _set_flames(on: bool) -> void:
	var flames := get_node_or_null("Flames") as AnimatedSprite2D
	if flames != null and flames.visible != on:
		flames.visible = on

var _fx_timer: float = 0.0
var _erupt_fx_played: bool = false

func _erupt_fx() -> void:
	_fx_timer += get_physics_process_delta_time()
	if not _erupt_fx_played:
		_erupt_fx_played = true
		PixelFx.spawn(get_parent(), "splash", global_position + Vector2(0, -10), {"scale": 1.2})  # ~قطر شعاع فوران
	if _fx_timer < 0.15:
		return
	_fx_timer = 0.0
	var area := get_tree().get_first_node_in_group("combat_area")
	if area != null and area.has_method("spawn_sparks"):
		area.call("spawn_sparks", global_position + Vector2(randf_range(-20, 20), 0), Color(0.8, 0.8, 0.85, 0.8), 3, 90.0)

func _erupt_hit() -> void:
	for node in get_tree().get_nodes_in_group("leader"):
		_try_hurt(node)
	for node in get_tree().get_nodes_in_group("companions"):
		_try_hurt(node)
	for node in get_tree().get_nodes_in_group("enemies"):
		_try_hurt(node)

func _try_hurt(node: Node) -> void:
	if not (node is Node2D):
		return
	if not node.has_method("is_alive") or not node.has_method("take_damage"):
		return
	if not bool(node.call("is_alive")):
		return
	var target := node as Node2D
	if global_position.distance_to(target.global_position) > effect_radius:
		return
	# حالت انداز: رهبر به جای آسیب، ضربه‌ی بالا می‌گیرد (یک‌بار در هر چرخه — مخزن مصرف می‌شود)
	if launcher:
		if node is PlayerController:
			var pc := node as PlayerController
			if pc.launch_impulse_y == 0.0:
				pc.launch_impulse_y = launch_impulse_y
			return
		if node.is_in_group("companions"):
			return  # همراه سوارِ بخار است — خیس و داغ نمی‌شود
	var id := target.get_instance_id()
	if _hit_done.has(id):
		return
	_hit_done[id] = true
	if node is EnemyController:
		(node as EnemyController).take_damage(damage, global_position)
	else:
		node.call("take_damage", damage, true)
