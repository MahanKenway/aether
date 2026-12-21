# فایل: ai_brain.gd
# مغز IAUS (الگوی Infinite Axis Utility System از Dave Mark) — لایه ۲ معماری.
# ورودی‌ها به محورهای ۰..۱ نرمال می‌شوند، هر «گزینه» از ضرب محورها امتیاز می‌گیرد،
# برنده با نویز کوچک RNG قطعی عامل انتخاب می‌شود و با هیسترزیس + تعهد زمانی پایدار می‌ماند.
# این کلاس «تصمیم» می‌دهد؛ «اجرا» با executorهای موجود است (enemy_life / npc_life / companion).
class_name AiBrain
extends RefCounted

const DECISION_INTERVAL := 0.6 # حداقل فاصله بین تعویض تصمیم (ثانیه)
const SWITCH_MARGIN := 0.15 # چلنجر باید ۱۵٪+ بهتر باشد تا جایگزین شود
const NOISE := 0.05 # نویز Dave Mark روی امتیازها

# گزینه‌های نبرد (دشمن)
enum CombatOption { FIGHT, FLANK, FLEE, KNEEL }
# گزینه‌های غیرنبردی (NPC و دشمن بیرون فایت)
enum LifeOption { WANDER, SCHEDULE, FLEE_HOME, IDLE }

var knowledge: AiKnowledge = null
var rng := RandomNumberGenerator.new()

# خصیصه‌های شخصیت (نرمال ۰..۱) — از enemy_data/تنظیم عامل
var aggression: float = 0.7 # میل به نبرد
var caution: float = 0.3 # احتیاط در برابر مهارت ادراک‌شده بازیکن
var diligence: float = 0.6 # وفاداری به برنامه روزانه (NPC)

# خروجی فعلی
var combat_choice: int = CombatOption.FIGHT
var life_choice: int = LifeOption.WANDER
var _choice_at: float = -10.0
var _combat_score: float = 0.0
var _life_score: float = 0.0
var _last_combat: int = -1
var _next_decide: float = 0.0

# نیازهای روزانه NPC (decay کند — الگوی Sims)
var need_rest: float = 0.2
var need_work: float = 0.3
var need_social: float = 0.2


func setup(seed_number: int, aggression_value: float = 0.7, caution_value: float = 0.3, diligence_value: float = 0.6) -> void:
	rng.seed = seed_number
	aggression = clampf(aggression_value, 0.0, 1.0)
	caution = clampf(caution_value, 0.0, 1.0)
	diligence = clampf(diligence_value, 0.0, 1.0)
	knowledge = AiKnowledge.new()
	knowledge.setup(null, seed_number ^ 0x5f3a)


# --- به‌روزرسانی ورودی‌ها ---

func decay_needs(delta: float) -> void:
	# ساعتی بازی ≈ ۶۰ ثانیه واقعی؛ نیازها در یک ساعت بازی حدود ۰٫۱ رشد کنند
	var step := delta * (0.1 / 60.0)
	need_rest = minf(1.0, need_rest + step)
	need_work = minf(1.0, need_work + step * 0.8)
	need_social = minf(1.0, need_social + step * 0.6)


func satisfy(need: String, amount: float = 1.0) -> void:
	match need:
		"rest":
			need_rest = maxf(0.0, need_rest - amount)
		"work":
			need_work = maxf(0.0, need_work - amount)
		"social":
			need_social = maxf(0.0, need_social - amount)


# --- تصمیم نبرد (دشمن) ---

