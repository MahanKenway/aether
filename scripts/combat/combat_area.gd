# فایل: combat_area.gd
# مدیر ناحیه مبارزه (محدود به صحنه، نه Autoload).
# رزونانس مشترک را می‌سازد، وضعیت runtime مبارزان را مقداردهی می‌کند،
# نوارهای رابط کاربری را به‌روز می‌کند، پاک‌سازی ناحیه را اعلام می‌کند
# و افکت‌های feel (hit-stop، اعداد خسارت) را هماهنگ می‌کند.
extends Node2D

const Balance := preload("res://data/game_balance.tres")

@export var burst_link: ResonanceLinkData

const KILL_HITSTOP_SEC: float = 0.09
const MAX_DAMAGE_NUMBERS: int = 20
const MAX_SPARKS: int = 60
const SparkTex := preload("res://assets/game/fx/circle_01.png")
const FireTex := preload("res://assets/game/fx/fire_01.png")
const SmokeTex := preload("res://assets/game/fx/smoke_01.png")
const MagicTex := preload("res://assets/game/fx/magic_01.png")
const ElectricTex := preload("res://assets/game/fx/overlay_electric.png")
const ElectricBlueTex := preload("res://assets/game/fx/overlay_electric_blue.png")
const IceTex := preload("res://assets/game/fx/overlay_ice.png")
const MAX_OVERLAYS: int = 12

var resonance: ResonanceMeter = null
var leader: PlayerController = null
var burst_timestamps: Array[float] = []
var damage_number_count: int = 0
var spark_count: int = 0
var marked_enemy: EnemyController = null
var _bar_wired: bool = false
# کش گره‌های HUD تا هر فریم get_node نشود
var _hud_nodes: Dictionary = {}

# علامت‌گذاری هدف برای همراه (علامت قبلی پاک می‌شود)
func set_mark(enemy: EnemyController) -> void:
	if marked_enemy != null and is_instance_valid(marked_enemy):
		marked_enemy.set_marked(false)
	marked_enemy = null
	if enemy != null and is_instance_valid(enemy) and enemy.is_alive():
		marked_enemy = enemy
		marked_enemy.set_marked(true)
		show_message("Marked: " + enemy.enemy_id)

func get_mark() -> EnemyController:
	if marked_enemy != null and is_instance_valid(marked_enemy) and marked_enemy.is_alive():
		return marked_enemy
	return null

func _ready() -> void:
	add_to_group("combat_area")
	resonance = ResonanceMeter.new()
	if burst_link != null:
		resonance.max_value = burst_link.max_resonance
	# با تأخیر اجرا می‌شود چون نودهای مبارز بعد از این نود آماده می‌شوند
	call_deferred("_setup_fighter_states")
	EventBus.enemy_defeated.connect(_on_enemy_defeated)
	EventBus.leveled_up.connect(_on_leveled_up)
	_cache_hud_nodes()
	# اتصال دکمه‌های ability از همان شروع صحنه (قبلاً فقط در مسیر ادامه سیو وصل می‌شد)
	_wire_ability_bar()
	show_message("Defeat all enemies!")

func _cache_hud_nodes() -> void:
	for key in ["%BossBar", "%BossName", "%HUD_HP", "%HUD_HPText", "%HUD_Pressure",
			"%HUD_PressureText", "%HUD_Resonance", "%HUD_ResonanceLabel", "%HUD_Burst",
			"%GoldLabel", "%QuestLabel",
			"%AbilityLight", "%AbilityHeavy", "%AbilityDash", "%AbilityBurst",
			"%AbilityAlly", "%AbilityPotion", "%AbilityParry", "%AbilityMark"]:
		_hud_nodes[key] = get_node_or_null(key)

func _hud(key: String) -> Node:
	var node: Node = _hud_nodes.get(key)
	if node == null or not is_instance_valid(node):
		node = get_node_or_null(key)
		_hud_nodes[key] = node
	return node

func _btn(key: String) -> Button:
	return _hud(key) as Button

func _setup_fighter_states() -> void:
	refresh_party()
	_restore_saved_leader()
	_place_at_spawn()
	if get_tree().get_nodes_in_group("enemies").size() > 0:
		AetherWorld.begin_fight()

