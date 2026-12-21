# lamp_post.gd
# چراغ خیابانی فاینال‌فانتزی‌طور: پایه آهنی + فانوس شیشه‌ای گرم + نور واقعی.
# کل اسپرایت در کد ساخته می‌شود (بدون نیاز به فایل خام)، مبدا = پای چراغ.
extends Node2D

const W := 20
const H := 60

static var _glow_tex: Texture2D = null

func _ready() -> void:
	var iron := Color(0.15, 0.15, 0.18)
	var iron_hi := Color(0.34, 0.34, 0.38)
	var brass := Color(0.58, 0.44, 0.22)
	var glass_top := Color(1.0, 0.88, 0.52)
	var glass_bot := Color(0.96, 0.58, 0.22)
	var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	# سکو: دو پله پهن در پایین
	_rect(img, 5, 55, 10, 4, iron)
	_rect(img, 6, 53, 8, 2, iron_hi)
	# میله: ۴ پیکسل + هایلایت سمت چپ
	_rect(img, 8, 18, 4, 36, iron)
	_rect(img, 8, 18, 1, 36, iron_hi)
	# طوقه‌های برنجی روی میله
	_rect(img, 7, 46, 6, 2, brass)
	_rect(img, 7, 26, 6, 2, brass)
	# فانوس: قاب آهنی + شیشه با گرادیان گرم
	_rect(img, 5, 6, 10, 12, iron)
	for y in range(8, 17):
		var t := float(y - 8) / 8.0
		_rect(img, 7, y, 6, 1, glass_top.lerp(glass_bot, t))
	_rect(img, 7, 8, 1, 9, Color(1.0, 0.97, 0.8))
	# کلاهک + دکمه
	_rect(img, 4, 3, 12, 3, iron)
	_rect(img, 4, 3, 12, 1, iron_hi)
	_rect(img, 9, 0, 2, 3, brass)
	var tex := ImageTexture.create_from_image(img)
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.centered = false
	spr.position = Vector2(-W / 2.0, -H)
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(spr)
	# هاله نور نرم دور فانوس
	if _glow_tex == null:
		_glow_tex = _make_radial(96)
	var halo := Sprite2D.new()
	halo.texture = _glow_tex
	halo.position = Vector2(0, -48)
	halo.scale = Vector2(1.1, 1.1)
	halo.modulate = Color(1.0, 0.8, 0.5, 0.30)
	halo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(halo)
	# نور واقعی صحنه
	var light := PointLight2D.new()
	light.texture = _glow_tex
	light.position = Vector2(0, -48)
	light.color = Color(1.0, 0.76, 0.45)
	light.energy = 0.85
	light.texture_scale = 2.4
	light.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(light)

func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for py in range(y, y + h):
		for px in range(x, x + w):
			if px >= 0 and px < W and py >= 0 and py < H:
				img.set_pixel(px, py, c)

static func _make_radial(size: int) -> Texture2D:
	var g := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c := Vector2(size / 2.0, size / 2.0)
	for y in range(size):
		for x in range(size):
			var d := Vector2(x, y).distance_to(c) / (size / 2.0)
			var a := clampf(1.0 - d, 0.0, 1.0)
			g.set_pixel(x, y, Color(1, 1, 1, a * a))
	return ImageTexture.create_from_image(g)
