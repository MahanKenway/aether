# فایل: exit_door.gd
# در خروج بین اتاق‌ها: با ورود رهبر، با fade به صحنه مقصد و نقطه ورود مشخص می‌رود.
class_name ExitDoor
extends Area2D

@export var target_scene: String = "res://scenes/world/test_room_2.tscn"
@export var target_spawn: String = ""
@export var door_name: String = "Gate"
# اگر true باشد به صحنه‌ای که از آن آمده‌ایم برمی‌گردیم (لوپ پورتال را می‌شکند)
@export var return_to_last: bool = false
# کلید لازم (خالی یعنی باز)
@export var requires_key: ItemData = null

var _used: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if _used:
		return
	if not body.is_in_group("leader"):
		return
	# کلید یا از مخزن کلیدها یا از موجودی (سیوهای قدیمی) قبول است
	if requires_key != null and not PartyManager.has_key(requires_key.resource_path) and PartyManager.item_count(requires_key.resource_path) <= 0:
		print("[Door] Locked. Find the key: ", requires_key.display_name)
		ToastManager.show_message("Locked! Find the " + requires_key.display_name + ".", "warning")
		return
	var dest := target_scene
	if return_to_last and not SceneManager.last_scene_path.is_empty():
		dest = SceneManager.last_scene_path
	# جلوگیری از لوپ: اگر مقصد همین صحنه است، هیچ
	if dest == get_tree().current_scene.scene_file_path:
		return
	_used = true
	AudioManager.play_synth("door")
	print("[Door] Entering: ", door_name, " -> ", dest)
	SceneManager.change_scene(dest, target_spawn)
