# ÙØ§ÛŒÙ„: player_controller.gd
# Ú©Ù†ØªØ±Ù„Ø± Ø±Ù‡Ø¨Ø± ØªÛŒÙ… Ø¯Ø± Ù…Ø¨Ø§Ø±Ø²Ù‡ Ø±ÛŒÙ„â€ŒØªØ§ÛŒÙ… (CharacterBody2D).
# Ø­Ø±Ú©ØªØŒ Ø¯Ø´ØŒ Ø­Ù…Ù„Ù‡ Ø³Ø¨Ú©/Ø³Ù†Ú¯ÛŒÙ†ØŒ ØªØ¹Ø§Ù…Ù„ Ùˆ Ø±Ø²ÙˆÙ†Ø§Ù†Ø³ Ø±Ø§ Ù…Ø¯ÛŒØ±ÛŒØª Ù…ÛŒâ€ŒÚ©Ù†Ø¯.
# ÙˆØ¶Ø¹ÛŒØªâ€ŒÙ‡Ø§ (Idle/Move/Dash/...) Ø§Ø² Ù‡Ù…ÛŒÙ† Ú©Ù†ØªØ±Ù„Ø± Ø§Ø³ØªÙØ§Ø¯Ù‡ Ù…ÛŒâ€ŒÚ©Ù†Ù†Ø¯.
class_name PlayerController
extends CharacterBody2D

const Balance := preload("res://data/game_balance.tres")

@export var character_data: CharacterData
@export var light_attack: AbilityData
@export var heavy_attack: AbilityData
@export var burst_link: ResonanceLinkData

# ÙˆØ¶Ø¹ÛŒØª Ø²Ù…Ø§Ù†â€ŒØ§Ø¬Ø±Ø§ÛŒ Ù…Ø¨Ø§Ø±Ø²Ù‡Ø› Ø§Ú¯Ø± ØµØ­Ù†Ù‡ Ù…Ø¨Ø§Ø±Ø²Ù‡ Ù†Ø¨Ø§Ø´Ø¯ null Ù…ÛŒâ€ŒÙ…Ø§Ù†Ø¯
var runtime: CombatantRuntimeState = null

# Ø§Ø±Ø¬Ø§Ø¹ Ø¨Ù‡ Ù…Ø§Ø´ÛŒÙ† ÙˆØ¶Ø¹ÛŒØª
@onready var state_machine: StateMachine = $StateMachine

# Ú©Ø´ Ø§Ù†ÛŒÙ…ÛŒØ´Ù† Ø§Ø³Ù¾Ø±Ø§ÛŒØª (Ø§Ú¯Ø± Visual Ø§Ø² Ù†ÙˆØ¹ AnimatedSprite2D Ø¨Ø§Ø´Ø¯)
var anim_visual: AnimatedSprite2D = null
var _anim_tex: Texture2D = null

# Ø¬Ù‡Øª Ø­Ø±Ú©Øª Ùˆ Ù†Ú¯Ø§Ù‡ ÙØ¹Ù„ÛŒ
var input_dir: Vector2 = Vector2.ZERO
var facing_direction: Vector2 = Vector2.DOWN
var dash_direction: Vector2 = Vector2.DOWN
var dash_cooldown_timer: float = 0.0
var spawn_position: Vector2 = Vector2.ZERO

# Ø¯Ø±Ø®ÙˆØ§Ø³Øªâ€ŒÙ‡Ø§ÛŒ ÙˆØ±ÙˆØ¯ÛŒ Ú©Ù‡ ÙˆØ¶Ø¹ÛŒØªâ€ŒÙ‡Ø§ Ù…ØµØ±Ù Ù…ÛŒâ€ŒÚ©Ù†Ù†Ø¯
var want_dash: bool = false
var want_light: bool = false
var want_heavy: bool = false
var want_parry: bool = false
var want_burst: bool = false
var want_ally: bool = false
var want_potion: bool = false
# Ø§Ù†ÛŒÙ…ÛŒØ´Ù† ÛŒÚ©â€ŒØ¨Ø§Ø±Ù…ØµØ±Ù (interact/burst/death) Ú©Ù‡ Ø±ÙˆÛŒ state machine Ø³ÙˆØ§Ø± Ù†Ù…ÛŒâ€ŒØ´ÙˆØ¯
var one_shot_anim: String = ""
var one_shot_timer: float = 0.0
# Ù¾Ù†Ø¬Ø±Ù‡ Ù¾Ø±ÛŒ ÙØ¹Ø§Ù„ Ùˆ Ú©ÙˆÙ„â€ŒØ¯Ø§ÙˆÙ† Ø¢Ù†
var parry_window_timer: float = 0.0
var parry_cooldown_timer: float = 0.0

# Ø¨Ø§ÙØ± ÙˆØ±ÙˆØ¯ÛŒ: Ø¯Ø±Ø®ÙˆØ§Ø³Øªâ€ŒÙ‡Ø§ Ù…Ø¯Øª Ú©ÙˆØªØ§Ù‡ÛŒ Ø²Ù†Ø¯Ù‡ Ù…ÛŒâ€ŒÙ…Ø§Ù†Ù†Ø¯ ØªØ§ Ø§Ø² Ù…ÛŒØ§Ù† hit-stop Ù‡Ù… Ø¹Ø¨ÙˆØ± Ú©Ù†Ù†Ø¯
# (Ù…Ù‚Ø¯Ø§Ø± Ø§Ø² game_balance.tres â†’ action_buffer_sec Ø¯Ø± _ready Ú©Ø´ Ù…ÛŒâ€ŒØ´ÙˆØ¯)
var buffer_timer: float = 0.0
var action_buffer_sec: float = 0.3
# Ø²Ù†Ø¬ÛŒØ±Ù‡ Ø­Ù…Ù„Ù‡ Ø³Ø¨Ú© (Û³ Ø¶Ø±Ø¨Ù‡ØŒ Ø³ÙˆÙ…ÛŒ Ù¾Ø§ÛŒØ§Ù†ÛŒ) â€” Ù…Ù‚Ø¯Ø§Ø± Ø§Ø² game_balance.tres
var chain_window_sec: float = 0.7
var chain_stage: int = 0
var chain_timer: float = 0.0

const ATTACK_ARC_DEGREES: float = 60.0

# Ø­Ø§Ù„Øª Ø¯ÙˆØ±Ø¨ÛŒÙ† (Ø§Ø² SceneManager ØªÙ†Ø¸ÛŒÙ… Ù…ÛŒâ€ŒØ´ÙˆØ¯)
var camera_mode: String = "top_down"
var gravity_scale: float = 1.0
var jump_velocity: float = -420.0
var air_dash_enabled: bool = true
var _side_scroll_velocity_y: float = 0.0
## Boost ÙˆØ§ÛŒØ³Ù¾ Ù‡Ù…ÛŒÙ† Ø§Ù„Ø§Ù† Ø¯Ø± Ø¬Ø±ÛŒØ§Ù† Ø§Ø³Øª (Ù¾Ù†Ø¬Ø±Ù‡â€ŒÛŒ Ú©ÙˆØªØ§Ù‡ Ø¶Ø±Ø¨Ù‡â€ŒÛŒ Ø¯ÙˆÙ…) â€” Ø¨Ø±Ø§ÛŒ Ù‡Ø§Ù„Ù‡â€ŒÛŒ Ù‡Ù…Ø±Ø§Ù‡
var boost_active: bool = false

# --- پرتاب دریچه‌ی بخار (فعل پیمایش — Pressure Row) ---
# مخزنِ ضربه: دریچه‌ی انداز این را پر می‌کند؛ _physics_process یک‌بار مصرفش می‌کند.
# رزرو ۰.0 یعنی «این چرخه فوران خورده» — قانونِ یک‌بارِ دریچه.
var launch_impulse_y: float = 0.0
var _launch_lock_timer: float = 0.0
# قفلِ کوتاه پس از پرتاب: قطعِ پرشِ متغیرِ بازیکن (رها کردن up) قوسِ پرتاب دریچه را نصف نمی‌کند.
const LAUNCH_LOCK_SEC := 0.5

# Ø§Ù„Ú¯ÙˆÛŒ Ø³Ø§ÛŒØ¯-Ø§Ø³Ú©Ø±ÙˆÙ„: Ú¯Ø±Ø§Ù†Ø´ ØªÙˆØ³Ø· _physics_process Ú©Ù†ØªØ±Ù„Ø± Ù‡Ø± ÙØ±ÛŒÙ… Ø±ÙˆÛŒ
# _side_scroll_velocity_y Ø§Ø¹Ù…Ø§Ù„ Ù…ÛŒâ€ŒØ´ÙˆØ¯Ø› Ø§Ø³ØªØªâ€ŒÙ‡Ø§ÛŒÛŒ Ú©Ù‡ Ø®ÙˆØ¯Ø´Ø§Ù† move_and_slide
# Ù…ÛŒâ€ŒØ²Ù†Ù†Ø¯ ÙÙ‚Ø· Ù‡Ù…ÛŒÙ† Ù…ØªØºÛŒØ± Ø±Ø§ Ù…ÛŒâ€ŒØ®ÙˆØ§Ù†Ù†Ø¯ (Idle/Move Ù‡Ù…Ø§Ù† Ø§Ù„Ú¯Ùˆ Ù‡Ø³ØªÙ†Ø¯).

# --- ÙØ§Ø² Û±: Ù¾Ú© Ø­Ø³ Ù¾Ø±Ø´ (Ø§Ø¹Ø¯Ø§Ø¯ Ø§Ø² research/platformer-companion) ---
## Ø«Ø§Ù†ÛŒÙ‡â€ŒÙ‡Ø§ÛŒ ÙØ±ØµØª Ù¾Ø±Ø´ Ø¨Ø¹Ø¯ Ø§Ø² ØªØ±Ú© Ù„Ø¨Ù‡ (coyote time)
var coyote_sec: float = 0.1
## Ù†Ú¯Ù‡â€ŒØ¯Ø§Ø´ØªÙ† Ø¯Ú©Ù…Ù‡ Ø¨Ø¹Ø¯ Ø§Ø² Ù¾Ø±Ø´ Ø§ÛŒÙ† Ù…Ø¯Øª Ø§ÙˆØ¬ Ø±Ø§ Ø§Ø¯Ø§Ù…Ù‡ Ù…ÛŒâ€ŒØ¯Ù‡Ø¯Ø› Ø±Ù‡Ø§ Ú©Ø±Ø¯Ù† Ù‚Ø·Ø¹ Ù…ÛŒâ€ŒÚ©Ù†Ø¯
var variable_jump_sec: float = 0.2
## Ú¯Ø±Ø§Ù†Ø´ Ù†ØµÙÙ‡ Ù†Ø²Ø¯ÛŒÚ© Ø§ÙˆØ¬ (Ø¢ÙˆÛŒØ®ØªÚ¯ÛŒ)
var apex_hang: bool = true
## Ø²Ù…Ø§Ù† Ø¨Ø§ÙØ± Ù¾Ø±Ø´ (ÙØ´Ø§Ø± Ù¾ÛŒØ´ Ø§Ø² ÙØ±ÙˆØ¯ Ù‡Ù… Ù¾Ø±Ø´ Ø«Ø¨Øª Ù…ÛŒâ€ŒØ´ÙˆØ¯)
var jump_buffer_sec: float = 0.15
var _coyote_timer: float = 0.0
var _jump_hold_timer: float = -1.0   # -1 = Ù¾Ø±Ø´ÛŒ Ø¯Ø± Ø¬Ø±ÛŒØ§Ù† Ù†ÛŒØ³Øª
var _jump_buf_timer: float = 0.0
var _was_on_floor: bool = false
## Ø¢Ø®Ø±ÛŒÙ† Ù¾Ø±Ø´: Ø§Ø±ØªÙØ§Ø¹ Ùˆ Ù…Ø¯Øª â€” Ø¨Ø±Ø§ÛŒ ØªØ³Øª Ù¾Ø°ÛŒØ±Ø´ ÙØ§Ø² Û±
var last_jump_peak_height: float = 0.0
var last_jump_air_time: float = 0.0

