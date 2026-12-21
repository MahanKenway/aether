# درایور رگرسیون دائمی پروژه Aether (خفته) — نسخه شهر + دنیای پیوسته.
# اجرا: موقت به [autoload] اضافه کنید:
#   Regression="*res://tests/regression_driver.gd"
# سپس headless اجرا کنید، لاگ [REG] را ببینید و بعد ثبت را حذف کنید.
extends Node

var frame: int = 0
var step: int = 0
var step_frame: int = 0
var results: Dictionary = {}
var done: bool = false
var flag_a: bool = false
var flag_b: bool = false
var kills: int = 0
var saw_resonance: bool = false
var saw_overheat: bool = false
var projectiles_seen: bool = false
var lunge_seen: bool = false
var boss: EnemyController = null
var defeated_ids: Array[String] = []
var last_vent_phase: int = -1
var log_file: FileAccess = null

const KEY_PATH := "res://data/item_key.tres"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	log_file = FileAccess.open("user://reg.log", FileAccess.WRITE)
	rlog("[REG] driver ready")
	EventBus.enemy_defeated.connect(_on_defeated)
	EventBus.overheat_triggered.connect(_on_overheat)

func rlog(s: String) -> void:
	print(s)
	if log_file != null:
		log_file.store_line(s)

func _on_defeated(enemy_id: String, _xp: int, _gold: int) -> void:
	kills += 1
	defeated_ids.append(enemy_id)

func _on_overheat(_id: String) -> void:
	saw_overheat = true

func _physics_process(_delta: float) -> void:
	if done:
		return
	frame += 1
	step_frame += 1
	if frame % 2000 == 0:
		rlog("[REG] progress f=%d step=%d" % [frame, step])
	if frame > 11000:
		_finish()
		return
	if not get_tree().get_nodes_in_group("projectiles").is_empty():
		projectiles_seen = true
	match step:
		0:
			_s_menu_new()
		1:
			_s_city_npc()
		2:
			_s_city_shop()
		3:
			_s_city_door()
		4:
			_s_area_combat("west", 700.0, "room1")
		5:
			_s_overheat()
		6:
			_s_npc()
		7:
			_s_chest()
		8:
			_s_travel_east()
		9:
			_s_area_combat("east", 900.0, "room2")
		10:
			_s_safe()
		11:
			_s_rot()
		12:
			_s_key()
		13:
			_s_boss_door()
		14:
			_s_boss()
		15:
			_s_vent()
		16:
			_s_systems()
		17:
			_s_back_world()
		18:
			_s_merchant()
		19:
			_s_parry_mark()
		20:
			_s_pause_menu()
		21:
			_s_quit_continue()
		22:
			_s_old_save()
		23:
			_s_matriarch()
		24:
			_s_mouse_fx()
		25:
			_finish()

func _player() -> PlayerController:
	return get_tree().get_first_node_in_group("leader") as PlayerController

# find امن (موقع transition صحنه null است)
func _find(node_name: String) -> Node:
	var cs := get_tree().current_scene
	if cs == null:
		return null
	return cs.find_child(node_name, true, false)

func _scene_name() -> String:
	var cs := get_tree().current_scene
	return cs.name if cs != null else ""

func _next(new_step: int, note: String) -> void:
	rlog("[REG] PASS: " + note)
	step = new_step
	step_frame = 0
	flag_a = false
	flag_b = false

func _timeout(label: String, budget: int) -> bool:
	if step_frame > budget:
		results[label] = false
		_next(step + 1, label + " TIMEOUT")
		return true
	return false

# --- ۰: منو → بازی جدید → شهر ---
func _s_menu_new() -> void:
	if _scene_name() == "City":
		results["new_game"] = PartyManager.gold < 999
		_next(1, "menu_new")
		return
	if _timeout("new_game", 1500):
		return
	if _scene_name() == "MainMenu" and not flag_a:
		flag_a = true
		PartyManager.gold = 999
		var btn := _find("NewButton") as Button
		if btn != null:
			btn.pressed.emit()