# بازگرداندن رهبر ذخیره‌شده (ادامه سیو)
func _restore_saved_leader() -> void:
	var wanted := SceneManager.pending_leader
	if wanted.is_empty():
		return
	SceneManager.pending_leader = ""
	if leader == null or leader.character_data == null:
		return
	if leader.character_data.display_name == wanted:
		return
	for node in get_tree().get_nodes_in_group("companions"):
		if node is CompanionController:
			var companion := node as CompanionController
			if companion.character_data != null and companion.character_data.display_name == wanted:
				swap_leader(companion.character_data)
				return
	_wire_ability_bar()

# اتصال دکمه‌های نوار ability به اقدام‌های رهبر
func _wire_ability_bar() -> void:
	if _bar_wired:
		return
	_bar_wired = true
	_connect_ability_button("%AbilityLight", _on_ability_light)
	_connect_ability_button("%AbilityHeavy", _on_ability_heavy)
	_connect_ability_button("%AbilityDash", _on_ability_dash)
	_connect_ability_button("%AbilityBurst", _on_ability_burst)
	_connect_ability_button("%AbilityAlly", _on_ability_ally)
	_connect_ability_button("%AbilityPotion", _on_ability_potion)
	_connect_ability_button("%AbilityParry", _on_ability_parry)
	_connect_ability_button("%AbilityMark", _on_ability_mark)

func _connect_ability_button(unique_path: String, method: Callable) -> void:
	var button := get_node_or_null(unique_path) as Button
	if button != null and not button.pressed.is_connected(method):
		button.pressed.connect(method)

func _on_ability_light() -> void:
	if leader != null and leader.is_alive():
		leader.want_light = true
		leader.buffer_timer = Balance.action_buffer_sec

func _on_ability_heavy() -> void:
	if leader != null and leader.is_alive():
		leader.want_heavy = true
		leader.buffer_timer = Balance.action_buffer_sec

func _on_ability_dash() -> void:
	if leader != null and leader.is_alive() and leader.can_dash():
		leader.want_dash = true
		leader.buffer_timer = Balance.action_buffer_sec

func _on_ability_burst() -> void:
	if leader != null and leader.is_alive():
		leader.try_burst()

func _on_ability_ally() -> void:
	if leader != null and leader.is_alive():
		leader.trigger_companion_special()

func _on_ability_potion() -> void:
	if leader != null and leader.is_alive():
		leader.use_potion()

func _on_ability_parry() -> void:
	if leader != null and leader.is_alive():
		leader.buffer_parry()

func _on_ability_mark() -> void:
	if leader != null and leader.is_alive():
		leader.try_mark()

# جان کامل با بونوس لول
func full_max_hp(data: CharacterData) -> int:
	return data.max_hp + PartyManager.max_hp_bonus(data.display_name)

# اعمال سلاح مجهز به حمله‌های رهبر
func _apply_equipped_weapon() -> void:
	if leader == null:
		return
	var weapon := PartyManager.equipped.get(0) as EquipmentData
	if weapon != null and weapon.light_ability != null and weapon.heavy_ability != null:
		leader.light_attack = weapon.light_ability
		leader.heavy_attack = weapon.heavy_ability

# بازسازی وضعیت runtime (شروع اتاق، تعویض رهبر، احیا)
func refresh_party() -> void:
	leader = get_tree().get_first_node_in_group("leader") as PlayerController
	if leader != null and leader.character_data != null:
		if leader.runtime == null or leader.runtime.max_hp != full_max_hp(leader.character_data):
			leader.runtime = CombatantRuntimeState.create(
				leader.character_data.display_name,
				full_max_hp(leader.character_data),
				leader.character_data.max_pressure,
				resonance)
		leader.runtime.aether_rot = PartyManager.has_rot(leader.runtime.combatant_id)
	# سلاح مجهز، ست حمله رهبر را تعیین می‌کند
	_apply_equipped_weapon()
	for node in get_tree().get_nodes_in_group("companions"):
		if node is CompanionController:
			var companion := node as CompanionController
			if companion.character_data != null:
				if companion.runtime == null or companion.runtime.max_hp != full_max_hp(companion.character_data):
					companion.runtime = CombatantRuntimeState.create(
						companion.companion_id,
						full_max_hp(companion.character_data),
						0,
						resonance)
				companion.runtime.aether_rot = PartyManager.has_rot(companion.runtime.combatant_id)
				companion.companion_id = companion.character_data.display_name

