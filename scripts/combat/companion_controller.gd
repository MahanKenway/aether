# فایل: companion_controller.gd
# کنترلر همراه هوش مصنوعی تیم (CharacterBody2D).
# رهبر را دنبال می‌کند و به دشمنان نزدیک به‌صورت خودکار حمله می‌کند.
class_name CompanionController
extends CharacterBody2D

@export var character_data: CharacterData
@export var basic_attack: AbilityData
@export var special_ability: AbilityData
@export var aggro_range: float = 260.0
@export var follow_offset: Vector2 = Vector2(60, 50)

var companion_id: String = "companion"
var runtime: CombatantRuntimeState = null
var anim_visual: AnimatedSprite2D = null
var _anim_tex: Texture2D = null
var attack_cooldown_timer: float = 0.0
var special_cooldown_timer: float = 0.0
var revive_timer: float = 0.0
var hurt_anim_timer: float = 0.0
# تایمرهای سینک انیمیشن ↔ گیم‌پلی (طول واقعی انیمیشن، نه اعداد جادویی)
var attack_anim_timer: float = 0.0
var action_anim_timer: float = 0.0
var action_anim_kind: String = ""
var facing_direction: Vector2 = Vector2.DOWN
var aether_idle: Variant = null
# --- AI Brain v1 (opt-in): اسلات فرمیشن + مغز امتیازدهنده ---
var ai_brain: AiBrain = null
var formation_index: int = -1
const AiBrainScript := preload("res://scripts/ai/ai_brain.gd")
const AetherCompanionLife := preload("res://scripts/systems/companion_life.gd")
# مقیاس پایه ویژوال (از صحنه) برای باب آیدل + جای نوار جان
var _base_scale: Vector2 = Vector2.ONE
var _cell_h: float = 32.0
var _bob_t: float = 0.0
# ست production (حروف کوچک) در برابر fallback قدیمی (حروف بزرگ)
var _using_production: bool = false

@onready var state_machine: StateMachine = $StateMachine

# مقیاس استراحت اسپرایت (بدون پرش و اسکوش) — افکت‌ها این را ملاک می‌گیرند
func fx_body_scale() -> Vector2:
	return _base_scale if _base_scale != Vector2.ZERO else Vector2.ONE

func _ready() -> void:
	add_to_group("companions")
	GroundShadow.attach(self)  # سایهٔ تماس زیر همراه (کامپوننت مشترک)
	if character_data != null:
		companion_id = character_data.display_name
	# اسلات فرمیشن: ترتیب ورود به گروه (چپ/راست/پشت رهبر) — فقط زیر فلگ opt-in
	formation_index = maxi(0, get_tree().get_nodes_in_group("companions").size() - 1)
	# گوش‌های پک: هر آسیب به همراه در حافظه دشمنانِ دارای مغز ثبت می‌شود (خطر = چابکی بیشتر)
	if AetherWorld.ai_brains_enabled:
		EventBus.companion_hurt.connect(_on_pack_hurt)
		ai_brain = AiBrainScript.new()
		ai_brain.setup(AetherWorld.seed_value + 977 * (formation_index + 1), 0.6, 0.5, 0.8)
		match formation_index:
			0:
				follow_offset = Vector2(-64, 34) # چپ-عقب رهبر
			1:
				follow_offset = Vector2(64, 34) # راست-عقب رهبر
			_:
				follow_offset = Vector2(0, 66) # پشت سر
	anim_visual = get_node_or_null("Visual") as AnimatedSprite2D
	if anim_visual != null:
		_base_scale = anim_visual.scale
	if character_data != null and (character_data.idle_life_enabled or (AetherWorld.companion_life_enabled and character_data.display_name == "Pepper")):
		aether_idle = AetherCompanionLife.new()
		aether_idle.setup(self)