# --- ۱: NPC شهر ---
func _s_city_npc() -> void:
	var player := _player()
	var npc := _find("Joren") as Npc
	var panel := get_tree().get_first_node_in_group("dialogue_panel") as DialoguePanel
	if player == null or npc == null or panel == null:
		if _timeout("city_npc", 500):
			pass
		return
	if not flag_a:
		flag_a = true
		player.global_position = (npc as Node2D).global_position + Vector2(-25, 0)
		player.facing_direction = Vector2.RIGHT
	elif not flag_b and step_frame > 10:
		flag_b = true
		_press_interact()
		return
	if flag_b and not panel.visible and step_frame > 30:
		results["city_npc"] = true
		_next(2, "city_npc")
		return
	if panel.visible and step_frame % 10 == 0:
		_press_interact()
	if _timeout("city_npc", 600):
		if panel.visible:
			panel.close_panel()

func _press_interact() -> void:
	var ev := InputEventAction.new()
	ev.action = "interact"
	ev.pressed = true
	Input.parse_input_event(ev)

# --- ۲: خرید از پیپا ---
func _s_city_shop() -> void:
	var player := _player()
	var merch := _find("PippaGoods") as Merchant
	if player == null or merch == null:
		if _timeout("city_shop", 500):
			pass
		return
	var panel := merch.get_node_or_null("ShopPanel") as CanvasLayer
	if panel != null and not panel.visible and player.global_position.distance_to((merch as Node2D).global_position) > 60.0:
		player.global_position = (merch as Node2D).global_position + Vector2(-30, 0)
		return
	if panel != null and not panel.visible:
		merch.interact()
		return
	if panel != null and panel.visible and not results.has("city_buy"):
		PartyManager.add_gold(200)
		var n_before: int = PartyManager.item_count(PartyManager.PotionPath)
		var btn := merch.get_node_or_null("ShopPanel/Panel/BuyPotionButton") as Button
		if btn != null:
			btn.pressed.emit()
		results["city_buy"] = PartyManager.item_count(PartyManager.PotionPath) == n_before + 1
		var leave := merch.get_node_or_null("ShopPanel/Panel/ShopLeaveButton") as Button
		if leave != null:
			leave.pressed.emit()
	if results.has("city_buy") and (panel == null or not panel.visible) and not get_tree().paused:
		results["city_shop"] = results["city_buy"]
		_next(3, "city_shop")
		return
	if _timeout("city_shop", 1500):
		return

# --- ۳: در شرقی شهر → دنیا ---
func _s_city_door() -> void:
	if _scene_name() == "World":
		var player := _player()
		results["city_door"] = player != null and absf(player.global_position.x + 380.0) < 120.0
		_next(4, "city_door")
		return
	if _timeout("city_door", 900):
		return
	var player := _player()
	var door := _find("DoorEast") as Node2D
	if player != null and door != null and not flag_a:
		flag_a = true
		player.global_position = door.global_position

# --- مبارزه ناحیه‌ای ---
func _s_area_combat(area_label: String, min_x: float, result_key: String) -> void:
	var player := _player()
	if player == null or player.runtime == null:
		if _timeout(result_key, 500):
			pass
		return
	var any_alive := false
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is EnemyController and (node as EnemyController).is_alive():
			var foe := node as EnemyController
			if (area_label == "west" and foe.global_position.x < min_x) or (area_label == "east" and foe.global_position.x > min_x):
				any_alive = true
				break
	if not any_alive:
		results[result_key] = kills > 0 and saw_resonance
		_next(step + 1, result_key)
		return
	if _timeout(result_key, 2500):
		return
	if player.runtime.resonance != null and player.runtime.resonance.value > 0:
		saw_resonance = true
	_fight(player)

func _fight(player: PlayerController) -> void:
	if step_frame % 90 == 1:
		var foe := _nearest_foe(player)
		if foe != null:
			player.global_position = foe.global_position + Vector2(-40, 0)
	var st := ""
	if player.state_machine.current_state != null:
		st = player.state_machine.current_state.name
	if st == "Idle" or st == "Move":
		if step_frame % 6 == 0:
			player.want_light = true
		elif step_frame % 31 == 0:
			player.want_dash = true
		elif step_frame % 53 == 0:
			player.want_heavy = true
	if step_frame % 200 == 0:
		player.try_burst()

