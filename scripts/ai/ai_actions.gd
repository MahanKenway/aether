# فایل: ai_actions.gd
# کاتالوگ اکشن‌های GOAP برای عامل‌های غیرنبردی (NPC و دشمن بیرون فایت).
# هر اکشن: name / preconditions / effects / cost — بدون منطق اجرا (مجری: npc_life).
# الگو: godot-goap (stateless actions + planner)
class_name AiActions
extends RefCounted

# شناسه اکشن‌های متادیتادار (مجری به cost/type نگاه می‌کند)
const WALK := "walk_to"
const WORK := "work_at"
const SLEEP := "sleep_at"
const IDLE := "idle_here"


## کاتالوگ مشترک آزمون/پایه — منحنی‌های «تشنگی/خستگی» نمونه مرجع self_test هستند
static func catalog() -> Array[Dictionary]:
	return [
		{"name": "drink", "preconditions": {"has_water": true}, "effects": {"thirsty": false}, "cost": 1.0},
		{"name": "fetch_water", "preconditions": {"at_well": true}, "effects": {"has_water": true}, "cost": 2.0},
		{"name": "walk_to_well", "preconditions": {}, "effects": {"at_well": true}, "cost": 2.0},
		{"name": "sleep", "preconditions": {"at_home": true}, "effects": {"tired": false}, "cost": 1.0},
		{"name": "walk_home", "preconditions": {}, "effects": {"at_home": true}, "cost": 1.5},
		# عامل‌های شهر
		{"name": WALK, "preconditions": {}, "effects": {"at_spot": true}, "cost": 2.0},
		{"name": WORK, "preconditions": {"at_spot": true}, "effects": {"work_done": true}, "cost": 1.0},
		{"name": SLEEP, "preconditions": {"at_spot": true}, "effects": {"tired": false}, "cost": 1.0},
		{"name": IDLE, "preconditions": {}, "effects": {"relaxed": true}, "cost": 0.5},
	]


## هدف قالبی برای یک نیاز: نیاز=false شود
static func need_goal(need: String) -> Dictionary:
	return {need: false}


## برنامه استاندارد برطرف‌کردن یک نیاز (برای نوار وضعیت و دیباگ)
static func solve_need(state: Dictionary, need: String) -> Array[String]:
	return AiPlanner.plan(state, catalog(), need_goal(need))
