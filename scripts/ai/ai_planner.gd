# فایل: ai_planner.gd
# برنامه‌ریز GOAP (Goal-Oriented Action Planning) — الگوی viniciusgerevini/godot-goap
# و GdPlanningAI: A* پس‌زنجیر روی وضعیت-جهان نمادین.
# کاملاً pure و static: هیچ دسترسی به درخت صحنه ندارد (قابل تست واحد).
# وضعیت-جهان = Dictionary{String: bool}؛ اکشن‌ها از ai_actions می‌آیند.
class_name AiPlanner
extends RefCounted

const MAX_DEPTH := 6
const MAX_EXPANDED := 64 # سقف گره‌های بسط‌یافته (کپ پرفورمنس پروژه)


## برنامه‌ریزی: جستجوی هزینه‌یکنواخت (UCS) روی زنجیره اکشن‌ها.
## پیش‌شرط هر اکشن نسبت به وضعیتِ در حال تحول (tail) بررسی می‌شود —
## یعنی اکشن‌هایی که وسط زنجیره فعال می‌شوند (مثل fetch_water پس از walk_to_well) قابل کشف‌اند.
## خروجی: Array[String] نام اکشن‌ها به ترتیب اجرا (خالی = برنامه ممکن نیست)
static func plan(state: Dictionary, actions: Array, goal: Dictionary) -> Array[String]:
	# هدف از قبل برقرار است: نیازی به پلن نیست (قرارداد: پلن خالی)
	if satisfies(state, goal):
		return []
	var best_cost := INF
	var best: Array[String] = []
	var open: Array = []
	var expanded := 0
	# بذر: فقط اکشن‌هایی که پیش‌شرط‌شان روی وضعیت اولیه برقرار است
	for action in actions:
		if not satisfies(state, action.get("preconditions", {})):
			continue
		open.append([float(action.get("cost", 1.0)), [str(action.get("name", ""))]])
	while not open.is_empty():
		open.sort_custom(func(a, b): return a[0] < b[0])
		var current: Array = open.pop_front()
		var cost: float = current[0]
		var chain: Array = current[1]
		if cost >= best_cost or chain.size() > MAX_DEPTH or expanded >= MAX_EXPANDED:
			continue
		expanded += 1
		var tail: Dictionary = state_after_chain(state, actions, chain)
		if satisfies(tail, goal):
			var typed: Array[String] = []
			for step in chain:
				typed.append(str(step))
			if cost < best_cost:
				best_cost = cost
				best = typed
			continue
		# بسط: همه اکشن‌ها (نه فقط گراف اولیه) — pre نسبت به tail
		for action in actions:
			var act: String = str(action.get("name", ""))
			if chain.has(act):
				continue # بدون تکرار اکشن در یک پلن
			if not satisfies(tail, action.get("preconditions", {})):
				continue
			open.append([cost + float(action.get("cost", 1.0)), chain + [act]])
	return best


## وضعیت پس از اجرای زنجیره اکشن‌ها (اثر تجمعی روی کپی state)
static func state_after_chain(state: Dictionary, actions: Array, chain: Array) -> Dictionary:
	var sim := state.duplicate()
	var by_name := {}
	for action in actions:
		by_name[str(action.get("name", ""))] = action
	for step in chain:
		var action: Dictionary = by_name.get(str(step), {})
		var effects: Dictionary = action.get("effects", {})
		for key in effects:
			sim[key] = bool(effects[key])
	return sim


static func satisfies(state: Dictionary, wants: Dictionary) -> bool:
	for key in wants:
		if not state.get(key, false) == bool(wants[key]):
			return false
	return true


# --- خودآزمایی (از Debug HUD اجرا می‌شود) ---

## سناریوهای معتبر/ناموفق؛ خروجی: گزارش متنی برای toast/print
static func self_test() -> String:
	var report: Array[String] = []
	# ۱) هدف دست‌یافتنی: fetch_water نیاز به at_well دارد؛ at_well با walk_to_well
	var actions := AiActions.catalog()
	var state := {"thirsty": true, "at_well": false, "has_water": false}
	var goal := {"thirsty": false}
	var result := plan(state, actions, goal)
	var ok1 := not result.is_empty() and result.has("drink") and result.has("fetch_water") and result.has("walk_to_well")
	report.append("test1_chain=%s [%s]" % [str(ok1), ", ".join(result)])
	# ۲) هدف غیرممکن: جادوی ناموجود
	var goal2 := {"has_sword_of_doom": true}
	var result2 := plan(state, actions, goal2)
	report.append("test2_impossible_empty=%s" % str(result2.is_empty()))
	# ۳) هدف از قبل برقرار: برنامه خالی
	var result3 := plan({"thirsty": false}, actions, {"thirsty": false})
	report.append("test3_satisfied_empty=%s" % str(result3.is_empty()))
	# ۴) هزینه بهینه: مسیر کوتاه‌تر انتخاب شود (sleep_home مستقیم vs زنجیره)
	var actions4 := AiActions.catalog()
	var state4 := {"tired": true, "at_home": false}
	var result4 := plan(state4, actions4, {"tired": false})
	var ok4 := not result4.is_empty() and result4[0] == "walk_home"
	report.append("test4_optimal_first=%s [%s]" % [str(ok4), ", ".join(result4)])
	var all_ok := ok1 and result2.is_empty() and result3.is_empty() and ok4
	report.append("SELF_TEST_%s" % ("PASS" if all_ok else "FAIL"))
	return "\n".join(report)