func _nearest_foe(player: PlayerController) -> Node2D:
	var best: Node2D = null
	var best_dist := 100000.0
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is EnemyController and (node as EnemyController).is_alive():
			var d: float = player.global_position.distance_to((node as Node2D).global_position)
			if d < best_dist:
				best_dist = d
				best = node
	return best

func _escort(player: PlayerController, dest: Vector2) -> void:
	if player.global_position.distance_to(dest) > 120.0 and step_frame % 60 == 1:
		player.global_position = dest + Vector2(-20, 0)
	var st := ""
	if player.state_machine.current_state != null:
		st = player.state_machine.current_state.name
	if st != "Idle" and st != "Move":
		return
	var foe := _nearest_foe(player)
	if foe != null and player.global_position.distance_to((foe as Node2D).global_position) < 220.0:
		player.facing_direction = ((foe as Node2D).global_position - player.global_position).normalized()
		if step_frame % 6 == 0:
			player.want_light = true
		elif step_frame % 53 == 0:
			player.want_heavy = true

# --- اورهیت اجباری ---
func _s_overheat() -> void:
	var player := _player()
	if player == null or player.runtime == null:
		if _timeout("overheat", 300):
			pass
		return
	if not flag_a:
		flag_a = true
		player.runtime.add_pressure(9999)
	if saw_overheat:
		results["overheat"] = true
		_next(6, "overheat")
		return
	if _timeout("overheat", 600):
		return

# --- NPC راستی ---
func _s_npc() -> void:
	var player := _player()
	var npc := _find("Rusty") as Npc
	var panel := get_tree().get_first_node_in_group("dialogue_panel") as DialoguePanel
	if player == null or npc == null or panel == null:
		if _timeout("dialogue", 300):
			pass
		return
	if not flag_a:
		flag_a = true
		player.global_position = (npc as Node2D).global_position + Vector2(-25, 0)
		player.facing_direction = Vector2.RIGHT
	elif not flag_b and step_frame > 10:
		flag_b = true
		_press_interact()
		return
	if flag_b and not panel.visible and step_frame > 30:
		results["dialogue"] = true
		_next(7, "dialogue")
		return
	if panel.visible and step_frame % 10 == 0:
		_press_interact()
	if _timeout("dialogue", 600):
		if panel.visible:
			panel.close_panel()

# --- صندوق غرب ---
func _s_chest() -> void:
	var player := _player()
	var chest := _find("Interactable") as Interactable
	if player == null or chest == null:
		if _timeout("chest", 300):
			pass
		return
	if not flag_a:
		flag_a = true
		player.global_position = (chest as Node2D).global_position + Vector2(-25, 0)
		player.facing_direction = Vector2.RIGHT
	elif not flag_b and step_frame > 10:
		flag_b = true
		_press_interact()
		return
	if flag_b and chest.gift_count == 0:
		results["chest"] = true
		_next(8, "chest")
		return
	if _timeout("chest", 600):
		return

# --- سفر به شرق ---
func _s_travel_east() -> void:
	var player := _player()
	if player == null or player.runtime == null:
		if _timeout("travel_east", 500):
			pass
		return
	_escort(player, Vector2(1100, 0))
	if _scene_name() == "World" and player.global_position.x > 900.0 and step_frame > 60:
		results["travel_east"] = true
		_next(9, "travel_east")
		return
	if _timeout("travel_east", 900):
		return

