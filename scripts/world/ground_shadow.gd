# فایل: ground_shadow.gd
# سایهٔ تماسِ نرم زیر پای بازیگرها — یک کامپوننت مشترک.
#
# جای سه کپیِ سخت‌لبهٔ ColorRect (npc.gd / patrol_npc.gd / scheduled_npc.gd) را می‌گیرد
# و به بازیکن/دشمن/همراه/آیتم‌ها هم سایه می‌دهد تا روی هوا شنا نکنند.
# بافت در کد ساخته می‌شود (هیچ فایل آرتی لازم نیست) و اندازه از ردِ پای خودِ بدن درمی‌آید.
#
# قرارداد z: سایه یک لایه زیرِ خودِ بدن می‌نشیند (z_index=-1 نسبی) تا همیشه
# پشتِ Visual و روی زمین (که z=-1/-2 است) بیفتد — حتی داخل والدِ y_sort شدهٔ Entities.
#
# مصرف: هر بازیگر خودش در _ready صدایش می‌زند (الگوی NpcLife):
#   GroundShadow.attach(self)
# خاموش‌کردنِ کامل: GroundShadow.enabled = false (برای نودهای بعدی؛ برای پنهان‌کردنِ
# موجودها روی گروهِ "ground_shadows" حلقه بزن).
class_name GroundShadow
extends Sprite2D

## کلیدِ کلّی — اگر false باشد attach برای هیچ بدنی سایه نمی‌سازد.
static var enabled: bool = true

const TEX_SIZE := 64          # رزولوشن بافتِ بیضی؛ بعداً به اندازهٔ واقعی کشیده می‌شود
const WIDTH_RATIO := 0.95     # پهنای سایه نسبت به پهنای ردِ پا
const MIN_WIDTH := 8.0
const MAX_WIDTH := 26.0
const FOOT_INSET := 4.0       # سایه کمی بالاتر از نوکِ پا می‌نشیند (نه لبه‌به‌لبه)
const ALPHA := 0.30           # همان شفافیتِ سایهٔ دستیِ قبلیِ NPCها
const SQUASH := 0.34          # نسبتِ ارتفاع به پهنای بیضی
const MOVE_GAIN := 0.32       # جمع‌شدنِ سایه هنگام حرکت (حسِ بلند شدن از زمین)
const MOVE_DECAY := 2.2
const BREATH_SPEED := 1.7

static var _tex: Texture2D = null

var _base_scale := Vector2.ONE
var _phase := 0.0
var _t := 0.0
var _move := 0.0
var _last_pos := Vector2.ZERO

## ساخت یا گرفتنِ سایهٔ یک بدن. idempotent است: سایهٔ موجودِ درست همان برگردانده می‌شود.
static func attach(body: Node2D) -> GroundShadow:
	if not enabled:
		return null
	if body == null or not is_instance_valid(body):
		return null
	var existing := body.get_node_or_null("Shadow")
	if existing is GroundShadow:
		return existing as GroundShadow
	if existing != null:
		existing.free()  # سایهٔ قدیمیِ سخت‌لبه (ColorRect) — نام باید برای نودِ جدید آزاد شود
	var shadow := GroundShadow.new()
	shadow.name = "Shadow"
	body.add_child(shadow)
	body.move_child(shadow, 0)  # پیش از Visual و پلاکِ نام
	return shadow

func _ready() -> void:
	if _tex == null:
		_tex = _make_ellipse(TEX_SIZE)
	texture = _tex
	centered = true
	z_index = -1
	z_as_relative = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	modulate = Color(0, 0, 0, ALPHA)
	add_to_group("ground_shadows")
	# فازِ مستقل از موقعیتِ بدن: هر بازیگر ضربِ خودش را دارد، ولی هر اجرا یکی است
	_phase = float(abs(hash(_body_path()))) / 4294967295.0 * TAU
	var footprint := footprint(body_node())
	var width := clampf(footprint.size.x * WIDTH_RATIO, MIN_WIDTH, MAX_WIDTH)
	_base_scale = Vector2(width / float(TEX_SIZE), width * SQUASH / float(TEX_SIZE))
	scale = _base_scale
	position = Vector2(footprint.position.x + footprint.size.x * 0.5, footprint.end.y - FOOT_INSET)
	_last_pos = _body_position()

