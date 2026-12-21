# فایل: enemy_controller.gd
# کنترلر دشمن در مبارزه ریل‌تایم (CharacterBody2D).
# هوش ساده: بیکار → تعقیب → حمله. با مرگ، سیگنال enemy_defeated می‌فرستد.
class_name EnemyController
extends CharacterBody2D

const PickupScene := preload("res://scenes/world/pickup.tscn")
const HeartItem := preload("res://data/item_heart.tres")
const PressureCellItem := preload("res://data/item_pressure_cell.tres")
const CoinItem := preload("res://data/item_coin.tres")
const ProjectileScene := preload("res://scenes/characters/projectile.tscn")
const EnemyScene := preload("res://scenes/characters/enemy.tscn")
const Balance := preload("res://data/game_balance.tres")

@export var enemy_data: EnemyData
var aether_brain: Variant = null
var _aether_death_handled: bool = false
const AetherEnemyLife := preload("res://scripts/systems/enemy_life.gd")

var enemy_id: String = "enemy"
var max_hp: int = 10
var current_hp: int = 10
var attack_cooldown_timer: float = 0.0
var lunge_cooldown_timer: float = 0.0
var lunge_direction: Vector2 = Vector2.RIGHT
var target: Node2D = null
# پس‌زدگی بعد از ضربه
var knockback: Vector2 = Vector2.ZERO
var knockback_timer: float = 0.0
# انیمیشن اسپرایت (اگر Visual از نوع AnimatedSprite2D باشد)
var anim_visual: AnimatedSprite2D = null
# مقیاس پایه نمایش (برای squash و pop)
var visual_base_scale: Vector2 = Vector2.ONE
const KenneySheet := preload("res://assets/game/tiles/kenney_dungeon.png")
# وضعیت مینی‌باس
var has_summoned: bool = false
var enraged: bool = false
# گیجی (vent-luring و شکاف اتر مشترک)
var stagger_timer: float = 0.0
var fracture_broken: bool = false
# شکاف اتر: نقطه ضعف قابل رویت
var fracture: float = 0.0
var marked: bool = false

@onready var state_machine: StateMachine = $StateMachine

func _ready() -> void:
	add_to_group("enemies")
	GroundShadow.attach(self)  # سایهٔ تماس زیر دشمن (کامپوننت مشترک)
	var aether_seed := AetherWorld.register_enemy(self)
	if AetherWorld.combat_presets_enabled and not has_meta("aether_mini"):
		enemy_data = AetherWorld.preset(enemy_data)
	if enemy_data != null:
		enemy_id = enemy_data.display_name
		max_hp = maxi(1, enemy_data.max_hp)
		current_hp = max_hp
		if enemy_data.enrages or enemy_data.can_summon:
			add_to_group("boss")
	_update_hp_bar()
	_ready_fracture_visuals()
	_setup_visual()
	if enemy_data != null and enemy_data.emergent_enabled:
		aether_brain = AetherEnemyLife.new()
		aether_brain.setup(self, aether_seed)
		_update_hp_bar()
	# افکت ظاهر شدن
	scale = Vector2(0.2, 0.2)
	var pop := create_tween()
	pop.tween_property(self, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)

# تنظیم نمایش از روی دیتا: اسپرایت ثابت یا ست متحرک
func _setup_visual() -> void:
	if enemy_data == null:
		return
	visual_base_scale = Vector2.ONE * enemy_data.visual_scale
	var static_sprite := get_node_or_null("Visual") as Sprite2D
	if static_sprite != null and enemy_data.anim_set.is_empty() and enemy_data.sprite_rect.size.x > 0.0:
		var atlas := AtlasTexture.new()
		atlas.atlas = KenneySheet
		atlas.region = enemy_data.sprite_rect
		static_sprite.texture = atlas
		static_sprite.scale = visual_base_scale
		return
	anim_visual = get_node_or_null("Visual") as AnimatedSprite2D
	if anim_visual != null and enemy_data.anim_set == "boar" and enemy_data.sprite_sheet != null:
		anim_visual.sprite_frames = SpriteAnimBuilder.build_boar(enemy_data.sprite_sheet)
	if enemy_data.anim_set == "rtp" and enemy_data.sprite_sheet != null and enemy_data.anim_cell.x > 0.0:
		var old := get_node_or_null("Visual")
		var a := AnimatedSprite2D.new()
		a.name = "Visual"
		if old != null:
			a.position = (old as Node2D).position
			remove_child(old)
			old.queue_free()
		else:
			a.position = Vector2(0, -4)
		a.sprite_frames = SpriteAnimBuilder.build_rtp_enemy(enemy_data.sprite_sheet, enemy_data.anim_cell)
		a.scale = visual_base_scale
		add_child(a)
		anim_visual = a
		anim_visual.play("idle_DOWN")
		_raise_bars(enemy_data.anim_cell.y * visual_base_scale.x)

