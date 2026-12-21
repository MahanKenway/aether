# فایل: gamepad_map.gd
# نگاشت دسته (PlayStation / Xbox / Switch) روی InputMap — همه پلتفرم‌ها.
# JoyButton: A=0 Cross · B=1 Circle · X=2 Square · Y=3 Triangle
# L1=4 R1=5 Select=6 Start=7 · Trigger axes 4/5
extends Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bind_button("interact", JOY_BUTTON_A)
	_bind_button("light_attack", JOY_BUTTON_X)       # Square / X
	_bind_button("heavy_attack", JOY_BUTTON_Y)       # Triangle / Y
	_bind_button("dash", JOY_BUTTON_B)               # Circle / B
	_bind_button("parry", JOY_BUTTON_RIGHT_SHOULDER)
	_bind_button("burst", JOY_BUTTON_LEFT_SHOULDER)
	_bind_button("companion_special", JOY_BUTTON_LEFT_STICK)
	_bind_button("use_potion", JOY_BUTTON_RIGHT_STICK)
	_bind_button("mark_target", JOY_BUTTON_BACK)     # Select / Touchpad
	_bind_button("skill_menu", JOY_BUTTON_START)
	_bind_button("quest_log", JOY_BUTTON_START)
	_bind_button("pause_menu", JOY_BUTTON_START)
	# حرکت: آنالوگ چپ
	_bind_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_bind_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_bind_axis("move_up", JOY_AXIS_LEFT_Y, -1.0)
	_bind_axis("move_down", JOY_AXIS_LEFT_Y, 1.0)
	# دش با تریگر راست هم
	_bind_trigger("dash", JOY_AXIS_TRIGGER_RIGHT)

func _bind_button(action: String, button: int) -> void:
	if not InputMap.has_action(action):
		return
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)

func _bind_axis(action: String, axis: int, axis_value: float) -> void:
	if not InputMap.has_action(action):
		return
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = axis_value
	InputMap.action_add_event(action, ev)

func _bind_trigger(action: String, axis: int) -> void:
	if not InputMap.has_action(action):
		return
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = 1.0
	InputMap.action_add_event(action, ev)
