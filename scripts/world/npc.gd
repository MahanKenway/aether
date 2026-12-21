# فایل: npc.gd
# شخصیت غیرقابل بازی: با تعامل (Enter) دیالوگ باز می‌کند.
class_name Npc
extends Area2D

@export var speaker_name: String = "Stranger"
@export var lines: Array[String] = ["..."]
@export var npc_texture: Texture2D = null
@export var tint: Color = Color(1, 1, 1)
# حالت فریم: rep24 پیش‌فرض؛ serial32/strip16/strip18/sheet40 برای ست‌های دیگر
@export var frame_mode: String = "rep24"
# مقیاس نمایش (برای شیت‌های درشت مثل barman ‏۴۸×۶۴)
@export var visual_scale: float = 3.0
# تنفس: سرعت و عمق متفاوت برای هر NPC + فاز تصادفی شروع
@export var breath_rate: float = 1.6
@export var breath_depth: float = 0.03
# پرسه‌زدن: شعاع گشت (۰ = ثابت)، سرعت، مکث بین قدم‌ها
@export var wander_radius: float = 0.0
@export var wander_speed: float = 36.0
@export var wander_wait: float = 2.5
# پرتره دیالوگ (خالی = بدون پرتره)
@export var portrait: Texture2D = null
# هدیه یک‌بارمصرف اولین گفتگو (الگوی پاداش quest-giver)
@export var gift: ItemData = null
@export var life_enabled: bool = false
@export var npc_id: String = ""
@export var stage_lines: Dictionary = {}
@export var greeting_lines: Dictionary = {}

const PickupScene := preload("res://scenes/world/pickup.tscn")

func _ready() -> void:
	AetherWorld.register_interactable(self)
	collision_layer = 2
	collision_mask = 0
	modulate = tint
	var vis := get_node_or_null("Visual") as AnimatedSprite2D
	if vis != null and npc_texture != null:
		vis.sprite_frames = SpriteAnimBuilder.build_npc(npc_texture, frame_mode)
		vis.scale = Vector2(visual_scale, visual_scale)
		vis.play("idle")
	# سایهٔ نرمِ مشترک زیر پا — اندازه از شکلِ برخورد درمی‌آید (GroundShadow)
	GroundShadow.attach(self)
	# رفتار طبیعی در یک فایل مشترک (نفس، پلاک، گشت)؛ منطق عین قبل است
	var life := NpcLife.new()
	life.target_visual = vis if npc_texture != null else null
	life.nameplate = get_node_or_null("NameLabel") as Label
	life.plate_width = 96.0
	life.breath_rate = breath_rate
	life.breath_depth = breath_depth
	life.wander_radius = wander_radius
	life.wander_speed = wander_speed
	life.wander_wait = wander_wait
	life.life_enabled = life_enabled or AetherWorld.npc_life_enabled
	life.npc_id = npc_id if not npc_id.is_empty() else str(get_path())
	life.greeting_lines = greeting_lines
	life.flat_greetings = lines
	add_child(life)

# از طریق raycast تعامل بازیکن صدا زده می‌شود (مثل Interactable)
func interact() -> void:
	var panel := get_tree().get_first_node_in_group("dialogue_panel") as DialoguePanel
	if panel == null:
		return
	EventBus.interacted.emit(self)
	print("[Npc] Talking to: ", speaker_name)
	# --- AI Brain v1: دیالوگ داستانی مرحله‌ای (opt-in) بر خطوط ثابت صحنه می‌چربد ---
	var dialogue_lines := lines
	if AetherWorld.npc_dialogues_enabled:
		var story := NpcDialogues.story_lines(speaker_name)
		if not story.is_empty():
			dialogue_lines = story
	elif life_enabled or AetherWorld.npc_life_enabled:
		dialogue_lines = AetherWorld.Rules.stage_lines(stage_lines, GameManager.quest_stage, lines)
	panel.open(speaker_name, dialogue_lines, portrait)
	if gift != null:
		var present := gift
		gift = null
		var pickup := PickupScene.instantiate() as Node2D
		pickup.set("item_data", present)
		get_parent().add_child(pickup)
		pickup.global_position = global_position + Vector2(0, 28)
		print("[Npc] Gift given: ", present.display_name)
		# A pickup was spawned, not added to inventory. Keep the message truthful.
		ToastManager.show_message(speaker_name + " left " + present.display_name + " nearby.")