func _raise_bars(h: float) -> void:
	# نوار جان بالای سر برای دشمنان درشت
	if h <= 52.0:
		return
	for n in ["HPBar", "FractureBar"]:
		var bar := get_node_or_null(n) as ProgressBar
		if bar != null:
			var dh := -h - 12.0 - bar.offset_top
			bar.offset_top += dh
			bar.offset_bottom += dh

# انیمیشن RTP: سطر هر جهت از شیت
func _update_rtp_anim() -> void:
	if anim_visual == null or enemy_data == null or enemy_data.anim_set != "rtp":
		return
	if not is_alive():
		return
	var dir := Vector2.DOWN
	if velocity.length() > 10.0:
		dir = velocity.normalized()
	elif target != null:
		dir = (target.global_position - global_position).normalized()
	var anim_name := "run_DOWN"
	if dir.y < -0.5:
		anim_name = "run_TOP"
	elif dir.x < -0.5:
		anim_name = "run_LEFT"
	elif dir.x > 0.5:
		anim_name = "run_RIGHT"
	if (aether_brain == null and state_machine.current_state != null and state_machine.current_state.name == "Idle") or (aether_brain != null and velocity.length_squared() <= 100.0):
		anim_name = "idle_DOWN"
	if anim_visual.animation != anim_name:
		anim_visual.play(anim_name)

# انیمیشن گراز: جهت از حرکت/هدف
func _update_boar_anim() -> void:
	if anim_visual == null or enemy_data == null or enemy_data.anim_set != "boar":
		return
	if not is_alive():
		return
	var dir := Vector2.DOWN
	if velocity.length() > 10.0:
		dir = velocity.normalized()
	elif target != null:
		dir = (target.global_position - global_position).normalized()
	var anim_name := "run_DOWN"
	if dir.y < -0.5:
		anim_name = "run_TOP"
	elif absf(dir.x) > 0.5:
		anim_name = "run_SIDE"
		anim_visual.flip_h = dir.x < 0.0
	else:
		anim_visual.flip_h = false
	if (aether_brain == null and state_machine.current_state != null and state_machine.current_state.name == "Idle") or (aether_brain != null and velocity.length_squared() <= 100.0):
		anim_name = "idle_DOWN"
		anim_visual.flip_h = false
	if anim_visual.animation != anim_name:
		anim_visual.play(anim_name)

func _physics_process(delta: float) -> void:
	if attack_cooldown_timer > 0.0:
		attack_cooldown_timer -= delta
	if lunge_cooldown_timer > 0.0:
		lunge_cooldown_timer -= delta
	if stagger_timer > 0.0:
		stagger_timer -= delta
		if stagger_timer <= 0.0:
			fracture_broken = false
	if aether_brain != null:
		aether_brain.tick(delta)
		return
	_update_target()
	_check_boss_phases()

# فازهای مینی‌باس: احضار در نیمه جان، خشم در ربع پایانی
func _check_boss_phases() -> void:
	if enemy_data == null or not is_alive():
		return
	var fraction := float(current_hp) / float(maxi(1, max_hp))
	if enemy_data.can_summon and not has_summoned and fraction <= 0.5:
		has_summoned = true
		_summon_help()
	if enemy_data.enrages and not enraged and fraction <= 0.25:
		enraged = true
		print("[Enemy] ", enemy_id, " ENRAGED!")
		ToastManager.show_message(enemy_id + " ENRAGED!", "warning")

func _summon_help() -> void:
	if enemy_data.summon_data == null:
		return
	# سقف جمعیت (مثل اسپاونر)
	if get_tree().get_nodes_in_group("enemies").size() >= 8:
		print("[Enemy] Summon skipped: enemy cap reached.")
		return
	for i in 2:
		if get_tree().get_nodes_in_group("enemies").size() >= 8:
			break
		var minion := EnemyScene.instantiate() as EnemyController
		minion.enemy_data = enemy_data.summon_data
		get_parent().add_child(minion)
		var angle := randf() * TAU
		minion.global_position = global_position + Vector2(cos(angle), sin(angle)) * 70.0
	print("[Enemy] ", enemy_id, " summons help!")