# قرار دادن تیم در نقطه ورود درخواستی (بعد از عبور از در یا ادامه سیو)
func _place_at_spawn() -> void:
	if leader == null:
		return
	var spawn_id := SceneManager.pending_spawn_id
	if not spawn_id.is_empty():
		SceneManager.pending_spawn_id = ""
		var marker := get_tree().current_scene.find_child("Spawn_" + spawn_id, true, false) as Node2D
		if marker != null:
			_place_party(marker.global_position)
			show_message("Entered: " + spawn_id)
			return
	if SceneManager.has_pending_position:
		SceneManager.has_pending_position = false
		_place_party(SceneManager.pending_position)
		show_message("Continued from save.")

func _place_party(pos: Vector2) -> void:
	leader.global_position = pos
	leader.spawn_position = pos
	for node in get_tree().get_nodes_in_group("companions"):
		if node is CompanionController:
			(node as CompanionController).global_position = pos + Vector2(-60, 50)

# تعویض رهبر با همراه (فقط بین مبارزه، از نقطه امن)
func swap_leader(new_leader_data: CharacterData) -> bool:
	if leader == null or new_leader_data == null:
		return false
	if leader.character_data == new_leader_data:
		return true
	for node in get_tree().get_nodes_in_group("companions"):
		if node is CompanionController:
			var companion := node as CompanionController
			if companion.character_data == new_leader_data:
				var old_data := leader.character_data
				var old_pos := leader.global_position
				var old_facing: Vector2 = leader.facing_direction
				leader.character_data = new_leader_data
				leader.global_position = companion.global_position
				companion.character_data = old_data
				companion.global_position = old_pos
				leader.facing_direction = old_facing
				leader.runtime = null
				companion.runtime = null
				refresh_party()
				show_message("Leader: " + new_leader_data.display_name)
				return true
	return false

func _process(_delta: float) -> void:
	_update_hud()
	_update_ability_bar()
	_update_boss_bar()

func _update_boss_bar() -> void:
	var boss_bar := _hud("%BossBar") as ProgressBar
	if boss_bar == null:
		return
	var boss_name := _hud("%BossName") as Label
	var boss: EnemyController = null
	for node in get_tree().get_nodes_in_group("boss"):
		if node is EnemyController and (node as EnemyController).is_alive():
			boss = node as EnemyController
			break
	if boss == null:
		boss_bar.visible = false
		if boss_name != null:
			boss_name.visible = false
		return
	boss_bar.visible = true
	boss_bar.max_value = boss.max_hp
	boss_bar.value = boss.current_hp
	if boss_name != null:
		boss_name.visible = true
		boss_name.text = boss.enemy_id

func _update_ability_bar() -> void:
	var light_btn := _btn("%AbilityLight")
	var heavy_btn := _btn("%AbilityHeavy")
	var dash_btn := _btn("%AbilityDash")
	var burst_btn := _btn("%AbilityBurst")
	var ally_btn := _btn("%AbilityAlly")
	var potion_btn := _btn("%AbilityPotion")
	var parry_btn := _btn("%AbilityParry")
	var mark_btn := _btn("%AbilityMark")
	if light_btn == null:
		return
	if leader == null or leader.runtime == null or not leader.runtime.is_alive():
		for button in [light_btn, heavy_btn, dash_btn, burst_btn, ally_btn, potion_btn, parry_btn, mark_btn]:
			if button != null:
				button.disabled = true
		return
	light_btn.disabled = false
	light_btn.text = "Light (LMB/J)"
	if heavy_btn != null and leader.heavy_attack != null:
		heavy_btn.disabled = not leader.can_heavy()
		heavy_btn.text = "Heavy (RMB/K, %dP)" % leader.heavy_attack.pressure_cost
	if dash_btn != null and leader.character_data != null:
		dash_btn.disabled = not leader.can_dash()
		dash_btn.text = "Dash (Shift, %dP)" % leader.character_data.dash_pressure_cost
	if burst_btn != null and burst_link != null and resonance != null:
		burst_btn.disabled = resonance.value < burst_link.required_resonance
		if resonance.value >= burst_link.required_resonance:
			burst_btn.text = "BURST! (L)"
		else:
			burst_btn.text = "Burst (R, %dR)" % burst_link.required_resonance
	if ally_btn != null:
		var companion := _first_alive_companion()
		if companion == null:
			ally_btn.disabled = true
			ally_btn.text = "Ally (F)"
		else:
			ally_btn.disabled = false
			if companion.special_cooldown_timer > 0.0:
				ally_btn.text = "Ally (%.1fs)" % companion.special_cooldown_timer
			else:
				ally_btn.text = "Ally (F)"
	if potion_btn != null:
		var potion_count := PartyManager.item_count(PartyManager.PotionPath)
		potion_btn.disabled = potion_count <= 0
		potion_btn.text = "Potion (Q) x%d" % potion_count
	if parry_btn != null:
		parry_btn.disabled = not leader.can_parry()
		parry_btn.text = "Parry (Space)"
	if mark_btn != null:
		mark_btn.disabled = false
		if get_mark() != null:
			mark_btn.text = "Marked!"
		else:
			mark_btn.text = "Mark (T)"
	var gold_label := _hud("%GoldLabel") as Label
	if gold_label != null:
		gold_label.text = "Gold: %d" % PartyManager.gold
	var quest_label := _hud("%QuestLabel") as Label
	if quest_label != null:
		var qt := QuestManager.active_title()
		var qd := QuestManager.active_desc()
		quest_label.text = "Quest: %s — %s" % [qt, qd]

