# فایل: npc_schedule.gd
# برنامه روزانه NPC — لیست ساعت → مقصد (نام Marker یا مسیر گره).
class_name NpcSchedule
extends Resource

@export var stop_names: Array[String] = []
@export var stop_hours: Array[int] = []
@export var activities: Array[String] = []
@export var walk_speed: float = 55.0

func stop_count() -> int:
	return stop_names.size()

func index_for_hour(h: int) -> int:
	if stop_hours.is_empty():
		return 0
	var best := 0
	for i in stop_hours.size():
		if h >= stop_hours[i]:
			best = i
	return best

func stop_name_at(index: int) -> String:
	if index < 0 or index >= stop_names.size():
		return ""
	return stop_names[index]

func activity_at(index: int) -> String:
	if index < 0 or index >= activities.size():
		return "idle"
	return activities[index]