func _ready() -> void:
	add_to_group("player")
	add_to_group("leader")
	GroundShadow.attach(self)  # سایهٔ تماس زیر پا (کامپوننت مشترک)
	spawn_position = global_position
	# Ù¾Ú© Ø­Ø³ Ø§Ø² Ù…Ù†Ø¨Ø¹ Ø­Ù‚ÛŒÙ‚Øª ÙˆØ§Ø­Ø¯ (game_balance.tres)
	action_buffer_sec = Balance.action_buffer_sec
	chain_window_sec = Balance.chain_window_sec
	jump_buffer_sec = Balance.jump_buffer_sec
	coyote_sec = Balance.coyote_sec
	variable_jump_sec = Balance.variable_jump_sec
	apex_hang = Balance.apex_hang
	anim_visual = get_node_or_null("Visual") as AnimatedSprite2D
	call_deferred("_spawn_pressure_gauge")

# Ú¯ÛŒØ¬ ÙØ´Ø§Ø±/Ø±Ø²ÙˆÙ†Ø§Ù†Ø³: ÛŒÚ© Ø¨Ø§Ø± Ø¯Ø± Ù‡Ø± ØµØ­Ù†Ù‡ØŒ Ù„Ø§ÛŒÙ‡ UI Ù…Ø³ØªÙ‚Ù„ Ø§Ø² Ù…Ø±Ú¯/ØªØ¹ÙˆÛŒØ¶ Ø¨Ø§Ø²ÛŒÚ©Ù†
func _spawn_pressure_gauge() -> void:
	var scene := get_tree().current_scene
	if scene == null or scene.has_node("GaugeLayer"):
		return
	var layer := CanvasLayer.new()
	layer.name = "GaugeLayer"
	layer.layer = 5
	scene.add_child(layer)
	layer.add_child(load("res://scripts/ui/pressure_gauge.gd").new())

func _process(_delta: float) -> void:
	_update_sprite_anim()

# Ø§Ù†ØªØ®Ø§Ø¨ Ø§Ù†ÛŒÙ…ÛŒØ´Ù† Ø§Ø² Ø±ÙˆÛŒ ÙˆØ¶Ø¹ÛŒØª Ùˆ Ø¬Ù‡Øª (Ø¨Ø§ ØªØ¹ÙˆÛŒØ¶ Ú©Ø§Ø±Ø§Ú©ØªØ± Ù‡Ù… Ú©Ø§Ø± Ù…ÛŒâ€ŒÚ©Ù†Ø¯)
# Ø³Øª production (Ø­Ø±ÙˆÙ Ú©ÙˆÚ†Ú©) Ø¯Ø± Ø¨Ø±Ø§Ø¨Ø± fallback Ù‚Ø¯ÛŒÙ…ÛŒ (Ø­Ø±ÙˆÙ Ø¨Ø²Ø±Ú¯) â€” Mira Ø³Ø§Ù„Ù… Ù…ÛŒâ€ŒÙ…Ø§Ù†Ø¯
var _using_production: bool = false
var _last_anim_state: String = ""

func _update_sprite_anim() -> void:
	if anim_visual == null or character_data == null:
		return
	var rebuilt := false
	if _anim_tex != character_data.sprite_sheet:
		_anim_tex = character_data.sprite_sheet
		if _anim_tex == null:
			return
		_using_production = false
		if character_data.anim_style == "aether_swordsman" and not character_data.animation_resource_path.is_empty():
			var production_frames := load(character_data.animation_resource_path) as SpriteFrames
			if production_frames != null:
				anim_visual.sprite_frames = production_frames
				anim_visual.scale = character_data.animation_scale
				_using_production = true
				rebuilt = true
		if not _using_production:
			anim_visual.sprite_frames = SpriteAnimBuilder.build_adventurer(_anim_tex)
			rebuilt = true
	if state_machine.current_state == null or anim_visual.sprite_frames == null:
		return
	var state_name := state_machine.current_state.name
	# ØªØ¹ÙˆÛŒØ¶ ÙˆØ¶Ø¹ÛŒØª â†’ Ø­ØªÙ…Ø§Ù‹ Ø§Ù†ÛŒÙ…ÛŒØ´Ù† ÛŒÚ©â€ŒØ¨Ø§Ø±Ù…ØµØ±Ù Ø±Ø§ Ø§Ø² Ø§ÙˆÙ„ Ù¾Ø®Ø´ Ú©Ù†
	# (non-loop Ø¨Ø¹Ø¯ Ø§Ø² Ù¾Ø§ÛŒØ§Ù† Ø§Ø³Ù…Ø´ Ø¹ÙˆØ¶ Ù†Ù…ÛŒâ€ŒØ´ÙˆØ¯Ø› play Ø¯ÙˆØ¨Ø§Ø±Ù‡ Ù„Ø§Ø²Ù… Ø§Ø³Øª)
	var state_changed := state_name != _last_anim_state
	_last_anim_state = state_name
	if _using_production:
		_update_production_anim(rebuilt or state_changed)
		return
	var kind := "Idle"
	match state_machine.current_state.name:
		"Move", "Dash":
			kind = "Run"
		"LightAttack", "HeavyAttack":
			kind = "Attack"
	var anim_name := "%s_%s" % [kind, _dir_suffix()]
	if not anim_visual.sprite_frames.has_animation(anim_name):
		return
	# حمله در ست fallback هم (مثل production) باید کامل داخل پنجرهٔ وضعیت جا شود؛
	# وگرنه وسطِ چرخهٔ ضربه قطع میشود و فریمِ ضربه هرگز دیده نمیشود.
	var tempo := 1.0
	if kind == "Attack":
		var window := _heavy_window_sec() if state_machine.current_state.name == "HeavyAttack" else _light_window_sec()
		tempo = _state_tempo("Attack", window, _dir_suffix())
	anim_visual.speed_scale = tempo
	if rebuilt or anim_visual.animation != anim_name:
		anim_visual.play(anim_name)

func _update_production_anim(rebuilt: bool) -> void:
	# Ú˜Ø³Øª ÛŒÚ©â€ŒØ¨Ø§Ø±Ù…ØµØ±Ù Â«Ø´Ø¨Ø­Â» Ù†Ø´ÙˆØ¯: Ø¨Ø§ Ø­Ø±Ú©Øª/Ø­Ù…Ù„Ù‡/Ø¯Ø´ ÙÙˆØ±Ø§Ù‹ Ù‚Ø·Ø¹ Ø´ÙˆØ¯
	if not one_shot_anim.is_empty() and (input_dir != Vector2.ZERO or want_light or want_heavy or want_dash):
		one_shot_anim = ""
		one_shot_timer = 0.0
	# Ø§Ù†ÛŒÙ…ÛŒØ´Ù† ÛŒÚ©â€ŒØ¨Ø§Ø±Ù…ØµØ±Ù Ø§ÙˆÙ„ÙˆÛŒØª Ø¯Ø§Ø±Ø¯
	if not one_shot_anim.is_empty():
		var shot := "%s_%s" % [one_shot_anim, _dir_suffix_prod()]
		# Ø¯Ø± Ø­ÛŒÙ† ÛŒÚ©â€ŒØ¨Ø§Ø±Ù…ØµØ±ÙØŒ ØªØ¹ÙˆÛŒØ¶ ÙˆØ¶Ø¹ÛŒØª play Ø±Ø§ restart Ù†Ú©Ù†Ø¯
		# (Ø±Ø§Ù‡â€ŒØ±ÙØªÙ† Ø±ÙˆÛŒ Ú˜Ø³Øª ØªÙ…Ø§Ù…â€ŒÙ†Ø´Ø¯Ù‡ Ù†Ù‡Ø› Ù¾Ø§ÛŒØ§Ù† = ÙØ±ÛŒÙ… Ø¢Ø®Ø± Ù…ÛŒâ€ŒÙ…Ø§Ù†Ø¯)
		if anim_visual.sprite_frames.has_animation(shot) and (rebuilt or anim_visual.animation != shot):
			anim_visual.play(shot)
		return
	var kind := "idle"
	match state_machine.current_state.name:
		"Move":
			kind = "run"
		"Dash":
			kind = "dodge"
		"LightAttack":
			kind = "attack"
		"HeavyAttack":
			kind = "run_attack"
		"Hurt":
			kind = "hurt"
		"Parry":
			kind = "adjust_goggles"
	# Ø³Ø§ÛŒØ¯-Ø§Ø³Ú©Ø±ÙˆÙ„: Ù‡Ø± ÙˆØ¶Ø¹ÛŒØª ØºÛŒØ±Ø­Ù…Ù„Ù‡â€ŒØ§ÛŒ Ø¯Ø± Ù‡ÙˆØ§ = Ú˜Ø³Øª Ù¾Ø±Ø´ (Ø³Ù‚ÙˆØ·/Ø¯Ø´ Ù‡ÙˆØ§ÛŒÛŒ Ù‡Ù… Ø®ÙˆØ§Ù†Ø§ Ø¨Ù…Ø§Ù†Ø¯)
	if camera_mode == "side_scroll" and not is_on_floor() \
			and state_machine.current_state.name in ["Move", "Idle", "Dash", "Hurt", "Parry"]:
		kind = "jump"
	# Ø²Ø¯Ù† Ø¶Ø±Ø¨Ù‡ Ø¯Ø± Ù‡ÙˆØ§ Â— ÙÙ‚Ø· Ø¯Ø± Ø³Ø§ÛŒØ¯-Ø§Ø³Ú©Ø±ÙˆÙ„Ø› Ø¯Ø± Ù†Ù…Ø§ÛŒ Ø§Ø² Ø¨Ø§Ù„Ø§ Ú©Ù Ù‡ÛŒÚ† Ù¾Ù‡Ù†ÛŒ Ù…Ø§Ù†Ø¹ Ù†ÛŒØ³ØªØŒ is_on_floor()
	# Ù‡Ù…ÛŒØ´Ù‡ false Ø§Ø³Øª Ùˆ Ø§ÛŒÙ† Ø´Ø±Ø· Ø¨Ø§Ø¹Ø« Ù…ÛŒâ€ŒØ´Ø¯ Ù‡Ø± Ø¶Ø±Ø¨Ù‡ Ø¨Ø§ Ú˜Ø³Øª Â«Ù¾Ø±Ø´Â» (Ø¯Ø³Øª Ø¨Ø§Ù„Ø§) Ù¾Ø®Ø´ Ø´ÙˆØ¯.
	if camera_mode == "side_scroll" and kind in ["attack", "run_attack"] and not is_on_floor():
		kind = "jump"
	var anim_name := "%s_%s" % [kind, _dir_suffix_prod()]
	if not anim_visual.sprite_frames.has_animation(anim_name) and kind == "dodge":
		anim_name = "run_%s" % _dir_suffix_prod()
	if not anim_visual.sprite_frames.has_animation(anim_name):
		return
	# Ø­Ù…Ù„Ù‡/Ø¢Ø³ÛŒØ¨/Ù¾Ø±ÛŒ non-loop Ù‡Ø³ØªÙ†Ø¯: Ø§Ú¯Ø± ØªÙ…Ø§Ù… Ø´Ø¯Ù‡ ÛŒØ§ ØªØ§Ø²Ù‡ ÙˆØ§Ø±Ø¯ Ø´Ø¯ÛŒÙ…ØŒ Ø¯ÙˆØ¨Ø§Ø±Ù‡ play Ú©Ù†
	# Ø³ÛŒÙ†Ú© Ú¯ÛŒÙ…â€ŒÙ¾Ù„ÛŒ â†” Ø§Ù†ÛŒÙ…ÛŒØ´Ù†: Ø³Ø±Ø¹Øª Ø·ÙˆØ±ÛŒ Ú©Ù‡ Ø§Ù†ÛŒÙ…ÛŒØ´Ù† Ø¯Ù‚ÛŒÙ‚Ø§Ù‹ Ù‡Ù…â€ŒØ§Ù†Ø¯Ø§Ø²Ù‡ Ù¾Ù†Ø¬Ø±Ù‡ ÙˆØ¶Ø¹ÛŒØª ØªÙ…Ø§Ù… Ø´ÙˆØ¯
	var tempo := 1.0
	match kind:
		"dodge":
			tempo = _state_tempo("dodge", DASH_WINDOW_SEC)
		"hurt":
			tempo = _state_tempo("hurt", HURT_WINDOW_SEC)
		"adjust_goggles":
			tempo = _state_tempo("adjust_goggles", PARRY_WINDOW_SEC)
		"attack":
			tempo = _state_tempo("attack", _light_window_sec())
		"run_attack":
			tempo = _state_tempo("run_attack", _heavy_window_sec())
	anim_visual.speed_scale = tempo
	# Ø§Ú¯Ø± Ù‡Ù…ÛŒÙ† ÙØ±ÛŒÙ… force-play Ø´Ø¯Ù‡ (begin_light_attack)ØŒ Ø¯ÙˆØ¨Ø§Ø±Ù‡ restart Ù†Ú©Ù†
	if rebuilt:
		anim_visual.play(anim_name)
		return
	# یک‌بارمصرف که تمام شد، فریم آخر می‌ماند؛ play دوباره = پرش به فریم آماده‌باش (دست بالا می‌پرد)
	if anim_visual.animation != anim_name:
		anim_visual.play(anim_name)
	_update_wisp_ready()

