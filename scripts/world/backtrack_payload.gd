# فایل: backtrack_payload.gd
# صندوق بازگشت (FR-004): فقط با Boost+Dash قابل دسترسی — الگوی Well Dweller P3/P4.
# در سکوی بلند گذاشته می‌شود؛ بدون Boost نمی‌توان به آن رسید.
extends Area2D

@export var item_data: Resource = null
@export var required_ability: String = "wisp_boost"

var _collected: bool = false

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, 28)
	shape.shape = rect
	add_child(shape)
	_paint()
	body_entered.connect(_on_body)

func _paint() -> void:
	var icon := Sprite2D.new()
	icon.texture = load("res://assets/game/tiles/pixel_dungeon/tiles/chest0.png")
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.scale = Vector2(2, 2)
	icon.position = Vector2(0, -10)
	add_child(icon)
	var label := Label.new()
	label.text = "Boost+Dash"
	label.add_theme_font_size_override("font_size", 9)
	label.add_theme_color_override("font_color", Color(0.6, 1.0, 0.95, 0.8))
	label.position = Vector2(-28, -32)
	add_child(label)

func _on_body(body: Node2D) -> void:
	if _collected:
		return
	if not body.is_in_group("leader"):
		return
	# فقط اگر Boost استفاده شده باشد (meta روی رهبر)
	if not bool(body.get_meta("used_wisp_boost", false)):
		return
	_collected = true
	if item_data != null:
		var pickup := preload("res://scenes/world/pickup.tscn").instantiate()
		pickup.item_data = item_data
		pickup.global_position = global_position
		get_parent().add_child(pickup)
	ToastManager.show_message("Backtrack treasure!", "success")
	AudioManager.play_synth("pickup")
	queue_free()