func is_alive() -> bool:
	return current_hp > 0

func get_defense() -> int:
	if enemy_data == null:
		return 0
	return enemy_data.defense

# نزدیک‌ترین هدف زنده (رهبر یا همراهان)
func _update_target() -> void:
	var best: Node2D = null
	var best_dist := 20000.0
	for node in get_tree().get_nodes_in_group("leader"):
		var candidate := _as_target(node)
		if candidate != null:
			var dist := global_position.distance_to(candidate.global_position)
			if dist < best_dist:
				best_dist = dist
				best = candidate
	for node in get_tree().get_nodes_in_group("companions"):
		var candidate := _as_target(node)
		if candidate != null:
			var dist := global_position.distance_to(candidate.global_position)
			if dist < best_dist:
				best_dist = dist
				best = candidate
	target = best

# قرارداد هدف: متدهای is_alive و take_damage — بدون وابستگی نوعی برای جلوگیری از چرخه
func _as_target(node: Node) -> Node2D:
	if not (node is Node2D):
		return null
	if not node.has_method("is_alive") or not node.has_method("take_damage"):
		return null
	if not bool(node.call("is_alive")):
		return null
	if not (node as Node2D).visible:
		return null
	return node as Node2D

func is_staggered() -> bool:
	return stagger_timer > 0.0

# مقیاس استراحت اسپرایت (بدون اسکوش لحظه‌ای) — افکت‌ها باید همین را ملاک بگیرند
func fx_body_scale() -> Vector2:
	return visual_base_scale

func apply_stagger(duration_sec: float) -> void:
	stagger_timer = maxf(stagger_timer, duration_sec)

func set_marked(value: bool) -> void:
	marked = value
	var marker := get_node_or_null("MarkVisual") as Polygon2D
	if marker != null:
		marker.visible = value

func take_damage(amount: int, from_pos: Vector2 = Vector2.ZERO, knockback_power: float = 220.0, kind: int = 0, from_lure: bool = false) -> void:
	if not is_alive():
		return
	if aether_brain != null:
		amount = int(float(amount) * aether_brain.incoming_multiplier())
	# در گیجی شکاف، خسارت بیشتر
	if is_staggered() and fracture_broken:
		amount = int(float(amount) * Balance.fracture_bonus_mult)
	current_hp = maxi(0, current_hp - amount)
	if aether_brain != null:
		aether_brain.on_damage(amount)
	var area := get_tree().get_first_node_in_group("combat_area")
	if area != null and area.has_method("spawn_damage_number"):
		area.call("spawn_damage_number", global_position, amount, not is_alive(), kind)
	# پس‌زدگی کوتاه
	var push_dir := Vector2.RIGHT
	if from_pos != Vector2.ZERO and from_pos != global_position:
		push_dir = (global_position - from_pos).normalized()
	knockback = push_dir * knockback_power
	knockback_timer = 0.12
	# فریب vent: knockback قوی داخل ناحیه vent = جایزه + گیجی
	_check_vent_lure(knockback_power, from_lure)
	# شکاف اتر پر می‌شود
	_update_fracture(float(amount))
	var visual := get_node_or_null("Visual") as Node2D
	if visual != null and aether_brain == null:
		visual.scale = visual_base_scale * Vector2(0.75, 1.25)
		var squash := create_tween()
		squash.tween_property(visual, "scale", visual_base_scale, 0.16).set_trans(Tween.TRANS_BACK)
	if aether_brain == null:
		_flash()
	_update_hp_bar()
	_update_fracture_bar()
	if not is_alive():
		if aether_brain != null:
			if _aether_death_handled:
				return
			_aether_death_handled = true
		AudioManager.play_synth("enemy_die")
		print("[Enemy] Enemy defeated: ", enemy_id)
		var big_death := is_in_group("boss")
		if aether_brain != null:
			aether_brain.on_death()
		if area != null:
			if area.has_method("hitstop") and not (aether_brain != null and aether_brain.is_boss):
				area.call("hitstop", 0.15 if big_death else 0.09)
			if area.has_method("shake_camera"):
				area.call("shake_camera", 0.6 if big_death else 0.4)
			if area.has_method("spawn_sparks"):
				area.call("spawn_sparks", global_position, Color(1.0, 0.3, 0.25), 14 if big_death else 8, 200.0 if big_death else 160.0)
			PixelFx.spawn_on(self, "poof", {"mult": 1.6 if big_death else 0.7})
		_drop_pickup()
		var xp_gain := 0
		var gold_gain := 0
		if enemy_data != null:
			xp_gain = enemy_data.experience_reward
			gold_gain = enemy_data.gold_reward
			if enemy_data.quest_boss:
				GameManager.on_warden_defeated()
		EventBus.enemy_defeated.emit(enemy_id, xp_gain, gold_gain)
		queue_free()

