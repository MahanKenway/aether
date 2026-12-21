extends RefCounted
## Opt-in combat controller. Legacy State nodes early-return while this owns motion.
## Physics writes only fixed storage/scalars. Spawns, resource work and VFX drain in render().
const Rules := preload("res://scripts/systems/aether_rules.gd")
const AiBrainScript := preload("res://scripts/ai/ai_brain.gd")
enum { APPROACH, WINDUP, RECOVER, LUNGE, FLEE, KNEEL }
var foe: Variant
var data: Variant
var rng := RandomNumberGenerator.new()
# مغز IAUS (opt-in): فقط وقتی enemy_data.ai_brain_enabled فعال باشد ساخته می‌شود
var ai_brain: AiBrain = null
var mode: int = APPROACH
var timer: float = 0.0
var courage: float = 70.0
var burst_until: float = -1.0
var slot_index: int = 0
var is_boss: bool = false
var phase_index: int = 1
var affix_names: Array[String] = []
var swift: bool = false
var brutal: bool = false
var siphon: bool = false
var splitter: bool = false
var _split_done: bool = false
var _summon_pending: int = 0
var _mini_pending: bool = false
var _attack_pending: int = -1
var _pending_direction: Vector2 = Vector2.RIGHT
var _move: int = 0
var _last_move: int = -1
var _patterns := PackedInt32Array()
var _pattern_cursor: int = 0
var _last_pattern: int = -1
var _pattern_ready: bool = true
var _pattern_variant: int = 0
var _delayed_spent: bool = false
var _delayed_this_swing: bool = false
var _direction: Vector2 = Vector2.RIGHT
var _visual: Node2D = null
var _visual_scale: Vector2 = Vector2.ONE
var _visual_color: Color = Color.WHITE
var _visual_owned: bool = false
var _intro_done: bool = false
var _next_target: float = 0.0
var _hot: bool = false
var _hazard_direction: Vector2 = Vector2.ZERO
var _hazard_valid: bool = false
var _source_nodes: Array[Node2D] = []
var _source_damage := PackedFloat64Array()
var _source_time := PackedFloat64Array()
var _source_cursor: int = 0
var _flee_cooldown: float = 0.0
var _charge_hit: bool = false
var _lunge_requested: bool = false
var _ult_pending: bool = false
var _summon_turn: int = 0
var _volley_followup: int = 0
var _followup_at: float = 0.0

func setup(owner_node: Node, seed_number: int) -> void:
	foe = owner_node
	data = foe.enemy_data
	rng.seed = seed_number
	is_boss = not data.boss_profile.is_empty()
	courage = clampf(data.starting_courage, 0.0, 100.0)
	affix_names = Rules.affixes(rng, data.elite_affix_count, data.slime_split_allowed)
	swift = affix_names.has("swift")
	brutal = affix_names.has("brutal")
	siphon = affix_names.has("siphon")
	splitter = affix_names.has("splitter")
	if brutal:
		foe.max_hp = maxi(1, int(foe.max_hp * 0.85))
		foe.current_hp = foe.max_hp
	if is_boss:
		foe.add_to_group("boss")
		foe.tree_exiting.connect(AetherWorld.unlock_doors.bind(foe))
	_visual = foe.get_node_or_null("Visual") as Node2D
	if _visual != null:
		_visual_scale = _visual.scale
		_visual_color = _visual.modulate
	_patterns = Rules.patterns(rng, -1)
	_source_nodes.resize(64)
	_source_damage.resize(64)
	_source_time.resize(64)
	_source_time.fill(-1000.0)
	# --- AI Brain v1 (opt-in): مغز IAUS روی این مجری سوار می‌شود ---
	if data.get("ai_brain_enabled") == true or AetherWorld.ai_brains_enabled:
		ai_brain = AiBrainScript.new()
		ai_brain.setup(seed_number ^ 0x9e37, float(data.get("ai_aggression", 0.7)), float(data.get("ai_caution", 0.3)))
		ai_brain.knowledge.setup(foe, seed_number ^ 0x9e37)
	var sensor := Timer.new()
	sensor.wait_time = 0.2
	sensor.timeout.connect(sense_hazards)
	foe.add_child(sensor)
	sensor.start()

