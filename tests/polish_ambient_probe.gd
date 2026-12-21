# پروب ماندگارِ صیقلِ محیطی (سایهٔ پای بازیگرها + تکونِ ملایمِ اشیا) — همه از مسیرِ واقعیِ بازی:
#   ۱) بازیکن/همراه سایهٔ نرم دارند: زیرِ Visual، روی زمین، و به‌اندازه‌ی ردِ پای خودِ بدن
#   ۲) هندسهٔ سایه از شکلِ برخورد درمی‌آید (چکِ عددی، نه چشمی)
#   ۳) سایه نرم است: گوشهٔ بافت شفاف و مرکز مات (یعنی بیضیِ رادیالی، نه ColorRectِ سخت‌لبه)
#   ۴) سایهٔ سخت‌لبهٔ قدیمی (ColorRect) دیگر هیچ‌جا نیست
#   ۵) NPC و آیتمی که در زمان اجرا ساخته می‌شوند هم سایه می‌گیرند (نودِ نو = سایهٔ نو)
#   ۶) هیچ بازیگری دو سایه نمی‌گیرد (attach idempotent است)
#   ۷) درخت/تختهٔ برچسب‌خورده «Sway» دارد و حولِ پایه تکان می‌خورد — خودِ پایه میخکوب می‌ماند
#   ۸) دوبار آماده‌سازیِ دکور، نودِ اضافه نمی‌سازد
#   ۹) خاموش/روشن کردن سایه و تکون کار می‌کند و حالتِ اصلی برمی‌گردد
# اجرا: godot --headless --path . --script res://tests/polish_ambient_probe.gd
# نکته: ارجاع استاتیک به autoload/class_name در --script ممنوع — همه از مسیر/نود حل می‌شود.
extends SceneTree

const CITY := "res://scenes/world/city.tscn"
const NPC_SCENE := "res://scenes/world/npc.tscn"
const PICKUP_SCENE := "res://scenes/world/pickup.tscn"
const NPC_TEX := "res://assets/game/chars/npc_man.png"
const SHADOW_SCRIPT := "ground_shadow.gd"
const SWAY_SCRIPT := "ambient_sway.gd"
const TEX_SIZE := 64.0
const FOOT_INSET := 4.0
const WIDTH_RATIO := 0.95
const ALPHA := 0.30
const SWAY_TAGGED := 6          # ۴ درخت + ۲ تختة راهنما در city.tscn
const SWAY_MAX_RAD := 0.07      # سقفِ دامنه: ۲٫۲° × ۱٫۲۵ (پراکندگیِ هش) × ۱٫۲۸ (موج دوم)

var _fails := 0

func _initialize() -> void:
	change_scene_to_file(CITY)
	_run.call_deferred()

