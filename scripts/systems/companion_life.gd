extends RefCounted
## Pepper opt-in: only handles peace-time following, never supersedes attacks.
const Rules := preload("res://scripts/systems/aether_rules.gd")
var companion: Node2D
var _last_leader_pos: Vector2
var _idle_since: float = 0.0
var _started: bool = false
var _base_scale: Vector2 = Vector2.ONE
var _visual: Node2D = null
var _next_sense: float = 0.0
var _look: Node2D = null

func setup(owner_node: Node2D) -> void:
	companion = owner_node
	_visual = companion.get_node_or_null("Visual") as Node2D
	if _visual != null:
		_base_scale = _visual.scale

func follow(leader: Node2D, base_speed: float) -> void:
	var now := AetherWorld.combat_clock
	if not _started:
		_started = true
		_last_leader_pos = leader.global_position
		_idle_since = now
	if leader.global_position.distance_squared_to(_last_leader_pos) > 4.0:
		_idle_since = now
		_last_leader_pos = leader.global_position
	var to := leader.global_position - companion.global_position
	var speed := Rules.follow_speed(to.length(), base_speed)
	companion.set("velocity", to.normalized() * speed)
	if speed > 0.0:
		companion.set("facing_direction", to.normalized())
	elif is_instance_valid(_look):
		companion.set("facing_direction", (_look.global_position - companion.global_position).normalized())
	companion.call("move_and_slide")
	if now >= _next_sense:
		_next_sense = now + 0.25
		_look = null
		var best := 14400.0
		for node in AetherWorld.interactables:
			if not is_instance_valid(node):
				continue
			var distance: float = node.global_position.distance_squared_to(companion.global_position)
			if distance < best:
				best = distance
				_look = node
	if _visual != null:
		var depth := 0.055 if speed == 0.0 and now - _idle_since >= 10.0 else 0.012
		_visual.scale = _base_scale * Vector2(1.0, 1.0 + sin(AetherWorld.real_seconds() * 2.3) * depth)

func reset() -> void:
	_started = false
	if is_instance_valid(_visual):
		_visual.scale = _base_scale