func reset_fight() -> void:
	burst_until = -1.0
	_delayed_spent = false
	_source_time.fill(-1000.0)
	_source_damage.fill(0.0)

func intro() -> void:
	if not is_boss or _intro_done:
		return
	_intro_done = true
	AetherWorld.begin_fight()
	if phase_index == 1:
		AetherWorld.lock_doors(foe)
	ToastManager.show_message(data.display_name, "warning", 3.0)
	# Procedural code-only roar, independent of the synth-key registry.
	AetherWorld.roar(data.boss_profile)

func record_damage(source: Node2D, actual: int) -> void:
	if not is_instance_valid(source) or actual <= 0:
		return
	_source_nodes[_source_cursor] = source
	_source_damage[_source_cursor] = actual
	_source_time[_source_cursor] = AetherWorld.combat_clock
	_source_cursor = (_source_cursor + 1) % 64

func on_damage(amount: int) -> void:
	if data.morale_enabled:
		courage = maxf(0.0, courage - float(amount) / maxi(1, foe.max_hp) * 100.0 - 4.0)
	# مهارت ادراکی مغز: آسیب بازیکن به حافظه می‌رود (رقابت منصفانه)
	if ai_brain != null and is_instance_valid(AetherWorld.leader):
		ai_brain.knowledge.note_player_hit(amount, maxi(1, foe.max_hp))
	if splitter and not _split_done and foe.current_hp > 0 and foe.current_hp <= foe.max_hp * 0.5:
		_split_done = true
		_mini_pending = true
	if is_boss:
		var desired := Rules.phase(foe.current_hp, foe.max_hp)
		while phase_index < desired and foe.current_hp > 0:
			phase_index += 1
			_delayed_spent = false
			_summon_pending += 2
			if phase_index == 2:
				# Phase 1 means the HP band 100% -> 66%, not the first attack.
				AetherWorld.unlock_doors(foe)
		if data.enrages and foe.current_hp <= foe.max_hp * 0.25:
			foe.enraged = true

func incoming_multiplier() -> float:
	return 1.5 if mode == KNEEL else 1.0

func attack_multiplier() -> float:
	return 1.35 if brutal else 1.0

func speed() -> float:
	var aura: bool = AetherWorld.aura_active and not is_boss and foe.global_position.distance_squared_to(AetherWorld.aura_origin) < 160000.0
	return data.move_speed * Rules.speed_multiplier(swift, AetherWorld.combat_clock < burst_until, aura)

func choose_target() -> void:
	var nearest: Node2D = null
	var highest: Node2D = null
	var best_distance := INF
	var best_damage := -1.0
	for candidate in AetherWorld.fighters:
		if not is_instance_valid(candidate) or not candidate.visible or not candidate.has_method("is_alive") or not candidate.call("is_alive"):
			continue
		var distance: float = foe.global_position.distance_squared_to(candidate.global_position)
		if distance < best_distance:
			best_distance = distance
			nearest = candidate
		if is_boss:
			var recent := 0.0
			for i in 64:
				if _source_nodes[i] == candidate and AetherWorld.combat_clock - _source_time[i] <= 10.0:
					recent += _source_damage[i]
			if recent > best_damage:
				best_damage = recent
				highest = candidate
		# حافظه مغز: هر دشمنِ دارای مغز، مهاجمان زنده را به‌یاد می‌سپارد
		if ai_brain != null:
			ai_brain.knowledge.remember(candidate)
	# رئیس: سهم آسیب اخیر، بقیه: نزدیک‌ترین؛ بیرون فایت: حافظه (recall) بر تعقیب کور می‌چربد
	foe.target = highest if is_boss and AetherWorld.event_attribution_ready and best_damage > 0.0 and rng.randf() < 0.7 else nearest

