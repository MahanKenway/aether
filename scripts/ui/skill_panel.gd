# فایل: skill_panel.gd
# پنل مهارت‌ها (K): نمایش unlock/equip — UI ساده AAA-style loadout.
extends CanvasLayer

const SkillLight := preload("res://data/skill_swift_slash.tres")
const SkillHeavy := preload("res://data/skill_steam_cleave.tres")
const SkillDash := preload("res://data/skill_ghost_step.tres")

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("skill_panel")
	SkillLoadout.unlock(SkillLight)
	SkillLoadout.unlock(SkillHeavy)
	SkillLoadout.equip(SkillLight)
	SkillLoadout.equip(SkillHeavy)
	_build_ui()
	EventBus.scene_transition_started.connect(_on_scene_change)
	EventBus.scene_transition_finished.connect(_on_scene_change)

func _on_scene_change(_path: String) -> void:
	# جلوگیری از گیر کردن pause بعد از ورود به شهر
	_close_panel()

func _close_panel() -> void:
	visible = false
	GameManager.release_pause("skills")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("skill_menu"):
		if visible:
			_close_panel()
		else:
			visible = true
			GameManager.request_pause("skills")
		get_viewport().set_input_as_handled()

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(380, 260)
	layer.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var title := Label.new()
	title.text = "SKILLS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	box.add_child(title)
	for skill in [SkillLight, SkillHeavy, SkillDash]:
		var btn := Button.new()
		btn.text = "%s — %s" % [skill.get("display_name"), skill.get("description")]
		btn.custom_minimum_size = Vector2(340, 40)
		btn.pressed.connect(_on_equip.bind(skill))
		box.add_child(btn)
	var hint := Label.new()
	hint.text = "I / Tab close · Ghost Step needs level 2"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 12)
	box.add_child(hint)

func _on_equip(skill: Resource) -> void:
	if skill == null:
		return
	if not SkillLoadout.is_unlocked(skill):
		var leader := get_tree().get_first_node_in_group("leader")
		var lvl := 1
		if leader != null and leader.has_method("get_runtime"):
			var rt: Variant = leader.call("get_runtime")
			if rt != null:
				lvl = PartyManager.get_level(str(rt.get("combatant_id")))
		if lvl < int(skill.get("unlock_level")):
			ToastManager.show_message("Locked — need level %d" % int(skill.get("unlock_level")), "warning")
			return
		SkillLoadout.unlock(skill)
	SkillLoadout.equip(skill)
	ToastManager.show_message("Equipped: %s" % str(skill.get("display_name")), "success")