func _process(delta: float) -> void:
	_sync_aether_idle()
	if anim_visual == null or character_data == null:
		return
	var rebuilt := false
	if _anim_tex != character_data.sprite_sheet:
		_anim_tex = character_data.sprite_sheet
		if _anim_tex == null:
			return
		_using_production = false
		if not character_data.animation_resource_path.is_empty():
			var production_frames := load(character_data.animation_resource_path) as SpriteFrames
			if production_frames != null:
				anim_visual.sprite_frames = production_frames
				anim_visual.scale = character_data.animation_scale
				_cell_h = 48.0 if character_data.anim_style == "aether_wisp" else 64.0
				_using_production = true
		if not _using_production:
			if character_data.anim_style == "rm":
				var cell: Vector2 = character_data.anim_cell
				if cell.x <= 0.0 or cell.y <= 0.0:
					cell = Vector2(24, 32)
				anim_visual.sprite_frames = SpriteAnimBuilder.build_rm_companion(_anim_tex, 3, cell)
				_cell_h = cell.y
			else:
				anim_visual.sprite_frames = SpriteAnimBuilder.build_adventurer(_anim_tex)
				_cell_h = 128.0
		rebuilt = true
		_base_scale = anim_visual.scale
		_layout_hp_bar()
	if aether_idle != null and state_machine.current_state != null and state_machine.current_state.name != "Follow":
		aether_idle.reset()
	if state_machine.current_state == null:
		return
	if hurt_anim_timer > 0.0:
		hurt_anim_timer -= delta
	if attack_anim_timer > 0.0:
		attack_anim_timer -= delta
	if action_anim_timer > 0.0:
		action_anim_timer -= delta
	var kind := "Idle"
	var suffix := "DOWN"
	if _using_production:
		# اولویت نمایش: مرگ > آسیب > اکشن ویژه > ضربه > حرکت > سکون
		# (مرگ فقط یک‌بار از فریم صفر: ری‌استرب پشت‌سرهم، جسد را فلیکر نمی‌کند)
		var death_start := not is_alive() and (rebuilt or anim_visual.animation != "death_%s" % suffix)
		if not is_alive() and anim_visual.sprite_frames.has_animation("death_%s" % suffix):
			kind = "death"
			if death_start:
				anim_visual.play("death_%s" % suffix)
		elif hurt_anim_timer > 0.0:
			kind = "hurt"
		elif action_anim_timer > 0.0 and anim_visual.sprite_frames.has_animation("%s_%s" % [action_anim_kind, _dir_suffix_prod()]):
			kind = action_anim_kind
		elif attack_anim_timer > 0.0:
			kind = "attack"
		elif velocity.length() > 10.0:
			kind = "run"
		else:
			kind = "idle"
		suffix = _dir_suffix_prod()
	else:
		if state_machine.current_state.name == "Attack" and velocity.length() <= 10.0:
			# ضربه فقط تازه بعد از strike نمایش داده شود؛ بین کول‌داون‌ها استراحت
			kind = "Attack" if attack_cooldown_timer > 0.55 else "Idle"
		elif velocity.length() > 10.0:
			kind = "Run"
		if facing_direction.y < -0.5:
			suffix = "TOP"
		elif facing_direction.y <= 0.5 and facing_direction.x > 0.0:
			suffix = "RIGHT"
		elif facing_direction.y <= 0.5 and facing_direction.x < 0.0:
			suffix = "LEFT"
	var anim_name := "%s_%s" % [kind, suffix]
	# ژست‌های non-loop وقتی تمام شدند باید دوباره play شوند (ضربه/آسیب؛ مرگ نه)
	var gesture := kind in ["attack", "hurt"] or (kind == action_anim_kind and is_alive())
	if anim_visual.sprite_frames.has_animation(anim_name) and (rebuilt or anim_visual.animation != anim_name or (gesture and not anim_visual.is_playing())):
		anim_visual.play(anim_name)
	# باب ملایم آیدل (تک‌فریم‌ها جان می‌گیرند)؛ حرکت/حمله مقیاس پایه
	var idle_kind := kind == "Idle" or kind == "idle"
	if idle_kind:
		_bob_t += delta
		var depth := 0.012 if character_data.anim_style == "aether_wisp" else 0.025
		anim_visual.scale = _base_scale * (1.0 + depth * sin(_bob_t * 3.0))
	else:
		anim_visual.scale = _base_scale
		_bob_t = 0.0