func tick(delta: float) -> void:
	if get_tree_paused() or not foe.is_alive():
		return
	var now: float = AetherWorld.combat_clock
	if now >= _next_target or not is_instance_valid(foe.target):
		_next_target = now + (2.0 if is_boss else 0.25)
		choose_target()
	if mode == KNEEL:
		timer -= delta
		foe.velocity = Vector2.ZERO
		if timer <= 0.0:
			mode = APPROACH
		return
	if foe.is_staggered():
		# Cancel, do not merely suspend a pending damage frame after parry.
		mode = RECOVER
		timer = 0.2
		_attack_pending = -1
		_volley_followup = 0
		foe.velocity = foe.velocity.move_toward(Vector2.ZERO, 1400.0 * delta)
		foe.move_and_slide()
		return
	if foe.knockback_timer > 0.0:
		foe.knockback_timer -= delta
		foe.velocity = foe.knockback
		foe.knockback = foe.knockback.move_toward(Vector2.ZERO, 1400.0 * delta)
		foe.move_and_slide()
		return
	if not is_instance_valid(foe.target):
		foe.velocity = Vector2.ZERO
		return
	var to: Vector2 = foe.target.global_position - foe.global_position
	var distance := to.length()
	if distance > data.detect_range * 1.5 and mode == APPROACH:
		foe.velocity = Vector2.ZERO
		return
	if not AetherWorld.fight_active:
		# Deferred to render: beginning a fight clears fixed arrays of all actors.
		return
	if data.morale_enabled:
		var allies := maxi(0, AetherWorld.active_count - 1) if foe.global_position.distance_squared_to(AetherWorld.center) < 90000.0 else 0
		courage = minf(100.0, courage + delta * (float(mini(allies, 3)) + (3.0 if AetherWorld.aura_active else 0.0)))
		var elite: bool = data.elite_affix_count > 0
		# --- IAUS: تصمیم فرار/تسلیم امتیازمحور؛ خروجی همان حالت‌های FLEE/KNEEL مجری فعلی ---
		if mode != FLEE and mode != KNEEL and now >= _flee_cooldown:
			var brain_call := false
			if ai_brain != null:
				ai_brain.knowledge.tick_sense(now, data.detect_range)
				ai_brain.knowledge.try_share(now, 300.0)
				var dist := INF
				if is_instance_valid(foe.target):
					dist = foe.global_position.distance_to(foe.target.global_position)
				var choice := ai_brain.decide_combat(float(foe.current_hp) / float(maxi(1, foe.max_hp)), courage, dist, allies, data.attack_range, now, elite, is_boss, foe.enraged)
				brain_call = true
				if choice == 3 and hp_low_enough_for_morale(): # KNEEL
					mode = KNEEL
					timer = 2.0
					_attack_pending = -1
					_volley_followup = 0
				elif choice == 2: # FLEE
					mode = FLEE
					timer = 4.0
					_attack_pending = -1
					_volley_followup = 0
			if not brain_call and Rules.may_flee(courage, elite, is_boss, foe.enraged):
				mode = FLEE
				timer = 4.0
				_attack_pending = -1
				_volley_followup = 0
	if mode == FLEE:
		timer -= delta
		foe.velocity = -to.normalized() * speed() * 1.15
		foe.move_and_slide()
		if timer <= 0.0:
			courage = maxf(courage, 35.0)
			_flee_cooldown = now + 4.0
			mode = APPROACH
		return
	if mode == WINDUP:
		timer -= delta
		foe.velocity = Vector2.ZERO
		if data.hazard_awareness and _hot and data.is_ranged:
			mode = APPROACH
			_attack_pending = -1
			return
		if timer <= 0.0:
			if (_move == 2 and is_boss) or _lunge_requested:
				mode = LUNGE
				timer = 0.65 if is_boss else 0.28
				_charge_hit = false
			else:
				_attack_pending = _move
				_pending_direction = _direction
				mode = RECOVER
				timer = foe._cooldown_time()
		return
	if mode == LUNGE:
		timer -= delta
		foe.velocity = _direction * data.lunge_speed
		foe.move_and_slide()
		if not _charge_hit and distance < data.attack_range and distance < 65.0:
			_charge_hit = true
			_attack_pending = 2 if is_boss else 0
			_pending_direction = _direction
		if timer <= 0.0 or foe.is_on_wall():
			if foe.is_on_wall() and is_boss:
				_ult_pending = true # render-only camera feedback
			mode = RECOVER
			timer = 0.7
		return
	if mode == RECOVER:
		timer -= delta
		foe.velocity = Vector2.ZERO
		if data.hazard_awareness and _hot and data.is_ranged:
			foe.velocity = -_hazard_direction * speed()
			foe.move_and_slide()
		if timer <= 0.0:
			mode = APPROACH
		return
	if data.pack_tactics:
		AetherWorld.coordination_open(foe)
	var can_attack: bool = distance <= data.attack_range
	if data.is_ranged:
		can_attack = distance >= 260.0 and distance <= 340.0 if data.pack_tactics else distance <= data.attack_range + 60.0
	if is_boss:
		can_attack = distance <= maxf(340.0, data.attack_range)
	if data.hazard_awareness and _hot and data.is_ranged:
		can_attack = false
	if can_attack and foe.attack_cooldown_timer <= 0.0 and _pattern_ready:
		if data.has_lunge and data.pack_tactics and not AetherWorld.coordination_open(foe):
			_move_toward(to, distance)
			return
		start_windup(to)
		return
	if data.has_lunge and not is_boss and distance > data.attack_range and distance < 230.0 and foe.lunge_cooldown_timer <= 0.0:
		if not data.pack_tactics or AetherWorld.coordination_open(foe):
			start_windup(to, true)
			foe.lunge_cooldown_timer = data.lunge_cooldown_sec
			return
	_move_toward(to, distance)

