# فایل: state.gd
# کلاس پایه برای یک وضعیت (State) در ماشین وضعیت.
# وضعیت‌های خاص (مثل IdleState) از این کلاس ارث می‌برند.
class_name State
extends Node

# ارجاع به ماشین وضعیت والد
var state_machine: StateMachine

# وقتی وارد این وضعیت می‌شویم
func enter() -> void:
	pass

# هر فریم در این وضعیت
func physics_process(_delta: float) -> void:
	pass

# وقتی از این وضعیت خارج می‌شویم
func exit() -> void:
	pass
