# فایل: party_manager.gd
# مدیریت تیم: اعضا، لول/XP، سکه، موجودی آیتم‌ها، تجهیزات و پرچم پوسیدگی.
# وضعیت ماندگار اجرا اینجاست؛ منطق مبارزه در صحنه است.
extends Node

const Balance := preload("res://data/game_balance.tres")
const PotionPath := "res://data/item_potion.tres"

# لیست اعضای فعال تیم
var party_members: Array[CharacterData] = []
# نام شخصیت به لول/XP
var levels: Dictionary = {}
var xp: Dictionary = {}
# سکه تیم
var gold: int = 0
# مسیر ریسورس آیتم به تعداد
var inventory: Dictionary = {}
# اسلات تجهیز (کلید int از enum) به EquipmentData
var equipped: Dictionary = {}
# کلیدهای پیدا شده (بر اساس مسیر ریسورس آیتم) — جدا از موجودی مصرفی
var known_keys: Array[String] = []
# مسیر سلاح‌های خریداری‌شده (برای جلوگیری از خرید تکراری)
var owned_equipment: Array[String] = []
# نام شخصیت به وضعیت پوسیدگی (در طول اجرا زنده می‌ماند)
var rot_flags: Dictionary = {}

func _ready() -> void:
	reset_run()

# شروع اجرای تازه (منوی اصلی: بازی جدید)
func reset_run() -> void:
	levels.clear()
	xp.clear()
	gold = 0
	inventory.clear()
	equipped.clear()
	owned_equipment.clear()
	rot_flags.clear()
	known_keys.clear()
	party_members.clear()
	# کیف شروع بازی
	inventory[PotionPath] = 2

# --- لول و XP ---
func get_level(char_id: String) -> int:
	return int(levels.get(char_id, 1))

func get_xp(char_id: String) -> int:
	return int(xp.get(char_id, 0))

# افزودن XP؛ خروجی: لول جدید (تغییر نکرده هم همان لول قبلی است)
func add_xp(char_id: String, amount: int) -> int:
	if amount <= 0:
		return get_level(char_id)
	xp[char_id] = get_xp(char_id) + amount
	var level := get_level(char_id)
	while get_xp(char_id) >= Balance.xp_for_level(level):
		xp[char_id] = get_xp(char_id) - Balance.xp_for_level(level)
		level += 1
		levels[char_id] = level
		EventBus.leveled_up.emit(char_id, level)
		print("[PartyManager] ", char_id, " reached level ", level, "!")
	return level

func stat_bonus(char_id: String) -> int:
	return (get_level(char_id) - 1) * Balance.level_stat_bonus

func max_hp_bonus(char_id: String) -> int:
	return (get_level(char_id) - 1) * Balance.level_hp_bonus

# --- سکه ---
func add_gold(amount: int) -> void:
	if amount <= 0:
		return
	gold += amount
	EventBus.gold_changed.emit(gold)

func spend_gold(amount: int) -> bool:
	if gold < amount:
		return false
	gold -= amount
	EventBus.gold_changed.emit(gold)
	return true

# --- موجودی ---
func add_item(res_path: String, count: int = 1) -> void:
	inventory[res_path] = item_count(res_path) + count
	EventBus.inventory_changed.emit()

func item_count(res_path: String) -> int:
	return int(inventory.get(res_path, 0))

# برداشتن یک عدد؛ خروجی ریسورس آیتم یا null
func take_item(res_path: String) -> ItemData:
	if item_count(res_path) <= 0:
		return null
	inventory[res_path] = item_count(res_path) - 1
	EventBus.inventory_changed.emit()
	return load(res_path) as ItemData

# --- کلیدها (قفل درها) ---
func add_key(res_path: String) -> void:
	if not known_keys.has(res_path):
		known_keys.append(res_path)

func has_key(res_path: String) -> bool:
	return known_keys.has(res_path)

# --- تجهیزات ---
func equip(item: EquipmentData) -> void:
	if item == null:
		return
	equipped[int(item.slot)] = item
	print("[PartyManager] Equipped: ", item.display_name)

func weapon_attack_bonus() -> int:
	var item := equipped.get(0) as EquipmentData
	if item == null:
		return 0
	return item.attack_bonus

func armor_defense_bonus() -> int:
	var item := equipped.get(1) as EquipmentData
	if item == null:
		return 0
	return item.defense_bonus

func has_weapon() -> bool:
	return equipped.has(0)

# --- پوسیدگی اتر ماندگار بین اتاق‌ها ---
func set_rot(combatant_id: String, rotted: bool) -> void:
	rot_flags[combatant_id] = rotted
	print("[PartyManager] Rot flag: ", combatant_id, " = ", str(rotted))

func has_rot(combatant_id: String) -> bool:
	return bool(rot_flags.get(combatant_id, false))

func clear_rot() -> void:
	rot_flags.clear()
	print("[PartyManager] All rot cleared.")

# --- اعضا (فاز ۱) ---
func add_member(member: CharacterData) -> void:
	if not party_members.has(member):
		party_members.append(member)
		print("[PartyManager] عضو اضافه شد: ", member.display_name)

func remove_member(member: CharacterData) -> void:
	party_members.erase(member)
	print("[PartyManager] عضو حذف شد: ", member.display_name)

func clear_party() -> void:
	party_members.clear()
