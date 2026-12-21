# فایل: skill_data.gd
# مهارت قابل تجهیز بازیکن (loadout) — الگوی skill slot AAA.
class_name SkillData
extends Resource

enum Slot { LIGHT, HEAVY, DASH, UTILITY }

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var slot: Slot = Slot.LIGHT
@export var unlock_level: int = 1
@export var power_mult: float = 1.0
@export var cost_pressure: int = 0
@export var cooldown_sec: float = 0.0
# تغییر رفتار مبارزه
@export var extra_iframes: float = 0.0
@export var aoe_radius: float = 0.0
@export var lunge_bonus: float = 0.0