# انداختن pickup هنگام مرگ: سکه‌های قابل دیدن + شاید قلب/سلول
func _drop_pickup() -> void:
	if has_meta("aether_mini"):
		return
	if aether_brain != null and (enemy_data.loot_enabled or enemy_data.elite_affix_count > 0 or aether_brain.is_boss) and aether_drop_loot():
		return
	if enemy_data == null:
		return
	var coins := clampi(int(enemy_data.gold_reward / 5), 1, 5)
	for i in coins:
		_spawn_pickup(CoinItem, Vector2(randf_range(-18, 18), randf_range(-18, 18)))
	var roll := randf()
	var bonus: ItemData = null
	if roll < enemy_data.heart_drop_chance:
		bonus = HeartItem
	elif roll < enemy_data.heart_drop_chance + enemy_data.pressure_drop_chance:
		bonus = PressureCellItem
	if bonus != null:
		_spawn_pickup(bonus, Vector2(randf_range(-24, 24), 20.0))

func _spawn_pickup(item: ItemData, offset: Vector2) -> void:
	var pickup := PickupScene.instantiate() as Node2D
	pickup.set("item_data", item)
	get_parent().add_child(pickup)
	pickup.global_position = global_position + offset

# فریب vent: اگر با knockback قوی داخل ناحیه vent باشد، جایزه + گیجی
func _check_vent_lure(knockback_power: float, from_lure: bool) -> void:
	if from_lure or knockback_power < Balance.vent_lure_min_knockback:
		return
	for node in get_tree().get_nodes_in_group("vents"):
		if not (node is Node2D):
			continue
		var vent := node as Node2D
		var radius: float = float(vent.get("effect_radius"))
		if global_position.distance_to(vent.global_position) > radius + 40.0:
			continue
		var bonus := int(float(vent.get("damage")) * Balance.vent_lure_bonus_mult)
		print("[Enemy] Vent lured! Bonus damage.")
		apply_stagger(Balance.vent_lure_stagger_sec)
		take_damage(bonus, vent.global_position, 0.0, 0, true)
		return

# پر شدن شکاف اتر؛ پر شدن = گیجی + ریست
func _update_fracture(amount: float) -> void:
	if enemy_data == null or enemy_data.fracture_max <= 0.0:
		return
	fracture = minf(enemy_data.fracture_max, fracture + amount)
	if fracture >= enemy_data.fracture_max:
		fracture = 0.0
		fracture_broken = true
		apply_stagger(Balance.fracture_stagger_sec)
		AudioManager.play_synth("fracture")
		print("[Enemy] Fracture broken! Staggered.")
		var area := get_tree().get_first_node_in_group("combat_area")
		if area != null and area.has_method("spawn_sparks"):
			area.call("spawn_sparks", global_position, Color(0.3, 0.95, 1.0), 12, 180.0)
	_update_fracture_bar()

func deal_strike() -> void:
	if aether_brain != null:
		if aether_brain.mode == aether_brain.FLEE or is_staggered():
			return
		if enemy_data.is_ranged and is_instance_valid(target):
			aether_volley((target.global_position - global_position).normalized(), enemy_data.volley_count, 0.22, 1.0)
		else:
			aether_contact_strike()
		attack_cooldown_timer = _cooldown_time()
		return
	if target == null or not is_alive():
		return
	if enemy_data != null and enemy_data.is_ranged:
		_fire_volley()
		return
	var reach := 44.0
	if enemy_data != null:
		reach = enemy_data.attack_range + 12.0
	if global_position.distance_to(target.global_position) > reach:
		return
	var damage := 5
	if enemy_data != null:
		damage = maxi(1, enemy_data.attack_power + enemy_data.strength - _target_defense())
	target.call("take_damage", damage, true)
	attack_cooldown_timer = _cooldown_time()

func _cooldown_time() -> float:
	var base := 1.2
	if enemy_data != null:
		base = enemy_data.attack_cooldown_sec
	if enraged:
		base *= 0.6
	return base