# --- Ù‡Ù…â€ŒØ®ÙˆØ§Ù†ÛŒ Ø¨ØµØ±ÛŒ ÙˆØ§ÛŒØ³Ù¾: Ù‡Ø§Ù„Ù‡â€ŒÛŒ Ø§ØªØ± ÙÙ‚Ø· ÙˆÙ‚ØªÛŒ Ø±ÙˆØ´Ù† Ú©Ù‡ Boost Ø¯Ø± Ø¯Ø³ØªØ±Ø³ Ø§Ø³Øª ---
# (Ø§Ù„Ú¯ÙˆÛŒ HK/Souls: Ø³Ù„Ø§Ø­/Ù‡Ù…Ø±Ø§Ù‡ Ù‡Ù…ÛŒØ´Ù‡ ÙˆØ¶Ø¹ÛŒØª Ø§Ú©Ø´Ù† Ø¨Ø¹Ø¯ÛŒ Ø±Ø§ Ù†Ø´Ø§Ù† Ø¯Ù‡Ø¯ â€” F2 Ø®ÙˆØ§Ù†Ø§ÛŒÛŒ)
func _update_wisp_ready() -> void:
	if camera_mode != "side_scroll":
		return
	var comp := _companion_ref()
	if comp == null or comp.get_node_or_null("Visual") == null:
		return
	var visual := comp.get_node("Visual") as CanvasItem
	if _wisp_boost_ready():
		visual.self_modulate = Color(0.75, 1.0, 0.95, 1.0)   # Ù‡Ø§Ù„Ù‡â€ŒÛŒ ÙÛŒØ±ÙˆØ²Ù‡â€ŒØ§ÛŒ = F Ø¢Ù…Ø§Ø¯Ù‡
	elif not boost_active:
		visual.self_modulate = Color.WHITE

func _clear_wisp_ready() -> void:
	var comp := _companion_ref()
	if comp != null and comp.get_node_or_null("Visual") != null:
		(comp.get_node("Visual") as CanvasItem).self_modulate = Color.WHITE

# Ù¾Ø®Ø´ Ø§Ù†ÛŒÙ…ÛŒØ´Ù† ÛŒÚ©â€ŒØ¨Ø§Ø±Ù…ØµØ±ÙØ› Ù¾Ø³ Ø§Ø² Ù¾Ø§ÛŒØ§Ù† Ø¨Ù‡ Ø­Ø§Ù„Øª Ø¹Ø§Ø¯ÛŒ Ø¨Ø±Ù…ÛŒâ€ŒÚ¯Ø±Ø¯Ø¯
func play_one_shot(anim_base: String, duration_sec: float = 0.6) -> void:
	if anim_visual == null or anim_visual.sprite_frames == null or not _using_production:
		return
	one_shot_anim = anim_base
	one_shot_timer = duration_sec
	anim_visual.speed_scale = 1.0
	# ÛŒÚ©â€ŒØ¨Ø§Ø±Ù…ØµØ±Ù Ú©Ø§Ù…Ù„ Ù¾Ø®Ø´ Ø´ÙˆØ¯Ø› Ù†Ù‡ Ø§ÛŒÙ†Ú©Ù‡ ÙˆØ³Ø· Ú˜Ø³Øª Ù‚Ø·Ø¹ Ø´ÙˆØ¯
	var shot := "%s_%s" % [anim_base, _dir_suffix_prod()]
	if anim_visual.sprite_frames.has_animation(shot):
		var frames := anim_visual.sprite_frames.get_frame_count(shot)
		var fps := anim_visual.sprite_frames.get_animation_speed(shot)
		if frames > 0 and fps > 0.0:
			var length := float(frames) / fps
			if length > one_shot_timer:
				one_shot_timer = length

func _dir_suffix() -> String:
	if facing_direction.y > 0.5:
		return "DOWN"
	if facing_direction.y < -0.5:
		return "TOP"
	if facing_direction.x > 0.0:
		return "RIGHT"
	return "LEFT"

func _dir_suffix_prod() -> String:
	if facing_direction.y > 0.5:
		return "down"
	if facing_direction.y < -0.5:
		return "up"
	if facing_direction.x > 0.0:
		return "right"
	return "left"

# --- Ø³ÛŒÙ†Ú© Ø§Ù†ÛŒÙ…ÛŒØ´Ù† â†” Ú¯ÛŒÙ…â€ŒÙ¾Ù„ÛŒ ---
# Ù¾Ù†Ø¬Ø±Ù‡â€ŒÙ‡Ø§ÛŒ ÙˆØ¶Ø¹ÛŒØª (Ù‡Ù…Ø§Ù‡Ù†Ú¯ Ø¨Ø§ ÙØ§ÛŒÙ„â€ŒÙ‡Ø§ÛŒ state) Ø¨Ø±Ø§ÛŒ Ù…Ù‚ÛŒØ§Ø³â€ŒÚ©Ø±Ø¯Ù† Ø³Ø±Ø¹Øª Ø§Ù†ÛŒÙ…ÛŒØ´Ù†
const DASH_WINDOW_SEC := 0.18
const HURT_WINDOW_SEC := 0.25
const PARRY_WINDOW_SEC := 0.25

# طول انیمیشن یک حرکت (ثانیه در سرعت ۱) با پسوند جهت دلخواه،
# چون ست production (attack_right) و ست fallback (Attack_RIGHT) نام‌های متفاوتی دارند.
func _gesture_len(kind: String, suffix: String) -> float:
	if anim_visual == null or anim_visual.sprite_frames == null:
		return 0.0
	var anim_name := "%s_%s" % [kind, suffix]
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

func _prod_len(kind: String) -> float:
	if not _using_production:
		return 0.0
	return _gesture_len(kind, _dir_suffix_prod())

## سقفِ سرعت پخش، فقط تورِ ایمنی (بالاترین نیاز فعلی: dash، ۱٫۰s ÷ ۰٫۱۸s ≈ ۵٫۶×).
## چرا سقفِ ۲× برداشته شد: طول attack در ست swordsman برابر ۱٫۲s است (فریمِ آماده‌باش ۰٫۵s)
## و پنجرهٔ حملهٔ سبک ۰٫۳۲s؛ با سقفِ ۲× فقط ۳ فریم از ۸ فریم (همه آماده‌باش/پیچ) روی صفحه
## می‌آمد و فریمِ کشیدگی شمشیر هرگز دیده نمی‌شد. حالا کل چرخهٔ ۸ فریمی داخل پنجره پخش می‌شود.
const MAX_ANIM_SPEED_SCALE := 6.0

func _state_tempo(kind: String, window_sec: float, suffix: String = "") -> float:
	if window_sec <= 0.0:
		return 1.0
	var dir := suffix if not suffix.is_empty() else _dir_suffix_prod()
	var length := _gesture_len(kind, dir)
	return clampf(length / window_sec, 1.0, MAX_ANIM_SPEED_SCALE) if length > 0.0 else 1.0

func _light_window_sec() -> float:
	return light_attack.duration_sec if light_attack != null else 0.28

func _heavy_window_sec() -> float:
	return heavy_attack.duration_sec if heavy_attack != null else 0.5

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_try_interact()
		return
	if event.is_action_pressed("dash"):
		want_dash = true
		buffer_timer = action_buffer_sec
	elif event.is_action_pressed("light_attack"):
		want_light = true
		buffer_timer = action_buffer_sec
		if event is InputEventMouseButton:
			_face_mouse()
	elif event.is_action_pressed("heavy_attack"):
		want_heavy = true
		buffer_timer = action_buffer_sec
		if event is InputEventMouseButton:
			_face_mouse()
	elif event.is_action_pressed("burst"):
		want_burst = true
		buffer_timer = action_buffer_sec
	elif event.is_action_pressed("companion_special"):
		want_ally = true
		buffer_timer = action_buffer_sec
	elif event.is_action_pressed("use_potion"):
		want_potion = true
		buffer_timer = action_buffer_sec
	elif event.is_action_pressed("quest_log"):
		toggle_quest_log()
	elif event.is_action_pressed("parry"):
		buffer_parry()
	elif event.is_action_pressed("mark_target"):
		try_mark()