func get_tree_paused() -> bool:
	return not AetherWorld.combat_allowed()

func _move_toward(to: Vector2, distance: float) -> void:
	var direction := to.normalized()
	if data.pack_tactics and data.is_ranged:
		direction *= Rules.ranged_direction(distance)
	elif data.pack_tactics:
		var goal: Vector2 = foe.target.global_position + Rules.flank(slot_index, AetherWorld.melee_count, maxf(24.0, data.attack_range * 0.85))
		direction = (goal - foe.global_position).normalized()
	if data.hazard_awareness and _hot and data.is_ranged:
		direction = -_hazard_direction
	foe.velocity = direction * speed()
	foe.move_and_slide()

func start_windup(to: Vector2, lunge: bool = false) -> void:
	_lunge_requested = lunge
	_move = 0
	if is_boss:
		var pattern := _patterns[_pattern_cursor]
		_last_pattern = pattern
		_pattern_cursor += 1
		_move = (pattern * 2 + _pattern_variant) % (phase_index * 2)
		_pattern_variant = 1 - _pattern_variant
		if _move == _last_move:
			_move = (_move + 1) % (phase_index * 2)
		_last_move = _move
		if _pattern_cursor >= 3:
			_pattern_ready = false
		_delayed_this_swing = not _delayed_spent and AetherWorld.repeated_parries()
		if _delayed_this_swing:
			_delayed_spent = true
	_direction = to.normalized()
	var panic: bool = data.adaptive_pressure and AetherWorld.panic_dodges()
	timer = Rules.windup(data.heavy_telegraph or is_boss, panic, _delayed_this_swing)
	mode = WINDUP

func sense_hazards() -> void:
	_hot = false
	_hazard_valid = false
	if not data.hazard_awareness:
		return
	var closest := 40000.0
	for hazard in AetherWorld.hazards:
		if not is_instance_valid(hazard) or not hazard.call("aether_is_hot"):
			continue
		var offset: Vector2 = hazard.global_position - foe.global_position
		var distance := offset.length_squared()
		var radius: float = hazard.call("aether_radius")
		if distance <= radius * radius:
			_hot = true
		if distance < closest:
			closest = distance
			_hazard_direction = offset.normalized() if distance > 0.01 else Vector2.RIGHT
			_hazard_valid = true

func bias_knockback(target: Node2D) -> void:
	if data.hazard_awareness and data.brute_knockback and _hazard_valid and target.has_method("aether_apply_knockback"):
		var away: Vector2 = (target.global_position - foe.global_position).normalized()
		target.call("aether_apply_knockback", (away * 0.4 + _hazard_direction * 0.6).normalized() * 220.0)