# شلیک والی پرتابه به سمت هدف
func _fire_volley() -> void:
	if target == null or enemy_data == null:
		return
	var base_dir: Vector2 = (target.global_position - global_position).normalized()
	var count := maxi(1, enemy_data.volley_count)
	for i in count:
		var proj := ProjectileScene.instantiate() as Projectile
		var spread := 0.0
		if count > 1:
			spread = deg_to_rad(12.0) * float(i - (count - 1) / 2) * 2.0
		proj.direction = base_dir.rotated(spread)
		proj.speed = enemy_data.projectile_speed
		proj.damage = maxi(1, enemy_data.attack_power + enemy_data.strength - _target_defense())
		get_parent().add_child(proj)
		proj.global_position = global_position
	attack_cooldown_timer = _cooldown_time()

# شروع یورش: جهت قفل می‌شود و در استیت Lunge اجرا می‌شود
func try_lunge() -> bool:
	if enemy_data == null or not enemy_data.has_lunge:
		return false
	if lunge_cooldown_timer > 0.0 or target == null:
		return false
	lunge_direction = (target.global_position - global_position).normalized()
	lunge_cooldown_timer = enemy_data.lunge_cooldown_sec
	state_machine.change_state("Lunge")
	return true

func _target_defense() -> int:
	# بدون ارجاع نوعی به کنترلرها برای جلوگیری از وابستگی چرخه‌ای
	if target == null or not target.has_method("get_defense"):
		return 0
	return int(target.call("get_defense"))

func _flash() -> void:
	var visual := get_node_or_null("Visual") as CanvasItem
	if visual == null:
		return
	visual.modulate = Color(1.0, 0.35, 0.35)
	var tween := create_tween()
	tween.tween_interval(0.1)
	tween.tween_callback(_clear_flash)

func _clear_flash() -> void:
	var visual := get_node_or_null("Visual") as CanvasItem
	if visual != null:
		visual.modulate = Color(1, 1, 1)

func _update_hp_bar() -> void:
	var bar := get_node_or_null("HPBar") as ProgressBar
	if bar == null:
		return
	bar.max_value = max_hp
	bar.value = current_hp

func _update_fracture_bar() -> void:
	var bar := get_node_or_null("FractureBar") as ProgressBar
	var glow := get_node_or_null("FractureGlow") as Polygon2D
	var has_meter := enemy_data != null and enemy_data.fracture_max > 0.0
	if bar != null:
		bar.visible = has_meter
		if has_meter:
			bar.max_value = enemy_data.fracture_max
			bar.value = fracture
	if glow != null:
		glow.visible = has_meter

func _ready_fracture_visuals() -> void:
	_update_fracture_bar()
	set_marked(false)

func _process(_delta: float) -> void:
	if aether_brain != null:
		aether_brain.render()
	_update_boar_anim()
	_update_rtp_anim()
	# پالس نقطه ضعف شکاف
	if enemy_data != null and enemy_data.fracture_max > 0.0 and is_alive():
		var glow := get_node_or_null("FractureGlow") as Polygon2D
		if glow != null:
			var pulse := 0.45 + 0.35 * sin(Time.get_ticks_msec() / 1000.0 * 5.0)
			glow.modulate = Color(0.3, 0.95, 1.0, pulse)

# Additive integration methods. Called from the enhanced brain's render drain.
func aether_contact_strike() -> void:
	if not is_instance_valid(target) or not is_alive():
		return
	if global_position.distance_to(target.global_position) > minf(65.0, enemy_data.attack_range + 12.0):
		return
	var amount := maxi(1, int((enemy_data.attack_power + enemy_data.strength) * aether_brain.attack_multiplier()) - _target_defense())
	var runtime: Variant = target.get("runtime")
	var before := int(runtime.current_hp) if runtime != null else -1
	target.call("take_damage", amount, true)
	var actual := maxi(0, before - int(runtime.current_hp)) if runtime != null else 0
	if actual > 0:
		if aether_brain.siphon:
			current_hp = mini(max_hp, current_hp + int(ceil(actual * 0.1)))
			_update_hp_bar()
		aether_brain.bias_knockback(target)

