# فایل: ai_knowledge.gd
# حافظه و حواس عامل — لایه‌ی بین دنیا و مغز IAUS.
# الگوی کلاسیک perception→memory→recall (تأخیر حافظه چندثانیه‌ای، نه فیدبک فوری).
# قطعیت: هر نمونه RNG خودش را از seed پروژه + شناسه عامل می‌سازد (aether_world قاعده).
class_name AiKnowledge
extends RefCounted

const MEMORY_SEC := 4.0 # مدت زنده‌ماندن خاطره موقعیت تهدید
const THREAT_CAP := 8 # کپ حافظه تهدیدها (هم‌تراز ENEMY_CAP پروژه)
const SENSE_INTERVAL := 0.2 # ۵Hz — هم‌تراز تایمر سنسورهای موجود

var owner_node: Node2D = null
var rng := RandomNumberGenerator.new()
var _threats := {} # id -> {"pos": Vector2, "seen_at": float}
var _skill_accum: float = 0.0 # برون‌دادی: مهارت ادراک‌شده بازیکن ۰..۱
var _skill_samples: int = 0
var _next_sense: float = 0.0
var _shared_until: float = -1.0


func setup(node: Node2D, seed_number: int) -> void:
	owner_node = node
	rng.seed = seed_number


## حواس: هر ۰٫۲ ثانیه تهدیدهای زنده در برد ادراک را به حافظه می‌سپارد
func tick_sense(now: float, detect_range: float) -> void:
	if now < _next_sense or owner_node == null or not is_instance_valid(owner_node):
		return
	_next_sense = now + SENSE_INTERVAL
	var range_sq := detect_range * detect_range
	# دشمنان فقط گروه «leader + companions» را تهدید می‌بینند؛ NPCها هر دو گروه را
	var prey_groups: Array[String] = ["leader", "companions"]
	for group in prey_groups:
		for node in owner_node.get_tree().get_nodes_in_group(group):
			if node == owner_node or not is_instance_valid(node):
				continue
			if node.has_method("is_alive") and not node.call("is_alive"):
				continue
			if owner_node.global_position.distance_squared_to(node.global_position) > range_sq:
				continue
			remember(node)


func remember(node: Node2D) -> void:
	if node == null:
		return
	var id := node.get_instance_id()
	# فرسایش: اگر حافظه پر شد، قدیمی‌ترین خاطره حذف شود
	if not _threats.has(id) and _threats.size() >= THREAT_CAP:
		var oldest := -1
		var oldest_at := INF
		for key in _threats:
			if _threats[key]["seen_at"] < oldest_at:
				oldest_at = _threats[key]["seen_at"]
				oldest = key
		if oldest >= 0:
			_threats.erase(oldest)
	_threats[id] = {"pos": node.global_position, "seen_at": AetherWorld.combat_clock}


## یادآوری: نزدیک‌ترین تهدیدِ به‌یادمانده (حتی خارج از برد دید — رفتار تعقیب هوشمند)
func recall_nearest(max_age_sec: float = MEMORY_SEC) -> Dictionary:
	var now := AetherWorld.combat_clock
	var best := {}
	var best_dist := INF
	for key in _threats.keys():
		var memory: Dictionary = _threats[key]
		if now - memory["seen_at"] > max_age_sec:
			_threats.erase(key)
			continue
		if owner_node == null or not is_instance_valid(owner_node):
			continue
		var dist: float = owner_node.global_position.distance_squared_to(memory["pos"])
		if dist < best_dist:
			best_dist = dist
			best = memory
	return best


func forget_all() -> void:
	_threats.clear()


func threat_count() -> int:
	return _threats.size()


## اشتراک اطلاعات پک: خاطره‌های عامل دیگر را می‌گیرد (درون شعاع پک فراخوانی شود)
func share_from(other: AiKnowledge, radius: float) -> void:
	if other == null or other == self or owner_node == null:
		return
	if not is_instance_valid(other.owner_node):
		return
	if owner_node.global_position.distance_squared_to(other.owner_node.global_position) > radius * radius:
		return
	for key in other._threats:
		if not _threats.has(key):
			_threats[key] = {"pos": other._threats[key]["pos"], "seen_at": other._threats[key]["seen_at"] - 0.5} # خاطره دست‌دوم کمی کهنه‌تر


## گاه‌شماری اشتراک اطلاعات (هر ۲ ثانیه یک‌بار برای هر عامل)
func try_share(now: float, pack_radius: float) -> void:
	if now < _shared_until:
		return
	_shared_until = now + 2.0
	for foe in AetherWorld.enemies:
		if foe == owner_node or not is_instance_valid(foe):
			continue
		var brain = foe.get("aether_brain")
		if brain == null or brain.get("knowledge") == null:
			continue
		share_from(brain.get("knowledge"), pack_radius)


## گزارش آسیب و پاری بازیکن → برآورد مهارت ادراک‌شده (۰..۱)
## الگوی «رقابت منصفانه»: دشمن جلوی بازیکن ماهر محتاط‌تر می‌شود
func note_player_hit(damage: int, target_max_hp: int) -> void:
	if target_max_hp <= 0:
		return
	_skill_accum = clampf(_skill_accum + float(damage) / float(target_max_hp) * 0.10, 0.0, 1.0)
	_skill_samples += 1


func note_player_parried() -> void:
	_skill_accum = clampf(_skill_accum + 0.15, 0.0, 1.0)
	_skill_samples += 1


## هشدار پک: آسیب دیدن همراه/متحد = بازیکن فعال و خطرناک (رشد ملایم ادراک)
func note_pack_alarm() -> void:
	_skill_accum = clampf(_skill_accum + 0.05, 0.0, 1.0)
	_skill_samples += 1


## مهارت ادراکی نرمال‌شده؛ ورودی منحنی‌ها. decay آرام تا ماهیت گذرا نباشد
func perceived_player_skill() -> float:
	if _skill_samples == 0:
		return 0.35 # پیش‌فرض بی‌طرف
	return clampf(_skill_accum * AiResponseCurves.logit(minf(1.0, float(_skill_samples) / 6.0), 4.0), 0.05, 1.0)