## تصمیم نبرد؛ ورودی‌ها: نسبت جان، شجاعت، فاصله تهدید px، تعداد متحد زنده، برد حمله px
func decide_combat(hp_ratio: float, courage: float, threat_dist: float, allies: int, attack_range: float, now: float, elite: bool = false, boss: bool = false, enraged: bool = false) -> int:
	if now < _next_decide:
		return combat_choice
	_next_decide = now + DECISION_INTERVAL
	var in_range: float = 1.0 if threat_dist <= attack_range else 0.0
	var dist_axis: float = AiResponseCurves.inverse(clampf(threat_dist / 400.0, 0.0, 1.0))
	var courage_axis: float = AiResponseCurves.linear(courage / 100.0, 1.2, -0.1)
	var hp_axis: float = AiResponseCurves.linear(hp_ratio, 1.0, 0.0)
	var skill: float = knowledge.perceived_player_skill()
	var fear_axis: float = AiResponseCurves.quadratic(caution * skill, 1.0, 0.2, 0.0)
	var allies_axis: float = AiResponseCurves.logit(minf(1.0, float(allies) / 3.0), 5.0)
	# تقویت غریزه فرار برای غیرنخبه غیررئیس با شجاعت کم (هم‌راستا با Rules.may_flee)
	var flee_axis: float = AiResponseCurves.quadratic(1.0 - courage / 100.0, 1.0, 0.0, 0.0)
	if elite or boss:
		flee_axis *= 0.1
	if enraged:
		flee_axis = 0.0
	var scores: Array[float] = [
		AiResponseCurves.score([aggression, hp_axis, courage_axis, dist_axis, in_range * 0.5 + 0.5]), # FIGHT
		AiResponseCurves.score([aggression, allies_axis, dist_axis]), # FLANK
		flee_axis * maxf(0.05, 1.0 - fear_axis * 0.3), # FLEE
		AiResponseCurves.score([1.0 - courage_axis, fear_axis]) * (1.0 if hp_ratio < 0.35 else 0.25), # KNEEL
	]
	var winner := AiResponseCurves.choose(scores, rng, NOISE)
	var winner_score: float = scores[winner] if winner >= 0 else 0.0
	# هیسترزیس: فقط اگر چلنجر به‌قدر کافی بهتر باشد یا تعهد تمام شده باشد
	var stable := now - _choice_at >= DECISION_INTERVAL
	if winner != _last_combat and _last_combat >= 0 and not stable and not AiResponseCurves.better(_combat_score, winner_score, SWITCH_MARGIN):
		return combat_choice
	if winner != combat_choice or stable:
		combat_choice = winner if winner >= 0 else CombatOption.FIGHT
		_choice_at = now
	_last_combat = winner
	_combat_score = winner_score
	return combat_choice


# --- تصمیم زندگی (NPC / دشمن بیرون فایت) ---

## تصمیم غیرنبردی؛ فوریت برنامه ۰..۱ (اگر برنامه‌ای برای همین ساعت باشد نزدیک ۱)
func decide_life(schedule_urgency: float, danger: bool, at_home: bool, now: float) -> int:
	if now < _next_decide:
		return life_choice
	_next_decide = now + DECISION_INTERVAL
	var urgency_axis: float = AiResponseCurves.linear(schedule_urgency, 1.0, 0.0)
	var rest_axis: float = AiResponseCurves.quadratic(need_rest, 1.0, 0.4, 0.0)
	var work_axis: float = AiResponseCurves.quadratic(need_work, 0.8, 0.2, 0.0)
	var home_axis: float = 1.0 if at_home else 0.35
	var scores: Array[float] = [
		AiResponseCurves.score([1.0 - urgency_axis, 0.4 + 0.3 * rng.randf()]), # WANDER
		AiResponseCurves.score([urgency_axis, diligence, work_axis + 0.2]), # SCHEDULE
		AiResponseCurves.score([rest_axis, home_axis]) * (3.0 if danger else 1.0), # FLEE_HOME (اضطرار ×۳)
		AiResponseCurves.score([0.3, rest_axis * 0.5]), # IDLE
	]
	var winner := AiResponseCurves.choose(scores, rng, NOISE)
	var winner_score: float = scores[winner] if winner >= 0 else 0.0
	var stable := now - _choice_at >= DECISION_INTERVAL
	if winner != _last_combat and _last_combat >= 0 and not stable and not AiResponseCurves.better(_life_score, winner_score, SWITCH_MARGIN):
		return life_choice
	if winner != life_choice or stable:
		life_choice = winner if winner >= 0 else LifeOption.WANDER
		_choice_at = now
	_last_combat = winner
	_life_score = winner_score
	return life_choice


## فوریت برنامه: چقدر تا موعد ایستگاه بعدی مانده (۰..۱) — برای decide_life
static func schedule_urgency(minutes_to_next_stop: float) -> float:
	# ۴۵ دقیقه بازی یا کمتر = فوری؛ ۱۲۰ دقیقه = بی‌فوریت
	return clampf(1.0 - (minutes_to_next_stop - 45.0) / 75.0, 0.0, 1.0)
