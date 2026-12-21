# فایل: combatant_runtime_state.gd
# وضعیت متغیر یک مبارز در نبرد ریل‌تایم (جان، فشار، کمبو و...).
# عمداً Resource نیست چون وضعیت هر نبرد است، نه قالب داده مشترک.
class_name CombatantRuntimeState
extends RefCounted

var combatant_id: String = ""
var max_hp: int = 1
var current_hp: int = 1
var max_pressure: int = 0
var current_pressure: int = 0
# شمارنده ضربات بدون آسیب (محرک پر شدن رزونانس)
var hit_combo: int = 0
# وضعیت داغ‌شدن
var overheat_armed: bool = false
var overheat_timer: float = 0.0
var overheat_boost: bool = false
# پوسیدگی اتر (کاهش خسارت، ماندگار بین اتاق‌ها)
var aether_rot: bool = false
# باف موقت خسارت از مایل‌ستون کمبو
var damage_buff_mult: float = 1.0
var damage_buff_timer: float = 0.0
# مصونیت موقت (بعد از ضربه یا هنگام دش)
var iframe_timer: float = 0.0
# ارجاع به رزونانس مشترک تیم
var resonance: ResonanceMeter = null

static func create(id: String, hp: int, pressure_max: int, shared_resonance: ResonanceMeter) -> CombatantRuntimeState:
	var s := CombatantRuntimeState.new()
	s.combatant_id = id
	s.max_hp = maxi(1, hp)
	s.current_hp = s.max_hp
	s.max_pressure = maxi(0, pressure_max)
	s.resonance = shared_resonance
	return s

func is_alive() -> bool:
	return current_hp > 0

func is_invulnerable() -> bool:
	return iframe_timer > 0.0

func add_pressure(amount: int) -> void:
	if amount <= 0 or max_pressure <= 0:
		return
	current_pressure = mini(max_pressure, current_pressure + amount)
	if current_pressure >= max_pressure:
		overheat_armed = true
		overheat_timer = 0.0

func spend_pressure(amount: int) -> bool:
	if current_pressure < amount:
		return false
	current_pressure -= amount
	overheat_armed = false
	overheat_timer = 0.0
	return true

func tick(delta: float) -> void:
	if iframe_timer > 0.0:
		iframe_timer -= delta
	if damage_buff_timer > 0.0:
		damage_buff_timer -= delta
		if damage_buff_timer <= 0.0:
			damage_buff_mult = 1.0