func _dir_suffix_prod() -> String:
	if facing_direction.y < -0.5:
		return "up"
	if facing_direction.y <= 0.5 and facing_direction.x > 0.0:
		return "right"
	if facing_direction.y <= 0.5 and facing_direction.x < 0.0:
		return "left"
	return "down"

# طول واقعی انیمیشن production (ثانیه در سرعت ۱)؛ ست‌های قدیمی → ۰
func _prod_anim_len(base: String) -> float:
	if anim_visual == null or anim_visual.sprite_frames == null or not _using_production:
		return 0.0
	var anim_name := "%s_%s" % [base, _dir_suffix_prod()]
	if not anim_visual.sprite_frames.has_animation(anim_name):
		return 0.0
	var frames := anim_visual.sprite_frames.get_frame_count(anim_name)
	var fps := anim_visual.sprite_frames.get_animation_speed(anim_name)
	if frames <= 0 or fps <= 0.0:
		return 0.0
	if ClassDB.class_has_method("SpriteFrames", "get_frame_duration"):
		var total := 0.0
		for i in frames:
			total += anim_visual.sprite_frames.get_frame_duration(anim_name, i)
		return total / fps
	return float(frames) / fps

# اکشن صریح (special/death/spawn) با fallback امن؛ خروجی: آیا چیزی پخش شد
func _play_action(action: String) -> bool:
	if anim_visual == null or anim_visual.sprite_frames == null:
		return false
	# کاندیداها حروف کوچک‌اند: ست‌های قدیمی (حروف بزرگ) عمداً هیچ‌چیز پیدا نمی‌کنند
	var suffix := _dir_suffix_prod() if _using_production else "DOWN"
	for candidate in [action, "attack", "idle"]:
		var anim_name := "%s_%s" % [candidate, suffix]
		if anim_visual.sprite_frames.has_animation(anim_name):
			# play روی همان انیمیشن «ادامه» می‌دهد؛ اکشن تازه باید از فریم صفر شروع شود
			if anim_visual.animation == anim_name and anim_visual.is_playing():
				anim_visual.stop()
			anim_visual.play(anim_name)
			return true
	return false

func _physics_process(delta: float) -> void:
	if attack_cooldown_timer > 0.0:
		attack_cooldown_timer -= delta
	if special_cooldown_timer > 0.0:
		special_cooldown_timer -= delta
	if runtime != null:
		runtime.tick(delta)
	# احیا/نوار جان در همه‌ی حالت‌ها مشترک است (حتی قبل از انشعاب ساید-اسکرول)
	if runtime != null and not runtime.is_alive():
		revive_timer += delta
		if revive_timer >= 5.0:
			_revive()
	# --- ساید-اسکرول: وایسپ معلق است (Ori/Sein) — AI زمینی و درگیری دشمن ندارد ---
	var leader := get_leader()
	if leader != null and "camera_mode" in leader and leader.get("camera_mode") == "side_scroll":
		_side_scroll_hover(leader, delta)
		_update_hp_bar()
		return
	# --- AI Brain v1: فراخوانی امتیازی Special — رئیس نزدیک یا رهبر کم‌جان ---
	if ai_brain != null and special_ability != null and special_cooldown_timer <= 0.0 and is_alive():
		var brain_leader := get_leader()
		var leader_ratio := 1.0
		if brain_leader != null and "runtime" in brain_leader and brain_leader.get("runtime") != null:
			var rt: Variant = brain_leader.get("runtime")
			leader_ratio = float(rt.current_hp) / float(maxi(1, rt.max_hp))
		var boss_near := false
		for boss in get_tree().get_nodes_in_group("boss"):
			if is_instance_valid(boss) and boss.has_method("is_alive") and boss.call("is_alive") and global_position.distance_squared_to(boss.global_position) < aggro_range * aggro_range:
				boss_near = true
				break
		if boss_near and leader_ratio < 0.5:
			try_special()
	_update_hp_bar()

func is_alive() -> bool:
	return runtime == null or runtime.is_alive()

# --- فاز ۲: افعال وایسپ (قانون کازویی: همراه صاحبِ کاری است که بازیکن تنها نمی‌تواند) ---

