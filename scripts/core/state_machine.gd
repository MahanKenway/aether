# فایل: state_machine.gd
# یک ماشین وضعیت عمومی و قابل استفاده مجدد (بر پایه Node).
# هر وضعیت یک زیرگره State است و فقط یکی از آن‌ها فعال است.
class_name StateMachine
extends Node

signal state_changed(new_state_name: String)

# نام وضعیت اولیه
@export var initial_state: String = "Idle"

var current_state: State = null

func _ready() -> void:
	# به دنبال وضعیت اولیه می‌گردیم
	if initial_state.is_empty():
		return
	current_state = _find_state(initial_state)
	if current_state:
		_enter_state(current_state)
	else:
		push_warning("StateMachine: وضعیت اولیه پیدا نشد: " + initial_state)

func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_process(delta)

# تغییر به وضعیت جدید
func change_state(state_name: String) -> void:
	change_state_ex(state_name, false)

# force=true برای re-enter همان وضعیت (مثلاً کنسل اسپم light)
func change_state_ex(state_name: String, force: bool) -> void:
	var next_state := _find_state(state_name)
	if next_state == null:
		push_warning("StateMachine: وضعیت پیدا نشد: " + state_name)
		return
	if current_state == next_state and not force:
		return
	if current_state:
		current_state.exit()
	current_state = next_state
	_enter_state(current_state)

func _enter_state(state: State) -> void:
	state.state_machine = self
	state.enter()
	state_changed.emit(state.name)

func _find_state(state_name: String) -> State:
	for child in get_children():
		if child is State and child.name == state_name:
			return child
	return null
