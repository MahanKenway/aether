# فایل: animated_decor.gd
# دکور متحرک جنریک: یک نوار فریم افقی را لوپ می‌کند.
# برای چرخ‌دنده، نوار نقاله، کوره و دود استفاده می‌شود.
class_name AnimatedDecor
extends AnimatedSprite2D

@export var sheet: Texture2D = null
@export var frame_count: int = 4
@export var frame_size: Vector2 = Vector2(64, 64)
@export var fps: float = 8.0

func _ready() -> void:
	if sheet == null:
		return
	sprite_frames = SpriteAnimBuilder.build_strip(sheet, frame_count, frame_size, fps)
	play("default")
