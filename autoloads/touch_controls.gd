# فایل: touch_controls.gd
# جوی‌استیک مجازی موبایل — چپ صفحه حرکت، فقط روی touch
extends CanvasLayer

const DEAD := 0.15
const RADIUS := 72.0

var _base: Vector2 = Vector2.ZERO
var _knob: Vector2 = Vector2.ZERO
var _touch_index: int = -1
var _stick: Control
var _knob_ctrl: Control
var _btn_attack: Button
var _btn_dash: Button
var _btn_interact: Button

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = DisplayServer.is_touchscreen_available()
	if not visible:
		set_process_unhandled_input(false)
		return
	_build_ui()

func _build_ui() -> void:
	_stick = Control.new()
	_stick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stick)
	_knob_ctrl = ColorRect.new()
	_knob_ctrl.color = Color(1, 1, 1, 0.18)
	_knob_ctrl.size = Vector2(48, 48)
	_knob_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_knob_ctrl)
	_btn_attack = _make_btn("ATK", Vector2(-80, -90), "light_attack")
	_btn_dash = _make_btn("DASH", Vector2(-160, -50), "dash")
	_btn_interact = _make_btn("E", Vector2(-80, -160), "interact")
	_layout()

func _make_btn(text: String, offset: Vector2, action: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(64, 64)
	b.modulate = Color(1, 1, 1, 0.75)
	b.pressed.connect(func() -> void:
		Input.action_press(action)
	)
	b.released.connect(func() -> void:
		Input.action_release(action)
	)
	add_child(b)
	return b

func _layout() -> void:
	var vp := get_viewport().get_visible_rect().size
	_btn_attack.position = Vector2(vp.x + offset_x(-80), vp.y + offset_y(-90))
	# Godot: position from bottom-right
	_btn_attack.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_btn_attack.offset_left = -90.0
	_btn_attack.offset_top = -100.0
	_btn_attack.offset_right = -20.0
	_btn_attack.offset_bottom = -20.0
	_btn_dash.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_btn_dash.offset_left = -170.0
	_btn_dash.offset_top = -70.0
	_btn_dash.offset_right = -100.0
	_btn_dash.offset_bottom = 0.0
	_btn_interact.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_btn_interact.offset_left = -90.0
	_btn_interact.offset_top = -180.0
	_btn_interact.offset_right = -20.0
	_btn_interact.offset_bottom = -110.0

func offset_x(_v: float) -> float:
	return 0.0
func offset_y(_v: float) -> float:
	return 0.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed and t.position.x < get_viewport().get_visible_rect().size.x * 0.5:
			if _touch_index == -1:
				_touch_index = t.index
				_base = t.position
				_knob = _base
				_update_visual()
		elif not t.pressed and t.index == _touch_index:
			_touch_index = -1
			_release_move()
			_update_visual()
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index == _touch_index:
			_knob = d.position
			_apply_move()
			_update_visual()

func _apply_move() -> void:
	var delta := _knob - _base
	if delta.length() < RADIUS * DEAD:
		_release_move()
		return
	var dir := delta.limit_length(RADIUS) / RADIUS
	Input.action_press("move_right") if dir.x > 0.2 else Input.action_release("move_right")
	Input.action_press("move_left") if dir.x < -0.2 else Input.action_release("move_left")
	Input.action_press("move_down") if dir.y > 0.2 else Input.action_release("move_down")
	Input.action_press("move_up") if dir.y < -0.2 else Input.action_release("move_up")

func _release_move() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(a)

func _update_visual() -> void:
	if _stick == null:
		return
	_stick.position = _base - Vector2(RADIUS, RADIUS)
	_stick.size = Vector2(RADIUS * 2, RADIUS * 2)
	_stick.modulate.a = 1.0 if _touch_index != -1 else 0.0
	_knob_ctrl.position = _knob - Vector2(24, 24)
	_knob_ctrl.modulate.a = 0.35 if _touch_index != -1 else 0.0
