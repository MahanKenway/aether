# فایل: pixelfx_fx.gd
# پخش‌کننده افکت‌های pixelfx (patch-gg/pixelfx): هر افکت یک شیت گرید PNG + فراداده
# (تعداد ستون، فریم، pivot از JSON همان شیت؛ fps برای حسِ این بازی دست‌کاری شده).
#
# هم‌ترازی: pixelfx همه افکت‌ها را حول یک آدمک مرجع ۲۴×۳۸ با «پا روی pivot» طراحی کرده.
# پس مقیاس هر افکت = قد واقعی بدنِ بازیگر / ۳۸ و محلش = پای همان بازیگر
# (قد و پا از کانال آلفای فریم اسپرایت اندازه‌گیری و یک‌بار کش می‌شود).
class_name PixelFx
extends RefCounted

const MAX_LIVE: int = 24
## قد آدمک مرجع pixelfx (۲۴×۳۸) — واحد مقیاس همه شیت‌ها
const BODY_PX: float = 38.0

const SHEETS: Dictionary = {
	"sword-slash": {"tex": preload("res://assets/game/fx/pixelfx/melee/sword-slash/sword-slash.png"), "cols": 5, "frames": 24, "cell": Vector2(136, 104), "fps": 60.0, "pivot": Vector2(44, 92), "scale": 2.0},
	"heavy-cleave": {"tex": preload("res://assets/game/fx/pixelfx/melee/heavy-cleave/heavy-cleave.png"), "cols": 6, "frames": 58, "cell": Vector2(208, 116), "fps": 95.0, "pivot": Vector2(68, 96), "scale": 1.5},
	"blunt-hit": {"tex": preload("res://assets/game/fx/pixelfx/impacts/blunt-hit/blunt-hit.png"), "cols": 5, "frames": 28, "cell": Vector2(128, 88), "fps": 70.0, "pivot": Vector2(64, 72), "scale": 2.0},
	"crit-hit": {"tex": preload("res://assets/game/fx/pixelfx/impacts/crit-hit/crit-hit.png"), "cols": 5, "frames": 28, "cell": Vector2(216, 136), "fps": 70.0, "pivot": Vector2(84, 106), "scale": 1.5},
	"parry": {"tex": preload("res://assets/game/fx/pixelfx/impacts/parry/parry.png"), "cols": 5, "frames": 31, "cell": Vector2(200, 112), "fps": 60.0, "pivot": Vector2(100, 96), "scale": 1.5},
	"chain-lightning": {"tex": preload("res://assets/game/fx/pixelfx/lightning/chain-lightning/chain-lightning.png"), "cols": 5, "frames": 55, "cell": Vector2(248, 104), "fps": 50.0, "pivot": Vector2(40, 82), "scale": 1.5},
	"poof": {"tex": preload("res://assets/game/fx/pixelfx/spawn/poof/poof.png"), "cols": 7, "frames": 49, "cell": Vector2(112, 92), "fps": 75.0, "pivot": Vector2(56, 80), "scale": 2.0},
	"coin-spin": {"tex": preload("res://assets/game/fx/pixelfx/pickups/coin-spin/coin-spin.png"), "cols": 7, "frames": 48, "cell": Vector2(56, 56), "fps": 45.0, "pivot": Vector2(28, 48), "scale": 2.0},
	"heart-pickup": {"tex": preload("res://assets/game/fx/pixelfx/pickups/heart-pickup/heart-pickup.png"), "cols": 7, "frames": 36, "cell": Vector2(56, 60), "fps": 50.0, "pivot": Vector2(28, 52), "scale": 2.0},
	"blessing": {"tex": preload("res://assets/game/fx/pixelfx/holy/blessing/blessing.png"), "cols": 12, "frames": 90, "cell": Vector2(80, 128), "fps": 70.0, "pivot": Vector2(40, 108), "scale": 1.5},
	"splash": {"tex": preload("res://assets/game/fx/pixelfx/water/splash/splash.png"), "cols": 7, "frames": 76, "cell": Vector2(176, 100), "fps": 50.0, "pivot": Vector2(88, 78), "scale": 2.0},
}

static var _frames_cache: Dictionary = {}
static var _bounds_cache: Dictionary = {}

# SpriteFrames یک‌بار ساخته و کش می‌شود (شیت گرید است، نه نوار افقی)
static func frames_for(effect: String) -> SpriteFrames:
	if not SHEETS.has(effect):
		return null
	if _frames_cache.has(effect):
		return _frames_cache[effect] as SpriteFrames
	var sheet: Dictionary = SHEETS[effect]
	var frames := SpriteAnimBuilder.build_fx_grid(sheet.tex, int(sheet.cols), int(sheet.frames), sheet.cell, float(sheet.fps))
	_frames_cache[effect] = frames
	return frames

# opts: scale (صریح)، mult (ضریب روی مقیاس بدن)، facing (علامت x)، angle،
#       offset (Vector2)، modulate، z_index
static func spawn(parent: Node, effect: String, world_pos: Vector2, opts: Dictionary = {}) -> AnimatedSprite2D:
	if not is_instance_valid(parent) or not SHEETS.has(effect):
		return null
	if not parent.is_inside_tree():
		return null
	if parent.get_tree().get_nodes_in_group("pixelfx_fx").size() >= MAX_LIVE:
		return null
	var frames := frames_for(effect)
	if frames == null:
		return null
	var sheet: Dictionary = SHEETS[effect]
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = false
	sprite.offset = -(sheet.pivot as Vector2)
	sprite.scale = Vector2.ONE * float(opts.get("scale", sheet.scale))
	var angle := float(opts.get("angle", 0.0))
	sprite.rotation = angle
	sprite.flip_h = angle == 0.0 and float(opts.get("facing", 0.0)) < 0.0  # افکت‌ها رو به راست طراحی شده‌اند
	sprite.z_index = int(opts.get("z_index", 4))
	var tint: Variant = opts.get("modulate", Color.WHITE)
	sprite.modulate = tint
	sprite.add_to_group("pixelfx_fx")
	parent.add_child(sprite)
	sprite.global_position = world_pos + (opts.get("offset", Vector2.ZERO) as Vector2)
	sprite.play("play")
	sprite.animation_finished.connect(sprite.queue_free)
	return sprite