# Ø¯Ø±Ø®ÙˆØ§Ø³Øª Ù¾Ø±ÛŒ (Ø¨Ø§ÙØ± Ù…Ø«Ù„ Ø¨Ù‚ÛŒÙ‡)
func buffer_parry() -> void:
	want_parry = true
	buffer_timer = action_buffer_sec

# Ø§Ø³ØªÙØ§Ø¯Ù‡ Ø§Ø² Ù…Ø¹Ø¬ÙˆÙ† (Ù…ÙˆØ¬ÙˆØ¯ÛŒ ØªÛŒÙ…)
func use_potion() -> void:
	if runtime == null or not runtime.is_alive():
		return
	var item := PartyManager.take_item(PartyManager.PotionPath)
	if item == null:
		show_note("No potions left!", "warning")
		return
	runtime.current_hp = mini(runtime.max_hp, runtime.current_hp + item.heal_hp)
	AetherWorld.report_potion(self)
	show_note("Potion used (+%d HP)" % item.heal_hp, "success")

# Ø¨Ø§Ø²/Ø¨Ø³ØªÙ‡ Ú©Ø±Ø¯Ù† Ù„Ø§Ú¯ Ú©ÙˆØ¦Ø³Øª
func toggle_quest_log() -> void:
	var panel := get_tree().get_first_node_in_group("quest_panel")
	if panel != null and panel.has_method("toggle"):
		panel.call("toggle")

# Ù‡Ù†Ú¯Ø§Ù… Ø­Ù…Ù„Ù‡ Ø¨Ø§ Ù…ÙˆØ³ØŒ Ø§ÙˆÙ„ Ø¨Ù‡ Ø³Ù…Øª Ù†Ø´Ø§Ù†Ú¯Ø± Ù†Ú¯Ø§Ù‡ Ù…ÛŒâ€ŒÚ©Ù†Ø¯ (Ø¨Ø¹Ø¯ aim-assist Ø¯Ù‚ÛŒÙ‚Ø´ Ù…ÛŒâ€ŒÚ©Ù†Ø¯)
func _face_mouse() -> void:
	var to_mouse: Vector2 = get_global_mouse_position() - global_position
	if to_mouse.length() > 4.0:
		facing_direction = to_mouse.normalized()

func _physics_process(delta: float) -> void:
	_read_move_input()
	if camera_mode == "side_scroll":
		_apply_gravity(delta)
		_handle_jump(delta)
		_track_jump_telemetry(delta)
		if is_on_floor():
			_reset_wisp_boost()
		boost_active = _boost_active_timer > 0.0
		if boost_active:
			_boost_active_timer -= delta
		if _launch_lock_timer > 0.0:
			_launch_lock_timer -= delta
		# پرتاب دریچه‌ی بخار: اعمالِ ضربه‌ی ذخیره‌شده — حتی در کف (انداز از زمینِ واقعی می‌پراند)
		if launch_impulse_y != 0.0:
			_side_scroll_velocity_y = launch_impulse_y
			launch_impulse_y = 0.0
			_in_jump = true
			_jump_hold_timer = -1.0
			_launch_lock_timer = LAUNCH_LOCK_SEC
			AudioManager.play_synth("boost")
	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer -= delta
	if _boost_cd_timer > 0.0:
		_boost_cd_timer -= delta
	if _boost_fail_note_cd > 0.0:
		_boost_fail_note_cd -= delta
	if _vent_cd_timer > 0.0:
		_vent_cd_timer -= delta
	if buffer_timer > 0.0:
		buffer_timer -= delta
		if buffer_timer <= 0.0:
			want_dash = false
			want_light = false
			want_heavy = false
			want_parry = false
			want_burst = false
			want_ally = false
			want_potion = false
	# Ø§Ú©Ø´Ù†â€ŒÙ‡Ø§ÛŒ ÙÙˆØ±ÛŒ Ø¨Ø§ÙØ±Ø´Ø¯Ù‡ (Ø®Ø§Ø±Ø¬ Ø§Ø² state machine)
	if want_burst and runtime != null and runtime.is_alive():
		want_burst = false
		try_burst()
	if want_ally and runtime != null and runtime.is_alive():
		want_ally = false
		if camera_mode == "side_scroll":
			# F Ù‡ÙˆØ§ÛŒÛŒ Ø¯Ø± _handle_jump Ù…ØµØ±Ù Ù…ÛŒâ€ŒØ´ÙˆØ¯Ø› Ø§ÛŒÙ†â€ŒØ¬Ø§ ÙÙ‚Ø· ÙØ´Ø§Ø± Ø±ÙˆÛŒ Ø²Ù…ÛŒÙ† Ø§Ø³Øª â†’ Ø¢Ù…ÙˆØ²Ø´
			if is_on_floor() and _boost_fail_note_cd <= 0.0:
				_boost_fail_note_cd = Balance.boost_fail_note_cd_sec
				show_note("Wisp Boost works mid-air â€” jump first!", "info")
		elif runtime.overheat_armed and _vent_cd_timer <= 0.0:
			# Ø§ÙˆÙ„ÙˆÛŒØª F: Ø§Ú¯Ø± Ø¯ÛŒÚ¯ Ø¯Ø§Øº Ø§Ø³Øª â†’ Vent (Ø¯Ø±ÛŒÚ†Ù‡ Ø§Ø·Ù…ÛŒÙ†Ø§Ù†)ØŒ ÙˆÚ¯Ø±Ù†Ù‡ Ø§Ø³Ù¾Ø´ÛŒØ§Ù„ Ù‡Ù…Ø±Ø§Ù‡
			_vent_overheat()
		else:
			trigger_companion_special()
	if want_potion and runtime != null and runtime.is_alive():
		want_potion = false
		use_potion()
	if one_shot_timer > 0.0:
		one_shot_timer -= delta
		if one_shot_timer <= 0.0:
			one_shot_anim = ""
	if parry_window_timer > 0.0:
		parry_window_timer -= delta
		if parry_window_timer <= 0.0:
			_clear_parry_visual()
	if parry_cooldown_timer > 0.0:
		parry_cooldown_timer -= delta
	var chain_window := chain_window_sec
	if light_attack != null:
		chain_window = light_attack.chain_window_sec
	if chain_timer > 0.0:
		chain_timer -= delta
		if chain_timer <= 0.0:
			chain_stage = 0
	if runtime != null:
		runtime.tick(delta)
		_update_overheat(delta)

func _read_move_input() -> void:
	input_dir = Vector2.ZERO
	if Input.is_action_pressed("move_up"):
		input_dir.y -= 1
	if Input.is_action_pressed("move_down"):
		input_dir.y += 1
	if Input.is_action_pressed("move_left"):
		input_dir.x -= 1
	if Input.is_action_pressed("move_right"):
		input_dir.x += 1
	if input_dir != Vector2.ZERO:
		input_dir = input_dir.normalized()
	if camera_mode == "side_scroll":
		# Ø¯Ø± Ø­Ø§Ù„Øª Ø³Ø§ÛŒØ¯-Ø§Ø³Ú©Ø±ÙˆÙ„ ÙÙ‚Ø· Ø§ÙÙ‚ÛŒ
		input_dir.y = 0.0
		if input_dir != Vector2.ZERO:
			input_dir = input_dir.normalized()
			# Ù†Ú¯Ø§Ù‡ ÙÙ‚Ø· Ø¨Ø§ ÙˆØ±ÙˆØ¯ÛŒ Ø§ÙÙ‚ÛŒ Ø¹ÙˆØ¶ Ø´ÙˆØ¯Ø› Ø¹Ù…ÙˆØ¯ÛŒ ÛŒØ¹Ù†ÛŒ Ù¾Ø±Ø´ØŒ Ù†Ù‡ Ú†Ø±Ø®Ø´ Ø§Ø³Ù¾Ø±Ø§ÛŒØª
			facing_direction = input_dir
	elif input_dir != Vector2.ZERO:
		# ØªØ§Ù¾-Ø¯Ø§ÙˆÙ†: Ù†Ú¯Ø§Ù‡ Ø¨Ø§ Ø¬Ù‡Øª Ø±Ø§Ù‡â€ŒØ±ÙØªÙ† Ø¹ÙˆØ¶ Ø´ÙˆØ¯ â€” ÙˆÚ¯Ø±Ù†Ù‡ Ø§Ø³Ù¾Ø±Ø§ÛŒØª Ù‡Ù…ÛŒØ´Ù‡ Ø±Ùˆ Ø¨Ù‡ Ù¾Ø§ÛŒÛŒÙ† Ù…ÛŒâ€ŒÙ…Ø§Ù†Ø¯
		# (Ù…ÙˆØ³ ÙÙ‚Ø· Ù‡Ù†Ú¯Ø§Ù… Ø­Ù…Ù„Ù‡ Ø¬Ù‡Øª Ù…ÛŒâ€ŒØ¯Ù‡Ø¯Ø› Ø§ÛŒÙ†Ø¬Ø§ Ø¬Ù‡ØªÙ Ø­Ø±Ú©Øª Ø­Ø±Ù Ø¢Ø®Ø± Ø±Ø§ Ù…ÛŒâ€ŒØ²Ù†Ø¯)
		facing_direction = input_dir

# --- Ø¯Ø´ ---
func can_dash() -> bool:
	if runtime == null or character_data == null:
		return false
	if dash_cooldown_timer > 0.0:
		return false
	return runtime.current_pressure >= character_data.dash_pressure_cost

func begin_dash() -> void:
	want_dash = false
	dash_direction = facing_direction
	if input_dir != Vector2.ZERO:
		dash_direction = input_dir
	if camera_mode == "side_scroll":
		# Ø¯Ø´ ÙÙ‚Ø· Ø§ÙÙ‚ÛŒ Ø¯Ø± Ø­Ø§Ù„Øª Ø³Ø§ÛŒØ¯-Ø§Ø³Ú©Ø±ÙˆÙ„
		dash_direction.y = 0.0
		if dash_direction != Vector2.ZERO:
			dash_direction = dash_direction.normalized()
		# Ø³Ù‚ÙˆØ·Ù Ù¾ÛŒØ´ Ø§Ø² Ø¯Ø´ Ø­ÙØ¸ Ø´ÙˆØ¯Ø› Ø¯Ø´ Ø±ÙˆÛŒ Ø¢Ù† Ø³ÙˆØ§Ø± Ù…ÛŒâ€ŒØ´ÙˆØ¯ (Ù†Ù‡ Ø§Ù†Ø¬Ù…Ø§Ø¯ Ø¹Ù…ÙˆØ¯ÛŒ)
		velocity.y = _side_scroll_velocity_y
	runtime.spend_pressure(character_data.dash_pressure_cost)
	EventBus.pressure_changed.emit(runtime.combatant_id, runtime.current_pressure, runtime.max_pressure)
	dash_cooldown_timer = character_data.dash_cooldown_sec
	# i-frame â‰ˆ 70% Ù…Ø¯Øª Ø¯Ø´ (ØªØ­Ù‚ÛŒÙ‚ game-feel)
	runtime.iframe_timer = character_data.dash_distance / dash_speed() * 0.7 + float(get_meta("skill_dash_iframes", 0.0))