func _first_alive_companion() -> CompanionController:
	for node in get_tree().get_nodes_in_group("companions"):
		if node is CompanionController and (node as CompanionController).is_alive():
			return node as CompanionController
	return null

# --- ثبت انفجار برای قانون پوسیدگی ریل‌تایم ---
func record_burst() -> void:
	if burst_link == null or leader == null or leader.runtime == null:
		return
	var now := Time.get_ticks_msec() / 1000.0
	burst_timestamps.append(now)
	while not burst_timestamps.is_empty() and burst_timestamps[0] <= now - burst_link.rot_window_sec:
		burst_timestamps.pop_front()
	if burst_timestamps.size() >= burst_link.rot_burst_limit and not leader.runtime.aether_rot:
		leader.runtime.aether_rot = true
		PartyManager.set_rot(leader.runtime.combatant_id, true)
		show_message(leader.runtime.combatant_id + " has AETHER ROT! (less damage)")

# --- hit-stop: واگذار به SceneManager ماندگار تا با تعویض صحنه نمیرد ---
func hitstop(duration_sec: float) -> void:
	SceneManager.hitstop(duration_sec)

# --- اعداد خسارت شناور (با سقف برای جلوگیری از شلوغی) ---
# kind: 0 عادی، 1 بحرانی، 2 برست، 3 آسیب به بازیکن
# فرزند ریشه صحنه می‌شود تا با y-sort درست مرتب شود
func spawn_damage_number(world_pos: Vector2, amount: int, big: bool = false, kind: int = 0) -> void:
	if damage_number_count >= MAX_DAMAGE_NUMBERS:
		return
	damage_number_count += 1
	var label := Label.new()
	label.text = str(amount)
	label.position = world_pos + Vector2(-12, -34)
	match kind:
		1:
			label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
			label.add_theme_font_size_override("font_size", 20)
		2:
			label.add_theme_color_override("font_color", Color(0.3, 0.95, 1.0))
			label.add_theme_font_size_override("font_size", 22)
		3:
			label.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
			label.add_theme_font_size_override("font_size", 17)
		_:
			if big:
				label.add_theme_font_size_override("font_size", 24)
			else:
				label.add_theme_font_size_override("font_size", 15)
	get_parent().add_child(label)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 26.0, 0.5)
	tween.tween_property(label, "modulate:a", 0.0, 0.5)
	tween.chain().tween_callback(_on_damage_number_done.bind(label))

func _on_damage_number_done(label: Label) -> void:
	damage_number_count = maxi(0, damage_number_count - 1)
	label.queue_free()

# --- لرزش دوربین ---
func shake_camera(amount: float) -> void:
	if not GameManager.shake_enabled:
		return
	var camera := get_tree().get_first_node_in_group("shake_camera")
	if camera != null and camera.has_method("add_trauma"):
		camera.call("add_trauma", amount)

# --- جرقه‌های ضربه (اسپرایت Kenney؛ رنگ، ته‌مایه را حفظ می‌کند) ---
func _spark_texture_for(color: Color) -> Texture2D:
	if color.b > 0.8 and color.g > 0.7:
		return MagicTex
	if color.r > 0.85 and color.g < 0.5:
		return FireTex
	if absf(color.r - color.g) < 0.15 and absf(color.g - color.b) < 0.15:
		return SmokeTex
	return SparkTex