func _run() -> void:
	await process_frame
	await process_frame
	var player := get_first_node_in_group("player") as Node2D
	if player == null:
		_finish("FAIL boot: no player in city")
		return

	# --- ۱+۲+۳) سایهٔ بازیکن (خودِ PlayerController در _ready صدایش می‌زند) ---
	var shadow := await _wait_for_child(player, "Shadow", 20)
	_check(shadow != null, "player has a Shadow node right after boot")
	if shadow == null:
		_finish("FAIL: no player shadow")
		return
	_check(_is_script(shadow, SHADOW_SCRIPT), "player shadow is the shared component (%s)" % _script_name(shadow))
	_check(shadow is Sprite2D and (shadow as Sprite2D).texture != null, "shadow has a texture")
	_check(shadow.z_index < 0 and shadow.z_index < (player.get_node("Visual") as CanvasItem).z_index,
		"shadow draws below the Visual (z=%d)" % shadow.z_index)
	_check(player.get_child(0) == shadow, "shadow is the first child (drawn behind nameplate/visual)")
	var rect := _collision_rect(player)
	_check(absf((shadow as Node2D).position.y - (rect.end.y - FOOT_INSET)) <= 0.05,
		"shadow sits at the feet: y=%.1f (collision bottom %.1f - inset)" % [(shadow as Node2D).position.y, rect.end.y])
	var width := (shadow as Node2D).scale.x * TEX_SIZE
	_check(absf(width - clampf(rect.size.x * WIDTH_RATIO, 8.0, 26.0)) <= 0.05,
		"shadow width follows the footprint: %.1fpx for a %.0fpx body" % [width, rect.size.x])
	var img := (shadow as Sprite2D).texture.get_image()
	_check(img.get_pixel(0, 0).a <= 0.01 and img.get_pixel(int(TEX_SIZE / 2.0), int(TEX_SIZE / 2.0)).a >= 0.9,
		"shadow is soft, not a hard rect (corner a=%.2f center a=%.2f)" % [img.get_pixel(0, 0).a, img.get_pixel(int(TEX_SIZE / 2.0), int(TEX_SIZE / 2.0)).a])
	_check(absf((shadow as CanvasItem).modulate.a - ALPHA) <= 0.09,
		"shadow opacity is subtle (a=%.2f)" % (shadow as CanvasItem).modulate.a)
	_check(get_nodes_in_group("ground_shadows").size() >= 2,
		"shadows are enumerable via the ground_shadows group (%d)" % get_nodes_in_group("ground_shadows").size())
	var owners := PackedStringArray()
	for node in get_nodes_in_group("ground_shadows"):
		var body := (node as Node2D).get_parent()
		owners.append("%s/%s" % [_script_name(body), body.name])
	print("[Polish] shadow owners: ", ", ".join(owners))

	# --- همراه: همان مسیر ---
	var wisp := get_first_node_in_group("companions") as Node2D
	var wisp_shadow := await _wait_for_child(wisp, "Shadow", 20)
	_check(wisp_shadow != null and _is_script(wisp_shadow, SHADOW_SCRIPT), "companion wisp has a shadow too")

	# --- ۴) سایهٔ سخت‌لبهٔ قدیمی هیچ‌جا نمانده ---
	var hard := 0
	for node in _all_children(current_scene):
		if node.name == "Shadow" and node is Control:
			hard += 1
	_check(hard == 0, "no hard-edged ColorRect shadow left in the city (%d)" % hard)

	# --- ۵+۶) NPC و آیتمِ ساخته‌شده در زمان اجرا: سایهٔ نو، فقط یکی ---
	var npc := _spawn_npc()
	var npc_shadow := await _wait_for_child(npc, "Shadow", 20)
	_check(npc_shadow != null and _is_script(npc_shadow, SHADOW_SCRIPT), "an NPC spawned at runtime gets a shadow")
	_check(_count_named(npc, "Shadow") == 1 and _count_named(npc, "Shadow2") == 0,
		"the fresh NPC has exactly one shadow (%d)" % _count_named(npc, "Shadow"))
	var item := _spawn_pickup()
	var item_shadow := await _wait_for_child(item, "Shadow", 20)
	_check(item_shadow != null and _is_script(item_shadow, SHADOW_SCRIPT), "a pickup spawned at runtime gets a shadow")
	_check(item_shadow != null and (item_shadow as CanvasItem).modulate.a <= ALPHA + 0.01, "pickup shadow stays subtle")
	var shadows_before := _count_named(current_scene, "Shadow")

	# --- ۷) تکونِ درخت‌ها حولِ پایه ---
	var swayed := get_nodes_in_group("ambient_sway")
	_check(swayed.size() == SWAY_TAGGED, "tagged props sway: %d of %d" % [swayed.size(), SWAY_TAGGED])
	var tree := current_scene.find_child("Tree1", true, false) as Node2D
	if tree == null:
		_finish("FAIL: Tree1 missing")
		return
	var sway := tree.get_node_or_null("Sway")
	_check(sway != null and _is_script(sway, SWAY_SCRIPT), "tree has the shared sway component (%s)" % _script_name(sway))
	if sway == null:
		_finish("FAIL: no sway on Tree1")
		return
	var base_pos: Vector2 = sway.get("_base_pos")
	var base_rot: float = sway.get("_base_rot")
	var anchor: Vector2 = sway.get("_pivot")
	var pivot_offset := anchor - base_pos   # (۰, +پایه): فاصلهٔ محور از مرکز اسپرایت
	_check(pivot_offset.y > 4.0 and absf(pivot_offset.x) <= 0.01,
		"sway pivot is the prop's base, straight below centre (offset=%s)" % pivot_offset)
	var max_rot := 0.0
	var max_foot := 0.0
	var max_centre := 0.0
	for i in 90:
		await process_frame
		max_rot = maxf(max_rot, absf(tree.rotation - base_rot))
		# پای درخت = نقطه‌ای که باید میخکوب بماند (مرکز به‌قدرِ قوسِ کوچک جابه‌جا می‌شود)
		max_foot = maxf(max_foot, (tree.position + pivot_offset.rotated(tree.rotation)).distance_to(anchor))
		max_centre = maxf(max_centre, tree.position.distance_to(base_pos))
	_check(max_rot > 0.0015, "tree actually moves (max %.3f° over 1.5s)" % rad_to_deg(max_rot))
	_check(max_rot <= SWAY_MAX_RAD, "sway stays gentle (max %.3f° <= %.1f°)" % [rad_to_deg(max_rot), rad_to_deg(SWAY_MAX_RAD)])
	_check(max_foot <= 0.05, "tree foot stays planted while it sways (foot drift %.3fpx)" % max_foot)
	_check(max_centre <= 1.6, "only the sprite centre travels a small arc (max %.2fpx)" % max_centre)

	# --- ۸) دوبار آماده‌سازی دکور = همان تعداد نود ---
	current_scene.call("_dress_props")
	current_scene.call("_dress_props")
	_check(_count_named(current_scene, "Sway") == SWAY_TAGGED and _count_named(current_scene, "Sway2") == 0,
		"dressing twice adds nothing (%d sway nodes)" % _count_named(current_scene, "Sway"))
	_check(_count_named(current_scene, "Shadow") == shadows_before, "dressing twice adds no shadow")

	# --- ۹) خاموش/روشن ---
	(sway as Node).call("set_enabled", false)
	_check(absf(tree.rotation - base_rot) <= 0.0001 and tree.position.distance_to(base_pos) <= 0.0001,
		"sway off restores the original transform")
	(shadow as Node).call("set_enabled", false)
	_check(not (shadow as CanvasItem).visible, "shadow off hides it")
	(shadow as Node).call("set_enabled", true)
	(sway as Node).call("set_enabled", true)
	_check((shadow as CanvasItem).visible and get_nodes_in_group("ground_shadows").size() >= 2, "both switches come back on")
	print("[Polish] summary player_shadow=%.1fpx y=%.1f wisp=%.1fpx tree_max=%.3fdeg foot=%.3fpx centre=%.2fpx shadows=%d sways=%d" % [
		width, (shadow as Node2D).position.y, (wisp_shadow as Node2D).scale.x * TEX_SIZE,
		rad_to_deg(max_rot), max_foot, max_centre,
		_count_named(current_scene, "Shadow"), _count_named(current_scene, "Sway")])
	_finish("DONE fails=%d" % _fails)