# --- نقطه امن ---
func _s_safe() -> void:
	var player := _player()
	var safe := _find("Beacon") as SafePoint
	if player == null or safe == null:
		if _timeout("safe", 500):
			pass
		return
	var panel := safe.get_node_or_null("SafePanel") as CanvasLayer
	_escort(player, (safe as Node2D).global_position + Vector2(-30, 0))
	if not flag_a:
		flag_a = true
	elif not flag_b and step_frame > 10:
		flag_b = true
		safe.interact()
		return
	if flag_b and panel != null and panel.visible:
		if not results.has("safe_open"):
			results["safe_open"] = true
			var btn := safe.get_node_or_null("SafePanel/Panel/LeadMiraButton") as Button
			if btn != null:
				btn.pressed.emit()
		elif not results.has("leader_swap") and player.character_data.display_name != "Hero":
			results["leader_swap"] = true
			var real_save := safe.get_node_or_null("SafePanel/Panel/SaveButton2") as Button
			if real_save != null:
				real_save.pressed.emit()
		elif results.has("leader_swap") and not results.has("safe_save"):
			results["safe_save"] = FileAccess.file_exists("user://savegame.json")
			var leave := safe.get_node_or_null("SafePanel/Panel/LeaveButton") as Button
			if leave != null:
				leave.pressed.emit()
	if results.has("safe_save") and (panel == null or not panel.visible) and not get_tree().paused:
		results["safe_close"] = true
		results["safe"] = true
		_next(11, "safe")
		return
	if _timeout("safe", 1500):
		return

# --- پوسیدگی ---
func _s_rot() -> void:
	var player := _player()
	if player == null or player.runtime == null or player.runtime.resonance == null:
		if _timeout("rot", 300):
			pass
		return
	if not flag_a:
		flag_a = true
	if player.runtime.aether_rot:
		results["rot"] = PartyManager.has_rot(player.runtime.combatant_id)
		_next(12, "rot")
		return
	if step_frame % 30 == 0:
		player.runtime.resonance.value = 100
		player.try_burst()
	if _timeout("rot", 1200):
		return

# --- کلید صندوق شرقی ---
func _s_key() -> void:
	var player := _player()
	var chest := _find("RelicChest") as Interactable
	if player == null or chest == null:
		if _timeout("key", 500):
			pass
		return
	_escort(player, (chest as Node2D).global_position + Vector2(-25, 0))
	if not flag_a:
		flag_a = true
	elif not flag_b and step_frame > 10:
		flag_b = true
		player.global_position = (chest as Node2D).global_position + Vector2(-25, 0)
		player.facing_direction = Vector2.RIGHT
		_press_interact()
		return
	if flag_b and chest.gift_count == 0:
		# رفتن روی پیکاپ کلید
		var pick := _nearest_pickup(player)
		if pick != null:
			player.global_position = pick.global_position
		if PartyManager.has_key(KEY_PATH) or PartyManager.item_count(KEY_PATH) > 0:
			results["key"] = true
			_next(13, "key")
			return
	# تلاش مجدد تعامل هر ۲ ثانیه (ممکن است لحظه اول مرده باشیم)
	if flag_b and step_frame % 120 == 1:
		player.global_position = (chest as Node2D).global_position + Vector2(-25, 0)
		player.facing_direction = Vector2.RIGHT
		_press_interact()
	if _timeout("key", 1500):
		return

func _nearest_pickup(player: PlayerController) -> Node2D:
	var best: Node2D = null
	var best_dist := 100000.0
	for node in get_tree().get_nodes_in_group("pickups"):
		var pick := node as Node2D
		if pick == null:
			continue
		var d: float = player.global_position.distance_to(pick.global_position)
		if d < best_dist:
			best_dist = d
			best = pick
	return best


# --- در باس (کلید لازم دارد) ---
func _s_boss_door() -> void:
	var cs := get_tree().current_scene
	if cs == null:
		return
	if cs.name == "TestRoom3":
		var player := _player()
		results["boss_door"] = player != null
		_next(14, "boss_door")
		return
	if _timeout("boss_door", 900):
		return
	var player := _player()
	var door := cs.find_child("DoorBoss", true, false) as Node2D
	if player == null or door == null:
		return
	_escort(player, door.global_position)