func spawn_sparks(world_pos: Vector2, color: Color, count: int, speed: float) -> void:
	for i in count:
		if spark_count >= MAX_SPARKS:
			return
		spark_count += 1
		var shard := Sprite2D.new()
		shard.texture = _spark_texture_for(color)
		shard.modulate = color
		shard.add_to_group("sparks")
		get_parent().add_child(shard)
		shard.global_position = world_pos
		var dir := Vector2.RIGHT.rotated(randf() * TAU)
		var tween := create_tween().set_parallel(true)
		tween.tween_property(shard, "global_position", world_pos + dir * randf_range(speed * 0.3, speed), 0.35)
		tween.tween_property(shard, "modulate:a", 0.0, 0.35)
		tween.tween_callback(_on_spark_done.bind(shard))

func _on_spark_done(shard: Node2D) -> void:
	spark_count = maxi(0, spark_count - 1)
	if is_instance_valid(shard):
		shard.queue_free()

# --- افکت overlay تک‌اجرا (برق/یخ): AnimatedSprite2D موقت با حذف خودکار ---
var overlay_count: int = 0

func spawn_overlay(world_pos: Vector2, tex: Texture2D, cell: Vector2, fps: float, sc: float = 2.0, modulate: Color = Color(1, 1, 1)) -> void:
	if overlay_count >= MAX_OVERLAYS or tex == null:
		return
	overlay_count += 1
	var a := AnimatedSprite2D.new()
	a.sprite_frames = SpriteAnimBuilder.build_overlay(tex, cell, fps)
	a.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	a.scale = Vector2(sc, sc)
	a.modulate = modulate
	a.add_to_group("overlays")
	get_parent().add_child(a)
	a.global_position = world_pos
	a.play("play")
	a.animation_finished.connect(_on_overlay_done.bind(a))

func _on_overlay_done(a: AnimatedSprite2D) -> void:
	overlay_count = maxi(0, overlay_count - 1)
	if is_instance_valid(a):
		a.queue_free()

func spawn_electric(world_pos: Vector2, blue: bool = false) -> void:
	spawn_overlay(world_pos, ElectricBlueTex if blue else ElectricTex, Vector2(48, 64), 24.0, 2.0)

func spawn_levelup_fx(fighter: Node2D) -> void:
	spawn_overlay(fighter.global_position + Vector2(0, -20), IceTex, Vector2(48, 64), 10.0, 2.0)
	PixelFx.spawn_on(fighter, "blessing", {"mult": 1.0, "z_index": 6})
	spawn_sparks(fighter.global_position, Color(0.6, 0.9, 1.0), 10, 160.0)

# اعمال لول‌آپ به runtime مبارز
func _on_leveled_up(combatant_id: String, new_level: int) -> void:
	var fighters: Array[Node] = []
	if leader != null:
		fighters.append(leader)
	for node in get_tree().get_nodes_in_group("companions"):
		fighters.append(node)
	for fighter in fighters:
		if not fighter.has_method("get_runtime"):
			continue
		var runtime: CombatantRuntimeState = fighter.call("get_runtime")
		if runtime == null or runtime.combatant_id != combatant_id:
			continue
		var data: CharacterData = null
		if fighter == leader and leader.character_data != null:
			data = leader.character_data
		elif fighter is CompanionController:
			data = (fighter as CompanionController).character_data
		if data == null:
			continue
		var new_max := full_max_hp(data)
		runtime.current_hp = mini(new_max, runtime.current_hp + (new_max - runtime.max_hp))
		runtime.max_hp = new_max
		AudioManager.play_sfx("res://audio/sfx/levelup.ogg")
		show_message("%s reached level %d!" % [combatant_id, new_level])
		if fighter is Node2D:
			spawn_levelup_fx(fighter as Node2D)