## هواپیمایی معلق در ساید-اسکرول: نقطه‌ی هدف پشت‌سر رهبر با خط عمودی امن.
## هیچ AI زمینیای اینجا نیست؛ وایسپ «چراغ راه» است، نه مأمور حمله (Ori/Sein، Golem Magic).
func _side_scroll_hover(leader: Node2D, delta: float) -> void:
	var dir := 1.0
	if "facing_direction" in leader:
		dir = signf((leader.get("facing_direction") as Vector2).x)
		if dir == 0.0:
			dir = 1.0
	var hover_target := _hover_target_pos(leader, dir)
	var to_target := hover_target - global_position
	var speed := 190.0
	if character_data != null:
		speed = character_data.move_speed
	# تعقیب نرم با دمپینگ؛ فاصله‌ی نزدیک = ایست (پرواز نلرزد)
	velocity = to_target.limit_length(speed) if to_target.length() > 10.0 else Vector2.ZERO
	move_and_slide()
	if absf(to_target.x) > 14.0:
		facing_direction = Vector2(signf(to_target.x), 0.0)
	elif "facing_direction" in leader:
		facing_direction = Vector2(dir, 0.0)

## نقطه‌ی بالارفتن: پشت‌سر رهبر + هم‌تراز سرش، اما هرگز پایین‌تر از کف نیست.
## گپِ مرگ زیر رهبر وایسپ را نمی‌کشد — خط عمودی امن انتخاب می‌شود (الگوی Tailis).
func _hover_target_pos(leader: Node2D, dir: float) -> Vector2:
	var leader_pos := leader.global_position
	var target := leader_pos + Vector2(-dir * 34.0, -46.0)
	# زیر پای هدف باید تا ۶۰px پایین‌تر زمینِ ایست باشد؛ وگرنه بالاتر می‌ایستد
	var probe := probe_ray(target, Vector2.DOWN * 90.0)
	if probe.is_empty():
		# زمینِ زیر نقض است (لبه‌ی گپ) → کمی به سمت رهبر و بالاتر
		var inner := probe_ray(leader_pos + Vector2(-dir * 18.0, 0.0), Vector2.DOWN * 140.0)
		if inner.is_empty():
			target.y = leader_pos.y - 80.0
		else:
			target = leader_pos + Vector2(-dir * 18.0, (inner["position"] as Vector2).y - 56.0)
	return target

func probe_ray(from: Vector2, offset: Vector2) -> Dictionary:
	var space := get_world_2d().direct_space_state
	var q := PhysicsRayQueryParameters2D.create(from, from + offset, 1)
	return space.intersect_ray(q)