func dash_speed() -> float:
	# Ø³Ø±Ø¹Øª Ø¯Ø´ Ø§Ø² Ù…Ø³Ø§ÙØª Ùˆ Ø²Ù…Ø§Ù† Ø«Ø§Ø¨Øª Ø¯Ø´ Ø¨Ù‡ Ø¯Ø³Øª Ù…ÛŒâ€ŒØ¢ÛŒØ¯
	return character_data.dash_distance / 0.18

# --- Ø­Ù…Ù„Ù‡ Ø³Ø¨Ú© (Ø²Ù†Ø¬ÛŒØ±Ù‡ Û³ Ø¶Ø±Ø¨Ù‡â€ŒØ§ÛŒ) ---
func begin_light_attack() -> void:
	AudioManager.play_sfx("res://audio/sfx/swing_light.ogg")
	want_light = false
	if chain_timer > 0.0:
		chain_stage = (chain_stage + 1) % 3
	else:
		chain_stage = 0
	if character_data != null:
		_snap_facing_to_enemy(character_data.light_attack_range + 35.0)
	# Ø§Ù†ÛŒÙ…ÛŒØ´Ù† Ù‡Ù…Ø§Ù† Ù„Ø­Ø¸Ù‡ Ú©Ù„ÛŒÚ© â€” Ù†Ù‡ ÙØ±ÛŒÙ… Ø¨Ø¹Ø¯ÛŒ _processØ›
	# Ø³Ø±Ø¹Øª Ø·ÙˆØ±ÛŒ Ú©Ù‡ Ú©Ù„ Ú†Ø±Ø®Ù‡ Ø¶Ø±Ø¨Ù‡ Ø¯Ù‚ÛŒÙ‚Ø§Ù‹ Ø¯Ø± Ù¾Ù†Ø¬Ø±Ù‡ Ø­Ù…Ù„Ù‡ (duration_sec) ØªÙ…Ø§Ù… Ø´ÙˆØ¯
	_force_play_production("attack")
	if anim_visual != null and _using_production:
		anim_visual.speed_scale = _state_tempo("attack", _light_window_sec())
	# افکت هم‌زمان با شروع تاب، نه لحظه اصابت
	_spawn_pixelfx("sword-slash", self, 1.0, 44.0)

func _force_play_production(kind: String) -> void:
	if anim_visual == null or anim_visual.sprite_frames == null or not _using_production:
		return
	var anim_name := "%s_%s" % [kind, _dir_suffix_prod()]
	if not anim_visual.sprite_frames.has_animation(anim_name):
		if kind == "dodge":
			anim_name = "run_%s" % _dir_suffix_prod()
		if not anim_visual.sprite_frames.has_animation(anim_name):
			return
	# play() Ø±ÙˆÛŒ Ù‡Ù…Ø§Ù† Ø§Ù†ÛŒÙ…ÛŒØ´Ù† Ø¯Ø± Godot 4 Â«Ø§Ø¯Ø§Ù…Ù‡Â» Ù…ÛŒâ€ŒØ¯Ù‡Ø¯ Ù†Ù‡ restartØ›
	# Ø²Ù†Ø¬ÛŒØ±Ù‡ Ø¶Ø±Ø¨Ù‡ Ø¨Ø§ÛŒØ¯ Ù‡Ø± Ø¨Ø§Ø± Ø³ÛŒÙ†Ú¯ ØªØ§Ø²Ù‡ Ø±Ø§ Ø§Ø² ÙØ±ÛŒÙ… ØµÙØ± Ø¨Ø¨ÛŒÙ†Ø¯
	if anim_visual.animation == anim_name and anim_visual.is_playing():
		anim_visual.stop()
	anim_visual.play(anim_name)
	_last_anim_state = state_machine.current_state.name if state_machine.current_state != null else "LightAttack"

func strike_light() -> void:
	if runtime == null or light_attack == null:
		return
	chain_timer = light_attack.chain_window_sec
	var is_finisher := chain_stage == 2
	# Ø¬Ù‡Ø´ Ú©ÙˆØªØ§Ù‡ Ø¨Ù‡ Ø¬Ù„Ùˆ Ø¯Ø± Ù„Ø­Ø¸Ù‡ Ø¶Ø±Ø¨Ù‡
	var lunge := facing_direction
	if camera_mode == "side_scroll":
		lunge = Vector2(signf(facing_direction.x), 0.0)  # Ø¬Ù‡Ø´ ÙÙ‚Ø· Ø§ÙÙ‚ÛŒ â€” Ù†Ù‡ Ø´ÛŒØ±Ø¬Ù‡ Ø¨Ù‡ Ø²Ù…ÛŒÙ†
	velocity = lunge * (200.0 if is_finisher else 150.0)
	squash_visual(1.25, 0.8)
	var targets := enemies_in_arc(character_data.light_attack_range, ATTACK_ARC_DEGREES)
	for enemy in targets:
		var damage := _compute_damage(light_attack.power, get_attack_stat(), enemy.get_defense())
		if is_finisher:
			damage = int(float(damage) * light_attack.chain_finisher_mult)
		var crit := _roll_crit()
		if crit:
			damage = int(float(damage) * character_data.crit_multiplier)
		damage = _apply_attack_mods(damage)
		damage = _apply_skill_mult(damage, true)
		enemy.take_damage(damage, global_position, light_attack.knockback_power)
		_on_landed_hit(crit, is_finisher, enemy.global_position)
		_spawn_pixelfx("blunt-hit", enemy, 0.7)
		if is_finisher:
			spawn_sparks(enemy.global_position, Color(1.0, 0.8, 0.3), 5, 130.0)
		else:
			spawn_sparks(enemy.global_position, Color(1, 1, 1, 0.9), 3, 100.0)
	if is_finisher:
		chain_stage = 0
		chain_timer = 0.0

# Ø§Ø¹Ù…Ø§Ù„ Ù…Ø§Ø¯Ù‡Ø§ÛŒ Ù…Ø´ØªØ±Ú© Ø­Ù…Ù„Ù‡ (Ø¨ÙˆØ³Øª Ø¯Ø§Øºâ€ŒØ´Ø¯Ù†ØŒ Ø¨Ø§Ù Ú©Ù…Ø¨ÙˆØŒ Ù¾ÙˆØ³ÛŒØ¯Ú¯ÛŒ)
func _apply_attack_mods(damage: int) -> int:
	if runtime.overheat_boost:
		damage = int(float(damage) * character_data.overheat_boost_mult)
		runtime.overheat_boost = false
	if runtime.damage_buff_mult > 1.0:
		damage = int(float(damage) * runtime.damage_buff_mult)
	if runtime.aether_rot and burst_link != null:
		damage = int(float(damage) * burst_link.rot_damage_mult)
	return damage

func _apply_skill_mult(damage: int, is_light: bool) -> int:
	var key := "skill_light_mult" if is_light else "skill_heavy_mult"
	var mult := float(get_meta(key, 1.0))
	return int(float(damage) * mult)

# --- Ø­Ù…Ù„Ù‡ Ø³Ù†Ú¯ÛŒÙ† ---
func can_heavy() -> bool:
	if runtime == null or character_data == null or heavy_attack == null:
		return false
	return runtime.current_pressure >= heavy_attack.pressure_cost

func begin_heavy_attack() -> bool:
	AudioManager.play_sfx("res://audio/sfx/swing_heavy.ogg")
	want_heavy = false
	if not can_heavy():
		show_note("Not enough Pressure!", "warning")
		return false
	runtime.spend_pressure(heavy_attack.pressure_cost)
	EventBus.pressure_changed.emit(runtime.combatant_id, runtime.current_pressure, runtime.max_pressure)
	_snap_facing_to_enemy(character_data.heavy_attack_range + 35.0)
	_force_play_production("run_attack")
	if anim_visual != null and _using_production:
		anim_visual.speed_scale = _state_tempo("run_attack", _heavy_window_sec())
	_spawn_pixelfx("heavy-cleave", self, 0.6, 34.0)
	return true

func strike_heavy() -> void:
	if runtime == null or heavy_attack == null:
		return
	var lunge := facing_direction
	if camera_mode == "side_scroll":
		lunge = Vector2(signf(facing_direction.x), 0.0)  # Ø¬Ù‡Ø´ ÙÙ‚Ø· Ø§ÙÙ‚ÛŒ
	velocity = lunge * 200.0
	squash_visual(1.35, 0.7)
	var targets := enemies_in_arc(character_data.heavy_attack_range, ATTACK_ARC_DEGREES)
	for enemy in targets:
		var damage := _compute_damage(heavy_attack.power, get_attack_stat(), enemy.get_defense())
		var crit := _roll_crit()
		if crit:
			damage = int(float(damage) * character_data.crit_multiplier)
		damage = _apply_attack_mods(damage)
		damage = _apply_skill_mult(damage, false)
		enemy.take_damage(damage, global_position, heavy_attack.knockback_power)
		_on_landed_hit(crit, true, enemy.global_position)
		_spawn_pixelfx("crit-hit", enemy, 0.6)
		spawn_sparks(enemy.global_position, Color(1.0, 0.55, 0.2), 6, 150.0)
	feel_hit(0.35, heavy_attack.hitstop_sec)

# --- Ù¾Ø±ÛŒ: Ø¯ÙØ¹ Ø¨Ù‡â€ŒÙ…ÙˆÙ‚Ø¹ = Ø¨Ø¯ÙˆÙ† Ø®Ø³Ø§Ø±Øª + ØªØ¨Ø¯ÛŒÙ„ Ø¨Ù‡ ÙØ´Ø§Ø± ---
func can_parry() -> bool:
	return runtime != null and parry_cooldown_timer <= 0.0

func begin_parry() -> void:
	want_parry = false
	parry_window_timer = Balance.parry_window_sec
	parry_cooldown_timer = Balance.parry_cooldown_sec
	var visual := get_node_or_null("Visual") as CanvasItem
	if visual != null:
		visual.modulate = Color(0.4, 1.0, 1.0)

func _clear_parry_visual() -> void:
	if state_machine.current_state == null or state_machine.current_state.name != "Hurt":
		var visual := get_node_or_null("Visual") as CanvasItem
		if visual != null:
			visual.modulate = Color(1, 1, 1)

func _try_parry_negate(amount: int) -> bool:
	if parry_window_timer <= 0.0:
		return false
	parry_window_timer = 0.0
	_clear_parry_visual()
	var siphon := int(float(amount) * Balance.parry_siphon_mult)
	runtime.add_pressure(siphon)
	EventBus.pressure_changed.emit(runtime.combatant_id, runtime.current_pressure, runtime.max_pressure)
	AudioManager.play_synth("parry")
	_spawn_pixelfx("parry", self, 0.8)
	feel_hit(0.3, 0.08)
	show_note("Parried! +%d Pressure" % siphon, "success")
	return true

