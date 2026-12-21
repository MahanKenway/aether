# فایل: interactable.gd
# یک شیء تعامل‌پذیر در دنیا.
# وقتی بازیکن نزدیک است و دکمه تعامل را بزند، از طریق EventBus سیگنال interacted می‌فرستد.
class_name Interactable
extends Area2D

@export var interaction_label: String = "Interact"
# هدیه یک‌بارمصرف صندوق (اختیاری)
@export var gift: ItemData = null
@export var gift_count: int = 1

const PickupScene := preload("res://scenes/world/pickup.tscn")

signal interacted_with(interactable: Node)

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	# از گروه استفاده می‌کنیم تا وابستگی چرخه‌ای به PlayerController نداشته باشیم
	if body.is_in_group("player"):
		EventBus.interaction_available.emit(true)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		EventBus.interaction_available.emit(false)

# فراخوانی تعامل
func interact() -> void:
	interacted_with.emit(self)
	EventBus.interacted.emit(self)
	print("[Interactable] Interacted with: ", interaction_label)
	if gift != null and gift_count > 0:
		var drops := gift_count
		gift_count = 0
		for i in drops:
			var pickup := PickupScene.instantiate() as Node2D
			pickup.set("item_data", gift)
			get_parent().add_child(pickup)
			pickup.global_position = global_position + Vector2(-24 + i * 24, 24)
		print("[Interactable] Gift spawned: ", gift.display_name)