## Boost: سو مستقیم زیر پای رهبر می‌آید و پالس می‌گیرد — جای بازیکن معلوم است (DKC-partner)
func perform_air_boost(_leader_pos: Vector2) -> void:
	var leader := get_leader()
	if leader == null:
		return
	var under := leader.global_position + Vector2(0.0, 30.0)
	# هر ژست موجود: اولویت کانال اتر، بعد ضربه، بعد idle (ست Wisp فال‌بک attack دارد)
	_play_action("aether_channel")
	var tw := create_tween()
	tw.tween_property(self, "global_position", under, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(self, "scale", scale * 1.35, 0.12)
	tw.tween_property(self, "scale", scale, 0.25).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(self, "modulate", Color(0.6, 1.0, 0.95), 0.18)
	tw.tween_property(self, "modulate", Color.WHITE, 0.3)
	AudioManager.play_synth("wisp_boost")

## فیدبک شکست Boost: سو به سمت رهبر می‌لرزد و قرمز چشمک می‌زند (F2: شکست باید دیده شود)
func perform_boost_fail() -> void:
	_flash(Color(1.0, 0.35, 0.35))
	var leader := get_leader()
	if leader == null:
		return
	var tw := create_tween()
	var here := global_position
	var toward := leader.global_position + Vector2(0.0, 30.0)
	tw.tween_property(self, "global_position", here.lerp(toward, 0.35), 0.08)
	tw.tween_property(self, "global_position", here, 0.08)
	tw.tween_property(self, "global_position", here.lerp(toward, 0.2), 0.07)
	tw.tween_property(self, "global_position", here, 0.09)
	AudioManager.play_synth("boost_deny")

## واکنش به پرش رهبر (پر اولین پرش): حالت هوایی کوتاه برای حس همراهی
func on_leader_jump() -> void:
	var tw := create_tween()
	tw.tween_property(self, "global_position", global_position + Vector2(0, -18), 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "global_position", global_position, 0.2).set_trans(Tween.TRANS_SINE)

# خط لوله استت همراه: پایه + بونوس لول (بدون تجهیز)
func get_attack_stat() -> int:
	if character_data == null:
		return 0
	return character_data.strength + PartyManager.stat_bonus(character_data.display_name)

func get_defense() -> int:
	if character_data == null:
		return 0
	return character_data.defense

func get_leader() -> Node2D:
	return get_tree().get_first_node_in_group("leader") as Node2D

func nearest_enemy(max_dist: float) -> EnemyController:
	# هدف علامت‌خورده اولویت دارد (فرمان بازیکن)
	var area := get_tree().get_first_node_in_group("combat_area")
	if area != null and area.has_method("get_mark"):
		var marked: EnemyController = area.call("get_mark")
		if marked != null and global_position.distance_to(marked.global_position) <= max_dist * 1.5:
			return marked
	var best: EnemyController = null
	var best_dist := max_dist
	for node in get_tree().get_nodes_in_group("enemies"):
		if not (node is EnemyController):
			continue
		var enemy := node as EnemyController
		if not enemy.is_alive():
			continue
		var dist := global_position.distance_to(enemy.global_position)
		if dist < best_dist:
			best_dist = dist
			best = enemy
	return best

# حمله عادی به دشمن مشخص
func strike(target: EnemyController) -> void:
	if target == null or not target.is_alive() or basic_attack == null:
		return
	facing_direction = (target.global_position - global_position).normalized()
	var damage := maxi(1, basic_attack.power + get_attack_stat() - target.get_defense())
	var before_hp := target.current_hp
	target.take_damage(damage, global_position, basic_attack.knockback_power)
	if target.aether_brain != null:
		AetherWorld.report_damage(self, target, maxi(0, before_hp - target.current_hp))
	attack_cooldown_timer = 0.9
	# ژست ضربه به اندازه طول واقعی انیمیشن بماند (فال‌بک ۰٫۳s برای ست‌های قدیمی)
	attack_anim_timer = maxf(_prod_anim_len("attack"), 0.3)

# توانایی ویژه (ورودی E بازیکن): انفجار ناحیه‌ای دور همراه
func try_special() -> bool:
	if not is_alive() or special_ability == null:
		return false
	if special_cooldown_timer > 0.0:
		print("[Companion] Special on cooldown.")
		return false
	special_cooldown_timer = special_ability.cooldown_sec
	print("[Companion] Special ability!")
	var area := get_tree().get_first_node_in_group("combat_area")
	for node in get_tree().get_nodes_in_group("enemies"):
		if not (node is EnemyController):
			continue
		var enemy := node as EnemyController
		if enemy.is_alive() and global_position.distance_to(enemy.global_position) <= special_ability.effect_radius:
			enemy.take_damage(maxi(1, special_ability.power + get_attack_stat() - enemy.get_defense()), global_position, special_ability.knockback_power)
			if area != null and area.has_method("spawn_electric"):
				area.call("spawn_electric", enemy.global_position)
			PixelFx.spawn_beam(self, enemy, "chain-lightning", 0.8)
	if area != null and area.has_method("spawn_electric"):
		area.call("spawn_electric", global_position, true)
	# قفل اکشن تا _process ژست کانال اتر را بازنویسی نکند
	action_anim_kind = "aether_channel"
	action_anim_timer = maxf(_prod_anim_len("aether_channel"), 0.5)
	if _prod_anim_len("aether_channel") <= 0.0:
		# ست بدون کانال اتر (مثل Wisp): فال‌بک ژست ضربه تا دست خالی نماند
		action_anim_kind = "attack"
	_play_action("aether_channel")
	_flash(Color(0.4, 1.0, 0.8))
	return true

func take_damage(amount: int, _from_enemy: bool) -> void:
	if runtime == null or not runtime.is_alive() or runtime.is_invulnerable():
		return
	runtime.current_hp = maxi(0, runtime.current_hp - amount)
	runtime.iframe_timer = 0.5
	# مهارت ادراکی: هر ضربه به همراه = بازیکن در خطر است (ورودی مغز دشمنانِ هم‌پک)
	EventBus.companion_hurt.emit(self)
	_flash(Color(1.0, 0.3, 0.3))
	hurt_anim_timer = maxf(_prod_anim_len("hurt"), 0.35)
	_play_action("hurt")
	if not runtime.is_alive():
		revive_timer = 0.0
		# ست production انیمیشن death دارد؛ قدیمی‌ها مثل قبل مخفی می‌شوند
		visible = _play_action("death")
		print("[Companion] Companion down! Reviving soon...")

func _revive() -> void:
	var leader := get_leader()
	if leader != null:
		global_position = leader.global_position + follow_offset
	runtime.current_hp = runtime.max_hp
	runtime.iframe_timer = 2.0
	revive_timer = 0.0
	attack_cooldown_timer = 0.0
	special_cooldown_timer = 0.0
	visible = true
	anim_visual.scale = _base_scale
	# ژست ظهور هم به طول واقعی انیمیشن نمایش داده شود
	action_anim_kind = "spawn"
	action_anim_timer = maxf(_prod_anim_len("spawn"), 0.4)
	_play_action("spawn")
	print("[Companion] Companion revived.")

# نوار جان همیشه بالای سر (با هر سلول/مقیاسی) — جایگزین آفست‌های دستی صحنه‌ها
func _layout_hp_bar() -> void:
	var bar := get_node_or_null("HPBar") as ProgressBar
	if bar == null or anim_visual == null:
		return
	var top := anim_visual.position.y - _cell_h * _base_scale.y * 0.5 - 12.0
	bar.offset_left = -20.0
	bar.offset_right = 20.0
	bar.offset_top = top
	bar.offset_bottom = top + 7.0

func _flash(color: Color) -> void:
	var visual := get_node_or_null("Visual") as CanvasItem
	if visual != null:
		visual.modulate = color
		var tween := create_tween()
		tween.tween_interval(0.15)
		tween.tween_callback(_clear_flash)

func _clear_flash() -> void:
	if not is_alive():
		return
	var visual := get_node_or_null("Visual") as CanvasItem
	if visual != null:
		visual.modulate = Color(1, 1, 1)

func _update_hp_bar() -> void:
	var bar := get_node_or_null("HPBar") as ProgressBar
	if bar == null:
		return
	if runtime == null:
		bar.visible = false
		return
	bar.visible = true
	bar.max_value = runtime.max_hp
	bar.value = runtime.current_hp

# ثبت هشدار پک در حافظه دشمنان نزدیک (فقط دشمنان دارای مغز)
func _on_pack_hurt(hurt: CompanionController) -> void:
	if hurt == null or not is_instance_valid(hurt):
		return
	for foe in AetherWorld.enemies:
		if not is_instance_valid(foe):
			continue
		var brain: Variant = foe.get("aether_brain")
		if brain == null or brain.get("ai_brain") == null:
			continue
		if foe.global_position.distance_squared_to(hurt.global_position) > 32400.0:
			continue # ۱۸۰px: فقط پک محلی
		var memory := brain.get("ai_brain") as AiBrain
		if memory != null and memory.knowledge != null:
			memory.knowledge.note_pack_alarm()

func _sync_aether_idle() -> void:
	var enabled := character_data != null and (character_data.idle_life_enabled or (AetherWorld.companion_life_enabled and character_data.display_name == "Pepper"))
	if enabled and aether_idle == null:
		aether_idle = AetherCompanionLife.new()
		aether_idle.setup(self)
	elif not enabled and aether_idle != null:
		aether_idle.reset()
		aether_idle = null