# --- Ø¹Ù„Ø§Ù…Øªâ€ŒÚ¯Ø°Ø§Ø±ÛŒ Ù‡Ø¯Ù Ø¨Ø±Ø§ÛŒ Ù‡Ù…Ø±Ø§Ù‡ ---
func try_mark() -> void:
	if runtime == null:
		return
	var best: EnemyController = null
	var best_dist := Balance.mark_range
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
	if best == null:
		show_note("No target to mark!", "warning")
		return
	var area := get_tree().get_first_node_in_group("combat_area")
	if area != null and area.has_method("set_mark"):
		area.call("set_mark", best)
		AudioManager.play_synth("mark")

# --- Ø¶Ø±Ø¨Ù‡ Ø®ÙˆØ±Ø¯Ù† ---
func take_damage(amount: int, from_enemy: bool) -> void:
	if runtime == null or not runtime.is_alive():
		return
	if _try_parry_negate(amount):
		return
	if runtime.is_invulnerable():
		return
	runtime.current_hp = maxi(0, runtime.current_hp - amount)
	if from_enemy:
		# Ø¶Ø±Ø¨Ù‡ Ø®ÙˆØ±Ø¯Ù† Ú©Ù…Ø¨Ùˆ Ø±Ø§ ØµÙØ± Ù…ÛŒâ€ŒÚ©Ù†Ø¯ (Ø§Ù†ØªØ®Ø§Ø¨ Ø³Ø§Ø¯Ù‡â€ŒØªØ± Ø¨Ø±Ø§ÛŒ Ù†Ù…ÙˆÙ†Ù‡ Ø§ÙˆÙ„ÛŒÙ‡)
		runtime.hit_combo = 0
		feel_hit(0.45, 0.0)
		AudioManager.play_sfx("res://audio/sfx/hurt.ogg")
		print("[Player] Leader hit! Combo reset.")
	runtime.iframe_timer = 0.6
	if not runtime.is_alive():
		_respawn()
	elif from_enemy and state_machine.current_state != null and state_machine.current_state.name != "Hurt":
		state_machine.change_state("Hurt")

func _respawn() -> void:
	# Ø¨Ø¯ÙˆÙ† Ù…Ø±Ú¯ Ø¯Ø§Ø¦Ù…ÛŒ: Ø¨Ø§Ø²Ú¯Ø´Øª Ø¨Ù‡ Ù†Ù‚Ø·Ù‡ Ø´Ø±ÙˆØ¹ Ø¨Ø§ Ø¬Ø§Ù† Ú©Ø§Ù…Ù„
	global_position = spawn_position
	runtime.current_hp = runtime.max_hp
	runtime.current_pressure = 0
	runtime.overheat_armed = false
	runtime.hit_combo = 0
	runtime.iframe_timer = 2.0
	velocity = Vector2.ZERO
	print("[Player] Leader down! Respawning...")
	play_one_shot("wake_up", 0.9)
	show_note("You were knocked out!", "warning")
	if state_machine.current_state != null:
		state_machine.change_state("Idle")

# --- Ø¯Ø§Øºâ€ŒØ´Ø¯Ù† Ø±ÛŒÙ„â€ŒØªØ§ÛŒÙ… ---
func _update_overheat(delta: float) -> void:
	if not runtime.overheat_armed:
		return
	runtime.overheat_timer += delta
	if runtime.overheat_timer >= character_data.overheat_window_sec:
		runtime.overheat_armed = false
		runtime.overheat_timer = 0.0
		runtime.current_pressure = 0
		runtime.overheat_boost = true
		EventBus.overheat_triggered.emit(runtime.combatant_id)
		EventBus.pressure_changed.emit(runtime.combatant_id, 0, runtime.max_pressure)
		print("[Player] OVERHEAT! Self-damage + next hit boosted.")
		take_damage(character_data.overheat_self_damage, false)

# --- Ø±Ø²ÙˆÙ†Ø§Ù†Ø³ + Ù¾Ø§Ø¯Ø§Ø´ Ù…Ø§ÛŒÙ„â€ŒØ³ØªÙˆÙ† Ú©Ù…Ø¨Ùˆ ---
func _on_landed_hit(crit: bool, strong: bool, hit_pos: Vector2) -> void:
	AudioManager.play_synth("hit_light")
	runtime.hit_combo += 1
	if runtime.hit_combo % Balance.combo_milestone_hits == 0:
		runtime.damage_buff_mult = Balance.combo_buff_mult
		runtime.damage_buff_timer = Balance.combo_buff_sec
		if runtime.resonance != null:
			runtime.resonance.add(Balance.combo_milestone_resonance)
			EventBus.resonance_changed.emit(runtime.resonance.value, runtime.resonance.max_value)
		AudioManager.play_synth("levelup")
		show_note("Combo x%d! Damage up!" % runtime.hit_combo, "success")
	if light_attack != null:
		runtime.add_pressure(light_attack.pressure_gain)
	EventBus.pressure_changed.emit(runtime.combatant_id, runtime.current_pressure, runtime.max_pressure)
	if character_data == null:
		return
	var gain := character_data.max_resonance_contribution
	if crit:
		gain *= 2
	if runtime.resonance != null:
		runtime.resonance.add(gain)
		EventBus.resonance_changed.emit(runtime.resonance.value, runtime.resonance.max_value)
		if burst_link != null and runtime.resonance.value >= burst_link.required_resonance:
			EventBus.resonance_burst_available.emit()
	# Ø¨Ø§Ø²Ø®ÙˆØ±Ø¯ Ø­Ø³ÛŒ Ù…ØªÙ†Ø§Ø³Ø¨ Ø¨Ø§ Ø§Ù‡Ù…ÛŒØª Ø¶Ø±Ø¨Ù‡
	if crit:
		feel_hit(0.3, 0.05)
	elif strong:
		feel_hit(0.25, 0.0)

# Ù„Ø±Ø²Ø´ Ø¯ÙˆØ±Ø¨ÛŒÙ† Ùˆ hit-stop Ø§Ø² Ø·Ø±ÛŒÙ‚ Ù…Ø¯ÛŒØ± Ù†Ø§Ø­ÛŒÙ‡ (Ø¨Ø¯ÙˆÙ† ÙˆØ§Ø¨Ø³ØªÚ¯ÛŒ Ù†ÙˆØ¹ÛŒ)
func feel_hit(trauma: float, hitstop_sec: float) -> void:
	var area := get_tree().get_first_node_in_group("combat_area")
	if area == null:
		return
	if area.has_method("shake_camera"):
		area.call("shake_camera", trauma)
	if area.has_method("hitstop"):
		area.call("hitstop", hitstop_sec)

# Ø¬Ø±Ù‚Ù‡ Ø¯Ø± Ù…ÙˆÙ‚Ø¹ÛŒØª Ø¬Ù‡Ø§Ù†ÛŒ
func spawn_sparks(world_pos: Vector2, color: Color, count: int, speed: float) -> void:
	var area := get_tree().get_first_node_in_group("combat_area")
	if area != null and area.has_method("spawn_sparks"):
		area.call("spawn_sparks", world_pos, color, count, speed)

# افکت pixelfx: قد و پای بازیگر هدف ملاک است؛ جهت از facing_direction می‌آید
func _spawn_pixelfx(effect: String, target: Node2D, mult: float = 1.0, forward: float = 0.0) -> void:
	var opts := {"facing": facing_direction.x, "mult": mult, "offset": facing_direction * forward}
	if camera_mode != "side_scroll":
		opts["angle"] = facing_direction.angle()  # در نمای از بالا ضربه هم‌جهت بدن می‌چرخد
	PixelFx.spawn_on(target, effect, opts)

func spawn_afterimage() -> void:
	# Ø³Ù‚Ù Ù¾Ø±ÙÙˆØ±Ù…Ù†Ø³: Ø­Ø¯Ø§Ú©Ø«Ø± Û±Û² Ø´Ø¨Ø­ Ø²Ù†Ø¯Ù‡
	if get_tree().get_nodes_in_group("afterimages").size() >= 12:
		return
	var visual := get_node_or_null("Visual") as Node2D
	if visual == null:
		return
	# duplicate ØªØ§ Ø¨Ø§ Sprite Ø¢ÛŒÙ†Ø¯Ù‡ Ù‡Ù… Ú©Ø§Ø± Ú©Ù†Ø¯ØŒ Ù†Ù‡ ÙÙ‚Ø· Polygon
	var ghost := visual.duplicate() as Node2D
	if ghost == null:
		return
	ghost.modulate = Color(0.5, 0.85, 1.0, 0.6)
	ghost.add_to_group("afterimages")
	get_parent().add_child(ghost)
	ghost.global_position = global_position
	var tween := create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, 0.25)
	tween.tween_callback(ghost.queue_free)

# Ø§Ø³Ú©ÙˆØ§Ø´ Ù„Ø­Ø¸Ù‡ Ø¶Ø±Ø¨Ù‡ (Ø¬Ø§ÛŒÚ¯Ø²ÛŒÙ† Ø¢Ù…Ø§Ø¯Ù‡â€ŒØ§Ù†ÛŒÙ…ÛŒØ´Ù† Ø¨Ø±Ø§ÛŒ Ø­Ø³ ÙˆØ²Ù†)
# مقیاس استراحت اسپرایت (بدون اسکوش لحظه‌ای) — افکت‌ها باید همین را ملاک بگیرند
func fx_body_scale() -> Vector2:
	if character_data != null and _using_production:
		return character_data.animation_scale
	return Vector2.ONE

func squash_visual(sx: float, sy: float) -> void:
	var visual := get_node_or_null("Visual") as Node2D
	if visual == null:
		return
	var base := Vector2.ONE
	if character_data != null and _using_production:
		base = character_data.animation_scale
	visual.scale = base * Vector2(sx, sy)
	var tween := create_tween()
	tween.tween_property(visual, "scale", base, 0.14).set_trans(Tween.TRANS_BACK)

# --- Ø§Ù†ÙØ¬Ø§Ø± Ø±Ø²ÙˆÙ†Ø§Ù†Ø³ ---
func try_burst() -> void:
	if runtime == null or runtime.resonance == null or burst_link == null:
		return
	if state_machine.current_state != null and state_machine.current_state.name == "Dash":
		return
	if runtime.resonance.value < burst_link.required_resonance:
		show_note("Burst not ready!", "warning")
		return
	var companion := _first_alive_companion()
	if companion == null:
		show_note("Need an ally for Burst!", "warning")
		return
	var ally := companion as CompanionController
	runtime.resonance.spend(burst_link.resonance_cost)
	EventBus.resonance_changed.emit(runtime.resonance.value, runtime.resonance.max_value)
	EventBus.resonance_burst_used.emit(runtime.combatant_id, ally.companion_id)
	AudioManager.play_sfx("res://audio/sfx/burst.ogg")
	print("[Player] RESONANCE BURST with ally!")
	play_one_shot("aether_channel", 0.7)
	var area := get_tree().get_first_node_in_group("combat_area")
	if area != null and area.has_method("record_burst"):
		area.call("record_burst")
	feel_hit(0.7, burst_link.hitstop_sec)
	var center := (global_position + ally.global_position) * 0.5
	spawn_sparks(center, Color(0.3, 0.95, 1.0), 16, 220.0)
	var bonus := int((get_attack_stat() + ally.get_attack_stat()) / 2.0)
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is EnemyController:
			var foe := node as EnemyController
			if foe.is_alive() and center.distance_to(foe.global_position) <= burst_link.effect_radius:
				foe.take_damage(_compute_damage(burst_link.power, bonus, foe.get_defense()), center, burst_link.knockback_power)