# افکت هم‌تراز با یک بازیگر: اندازه از قد بدنش، محل از پای او
# opts: mult، facing/angle، offset، modulate، z_index
static func spawn_on(actor: Node2D, effect: String, opts: Dictionary = {}) -> AnimatedSprite2D:
	if not is_instance_valid(actor):
		return null
	var body := body_of(actor)
	var height := float(body.get("height", 0.0))
	if height <= 0.0:
		return spawn(actor.get_parent(), effect, actor.global_position, opts)
	var full := opts.duplicate()
	full["scale"] = scale_for_body(height, float(opts.get("mult", 1.0)))
	return spawn(actor.get_parent(), effect, actor.global_position + (body.get("feet", Vector2.ZERO) as Vector2), full)

# مقیاس افکت برای بدنی با این قد (آدمک مرجع pixelfx = ۳۸ px)
static func scale_for_body(body_height: float, mult: float = 1.0) -> float:
	return body_height / BODY_PX * mult

# پرتو بین دو بازیگر: از پای مبدأ، هم‌اندازه بدن هدف، هم‌جهت با خط واصل
static func spawn_beam(from: Node2D, target: Node2D, effect: String, mult: float = 1.0) -> AnimatedSprite2D:
	if not is_instance_valid(from) or not is_instance_valid(target):
		return null
	var height := float(body_of(target).get("height", 0.0))
	var feet: Vector2 = body_of(from).get("feet", Vector2.ZERO)
	return spawn(from.get_parent(), effect, from.global_position + feet, {
		"angle": (target.global_position - from.global_position).angle(),
		"scale": scale_for_body(height, mult),
	})

# {"height": قد بدن، "feet": بردار پای بازیگر نسبت به global_position}
# از آلفای فریم فعلی اسپرایت؛ نتیجه برای هر تکسچر/ناحیه کش می‌شود.
static func body_of(actor: Node2D) -> Dictionary:
	var empty := {"height": 0.0, "feet": Vector2.ZERO}
	if not is_instance_valid(actor):
		return empty
	var visual := actor.get_node_or_null("Visual") as Node2D
	if visual == null:
		return empty
	var tex: Texture2D = null
	var centered := true
	var offset := Vector2.ZERO
	if visual is AnimatedSprite2D:
		var anim_sprite := visual as AnimatedSprite2D
		centered = anim_sprite.centered
		offset = anim_sprite.offset
		tex = _current_frame_texture(anim_sprite)
	elif visual is Sprite2D:
		var sprite := visual as Sprite2D
		centered = sprite.centered
		offset = sprite.offset
		tex = sprite.texture
	if tex == null:
		return empty
	var atlas := tex
	var region := Rect2(0.0, 0.0, float(tex.get_width()), float(tex.get_height()))
	if tex is AtlasTexture:
		var atlas_tex := tex as AtlasTexture
		if atlas_tex.atlas == null:
			return empty
		atlas = atlas_tex.atlas
		region = atlas_tex.region
	var art := _art_bounds(atlas, region)
	# مقیاس استراحت: اسکوش لحظه‌ای (۰٫۸–۱٫۳۵) نباید اندازه افکت را بپراند
	var visual_scale := visual.scale
	if actor.has_method("fx_body_scale"):
		var rest: Variant = actor.call("fx_body_scale")
		if rest is Vector2 and (rest as Vector2) != Vector2.ZERO:
			visual_scale = rest
	var height := (art.y - art.x) * visual_scale.y
	if height <= 0.0:
		return empty
	var bottom := art.y - region.size.y * 0.5 if centered else art.y
	return {"height": height, "feet": Vector2(0.0, visual.position.y + (bottom + offset.y) * visual_scale.y)}

static func _current_frame_texture(sprite: AnimatedSprite2D) -> Texture2D:
	var frames := sprite.sprite_frames
	if frames == null or frames.get_animation_names().is_empty():
		return null
	var anim: StringName = sprite.animation
	if not frames.has_animation(anim):
		anim = StringName(frames.get_animation_names()[0])
	if frames.get_frame_count(anim) == 0:
		return null
	return frames.get_frame_texture(anim, clampi(sprite.frame, 0, frames.get_frame_count(anim) - 1))

# کادر عمودی محتوا (top, bottom) داخل ناحیه، از روی آلفا
static func _art_bounds(atlas: Texture2D, region: Rect2) -> Vector2:
	var key := "%s|%s|%s" % [atlas.resource_path, region.position, region.size]
	if _bounds_cache.has(key):
		return _bounds_cache[key]
	var image := atlas.get_image()
	if image == null:
		return Vector2(0.0, region.size.y)
	image.convert(Image.FORMAT_RGBA8)
	var top := region.size.y
	var bottom := 0.0
	var origin := Vector2i(region.position)
	for y in int(region.size.y):
		for x in int(region.size.x):
			if image.get_pixel(origin.x + x, origin.y + y).a > 0.05:
				top = minf(top, float(y))
				bottom = maxf(bottom, float(y) + 1.0)
	if bottom <= 0.0:
		return Vector2(0.0, region.size.y)
	var bounds := Vector2(top, bottom)
	_bounds_cache[key] = bounds
	return bounds
