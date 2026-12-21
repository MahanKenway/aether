# model_gallery.gd
# اتاق تست غرب شهر: ویترین NPCهای repack + Pepper و Kitty (بدون کالیشن).
# repack چارلز گابریل (CC-BY)، ‏Pepper از Pepper&Carrot ‏(CC-BY)، ‏Kitty ‏(CC-BY/GPL) — opengameart.org
extends Node2D

const FENCES := preload("res://assets/game/tiles/sprout_lands/Tilesets/Fences.png")
const CRATES := preload("res://assets/game/tiles/bloomseed/Static_Crates.png")
const SIGN := preload("res://assets/game/tiles/tiny_rpg_forest/environment/sliced-objects/sign.png")
const REP_ORANGE := preload("res://assets/game/chars/npc_rep_orange.png")
const REP_PINK := preload("res://assets/game/chars/npc_rep_pink.png")
const REP_GREEN := preload("res://assets/game/chars/npc_rep_green.png")
const REP_PURPLE := preload("res://assets/game/chars/npc_rep_purple.png")
const REP_BALD := preload("res://assets/game/chars/npc_rep_bald.png")
const REP_BLONDE := preload("res://assets/game/chars/npc_rep_blonde.png")
const REP_KNIGHT := preload("res://assets/game/chars/npc_rep_knight.png")
const PEPPER := preload("res://assets/game/chars/pepper.png")
const KITTY := preload("res://assets/game/tiles/autumn_farming/NPCs 40x40_savanna cat (no shadows).png")
const BARMAN := preload("res://assets/game/chars/npc_barman.png")
const SKELLY := preload("res://assets/game/enemies/skelly.png")
const MINIMARE := preload("res://assets/game/enemies/minimare.png")
const OBSERVER := preload("res://assets/game/enemies/observer.png")
const MUMMY := preload("res://assets/game/enemies/mummy.png")
const SKEL := preload("res://assets/game/enemies/skel_skeleton.png")
const SKEL_RED := preload("res://assets/game/enemies/skel_red.png")
const SKEL_WAR := preload("res://assets/game/enemies/skel_warrior.png")
const SKEL_DEM := preload("res://assets/game/enemies/skel_demon.png")
const SLIME_G := preload("res://assets/game/enemies/slime_green.png")
const SLIME_B := preload("res://assets/game/enemies/slime_blue.png")
const SLIME_V := preload("res://assets/game/enemies/slime_violet.png")
const FX_ELEC := preload("res://assets/game/fx/overlay_electric.png")
const FX_ICE := preload("res://assets/game/fx/overlay_ice.png")

