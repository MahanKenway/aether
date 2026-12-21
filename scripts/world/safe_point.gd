# ÙØ§ÛŒÙ„: safe_point.gd
# Ú†Ø±Ø§Øº Ø§ØªØ± (Ù†Ù‚Ø·Ù‡ Ø§Ù…Ù†): Ø´ÙØ§ÛŒ Ú©Ø§Ù…Ù„ØŒ Ù¾Ø§Ú©â€ŒØ³Ø§Ø²ÛŒ Ù¾ÙˆØ³ÛŒØ¯Ú¯ÛŒØŒ ØªØ¹ÙˆÛŒØ¶ Ø±Ù‡Ø¨Ø± Ùˆ Ø°Ø®ÛŒØ±Ù‡ Ø¨Ø§Ø²ÛŒ.
class_name SafePoint
extends Area2D

const HeroData := preload("res://data/character_hero.tres")
const MiraData := preload("res://data/character_mira.tres")

func _ready() -> void:
	collision_layer = 2
	collision_mask = 0
	$SafePanel.visible = false
	$SafePanel.process_mode = Node.PROCESS_MODE_ALWAYS
	$SafePanel/Panel/LeadHeroButton.pressed.connect(_on_switch_pressed.bind(HeroData))
	$SafePanel/Panel/LeadMiraButton.pressed.connect(_on_companion_pressed)
	$SafePanel/Panel/SaveButton2.pressed.connect(_on_save_pressed)
	$SafePanel/Panel/LeaveButton.pressed.connect(close_panel)

func interact() -> void:
	_heal_and_cleanse()
	$SafePanel.visible = true
	GameManager.request_pause("safe")
	GameManager.change_state(GameManager.GameState.DIALOGUE)
	EventBus.interacted.emit(self)
	# ثبت نقطه امن برای FastTravel (P5)
	var scene_path := get_tree().current_scene.scene_file_path
	if FastTravel != null:
		FastTravel.register_stop(scene_path.get_file().get_basename())
	print("[SafePoint] Rested at the beacon.")

func _heal_and_cleanse() -> void:
	for node in get_tree().get_nodes_in_group("leader"):
		if node.has_method("get_runtime"):
			var runtime: CombatantRuntimeState = node.call("get_runtime")
			if runtime != null:
				runtime.current_hp = runtime.max_hp
				runtime.current_pressure = 0
				runtime.aether_rot = false
	for node in get_tree().get_nodes_in_group("companions"):
		if node is CompanionController:
			var companion := node as CompanionController
			if companion.runtime != null:
				companion.runtime.current_hp = companion.runtime.max_hp
				companion.runtime.aether_rot = false
	PartyManager.clear_rot()
	ToastManager.show_message("Rested. Party healed, rot cleansed.", "success")

func _on_switch_pressed(data: CharacterData) -> void:
	var area := get_tree().get_first_node_in_group("combat_area")
	if area != null and area.has_method("swap_leader"):
		if bool(area.call("swap_leader", data)):
			print("[SafePoint] Leader switched to: ", data.display_name)

# Ø¯Ú©Ù…Ù‡Ù” Ø¯ÙˆÙ… Ø¨Ù‡ Ø¯ÛŒØªØ§ÛŒ Ø²Ù†Ø¯Ù‡Ù” Ù‡Ù…Ø±Ø§Ù‡ ÙØ¹Ù„ÛŒ Ø³Ùˆ Ù…ÛŒâ€ŒÚ©Ù†Ø¯ (Wisp ÛŒØ§ Ù‡Ø± Ù‡Ù…Ø±Ø§Ù‡ÛŒ Ú©Ù‡ Ø¯Ø± ØªÛŒÙ… Ø§Ø³Øª)ØŒ
# Ù†Ù‡ Ø¯ÛŒØªØ§ÛŒ Ù‡Ø§Ø±Ø¯Ú©Ø¯ Mira Ø§Ø² Ø¯ÙˆØ±Ø§Ù† Ù‚Ø¨Ù„ Ø§Ø² Ø¨Ø§Ø²Ø·Ø±Ø§Ø­ÛŒ â€” ÙˆÚ¯Ø±Ù†Ù‡ swap Ø¨ÛŒâ€ŒØµØ¯Ø§ Ø´Ú©Ø³Øª Ù…ÛŒâ€ŒØ®ÙˆØ±Ø¯.
func _on_companion_pressed() -> void:
	var data := _companion_data()
	if data == null:
		ToastManager.show_message("No companion to take the lead.", "warning")
		return
	_on_switch_pressed(data)

func _companion_data() -> CharacterData:
	for node in get_tree().get_nodes_in_group("companions"):
		if node is CompanionController:
			var cd := (node as CompanionController).character_data
			if cd != null:
				return cd
	return MiraData # Ø³Ø§Ø²Ú¯Ø§Ø±ÛŒ Ù‚Ø¯ÛŒÙ…ÛŒ: Ø§Ú¯Ø± Ù‡Ù…Ø±Ø§Ù‡ÛŒ Ø¯Ø± ØµØ­Ù†Ù‡ Ù†Ø¨ÙˆØ¯


func _on_save_pressed() -> void:
	var leader := get_tree().get_first_node_in_group("leader") as PlayerController
	var equipped_paths := {}
	for slot_key in PartyManager.equipped.keys():
		var item := PartyManager.equipped[slot_key] as EquipmentData
		if item != null and item.resource_path != "":
			equipped_paths[str(slot_key)] = item.resource_path
	var data := {
		"version": 3,
		"scene": get_tree().current_scene.scene_file_path if get_tree().current_scene != null else "",
		"player_position": [leader.global_position.x, leader.global_position.y] if leader != null else [0.0, 0.0],
		"rot": PartyManager.rot_flags,
		"gold": PartyManager.gold,
		"xp": PartyManager.xp,
		"levels": PartyManager.levels,
		"inventory": PartyManager.inventory,
		"equipped": equipped_paths,
		"quest_stage": GameManager.quest_stage,
		"leader": leader.character_data.display_name if leader != null and leader.character_data != null else "Hero",
		"world_clock": WorldClock.to_save(),
		"skills_unlocked": SkillLoadout.unlocked_ids.duplicate(),
		"quest_index": QuestManager.current_index,
	}.merged(SaveManager.global_state_to_save())
	if SaveManager.save_data(data):
		print("[SafePoint] Game saved.")
		ToastManager.show_message("Game saved. %s" % WorldClock.time_string(), "success")
	else:
		ToastManager.show_message("Save failed. Please try again.", "error")

func close_panel() -> void:
	$SafePanel.visible = false
	GameManager.release_pause("safe")
	GameManager.change_state(GameManager.GameState.EXPLORATION)

