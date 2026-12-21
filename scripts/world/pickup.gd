# فایل: pickup.gd
# آیتم قابل جمع‌آوری داخل مرحله (قلب جان، سلول فشار، خرده رزونانس).
# به سمت رهبر کشیده می‌شود و با تماس اثرش اعمال می‌شود.
class_name Pickup
extends Node2D

@export var item_data: ItemData
## اگر ست باشد، جمع‌کردنش یک مهارت را آزاد می‌کند (گیت‌های مهارتی — فاز ۵)
@export var grant_skill: Resource

# ثابت بودن در سطح: بدون منقضی‌شدن — pickup مرگ، بعد از ریسپاون باید همان‌جا باشد
var life_timer: float = 0.0
var bob_phase: float = 0.0
var bob_base_y: float = 0.0

const MAGNET_RANGE: float = 90.0
const COLLECT_RANGE: float = 24.0
const FLY_SPEED: float = 260.0

func _ready() -> void:
	add_to_group("pickups")
	GroundShadow.attach(self)  # سایهٔ زمین زیر آیتمِ شناور
	bob_phase = randf() * TAU
	bob_base_y = position.y
	_paint_by_kind()

func _physics_process(delta: float) -> void:
	if life_timer > 0.0:
		life_timer -= delta
		if life_timer <= 0.0:
			queue_free()
			return
	bob_phase += delta * 4.0
	var visual := get_node_or_null("Visual") as Node2D
	if visual != null:
		visual.position.y = sin(bob_phase) * 3.0
	var leader := get_tree().get_first_node_in_group("leader") as Node2D
	if leader == null or item_data == null:
		return
	var dist := global_position.distance_to(leader.global_position)
	if dist <= COLLECT_RANGE:
		_collect(leader)
	elif dist <= MAGNET_RANGE:
		global_position = global_position.move_toward(leader.global_position, FLY_SPEED * delta)

func _collect(leader: Node2D) -> void:
	AudioManager.play_sfx("res://audio/sfx/pickup.ogg")
	_spawn_collect_fx(leader)
	if grant_skill != null:
		SkillLoadout.unlock(grant_skill)
		AudioManager.play_synth("pickup")
		print("[Pickup] Skill unlocked: ", str(grant_skill.get("id")))
		queue_free()
		return
	if not leader.has_method("get_runtime"):
		_apply_fallback(leader)
		return
	var runtime: CombatantRuntimeState = leader.call("get_runtime")
	if runtime == null:
		return
	match item_data.pickup_kind:
		ItemData.PickupKind.HEALTH:
			runtime.current_hp = mini(runtime.max_hp, runtime.current_hp + item_data.pickup_amount)
			print("[Pickup] Healed +", item_data.pickup_amount)
		ItemData.PickupKind.PRESSURE:
			runtime.add_pressure(item_data.pickup_amount)
			EventBus.pressure_changed.emit(runtime.combatant_id, runtime.current_pressure, runtime.max_pressure)
			print("[Pickup] Pressure +", item_data.pickup_amount)
		ItemData.PickupKind.RESONANCE:
			if runtime.resonance != null:
				runtime.resonance.add(item_data.pickup_amount)
				EventBus.resonance_changed.emit(runtime.resonance.value, runtime.resonance.max_value)
			print("[Pickup] Resonance +", item_data.pickup_amount)
		ItemData.PickupKind.COIN:
			PartyManager.add_gold(item_data.pickup_amount)
			AudioManager.play_synth("coin")
			print("[Pickup] Gold +", item_data.pickup_amount)
		ItemData.PickupKind.KEY:
			# کلید در مخزن خودش ثبت می‌شود، نه موجودی مصرفی
			PartyManager.add_key(item_data.resource_path)
			AudioManager.play_synth("pickup")
			print("[Pickup] Got key: ", item_data.display_name)
	queue_free()

# اگر رهبر runtime نداشت، فقط پیام می‌دهیم و حذف می‌کنیم
# افکت جمع‌آوری: سکه و قلب از شیت‌های pixelfx، هم‌اندازه قدِ جمع‌کننده
func _spawn_collect_fx(leader: Node2D) -> void:
	if item_data == null:
		return
	var effect := ""
	match item_data.pickup_kind:
		ItemData.PickupKind.COIN:
			effect = "coin-spin"
		ItemData.PickupKind.HEALTH:
			effect = "heart-pickup"
	if effect.is_empty():
		return
	PixelFx.spawn_on(leader, effect, {"mult": 1.6})

func _apply_fallback(_leader: Node2D) -> void:
	print("[Pickup] Collected: ", item_data.display_name)
	queue_free()

# نگاشت نوع به ناحیه شیت کنی (معجون‌ها)؛ رزونانس همان سبز با ته‌مایه فیروزه‌ای اتر
const KenneySheet := preload("res://assets/game/tiles/kenney_dungeon.png")

func _paint_by_kind() -> void:
	var visual := get_node_or_null("Visual") as Sprite2D
	if visual == null or item_data == null:
		return
	visual.texture = KenneySheet
	visual.region_enabled = true
	visual.modulate = Color(1, 1, 1)
	match item_data.pickup_kind:
		ItemData.PickupKind.HEALTH:
			visual.region_rect = Rect2(112, 144, 16, 16)
		ItemData.PickupKind.PRESSURE:
			visual.region_rect = Rect2(128, 144, 16, 16)
		ItemData.PickupKind.RESONANCE:
			visual.region_rect = Rect2(96, 144, 16, 16)
			visual.modulate = Color(0.5, 1.0, 1.0)
		ItemData.PickupKind.COIN:
			visual.region_rect = Rect2(160, 160, 16, 16)
		ItemData.PickupKind.KEY:
			visual.region_rect = Rect2(128, 160, 16, 16)
			visual.modulate = Color(1.0, 0.9, 0.4)