func _on_enemy_defeated(enemy_id: String, xp_reward: int, _gold_reward: int) -> void:
	show_message("Defeated: " + enemy_id)
	if marked_enemy != null and not marked_enemy.is_alive():
		set_mark(null)
	# جایزه کمبوی کشتار (بدون آسیب + زنجیره) — تحقیق پاداش‌دهی
	var combo_xp := xp_reward
	if leader != null and leader.runtime != null and leader.runtime.hit_combo >= Balance.combo_milestone_hits:
		combo_xp = int(float(xp_reward) * Balance.combo_kill_xp_mult)
		PartyManager.add_gold(Balance.combo_kill_bonus_gold)
		show_message("Clean combo! +%dg" % Balance.combo_kill_bonus_gold)
	if leader != null and leader.runtime != null and leader.runtime.is_alive():
		PartyManager.add_xp(leader.runtime.combatant_id, combo_xp)
	for node in get_tree().get_nodes_in_group("companions"):
		if node is CompanionController:
			var companion := node as CompanionController
			if companion.runtime != null and companion.runtime.is_alive():
				PartyManager.add_xp(companion.runtime.combatant_id, combo_xp)
	# سکه‌ها به‌صورت pickup قابل دیدن می‌افتند (طلا دیگر نامرئی اضافه نمی‌شود)
	# پیشرفت کوئست از طریق enemy_controller (quest_boss) انجام می‌شود
	# queue_free deferred است، پس به‌جای خالی بودن گروه، زنده بودن را چک می‌کنیم
	var any_alive := false
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is EnemyController and (node as EnemyController).is_alive():
			any_alive = true
			break
	if not any_alive:
		EventBus.combat_area_cleared.emit()
		show_message("Area cleared!")
		# جایزه پاک‌سازی اتاق (مهارت، نه spam کشتار) — تحقیق پاداش‌دهی
		var bonus_xp: int = Balance.room_clear_xp
		var bonus_gold: int = Balance.room_clear_gold
		if leader != null and leader.runtime != null and leader.runtime.is_alive():
			PartyManager.add_xp(leader.runtime.combatant_id, bonus_xp)
			if leader.runtime.hit_combo > 0:
				PartyManager.add_xp(leader.runtime.combatant_id, int(bonus_xp * (Balance.combo_kill_xp_mult - 1.0)))
		for node in get_tree().get_nodes_in_group("companions"):
			if node is CompanionController:
				var c := node as CompanionController
				if c.runtime != null and c.runtime.is_alive():
					PartyManager.add_xp(c.runtime.combatant_id, bonus_xp)
		PartyManager.add_gold(bonus_gold)
		show_message("Room clear! +%d XP, +%dg" % [bonus_xp, bonus_gold])
		var current := get_tree().current_scene
		if current != null:
			GameManager.on_room_cleared(current.scene_file_path)

func show_message(text: String) -> void:
	# Compatibility adapter: keep callers outside this patch working.
	# Hide the old label to avoid rendering the notification twice.
	var label := get_node_or_null("%CombatMessage") as Label
	if label != null:
		label.hide()
	ToastManager.show_message(text)

func _update_hud() -> void:
	if leader == null or leader.runtime == null:
		return
	var hp_bar := _hud("%HUD_HP") as ProgressBar
	if hp_bar != null:
		hp_bar.max_value = leader.runtime.max_hp
		hp_bar.value = leader.runtime.current_hp
	var hp_text := _hud("%HUD_HPText") as Label
	if hp_text != null:
		hp_text.text = "%d/%d" % [leader.runtime.current_hp, leader.runtime.max_hp]
	var pr_bar := _hud("%HUD_Pressure") as ProgressBar
	if pr_bar != null:
		pr_bar.max_value = leader.runtime.max_pressure
		pr_bar.value = leader.runtime.current_pressure
	var pr_text := _hud("%HUD_PressureText") as Label
	if pr_text != null:
		var state_mark := ""
		if leader.runtime.overheat_armed:
			state_mark = " OVERHEAT!"
		elif leader.runtime.overheat_boost:
			state_mark = " BOOSTED"
		elif leader.runtime.aether_rot:
			state_mark = " [ROT]"
		pr_text.text = "%d/%d%s" % [leader.runtime.current_pressure, leader.runtime.max_pressure, state_mark]
	if resonance != null:
		var res_bar := _hud("%HUD_Resonance") as ProgressBar
		if res_bar != null:
			res_bar.max_value = resonance.max_value
			res_bar.value = resonance.value
		var res_label := _hud("%HUD_ResonanceLabel") as Label
		if res_label != null:
			res_label.text = "Resonance: %d/%d (combo %d)" % [resonance.value, resonance.max_value, leader.runtime.hit_combo]
		var burst_label := _hud("%HUD_Burst") as Label
		if burst_label != null and burst_link != null:
			if resonance.value >= burst_link.required_resonance:
				burst_label.text = "BURST READY (L)!"
			else:
				burst_label.text = "Burst: %d/%d" % [resonance.value, burst_link.required_resonance]