func _process(delta: float) -> void:
	var body := body_node()
	if body == null:
		return
	_t += delta
	var pos := body.global_position
	var moved := pos.distance_to(_last_pos)
	_last_pos = pos
	_move = clampf(maxf(_move - MOVE_DECAY * delta, 0.0) + moved * MOVE_GAIN, 0.0, 1.0)
	# نفسِ آرام + جمع‌شدنِ ملایم هنگام حرکت (سایه‌ای که با هر قدم کوتاه‌تر می‌شود)
	var lift := 1.0 - 0.16 * _move
	var breath := 1.0 + 0.035 * sin(_t * BREATH_SPEED + _phase)
	scale = Vector2(_base_scale.x * lift * breath, _base_scale.y * lift)
	modulate.a = ALPHA * (1.0 - 0.25 * _move)

## خاموش/روشن کردن بدونِ حذفِ نود (برای AetherPolish.set_shadows_enabled).
func set_enabled(value: bool) -> void:
	visible = value
	set_process(value)

## بدنی که سایه به آن چسبیده است (والد).
func body_node() -> Node2D:
	return get_parent() as Node2D

## ردِ پای بدن در فضای محلی: اول شکلِ برخورد، بعد اسپرایت، وگرنه پیش‌فرض.
func footprint(body: Node2D) -> Rect2:
	if body == null:
		return Rect2(-12.0, -2.0, 24.0, 4.0)
	if body is CollisionObject2D:
		var shape := body.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if shape != null:
			var rect := _shape_rect(shape)
			if rect.size.x > 0.0:
				return rect
	var visual := body.get_node_or_null("Visual")
	if visual is Sprite2D:
		var sprite := visual as Sprite2D
		var rect := sprite.get_rect()
		if rect.size.x > 0.0:
			# مقیاسِ اسپرایت هم باید در ردِ پا بیاید: get_rect() خام مقیاس‌نشده است، پس
			# پراپ‌های ۰٫۸۵–۱٫۱۵ سایه‌شان را در جای غلط می‌گرفتند (بالا یا درونِ زمین).
			# abs ⇒ flip (scale=-1) هیچ تغییری نمی‌دهد؛ برای scale=±۱ دقیقاً رفتارِ قبل.
			var vs := sprite.scale.abs()
			var size := rect.size * vs
			var origin := sprite.position
			if sprite.centered:
				origin -= size * 0.5
			else:
				origin += rect.position * vs
			return Rect2(origin, size)
	elif visual is AnimatedSprite2D:
		var frame := _frame_size(visual as AnimatedSprite2D)
		if frame.x > 0.0:
			return Rect2(visual.position - frame * 0.5, frame)
	return Rect2(-12.0, -2.0, 24.0, 4.0)

func _body_position() -> Vector2:
	var body := body_node()
	return Vector2.ZERO if body == null else body.global_position

func _body_path() -> String:
	var body := body_node()
	return "" if body == null else String(body.get_path())

func _shape_rect(shape_node: CollisionShape2D) -> Rect2:
	var shape := shape_node.shape
	var scale_abs := shape_node.global_scale.abs()
	if shape is RectangleShape2D:
		var size: Vector2 = (shape as RectangleShape2D).size * scale_abs
		return Rect2(shape_node.position - size * 0.5, size)
	if shape is CircleShape2D:
		var d: float = (shape as CircleShape2D).radius * 2.0 * scale_abs.x
		return Rect2(shape_node.position - Vector2(d, d) * 0.5, Vector2(d, d))
	return Rect2()

func _frame_size(anim: AnimatedSprite2D) -> Vector2:
	if anim.sprite_frames == null:
		return Vector2.ZERO
	var names := anim.sprite_frames.get_animation_names()
	if names.is_empty():
		return Vector2.ZERO
	var clip := anim.animation
	if not anim.sprite_frames.has_animation(clip):
		clip = StringName(names[0])
	var count := anim.sprite_frames.get_frame_count(clip)
	if count <= 0:
		return Vector2.ZERO
	var tex := anim.sprite_frames.get_frame_texture(clip, clampi(anim.frame, 0, count - 1))
	if tex == null:
		return Vector2.ZERO
	return tex.get_size() * anim.scale.abs()

## بیضیِ محوِ مرکزی — نرم‌ترین سایهٔ ممکن بدون فایل آرت.
static func _make_ellipse(size: int) -> Texture2D:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2(size, size) * 0.5
	var radius := size * 0.5
	for y in range(size):
		for x in range(size):
			var d := Vector2(x + 0.5, y + 0.5).distance_to(center) / radius
			var a := clampf(1.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a * a * (3.0 - 2.0 * a)))
	return ImageTexture.create_from_image(img)
