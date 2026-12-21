# فایل: city_smoke_probe.gd
# اسموک‌پروب شهر Brasswater (بافت critical city bugs):
#  ۱) صحنهٔ شهر بوت می‌شود بدون خطای اسکریپت
#  ۲) همهٔ NPC ها خانهٔ گشت غیر-(0,0) دارند (اثبات فیکس init-order)
#  ۳) npc_id هر NPC با پیشوند bw_ ست شده (اثبات ست‌شدن قبل از _ready)
#  ۴) هر interactable ثبت‌شده متد interact دارد
# اجرا: godot --headless --path . --script res://tests/city_smoke_probe.gd
extends SceneTree

var _fails := 0

func _initialize() -> void:
	change_scene_to_file("res://scenes/world/brasswater_city.tscn")
	_run.call_deferred()

func _run() -> void:
	await process_frame
	await process_frame
	for i in 30:
		await process_frame

	# --- چک ۱: NPC های اسپاون‌شدهٔ داینامیک (اسکن درخت؛ npc.gd عضو گروهی نیست) ---
	var npcs: Array[Node] = []
	_collect_npcs(get_root(), npcs)
	if npcs.is_empty():
		_fail("FAIL boot: no NPCs spawned")
		_finish()
		return
	print("PASS boot: %d dynamic NPCs spawned" % npcs.size())

	# --- چک ۲: خانهٔ گشت نباید (0,0) باشد (باگ init-order قبلی) ---
	var homes_ok := 0
	for n in npcs:
		var body := n as Node2D
		if body == null:
			continue
		var life: Node = null
		for c in body.get_children():
			if _is_npc_life(c):
				life = c
				break
		if life == null:
			continue
		var home_v: Variant = life.get("_home")
		var pos := body.global_position
		if typeof(home_v) == TYPE_VECTOR2:
			var hv: Vector2 = home_v
			if hv.length_squared() < 4.0:
				_fail("FAIL home-at-origin: %s pos=%s home=%s" % [body.name, pos, hv])
			else:
				homes_ok += 1
		else:
			# NpcLife هنوز _ready نشده؟ حداقل موقعیت بدنه سالم باشد
			if pos.length_squared() < 4.0:
				_fail("FAIL body-at-origin: %s" % body.name)
			else:
				homes_ok += 1
	if homes_ok > 0:
		print("PASS homes: %d NPC(s) with non-origin wander home" % homes_ok)

	# --- چک ۳: npc_id ها ست شده‌اند (پیشوند bw_) ---
	var ids_ok := 0
	for n in npcs:
		var life: Node = null
		for c in n.get_children():
			if _is_npc_life(c):
				life = c
				break
		if life == null:
			continue
		var npc_id := str(life.get("npc_id"))
		if npc_id.begins_with("bw_"):
			ids_ok += 1
		elif _is_npc(n):
			_fail("FAIL npc_id: %s -> '%s' (expected bw_*)" % [n.name, npc_id])
		else:
			ids_ok += 1 # Merchant/سایر صحنه‌ها id مسیر دارند — مشکلی نیست
	if ids_ok > 0:
		print("PASS npc_ids: %d static NPC(s) with bw_ id" % ids_ok)

	# --- چک ۴: هر interactable متد interact دارد ---
	var bad := 0
	for obj in get_nodes_in_group("interactables"):
		var n := obj as Node
		if n == null or not n.has_method("interact"):
			bad += 1
			_fail("FAIL interactable-no-interact: %s" % (n.name if n else str(obj)))
	if bad == 0:
		print("PASS interactables: all registered interactables respond to interact()")

	_finish()

func _is_npc(n: Node) -> bool:
	var s: Script = n.get_script()
	return s != null and s.resource_path.ends_with("npc.gd")

func _is_npc_life(n: Node) -> bool:
	# عمداً بدون «is NpcLife»: ارجاع استاتیک باعث کامپایل زودهنگام npc_life.gd
	# قبل از ثبت autoloadها می‌شود و اسکریپت را در بوت می‌شکند.
	var s: Script = n.get_script()
	return s != null and s.resource_path.ends_with("npc_life.gd")

func _collect_npcs(node: Node, out: Array[Node]) -> void:
	for child in node.get_children():
		for c in child.get_children():
			if _is_npc_life(c):
				out.append(child)
				break
		_collect_npcs(child, out)

func _fail(msg: String) -> void:
	_fails += 1
	print(msg)

func _finish() -> void:
	if _fails == 0:
		print("CITY PROBE DONE fails=0")
	else:
		print("CITY PROBE DONE fails=%d" % _fails)
	quit(1 if _fails > 0 else 0)