# --- ØªÙˆØ§Ù†Ø§ÛŒÛŒ ÙˆÛŒÚ˜Ù‡ Ù‡Ù…Ø±Ø§Ù‡ ---
func trigger_companion_special() -> void:
	var companion := _first_alive_companion()
	if companion == null:
		return
	if companion.has_method("try_special"):
		companion.call("try_special")

# --- Ø§Ø¨Ø²Ø§Ø±Ù‡Ø§ ---
func get_runtime() -> CombatantRuntimeState:
	return runtime

func is_alive() -> bool:
	# Ø¨Ø¯ÙˆÙ† runtime (Ø´Ù‡Ø±/Ø§Ú©Ø³Ù¾Ù„ÙˆØ±) Ø²Ù†Ø¯Ù‡ ÙØ±Ø¶ Ù…ÛŒâ€ŒØ´ÙˆØ¯Ø› Ù…Ø¨Ø§Ø±Ø²Ù‡ Ø¨Ø§ runtime Ú†Ú© Ù…ÛŒâ€ŒÚ©Ù†Ø¯
	return runtime == null or runtime.is_alive()

# Ø®Ø· Ù„ÙˆÙ„Ù‡ Ø§Ø³ØªØª: Ù¾Ø§ÛŒÙ‡ + Ø¨ÙˆÙ†ÙˆØ³ Ù„ÙˆÙ„ + Ø¨ÙˆÙ†ÙˆØ³ ØªØ¬Ù‡ÛŒØ² (Ø±Ù‡Ø¨Ø±)
func get_attack_stat() -> int:
	if character_data == null:
		return 0
	return character_data.strength + PartyManager.stat_bonus(character_data.display_name) + PartyManager.weapon_attack_bonus()

func get_defense() -> int:
	if character_data == null:
		return 0
	return character_data.defense + PartyManager.armor_defense_bonus()

func _compute_damage(power: int, stat: int, defense: int) -> int:
	return maxi(1, power + stat - defense)

func _roll_crit() -> bool:
	if character_data == null:
		return false
	return randf() < character_data.crit_chance

func enemies_in_arc(attack_range: float, half_angle: float) -> Array[EnemyController]:
	var out: Array[EnemyController] = []
	for node in get_tree().get_nodes_in_group("enemies"):
		if not (node is EnemyController):
			continue
		var enemy := node as EnemyController
		if not enemy.is_alive():
			continue
		var to_enemy: Vector2 = (enemy.global_position - global_position)
		if to_enemy.length() > attack_range:
			continue
		if facing_direction.dot(to_enemy.normalized()) >= cos(deg_to_rad(half_angle)):
			out.append(enemy)
	return out

func _snap_facing_to_enemy(search_range: float) -> void:
	var best: EnemyController = null
	var best_dist := search_range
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
	if best != null:
		facing_direction = (best.global_position - global_position).normalized()

func _first_alive_companion() -> Node:
	for node in get_tree().get_nodes_in_group("companions"):
		if node is CompanionController and (node as CompanionController).is_alive():
			return node
	return null

func show_note(text: String, kind: String = "info") -> void:
	print("[Player] " + text)
	ToastManager.show_message(text, kind)

# --- ØªØ¹Ø§Ù…Ù„ (ÙØ§Ø² Û±ØŒ Ø¨Ø¯ÙˆÙ† ØªØºÛŒÛŒØ± Ù…Ù†Ø·Ù‚) ---
func _try_interact() -> void:
	play_one_shot("interact", 0.45)
	var space := get_world_2d().direct_space_state
	var params := PhysicsRayQueryParameters2D.new()
	params.from = global_position
	params.to = global_position + facing_direction * 40.0
	params.collide_with_areas = true
	params.collide_with_bodies = false
	params.collision_mask = 2
	var result := space.intersect_ray(params)
	if result.is_empty():
		# فال‌بک مجاورت (الگوی نیمکت HK): بعضی تعاملی‌ها (هچ دیوار) بالاتر از خط پرتوند؛
		# نزدیک‌ترین ناحیهٔ تعاملِ لایهٔ ۲ در شعاع کوتاه انتخاب می‌شود
		var q := PhysicsShapeQueryParameters2D.new()
		var c := CircleShape2D.new()
		c.radius = 56.0
		q.shape = c
		q.transform = Transform2D(0.0, global_position)
		q.collide_with_areas = true
		q.collide_with_bodies = false
		q.collision_mask = 2
		var best: Object = null
		var best_d := 1e12
		for hit in space.intersect_shape(q, 8):
			var col: Object = hit["collider"]
			if col is Area2D and col.has_method("interact"):
				var d: float = global_position.distance_to((col as Node2D).global_position)
				if d < best_d:
					best_d = d
					best = col
		if best != null:
			best.call("interact")
		return
	var collider: Object = result["collider"]
	# Ø§Ø² has_method Ø§Ø³ØªÙØ§Ø¯Ù‡ Ù…ÛŒâ€ŒÚ©Ù†ÛŒÙ… ØªØ§ ÙˆØ§Ø¨Ø³ØªÚ¯ÛŒ Ú†Ø±Ø®Ù‡â€ŒØ§ÛŒ Ø¨Ù‡ Interactable Ù†Ø¯Ø§Ø´ØªÙ‡ Ø¨Ø§Ø´ÛŒÙ…
	if collider is Area2D and collider.has_method("interact"):
		collider.call("interact")

# --- Ø­Ø§Ù„Øª Ø³Ø§ÛŒØ¯-Ø§Ø³Ú©Ø±ÙˆÙ„ ---
func _apply_gravity(delta: float) -> void:
	if is_on_floor():
		_side_scroll_velocity_y = 0.0
		return
	# g Ù¾Ø§ÛŒÙ‡ Ø§Ø² engine (default 980) Ã— Ø¶Ø±ÛŒØ¨ Ù‚ÙˆØ³ Ù¾Ø±Ø´ Ø§Ø² Balance (gravity_mult)
	var g := ProjectSettings.get_setting("physics/2d/default_gravity") as float * gravity_scale * Balance.gravity_mult
	# Ø¢ÙˆÛŒØ®ØªÚ¯ÛŒ Ø§ÙˆØ¬: Ù†Ø²Ø¯ÛŒÚ© Ø±Ø£Ø³ Ù‚ÙˆØ³ØŒ Ú¯Ø±Ø§Ù†Ø´ Ù†ØµÙ (Hollow Knight lean)
	if apex_hang and _jump_hold_timer >= 0.0 and absf(_side_scroll_velocity_y) < 60.0:
		g *= 0.5
	_side_scroll_velocity_y += g * delta

func _handle_jump(delta: float) -> void:
	# coyote: Ø¨Ø¹Ø¯ Ø§Ø² ØªØ±Ú© Ù„Ø¨Ù‡ØŒ Ù…Ø¯ØªÛŒ ÙØ±ØµØª Ù¾Ø±Ø´ Ø¨Ø§Ù‚ÛŒ Ù…ÛŒâ€ŒÙ…Ø§Ù†Ø¯
	if _was_on_floor and not is_on_floor() and _side_scroll_velocity_y >= 0.0:
		_coyote_timer = coyote_sec
	_was_on_floor = is_on_floor()
	if _coyote_timer > 0.0:
		_coyote_timer -= delta
	# Boost ÙˆØ§ÛŒØ³Ù¾: F Ø¯Ø± Ù‡ÙˆØ§ â€” Ø¶Ø±Ø¨Ù‡ Ø¯ÙˆÙ… (Ù‚Ø¨Ù„ Ø§Ø² Ø¨Ø§ÙØ± Ù¾Ø±Ø´)
	if not is_on_floor() and Input.is_action_just_pressed("companion_special"):
		if _try_wisp_boost():
			_jump_buf_timer = 0.0
			velocity.y = _side_scroll_velocity_y
			return
	# Ø¨Ø§ÙØ±: ÙØ´Ø§Ø± Ù¾Ø±Ø´ Ú©Ù…ÛŒ Ù‚Ø¨Ù„ Ø§Ø² ÙØ±ÙˆØ¯ Ù‡Ù… Ø§Ø¬Ø±Ø§ Ù…ÛŒâ€ŒØ´ÙˆØ¯
	if Input.is_action_just_pressed("move_up"):
		_jump_buf_timer = jump_buffer_sec
	if _jump_buf_timer > 0.0:
		_jump_buf_timer -= delta
		if is_on_floor() or _coyote_timer > 0.0:
			_jump_buf_timer = 0.0
			_coyote_timer = 0.0
			_do_jump()
	# Ù¾Ø±Ø´ Ù…ØªØºÛŒØ±: Ø±Ù‡Ø§ Ú©Ø±Ø¯Ù† Ø²ÙˆØ¯Ù‡Ù†Ú¯Ø§Ù… Ù‚ÙˆØ³ Ø±Ø§ Ù‚Ø·Ø¹ Ù…ÛŒâ€ŒÚ©Ù†Ø¯
	if _jump_hold_timer >= 0.0:
		_jump_hold_timer += delta
		if _launch_lock_timer > 0.0:
			pass  # پرتاب دریچه: قطعِ پرشِ متغیرِ بازیکن اعمال نمی‌شود — قوسِ پرتاب کامل می‌ماند
		elif Input.is_action_pressed("move_up") and _jump_hold_timer < variable_jump_sec:
			pass  # نگه داشتن → اوج کامل
		else:
			if _side_scroll_velocity_y < -140.0:
				_side_scroll_velocity_y = -140.0  # Ù‚Ø·Ø¹ ØµØ¹ÙˆØ¯
			_jump_hold_timer = -1.0
	velocity.y = _side_scroll_velocity_y

func _do_jump() -> void:
	_side_scroll_velocity_y = jump_velocity
	_jump_hold_timer = 0.0
	_in_jump = true
	last_jump_peak_height = 0.0
	last_jump_air_time = 0.0
	_jump_start_y = global_position.y
	AudioManager.play_synth("jump")
	# ÙˆØ§ÛŒØ³Ù¾ Ù‡Ù… ÙˆØ§Ú©Ù†Ø´ Ù†Ø´Ø§Ù† Ø¯Ù‡Ø¯ (Ori: Ù‡Ù…Ø±Ø§Ù‡ Ù‡Ù…ÛŒØ´Ù‡ Ø¨Ø§ Ø¨Ø§Ø²ÛŒÚ©Ù† Ù‡Ù…â€ŒÙ†ÙØ³ Ø§Ø³Øª)
	var comp := _companion_ref()
	if comp != null and comp.is_alive():
		comp.on_leader_jump()