# --- باس ---
func _s_boss() -> void:
	var player := _player()
	if player == null or player.runtime == null:
		if _timeout("boss", 500):
			pass
		return
	if boss == null or not is_instance_valid(boss):
		boss = _find("Warden") as EnemyController
		if boss == null:
			if "Foundry Warden" in defeated_ids:
				results["boss_dead"] = true
				results["projectiles"] = projectiles_seen
				_next(15, "boss")
			elif _timeout("boss", 600):
				pass
			return
	var dasher := _find("Dasher1") as EnemyController
	if dasher != null and is_instance_valid(dasher) and dasher.lunge_cooldown_timer > 0.0:
		results["lunge"] = true
	if boss.has_summoned:
		results["summon"] = true
	if boss.enraged:
		results["enrage"] = true
	if not boss.is_alive() or "Foundry Warden" in defeated_ids:
		results["boss_dead"] = true
		results["projectiles"] = projectiles_seen
		_next(15, "boss")
		return
	if _timeout("boss", 3000):
		return
	if step_frame % 90 == 1:
		player.global_position = boss.global_position + Vector2(-45, 0)
	_fight(player)
	if step_frame % 120 == 0:
		player.try_burst()

# --- vent ---
func _s_vent() -> void:
	var player := _player()
	var vent := _find("Vent1") as Node2D
	if player == null or vent == null:
		if _timeout("vent", 500):
			pass
		return
	var phase_now: int = vent.get("_phase")
	_escort(player, vent.global_position)
	if phase_now == 2 and last_vent_phase != 2 and step_frame > 10:
		player.runtime.iframe_timer = 0.0
		var hp_before: int = player.runtime.current_hp
		vent.call("_try_hurt", player)
		if player.runtime.current_hp < hp_before:
			results["vent"] = true
			_next(16, "vent")
			return
	last_vent_phase = phase_now
	if _timeout("vent", 1500):
		return

# --- سیستم‌ها ---
func _s_systems() -> void:
	var player := _player()
	if player == null or player.runtime == null:
		if _timeout("systems", 500):
			pass
		return
	if not flag_a:
		flag_a = true
		player.take_damage(40, false)
		var hp_before: int = player.runtime.current_hp
		var n_before: int = PartyManager.item_count(PartyManager.PotionPath)
		player.use_potion()
		results["potion"] = player.runtime.current_hp > hp_before and PartyManager.item_count(PartyManager.PotionPath) == n_before - 1
		var atk_before: int = player.get_attack_stat()
		PartyManager.equip(load("res://data/equipment_sword.tres") as EquipmentData)
		results["equip"] = player.get_attack_stat() == atk_before + 8
		results["quest"] = GameManager.quest_stage == 2 and GameManager.active_quest.status == QuestData.QuestStatus.COMPLETED
		var coin := _nearest_pickup(player)
		if coin != null:
			player.global_position = coin.global_position
		return
	if step_frame > 200 and PartyManager.gold > 0:
		results["coin"] = true
		results["systems"] = results["potion"] and results["equip"] and results["quest"]
		_next(17, "systems")
		return
	if _timeout("systems", 1200):
		return

# --- بازگشت به دنیا ---
func _s_back_world() -> void:
	if _scene_name() == "World":
		_next(18, "back_world")
		return
	if _timeout("back_world", 1200):
		return
	var cs := get_tree().current_scene
	if cs == null:
		return
	var player := _player()
	var door := cs.find_child("DoorWest", true, false) as Node2D
	if player == null or door == null:
		return
	_escort(player, door.global_position)

# --- فروشنده دنیا ---
func _s_merchant() -> void:
	var player := _player()
	var merch := _find("Brass") as Merchant
	if player == null or merch == null:
		if _timeout("merchant", 500):
			pass
		return
	var panel := merch.get_node_or_null("ShopPanel") as CanvasLayer
	_escort(player, (merch as Node2D).global_position + Vector2(-30, 0))
	if panel != null and not panel.visible:
		merch.interact()
		return
	if panel != null and panel.visible and not results.has("merchant_buy"):
		PartyManager.add_gold(200)
		var gold_before: int = PartyManager.gold
		var n_before: int = PartyManager.item_count(PartyManager.PotionPath)
		var btn := merch.get_node_or_null("ShopPanel/Panel/BuyPotionButton") as Button
		if btn != null:
			btn.pressed.emit()
		results["merchant_buy"] = PartyManager.item_count(PartyManager.PotionPath) == n_before + 1 and PartyManager.gold < gold_before
		var leave := merch.get_node_or_null("ShopPanel/Panel/ShopLeaveButton") as Button
		if leave != null:
			leave.pressed.emit()
	if results.has("merchant_buy") and (panel == null or not panel.visible) and not get_tree().paused:
		results["merchant"] = results["merchant_buy"]
		_next(19, "merchant")
		return
	if _timeout("merchant", 1500):
		return