# آیا روحیه اجازه تسلیم (زانو) می‌دهد؟ — آستانه هم‌راستا با آستانه فرار موجود
func hp_low_enough_for_morale() -> bool:
	return courage < 30.0 and not is_boss

func render() -> void:
	if not foe.is_alive() or get_tree_paused():
		return
	if not AetherWorld.fight_active and is_instance_valid(foe.target) and foe.global_position.distance_to(foe.target.global_position) <= data.detect_range:
		AetherWorld.begin_fight()
	if not _pattern_ready:
		_patterns = Rules.patterns(rng, _last_pattern)
		_pattern_cursor = 0
		_pattern_ready = true
	if _mini_pending:
		_mini_pending = false
		foe.aether_spawn_minis()
	if _summon_pending > 0:
		foe.aether_summon(_summon_pending, _summon_turn)
		_summon_turn += 1
		_summon_pending = 0
	if _ult_pending:
		_ult_pending = false
		var area: Node = foe.get_tree().get_first_node_in_group("combat_area")
		if area != null and area.has_method("shake_camera"):
			area.call("shake_camera", 0.65)
	if foe.is_staggered() or mode == FLEE:
		_attack_pending = -1
		_volley_followup = 0
	if _attack_pending >= 0:
		var action := _attack_pending
		_attack_pending = -1
		execute_move(action, _pending_direction)
	if _volley_followup > 0 and AetherWorld.combat_clock >= _followup_at:
		_volley_followup -= 1
		_followup_at = AetherWorld.combat_clock + 0.25
		foe.aether_volley(_direction.rotated(0.25), 3, 0.16, 1.0)
	if _visual != null:
		if mode == WINDUP:
			_visual_owned = true
			_visual.scale = _visual_scale * 1.08
			_visual.modulate = _visual_color.lerp(Color(1.0, 0.35, 0.25), 0.3 + 0.25 * sin(AetherWorld.combat_clock * 18.0))
		elif mode == KNEEL:
			_visual_owned = true
			_visual.scale = _visual_scale * Vector2(1.08, 0.8)
		elif _visual_owned:
			_visual_owned = false
			_visual.scale = _visual_scale
			_visual.modulate = _visual_color

func execute_move(action: int, direction: Vector2) -> void:
	if not is_instance_valid(foe.target):
		return
	if not is_boss:
		foe.deal_strike()
		return
	var matriarch: bool = data.boss_profile == "matriarch"
	match action:
		0: # Phase 1: aimed fan / venom fan.
			foe.aether_volley(direction, 5 if matriarch else 3, 0.18, 0.9 if matriarch else 1.0)
		1: # Phase 1: closing crescent / surrounding ring.
			if matriarch:
				foe.aether_volley(direction, 8, TAU / 8.0, 0.65)
			else:
				foe.aether_volley(direction, 5, 0.28, 0.75)
		2: # Phase 2: wall-slam / brood charge, movement handled in tick.
			foe.aether_contact_strike()
		3: # Phase 2: summon rotation / retreating brood volley.
			foe.aether_summon(2, _summon_turn)
			_summon_turn += 1
			if matriarch:
				foe.aether_volley(-direction, 3, 0.22, 1.1)
		4: # Phase 3 ultimate: furnace wheel / royal storm, then real opening.
			foe.aether_volley(direction, 12 if matriarch else 10, TAU / (12.0 if matriarch else 10.0), 0.8)
			mode = KNEEL
			timer = 2.5
			ToastManager.show_message("Now! Strike!", "warning", 2.5)
		5: # Phase 3: delayed crossfire / execution barrage.
			foe.aether_volley(direction.rotated(-0.25), 3, 0.16, 1.0)
			_volley_followup = 1
			_followup_at = AetherWorld.combat_clock + 0.25
	foe.attack_cooldown_timer = foe._cooldown_time()

func on_death() -> void:
	AetherWorld.notify_death(foe)
	if is_boss:
		AetherWorld.boss_hitstop()
