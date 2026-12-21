# فایل: world_clock.gd
# ساعت درون‌بازی — تیک معنی‌دار (هر ۱۵ دقیقه بازی) نه هر فریم.
extends Node

signal time_tick(hour: int, minute: int)
signal day_advanced(day: int)

# سرعت: ۱ ساعت بازی = ۶۰ ثانیه واقعی
const REAL_SEC_PER_GAME_MIN := 1.0
const TICK_MINUTES := 15

var day: int = 1
var hour: int = 8
var minute: int = 0
var _acc: float = 0.0
var _last_tick_min: int = -1

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_acc += delta
	if _acc < REAL_SEC_PER_GAME_MIN:
		return
	_acc = 0.0
	minute += 1
	if minute >= 60:
		minute = 0
		hour += 1
		if hour >= 24:
			hour = 0
			day += 1
			day_advanced.emit(day)
	# فقط هر ۱۵ دقیقه بازی سیگنال
	if minute % TICK_MINUTES == 0 and minute != _last_tick_min:
		_last_tick_min = minute
		time_tick.emit(hour, minute)

func time_string() -> String:
	return "Day %d  %02d:%02d" % [day, hour, minute]

func total_minutes() -> int:
	return day * 1440 + hour * 60 + minute

# --- چرخهٔ ذخیره/بازیابی (SaveManager) ---
func to_save() -> Dictionary:
	return {"day": day, "hour": hour, "minute": minute}

func from_save(data: Dictionary) -> void:
	day = maxi(1, int(data.get("day", 1)))
	hour = clampi(int(data.get("hour", 8)), 0, 23)
	minute = clampi(int(data.get("minute", 0)), 0, 59)
	_acc = 0.0
	_last_tick_min = -1