func aether_volley(direction: Vector2, count: int, spread: float, speed_mult: float) -> void:
	if not is_alive() or enemy_data == null:
		return
	for i in clampi(count, 1, 16):
		var proj := ProjectileScene.instantiate() as Projectile
		proj.direction = direction.rotated((float(i) - float(count - 1) * 0.5) * spread)
		proj.speed = enemy_data.projectile_speed * speed_mult
		proj.damage = maxi(1, int((enemy_data.attack_power + enemy_data.strength) * aether_brain.attack_multiplier()) - _target_defense())
		# Projectile adapter must report actual hit damage, not attempted damage.
		proj.set_meta("aether_source", weakref(self))
		get_parent().add_child(proj)
		proj.global_position = global_position

func aether_projectile_hit(actual_damage: int) -> void:
	if aether_brain != null and aether_brain.siphon and is_alive() and actual_damage > 0:
		current_hp = mini(max_hp, current_hp + int(ceil(actual_damage * 0.1)))
		_update_hp_bar()

func aether_summon(requested: int, rotation_index: int = 0) -> void:
	var summon: EnemyData = enemy_data.summon_data
	if not enemy_data.summon_rotation.is_empty():
		summon = enemy_data.summon_rotation[rotation_index % enemy_data.summon_rotation.size()]
	if summon == null:
		return
	for i in mini(requested, 8):
		if AetherWorld.free_slots() <= 0:
			break
		var minion := EnemyScene.instantiate() as EnemyController
		minion.enemy_data = summon
		minion.position = (get_parent() as Node2D).to_local(global_position + Vector2.from_angle(aether_brain.rng.randf() * TAU) * 70.0)
		get_parent().add_child(minion)

func aether_spawn_minis() -> void:
	for i in 2:
		if AetherWorld.free_slots() <= 0:
			break
		var mini_data := enemy_data.duplicate() as EnemyData
		mini_data.elite_affix_count = 0
		mini_data.slime_split_allowed = false
		mini_data.boss_profile = ""
		mini_data.can_summon = false
		mini_data.enrages = false
		mini_data.max_hp = maxi(1, int(enemy_data.max_hp * 0.3))
		mini_data.attack_power = maxi(1, int(enemy_data.attack_power * 0.5))
		mini_data.strength = maxi(1, int(enemy_data.strength * 0.5))
		mini_data.visual_scale *= 0.6
		mini_data.experience_reward = 0
		mini_data.gold_reward = 0
		mini_data.loot_enabled = false
		var minion := EnemyScene.instantiate() as EnemyController
		minion.enemy_data = mini_data
		minion.set_meta("aether_mini", true)
		minion.position = (get_parent() as Node2D).to_local(global_position + Vector2(-18.0 if i == 0 else 18.0, 8.0))
		get_parent().add_child(minion)

func aether_drop_loot() -> bool:
	# Missing rarity content: keep real existing drops, never invent a rare item.
	var valid_pools := enemy_data.loot_enabled and not enemy_data.common_loot.is_empty() and not enemy_data.rare_loot.is_empty() and not enemy_data.epic_loot.is_empty()
	if valid_pools:
		for item_pool in [enemy_data.common_loot, enemy_data.rare_loot, enemy_data.epic_loot]:
			for candidate in item_pool:
				if candidate == null:
					valid_pools = false
	if valid_pools:
		var tier := AetherWorld.roll_loot()
		var pool: Array[ItemData] = enemy_data.common_loot
		if tier == 1:
			pool = enemy_data.rare_loot
		elif tier == 2:
			pool = enemy_data.epic_loot
		_spawn_pickup(pool[aether_brain.rng.randi_range(0, pool.size() - 1)], Vector2(0.0, 20.0))
	else:
		var roll: float = aether_brain.rng.randf()
		if roll < enemy_data.heart_drop_chance:
			_spawn_pickup(HeartItem, Vector2(0.0, 20.0))
		elif roll < enemy_data.heart_drop_chance + enemy_data.pressure_drop_chance:
			_spawn_pickup(PressureCellItem, Vector2(0.0, 20.0))
	var coins := clampi(int(enemy_data.gold_reward / 5), 1, 5)
	if enemy_data.elite_affix_count > 0 or aether_brain.is_boss:
		coins = aether_brain.rng.randi_range(5, 8)
	for i in coins:
		var pickup := PickupScene.instantiate() as Node2D
		pickup.set("item_data", CoinItem)
		get_parent().add_child(pickup)
		pickup.global_position = global_position + Vector2.from_angle(TAU * float(i) / coins) * 22.0
		if pickup.has_method("aether_magnet_boost"):
			pickup.call("aether_magnet_boost", 1.5, 6.0)
	return true
