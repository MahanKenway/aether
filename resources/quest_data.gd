# فایل: quest_data.gd
# این کلاس یک مأموریت/کوئست را تعریف می‌کند.
class_name QuestData
extends Resource

enum QuestStatus { NOT_STARTED, IN_PROGRESS, COMPLETED, FAILED }

@export var quest_name: String = "Quest"
@export var description: String = ""
@export var status: QuestStatus = QuestStatus.NOT_STARTED
# اهداف مرحله‌ای (به ترتیب)
@export var objectives: Array[String] = []
