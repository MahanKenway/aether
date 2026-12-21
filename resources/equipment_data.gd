# فایل: equipment_data.gd
# این کلاس یک قطعه تجهیزات (اسلحه، زره و...) را تعریف می‌کند.
class_name EquipmentData
extends Resource

enum Slot { WEAPON, ARMOR, ACCESSORY }

@export var display_name: String = "Equipment"
@export var slot: Slot = Slot.WEAPON
@export var attack_bonus: int = 0
@export var defense_bonus: int = 0
@export var magic_bonus: int = 0
# ست حمله مخصوص سلاح (خالی یعنی حمله‌های پیش‌فرض رهبر)
@export var light_ability: AbilityData = null
@export var heavy_ability: AbilityData = null