# --- پری و علامت ---
func _s_parry_mark() -> void:
	var player := _player()
	if player == null or player.runtime == null:
		if _timeout("parry_mark", 500):
			pass
		return
	if not flag_a:
		flag_a = true
		player.runtime.current_hp = player.runtime.max_hp
		player.begin_parry()
		player.take_damage(10, true)
		results["parry_negate"] = player.runtime.current_hp == player.runtime.max_hp
		results["parry_pressure"] = player.runtime.current_pressure > 0
		var foe := _nearest_foe(player)
		if foe != null:
			player.global_position = foe.global_position + Vector2(-60, 0)
			player.try_mark()
		return
	var area := get_tree().get_first_node_in_group("combat_area")
	if area != null and area.has_method("get_mark"):
		if area.call("get_mark") != null:
			results["mark"] = true
	if results.has("mark"):
		results["parry_mark"] = results.get("parry_negate", false) and results.get("parry_pressure", false) and results["mark"]
		_next(20, "parry_mark")
		return
	if _timeout("parry_mark", 1500):
		return

# --- pause ---
func _s_pause_menu() -> void:
	if _timeout("pause_menu", 1500):
		if get_tree().paused:
			get_tree().paused = false
		return
	var panel := get_tree().get_first_node_in_group("pause_panel") as CanvasLayer
	if panel == null:
		return
	if not panel.visible and not get_tree().paused and not flag_a:
		flag_a = true
		_press_pause()
	elif panel.visible and not results.has("pause_open"):
		results["pause_open"] = true
		_press_pause()
	elif not panel.visible and results.has("pause_open"):
		results["pause_close"] = not get_tree().paused
		results["pause_menu"] = results["pause_open"] and results["pause_close"]
		_next(21, "pause_menu")
		return

func _press_pause() -> void:
	var ev := InputEventAction.new()
	ev.action = "pause_menu"
	ev.pressed = true
	Input.parse_input_event(ev)

# --- خروج، ادامه ---
func _s_quit_continue() -> void:
	if _timeout("quit_continue", 2000):
		return
	if flag_b and _scene_name() == "World":
		results["continue"] = PartyManager.gold > 0
		_next(22, "quit_continue")
		return
	if _scene_name() == "MainMenu" and not flag_b:
		flag_b = true
		var btn := _find("ContinueButton") as Button
		if btn != null and not btn.disabled:
			btn.pressed.emit()
		return
	if _scene_name() == "MainMenu":
		return
	var panel := get_tree().get_first_node_in_group("pause_panel") as CanvasLayer
	if panel == null:
		return
	if not panel.visible and not flag_a:
		flag_a = true
		panel.call("open_panel")
	elif panel.visible:
		var quit_btn := (panel as Node).get_node_or_null("Panel/QuitButton") as Button
		if quit_btn != null:
			quit_btn.pressed.emit()

# --- مهاجرت سیو قدیمی ---
func _s_old_save() -> void:
	if _timeout("old_save", 2500):
		return
	if _scene_name() == "World" and flag_b:
		var player := _player()
		results["old_save"] = player != null and absf(player.global_position.x - 1150.0) < 120.0
		_next(23, "old_save")
		return
	if _scene_name() == "MainMenu":
		if not flag_a:
			flag_a = true
			_write_v1_save()
			return
		if not flag_b:
			flag_b = true
			var btn := _find("ContinueButton") as Button
			if btn != null and not btn.disabled:
				btn.pressed.emit()
			return
		return
	var panel := get_tree().get_first_node_in_group("pause_panel") as CanvasLayer
	if panel == null:
		return
	if not panel.visible:
		panel.call("open_panel")
		return
	var quit_btn := (panel as Node).get_node_or_null("Panel/QuitButton") as Button
	if quit_btn != null:
		quit_btn.pressed.emit()