## Ø´Ù…Ø§Ø±Ø´ ØªÙ„Ù…ØªØ±ÛŒ Ù¾Ø±Ø´ (Ø§Ø±ØªÙØ§Ø¹ Ø±Ø£Ø³ Ùˆ Ù…Ø¯Øª Ù¾Ø±ÙˆØ§Ø²) â€” ØªØ³Øª Ù¾Ø°ÛŒØ±Ø´ ÙØ§Ø² Û±
## Ù…Ù‚Ø¯Ø§Ø±Ù‡Ø§ Ø¨Ø¹Ø¯ Ø§Ø² ÙØ±ÙˆØ¯ Ø­ÙØ¸ Ù…ÛŒâ€ŒØ´ÙˆÙ†Ø¯Ø› ÙÙ‚Ø· Ù¾Ø±Ø´ Ø¨Ø¹Ø¯ÛŒ Ø±ÛŒØ³Øª Ù…ÛŒâ€ŒÚ©Ù†Ø¯.
var _in_jump: bool = false
func _track_jump_telemetry(delta: float) -> void:
	if _in_jump and not is_on_floor():
		last_jump_air_time += delta
		var drop := _jump_start_y - global_position.y
		if drop > last_jump_peak_height:
			last_jump_peak_height = drop
	elif _in_jump and is_on_floor() and _side_scroll_velocity_y >= 0.0:
		_in_jump = false  # ÙØ±ÙˆØ¯ ÙˆØ§Ù‚Ø¹ÛŒ (Ù†Ù‡ ÙØ±ÛŒÙ… Ø´Ø±ÙˆØ¹ Ù¾Ø±Ø´Ø› ssy Ù‡Ù†ÙˆØ² Ù…Ù†ÙÛŒ Ø§Ø³Øª)

var _jump_start_y: float = 0.0

## Boost Ù‡Ù…Ø±Ø§Ù‡: F Ø¯Ø± Ù‡ÙˆØ§ â€” Ø¶Ø±Ø¨Ù‡â€ŒÛŒ Ø¯ÙˆÙ… (Ú©Ø§Ø²ÙˆÛŒÛŒ Ø±ÙˆÙ„ØŒ Ø§Ù„Ù‡Ø§Ù… Ø§Ø² Ø¯ÙˆØ¨Ù„â€ŒØ¬Ø§Ù…Ù¾ Ù‡Ù…Ø±Ø§Ù‡â€ŒÙ…Ø­ÙˆØ±).
## Ù‡Ø²ÛŒÙ†Ù‡: Ø±Ø²ÙˆÙ†Ø§Ù†Ø³ Ø¯Ø± Ù†Ø¨Ø±Ø¯Ø› Ø¨ÛŒØ±ÙˆÙ† Ù†Ø¨Ø±Ø¯ Ø±Ø§ÛŒÚ¯Ø§Ù† Ø¨Ø§ Ú©ÙˆÙ„â€ŒØ¯Ø§ÙˆÙ†. Ø´Ú©Ø³Øª = ÙÛŒØ¯Ø¨Ú© Ø³Ù‡â€ŒÚ©Ø§Ù†Ø§Ù„Ù‡
## (Ú˜Ø³Øª Ù†Ø§Ø§Ù…ÛŒØ¯ÛŒ Ø³Ùˆ + ØµØ¯Ø§ÛŒ Ø®Ø·Ø§ + ØªÙˆØ³Øª) ØªØ§ Ø¨Ø§Ø²ÛŒÚ©Ù† Ø¨ÙÙ‡Ù…Ø¯ Ú†Ø±Ø§ Ù†Ø´Ø¯ (FR-006/F2).
func _try_wisp_boost() -> bool:
	want_ally = false  # Ù‡Ø± F Ø¯Ø± Ù‡ÙˆØ§ Ø¨Ø§ÙØ±Ù Ø§Ø³Ù¾Ø´ÛŒØ§Ù„ Ø±Ø§ Ù…ØµØ±Ù Ù…ÛŒâ€ŒÚ©Ù†Ø¯ (ÙÛŒØ¯Ø¨Ú© Ø¯ÙˆÚ¯Ø§Ù†Ù‡ Ù…Ù…Ù†ÙˆØ¹)
	if not air_dash_enabled:
		return false
	var comp := _companion_ref()
	if comp == null or not comp.is_alive():
		return false
	if _boost_used or _boost_cd_timer > 0.0:
		_wisp_boost_denied(comp, "cd")
		return false
	var cost := int(get_meta("wisp_boost_resonance_cost", 20))
	var used_resonance := false
	if runtime != null and runtime.resonance != null:
		if runtime.resonance.value < cost:
			_wisp_boost_denied(comp, "resonance")
			return false
		runtime.resonance.spend(cost)
		EventBus.resonance_changed.emit(runtime.resonance.value, runtime.resonance.max_value)
		used_resonance = true
	_boost_used = true
	set_meta("used_wisp_boost", true)
	_boost_cd_timer = Balance.boost_cd_resonant_sec if used_resonance else Balance.boost_cd_plain_sec
	# Ø¶Ø±Ø¨Ù‡Ù” Ø¯ÙˆÙ… Ú©ÙˆØªØ§Ù‡â€ŒØªØ±Ø› Ù‡Ù…â€ŒÙ…Ù‚ÛŒØ§Ø³ Ø¨Ø§ Ù‚ÙˆØ³ Ø¬Ø¯ÛŒØ¯ (420â†’323) ØªØ§ ØªØ±Ø§Ø² Ú¯Ù¾/Ø¨ÙˆØ³Øª Ø­ÙØ¸ Ø´ÙˆØ¯
	_side_scroll_velocity_y = jump_velocity * 0.85 * 1.3
	# Boost Ù‚ÙˆØ³ Ú©Ø§Ù…Ù„ Ø¯Ø§Ø±Ø¯ â€” Ø¨Ø±Ø´Ù Ù¾Ø±Ø´â€ŒÙ…ØªØºÛŒØ± (Ú©Ù‡ Ø¨Ø±Ø§ÛŒ Ù¾Ø±Ø´ Ø§ÙˆÙ„ Ø§Ø³Øª) Ù†Ø¨Ø§ÛŒØ¯ Ø¶Ø±Ø¨Ù‡â€ŒÛŒ Ø¯ÙˆÙ… Ø±Ø§ Ù†ØµÙ Ú©Ù†Ø¯
	_jump_hold_timer = -1.0
	_in_jump = true
	_boost_active_timer = Balance.boost_active_window_sec
	want_ally = false  # F Ø¨Ø§ÙØ±Ø´Ø¯Ù‡ Ù†Ø¨Ø§ÛŒØ¯ Ø§Ø³Ù¾Ø´ÛŒØ§Ù„ Ø±Ø§ Ù‡Ù… Ø´Ù„ÛŒÚ© Ú©Ù†Ø¯
	comp.perform_air_boost(global_position)
	AudioManager.play_synth("boost")
	return true

## Ø±ÛŒØ³Øª Ù¾Ø±-ÙØ±ÛŒÙ…: Ø±ÙˆÛŒ Ø²Ù…ÛŒÙ† Boost Ø¯ÙˆØ¨Ø§Ø±Ù‡ Ø´Ø§Ø±Ú˜ Ù…ÛŒâ€ŒØ´ÙˆØ¯ (Ø§Ù„Ú¯ÙˆÛŒ Ø¯ÙˆØ¨Ù„â€ŒØ¬Ø§Ù…Ù¾ Ø§Ø³ØªØ§Ù†Ø¯Ø§Ø±Ø¯)
func _reset_wisp_boost() -> void:
	_boost_used = false
	_boost_active_timer = 0.0

## ÙÛŒØ¯Ø¨Ú© Ø´Ú©Ø³Øª Boost: Ø³Ùˆ Ù†Ø§Ø§Ù…ÛŒØ¯ Ù…ÛŒâ€ŒØ´ÙˆØ¯ + ØµØ¯Ø§ÛŒ Ú©ÙˆØªØ§Ù‡ Ø®Ø·Ø§ + ØªÙˆØ³Øª (Ø¨Ø¯ÙˆÙ† Ø§Ø³Ù¾Ù…)
func _wisp_boost_denied(comp: CompanionController, reason: String) -> void:
	comp.perform_boost_fail()
	AudioManager.play_synth("hurt")
	if _boost_fail_note_cd <= 0.0:
		_boost_fail_note_cd = 0.8
		match reason:
			"cd":
				show_note("Wisp needs a moment... (Boost recharging)", "warning")
			"resonance":
				show_note("Not enough Resonance for Boost! Collect shards.", "warning")

var _boost_used: bool = false
var _boost_cd_timer: float = 0.0
var _boost_active_timer: float = 0.0
var _boost_fail_note_cd: float = 0.0
var _vent_cd_timer: float = 0.0

## Vent: F Ù‡Ù†Ú¯Ø§Ù… Ø¯Ø§ØºÛŒ â€” ØªØ®Ù„ÛŒÙ‡â€ŒÛŒ Ú©Ø§Ù…Ù„ ÙØ´Ø§Ø± Ø¨Ø¯ÙˆÙ† Ø¢Ø³ÛŒØ¨Ù Ø§ÙˆØ±Ù‡ÛŒØª (Ú©ÙˆÙ„â€ŒØ¯Ø§ÙˆÙ† Ø¨Ù„Ù†Ø¯)
func _vent_overheat() -> void:
	_vent_cd_timer = Balance.vent_cooldown_sec
	runtime.overheat_armed = false
	runtime.overheat_timer = 0.0
	runtime.current_pressure = 0
	EventBus.pressure_changed.emit(runtime.combatant_id, 0, runtime.max_pressure)
	AudioManager.play_synth("vent")
	EventBus.vent_used.emit(runtime.combatant_id)
	show_note("Wisp vented the pressure!", "success")

func _try_companion_boost_passive() -> void:
	# Ù¾Ø±Ø´ Ø§ÙˆÙ„ Ø±Ø§ÛŒÚ¯Ø§Ù† Ø§Ø³ØªØ› ÙÙ‚Ø· ÙÙ„Ú¯ Ø±Ø§ Ø±ÛŒØ³Øª Ú©Ù†
	_boost_used = false

func _companion_ref() -> CompanionController:
	for c in get_tree().get_nodes_in_group("companions"):
		if c is CompanionController and is_instance_valid(c):
			return c
	return null

## Ø¢ÛŒØ§ Boost Ø§Ù„Ø§Ù† Ù‚Ø§Ø¨Ù„ Ø§Ø³ØªÙØ§Ø¯Ù‡ Ø§Ø³ØªØŸ (Ù¾Ø±ÙˆØ¨ Ùˆ Ù‡Ø§Ù„Ù‡â€ŒÛŒ Ù‡Ù…Ø±Ø§Ù‡ Ø§ÛŒÙ† Ø±Ø§ Ù…ÛŒâ€ŒØ®ÙˆØ§Ù†Ù†Ø¯)
func _wisp_boost_ready() -> bool:
	if not air_dash_enabled or _boost_used or _boost_cd_timer > 0.0:
		return false
	var comp := _companion_ref()
	if comp == null or not comp.is_alive():
		return false
	if runtime != null and runtime.resonance != null:
		return runtime.resonance.value >= int(get_meta("wisp_boost_resonance_cost", 20))
	return true

func _check_on_floor() -> bool:
	return is_on_floor()