# ---------------------------------------------------------------- هلپرها
func _spawn_npc() -> Node2D:
	var packed := load(NPC_SCENE) as PackedScene
	var npc := packed.instantiate() as Node2D
	npc.set("speaker_name", "PolishProbe")
	npc.set("npc_texture", load(NPC_TEX))
	npc.global_position = Vector2(-500, 260)
	current_scene.add_child(npc)
	return npc

func _spawn_pickup() -> Node2D:
	var packed := load(PICKUP_SCENE) as PackedScene
	var item := packed.instantiate() as Node2D
	item.global_position = Vector2(-460, 260)
	current_scene.add_child(item)
	return item

func _wait_for_child(parent: Node, child_name: String, frames: int) -> Node:
	if parent == null:
		return null
	for i in frames:
		var found := parent.get_node_or_null(child_name)
		if found != null:
			return found
		await process_frame
	return parent.get_node_or_null(child_name)

func _all_children(root_node: Node) -> Array:
	if root_node == null:
		return []
	return root_node.find_children("*", "", true, false)

func _count_named(root_node: Node, wanted: String) -> int:
	var total := 0
	for node in _all_children(root_node):
		if node.name == wanted:
			total += 1
	return total

func _collision_rect(body: Node2D) -> Rect2:
	var shape := body.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape == null or not (shape.shape is RectangleShape2D):
		return Rect2()
	var size: Vector2 = (shape.shape as RectangleShape2D).size
	return Rect2(shape.position - size * 0.5, size)

func _is_script(node: Node, file_name: String) -> bool:
	if node == null:
		return false
	var script: Script = node.get_script()
	return script != null and String((script as Resource).resource_path).ends_with(file_name)

func _script_name(node: Node) -> String:
	if node == null:
		return "<null>"
	var script: Script = node.get_script()
	return "<none>" if script == null else String((script as Resource).resource_path).get_file()

func _check(cond: bool, label: String) -> void:
	if not cond:
		_fails += 1
	print("[Polish] ", "ok   " if cond else "FAIL ", label)

func _finish(msg: String) -> void:
	print("[Polish] PROBE ", msg)
	quit(0 if _fails == 0 else 1)
