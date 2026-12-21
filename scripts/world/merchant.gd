# فایل: merchant.gd
# فروشنده ساده: خرید معجون و شمشیر با سکه، با همان الگوی پنل نقطه امن.
class_name Merchant
extends Area2D

const PotionPath := "res://data/item_potion.tres"
const SwordPath := "res://data/equipment_sword.tres"
const ClawsPath := "res://data/equipment_claws.tres"
const POTION_PRICE: int = 20
const SWORD_PRICE: int = 100
const CLAWS_PRICE: int = 120

# موجودی فروشگاه (برای فروشنده‌های مختلف شهر)
@export var sells_potion: bool = true
@export var sells_sword: bool = true
@export var sells_claws: bool = true
# بافت فروشنده (ست حیوانی ۴۰px)؛ اگر خالی بود همان npc_man قدیمی
@export var merchant_texture: Texture2D = null
@export var frame_mode: String = "rep24"
@export var life_enabled: bool = false
@export var npc_id: String = ""
@export var greeting_lines: Dictionary = {}

func _ready() -> void:
	AetherWorld.register_interactable(self)
	collision_layer = 2
	collision_mask = 0
	var visual := get_node_or_null("Visual") as AnimatedSprite2D
	if visual != null:
		if merchant_texture != null:
			visual.sprite_frames = SpriteAnimBuilder.build_npc(merchant_texture, frame_mode)
		else:
			visual.sprite_frames = SpriteAnimBuilder.build_serial_idle(preload("res://assets/game/chars/npc_man.png"))
		visual.play("idle")
	# سایهٔ نرمِ مشترک زیر پا — فروشنده هم تا حالا سایه نداشت (GroundShadow)
	GroundShadow.attach(self)
	# رفتار طبیعی در یک فایل مشترک (نفس، پلاک)؛ ضرایب عین قبل (۰٫۹۹/۱٫۰۳)
	var life := NpcLife.new()
	life.target_visual = visual
	life.nameplate = get_node_or_null("NameLabel") as Label
	life.plate_width = 128.0
	life.breath_rate = 1.6
	life.breath_depth = 0.025
	life.life_enabled = life_enabled or AetherWorld.npc_life_enabled
	life.npc_id = npc_id if not npc_id.is_empty() else str(get_path())
	life.is_merchant = true
	life.greeting_lines = greeting_lines
	life.flat_greetings = ["Welcome. Take a look around."]
	add_child(life)
	$ShopPanel.visible = false
	$ShopPanel.process_mode = Node.PROCESS_MODE_ALWAYS
	$ShopPanel/Panel/BuyPotionButton.pressed.connect(_on_buy_potion)
	$ShopPanel/Panel/BuySwordButton.pressed.connect(_on_buy_equipment.bind(SwordPath, SWORD_PRICE))
	$ShopPanel/Panel/BuyClawsButton.pressed.connect(_on_buy_equipment.bind(ClawsPath, CLAWS_PRICE))
	$ShopPanel/Panel/ShopLeaveButton.pressed.connect(close_panel)

func interact() -> void:
	_refresh_gold()
	_refresh_weapon_buttons()
	($ShopPanel/Panel/BuyPotionButton as Button).visible = sells_potion
	($ShopPanel/Panel/BuySwordButton as Button).visible = sells_sword
	($ShopPanel/Panel/BuyClawsButton as Button).visible = sells_claws
	$ShopPanel.visible = true
	GameManager.request_pause("shop")
	GameManager.change_state(GameManager.GameState.DIALOGUE)
	EventBus.interacted.emit(self)
	print("[Merchant] Welcome!")

func _refresh_gold() -> void:
	($ShopPanel/Panel/ShopGoldLabel as Label).text = "Gold: %d" % PartyManager.gold

func _on_buy_potion() -> void:
	if not PartyManager.spend_gold(POTION_PRICE):
		ToastManager.show_message("Not enough gold!", "warning")
		print("[Merchant] Not enough gold!")
		return
	PartyManager.add_item(PotionPath, 1)
	print("[Merchant] Bought a Potion.")
	ToastManager.show_message("Bought a Potion.", "success")
	_refresh_gold()

func _on_buy_equipment(item_path: String, price: int) -> void:
	if PartyManager.owned_equipment.has(item_path):
		ToastManager.show_message("You already own this equipment.")
		print("[Merchant] Already owned.")
		return
	if not PartyManager.spend_gold(price):
		ToastManager.show_message("Not enough gold!", "warning")
		print("[Merchant] Not enough gold!")
		return
	var item := load(item_path) as EquipmentData
	PartyManager.owned_equipment.append(item_path)
	PartyManager.equip(item)
	print("[Merchant] Bought and equipped: ", item.display_name)
	ToastManager.show_message("Bought and equipped: " + item.display_name + ".", "success")
	_refresh_gold()
	_refresh_weapon_buttons()

func _refresh_weapon_buttons() -> void:
	($ShopPanel/Panel/BuySwordButton as Button).text = "Sword: OWNED" if PartyManager.owned_equipment.has(SwordPath) else "Steel Sword (100g)"
	($ShopPanel/Panel/BuyClawsButton as Button).text = "Claws: OWNED" if PartyManager.owned_equipment.has(ClawsPath) else "Raptor Claws (120g)"

func close_panel() -> void:
	$ShopPanel.visible = false
	GameManager.release_pause("shop")
	GameManager.change_state(GameManager.GameState.EXPLORATION)
