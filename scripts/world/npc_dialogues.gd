# فایل: npc_dialogues.gd
# لودر/انتخاب‌گر دیالوگ‌های داستانی NPC از data/npc_dialogues.json.
# مغز IAUS خط مناسب را انتخاب می‌کند: ایستگاه کوئست + موقعیت (near/night/fear) + نیاز روزانه.
# خروجی با کانال موجود (stage_lines / AetherWorld.bark) سازگار است — هیچ صحنه‌ای دستی ویرایش نمی‌شود.
class_name NpcDialogues
extends RefCounted

const DATA_PATH := "res://data/npc_dialogues.json"

static var _db: Dictionary = {}
static var _loaded: bool = false


## یک‌بار لود تنبل؛ خرابی فایل → دیتابیس خالی (رفتار فعلی: خطوط صحنه)
static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(DATA_PATH):
		push_warning("[NpcDialogues] data file missing: " + DATA_PATH)
		return
	var file := FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		_db = parsed


## پاک‌کردن کش (برای تست/هات‌ریلود)
static func reload() -> void:
	_loaded = false
	_db = {}
	_ensure_loaded()


## ایستگاه داستانی نرمال — دقیقاً روی پرچم‌های زنجیره کوئست (WorldState):
## 0 شروع، 1 رسیدن به براس‌واتر (brasswater_intro)،
## 2 پاک‌سازی سردابه (crypt_cleared/undercroft_cleared)، 3 شکست Warden (warden_defeated)
static func stage_index() -> int:
	if WorldState.get_flag("warden_defeated"):
		return 3
	if WorldState.get_flag("crypt_cleared") or WorldState.get_flag("undercroft_cleared"):
		return 2
	if WorldState.get_flag("brasswater_intro"):
		return 1
	return 0


## دیالوگ داستانی کامل یک NPC برای ایستگاه فعلی (۳..۵ خط)
static func story_lines(speaker_name: String) -> Array[String]:
	_ensure_loaded()
	var entry: Variant = _db.get(speaker_name, null)
	if not entry is Dictionary:
		return []
	var stages: Dictionary = entry.get("stages", {})
	var stage_key := str(stage_index())
	# پسروانه: اگر ایستگاه فعلی خالی بود، نزدیک‌ترین ایستگاه قبلی
	while stage_key != "0" and not stages.has(stage_key):
		stage_key = str(maxi(0, int(stage_key) - 1))
	var raw: Variant = stages.get(stage_key, null)
	var out: Array[String] = []
	if raw is Array:
		for line in raw:
			if line is String:
				out.append(line)
	return out


## bark موقعیتی (near/night/fear) — با کانال AetherWorld.bark پخش می‌شود
static func bark_for(speaker_name: String, context: String) -> String:
	_ensure_loaded()
	var entry: Variant = _db.get(speaker_name, null)
	if not entry is Dictionary:
		return ""
	var barks: Dictionary = entry.get("barks", {})
	var pool: Variant = barks.get(context, null)
	if pool is Array and not pool.is_empty():
		return str(pool[randi() % pool.size()])
	return ""


## اتصال به npc_profiles (کانال موجود AetherWorld): barks مرحله‌ای برای هر npc_id
## خروجی با قرارداد npc_life سازگار است: {"barks": {stage: [lines]}, "anchors": []}
## هر ایستگاه = barkهای «near» + خطوط داستانی همان ایستگاه؛ stage_lines همان را انتخاب می‌کند
static func apply_profiles() -> void:
	_ensure_loaded()
	for speaker_name in _db:
		var entry: Dictionary = _db[speaker_name]
		if not entry is Dictionary or entry.get("npc_id", "").is_empty():
			continue
		var barks_out := {}
		var near_barks: Variant = entry.get("barks", {}).get("near", [])
		var stages: Dictionary = entry.get("stages", {})
		for stage_key in stages:
			var pool: Array = []
			if near_barks is Array:
				for line in near_barks:
					pool.append(str(line))
			if stages[stage_key] is Array:
				for line in stages[stage_key]:
					pool.append(str(line))
			barks_out[str(stage_key)] = pool
		var profile := {"barks": barks_out, "anchors": []}
		# barkهای شب/ترس هم به پروفایل می‌روند (npc_life با کانتکست انتخاب می‌کند)
		var night: Variant = entry.get("barks", {}).get("night", [])
		if night is Array and not night.is_empty():
			var flat_night: Array[String] = []
			for line in night:
				flat_night.append(str(line))
			profile["night"] = flat_night
		var fear: Variant = entry.get("barks", {}).get("fear", [])
		if fear is Array and not fear.is_empty():
			var flat_fear: Array[String] = []
			for line in fear:
				flat_fear.append(str(line))
			profile["fear"] = flat_fear
		AetherWorld.npc_profiles[entry["npc_id"]] = profile