func _ready() -> void:
	_build_fence()
	_add_sign(Vector2(-502, 120), "Model Gallery")
	_showcase(Vector2(-700, 140), "Orange", SpriteAnimBuilder.build_rep_idle(REP_ORANGE), 3.0)
	_showcase(Vector2(-652, 140), "Pink", SpriteAnimBuilder.build_rep_idle(REP_PINK), 3.0)
	_showcase(Vector2(-604, 140), "Green", SpriteAnimBuilder.build_rep_idle(REP_GREEN), 3.0)
	_showcase(Vector2(-700, 200), "Purple", SpriteAnimBuilder.build_rep_idle(REP_PURPLE), 3.0)
	_showcase(Vector2(-652, 200), "Bald", SpriteAnimBuilder.build_rep_idle(REP_BALD), 3.0)
	_showcase(Vector2(-604, 200), "Blonde", SpriteAnimBuilder.build_rep_idle(REP_BLONDE), 3.0)
	_showcase(Vector2(-700, 260), "Knight", SpriteAnimBuilder.build_rep_idle(REP_KNIGHT), 3.0)
	_showcase(Vector2(-652, 260), "Pepper", SpriteAnimBuilder.build_rm_companion(PEPPER, 3, Vector2(24, 32)), 2.0, "Idle_DOWN")
	_showcase(Vector2(-604, 260), "Kitty", SpriteAnimBuilder.build_sheet_animal(KITTY), 2.0)
	_showcase(Vector2(-556, 260), "Mummy", SpriteAnimBuilder.build_rtp_enemy(MUMMY, Vector2(48, 64)), 1.5, "run_DOWN")
	_showcase(Vector2(-700, 320), "Barman", SpriteAnimBuilder.build_npc(BARMAN, "rep24"), 3.0)
	_showcase(Vector2(-652, 320), "Skelly", SpriteAnimBuilder.build_rtp_enemy(SKELLY, Vector2(32, 32)), 2.0, "run_DOWN")
	_showcase(Vector2(-604, 320), "Minimare", SpriteAnimBuilder.build_rtp_enemy(MINIMARE, Vector2(24, 32)), 2.5, "run_DOWN")
	_showcase(Vector2(-556, 320), "Observer", SpriteAnimBuilder.build_rtp_enemy(OBSERVER, Vector2(24, 32)), 2.5, "run_DOWN")
	_showcase(Vector2(-700, 380), "Skeleton", SpriteAnimBuilder.build_rtp_enemy(SKEL, Vector2(24, 32)), 2.0, "run_DOWN")
	_showcase(Vector2(-652, 380), "RedEyes", SpriteAnimBuilder.build_rtp_enemy(SKEL_RED, Vector2(24, 32)), 2.0, "run_DOWN")
	_showcase(Vector2(-604, 380), "Warrior", SpriteAnimBuilder.build_rtp_enemy(SKEL_WAR, Vector2(24, 32)), 2.0, "run_DOWN")
	_showcase(Vector2(-556, 380), "Demon", SpriteAnimBuilder.build_rtp_enemy(SKEL_DEM, Vector2(24, 32)), 2.0, "run_DOWN")
	_showcase(Vector2(-700, 440), "SlimeG", SpriteAnimBuilder.build_rtp_enemy(SLIME_G, Vector2(48, 64)), 1.5, "run_DOWN")
	_showcase(Vector2(-652, 440), "SlimeB", SpriteAnimBuilder.build_rtp_enemy(SLIME_B, Vector2(48, 64)), 1.5, "run_DOWN")
	_showcase(Vector2(-604, 440), "SlimeV", SpriteAnimBuilder.build_rtp_enemy(SLIME_V, Vector2(48, 64)), 1.5, "run_DOWN")
	_showcase(Vector2(-556, 440), "ElecFX", SpriteAnimBuilder.build_strip(FX_ELEC, 33, Vector2(48, 64), 12.0), 1.5, "default")
	_showcase(Vector2(-508, 440), "IceFX", SpriteAnimBuilder.build_strip(FX_ICE, 5, Vector2(48, 64), 8.0), 1.5, "default")

func _fence_post(p: Vector2, alt: bool) -> void:
	var atlas := AtlasTexture.new()
	atlas.atlas = FENCES
	atlas.region = Rect2(32, 0, 16, 16) if alt else Rect2(0, 0, 16, 16)
	var s := Sprite2D.new()
	s.texture = atlas
	s.position = p
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(s)

func _build_fence() -> void:
	# مستطیل -720..-520 × 100..480 با ورودی سمت شرق (y=148..196)
	var i := 0
	for x in range(-720, -512, 16):
		_fence_post(Vector2(x, 100), i % 2 == 0)
		_fence_post(Vector2(x, 480), i % 2 == 0)
		i += 1
	_fence_post(Vector2(-520, 100), true)
	_fence_post(Vector2(-520, 480), true)
	for y in range(116, 472, 16):
		_fence_post(Vector2(-720, y), y % 32 == 0)
		if y <= 132 or y >= 208:
			_fence_post(Vector2(-520, y), y % 32 == 0)

func _add_sign(p: Vector2, text: String) -> void:
	var s := Sprite2D.new()
	s.texture = SIGN
	s.position = p
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(s)
	_add_label_at(p + Vector2(14, -8), text)

func _add_label_at(p: Vector2, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.position = p
	l.size = Vector2(96, 18)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 9)
	l.add_theme_color_override("font_color", Color(1, 1, 1))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	add_child(l)

func _pedestal(p: Vector2) -> void:
	var atlas := AtlasTexture.new()
	atlas.atlas = CRATES
	atlas.region = Rect2(32, 0, 32, 32)
	var s := Sprite2D.new()
	s.texture = atlas
	s.position = p + Vector2(0, 26)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(s)

func _showcase(p: Vector2, title: String, frames: SpriteFrames, sc: float, anim := "idle") -> void:
	_pedestal(p)
	var a := AnimatedSprite2D.new()
	a.sprite_frames = frames
	a.scale = Vector2(sc, sc)
	a.position = p + Vector2(0, -12)
	a.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(a)
	a.play(anim)
	_add_label_at(p + Vector2(-48, -86), title)