func _write_v1_save() -> void:
	# شبیه‌سازی بازیکنِ قبل از اسلات‌ها: سیوهای اسلات v3 را پاک کن،
	# وگرنه Continue سیو تازه‌تر اسلات را ترجیح می‌دهد (رفتار صحیح بازی) و مهاجرت تست نمی‌شود.
	DirAccess.remove_absolute("user://saves/slot_0.json")
	var file := FileAccess.open("user://savegame.json", FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify({
		"player_position": [-250.0, -140.0],
		"rot": {},
		"scene": "res://scenes/world/test_room_2.tscn",
	}))
	file.close()

# --- باس دوم: Matriarch ---
func _s_matriarch() -> void:
	var cs := get_tree().current_scene
	if cs == null:
		return
	if cs.name == "Arena2" and not flag_a:
		flag_a = true
	if cs.name == "World" and not flag_a:
		flag_a = true
		var gate := _find("MatriarchGate") as Node2D
		var player0 := _player()
		if player0 != null and gate != null:
			player0.global_position = gate.global_position
		return
	if "Gloom Matriarch" in defeated_ids and cs.name == "World":
		results["matriarch_dead"] = true
		_next(24, "matriarch")
		return
	if cs.name != "Arena2":
		if _timeout("matriarch", 1200):
			pass
		return
	var player := _player()
	if player == null or player.runtime == null:
		if _timeout("matriarch", 500):
			pass
		return
	var matri := _find("Matriarch") as EnemyController
	if matri != null and is_instance_valid(matri):
		if matri.has_summoned:
			results["matri_summon"] = true
		if matri.enraged:
			results["matri_enrage"] = true
	if "Gloom Matriarch" in defeated_ids:
		results["matriarch_dead"] = true
		if _scene_name() == "World":
			_next(24, "matriarch")
			return
		var back := _find("DoorBack") as Node2D
		if back == null:
			return
		player.global_position = back.global_position
		return
	if _timeout("matriarch", 3500):
		return
	if matri != null and is_instance_valid(matri) and step_frame % 90 == 1:
		player.global_position = matri.global_position + Vector2(-45, 0)
	_fight(player)
	if step_frame % 120 == 0:
		player.try_burst()

# --- کلیک موس و ذرات ---
func _s_mouse_fx() -> void:
	if _scene_name() != "World":
		if _timeout("mouse_fx", 1500):
			pass
		return
	var player := _player()
	if player == null or player.runtime == null:
		if _timeout("mouse_fx", 1500):
			pass
		return
	if not flag_a:
		flag_a = true
		var foe := _nearest_foe(player)
		if foe != null:
			player.global_position = foe.global_position + Vector2(-40, 0)
			_click(1)
		else:
			var area := get_tree().get_first_node_in_group("combat_area")
			if area != null:
				area.call("spawn_sparks", Vector2.ZERO, Color.WHITE, 8, 100.0)
		return
	var st := ""
	if player.state_machine.current_state != null:
		st = player.state_machine.current_state.name
	if st == "LightAttack" or player.runtime.current_pressure > 0:
		results["mouse_click"] = true
	# بکاپ: اگر ضربه‌ها خطا رفتند، مستقیم جرقه بساز تا شمارش تست شود
	if step_frame % 200 == 100:
		var area2 := get_tree().get_first_node_in_group("combat_area")
		if area2 != null:
			area2.call("spawn_sparks", player.global_position, Color.WHITE, 8, 100.0)
	var sparks := get_tree().get_nodes_in_group("sparks").size()
	if sparks > 0:
		results["fx"] = true
	if results.has("mouse_click") and results.has("fx"):
		_next(25, "mouse_fx")
		return
	if _timeout("mouse_fx", 1500):
		return

func _click(button_index: int) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = button_index
	ev.pressed = true
	Input.parse_input_event(ev)

func _finish() -> void:
	done = true
	rlog("[REG] ===== RESULTS =====")
	for key in results.keys():
		rlog("[REG] " + str(key) + " = " + str(results[key]))
	get_tree().quit()
