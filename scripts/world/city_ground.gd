# city_ground.gd
# Beautiful tile-based ground: block-varied grass, two-tone dirt paths,
# soil yards under houses, prefab pond, stone plaza, masked foliage.
# _stamp_masked takes WORLD pixel coords (adds OX/OY internally).
extends Node2D

const T := 16
const HW := 48
const HH := 25
const MAP_W := (HW * 2 + 1) * T
const MAP_H := (HH * 2 + 1) * T
const OX := HW * T
const OY := HH * T

var _soil: Image
var _foliage: Image
var _sprout_grass: Image
var _sprout_paths: Image
var _sprout_biom: Image
var _cobble: Image
var _zelda: Image
# سلول‌های چمن زلدا (Overworld ‏۶۴۰×۵۷۶، گرید ۱۶px)
var _zelda_grass: Array[Vector2i] = [Vector2i(0, 10), Vector2i(0, 9), Vector2i(1, 9)]
var _pathmap: Image
# دسته‌بندی سلول‌های شیت Grass and path (۱۰×۶): داخلی خاکی و لبه‌های چمن‌دار
var _pc_interior: Array[Vector2i] = []
var _pc_top: Array[Vector2i] = []
var _pc_bottom: Array[Vector2i] = []
var _pc_left: Array[Vector2i] = []
var _pc_right: Array[Vector2i] = []
var _img: Image
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.seed = 12345
	_soil = Image.load_from_file("res://assets/game/tiles/autumn_farming/Tile Sets 16x16_Soil.png")
	_foliage = Image.load_from_file("res://assets/game/tiles/autumn_farming/Foliage and clutter.png")
	_sprout_grass = Image.load_from_file("res://assets/game/tiles/sprout_lands/Tilesets/Grass.png")
	_sprout_paths = Image.load_from_file("res://assets/game/tiles/sprout_lands/Objects/Paths.png")
	_sprout_biom = Image.load_from_file("res://assets/game/tiles/sprout_lands/Objects/Basic_Grass_Biom_things.png")
	_cobble = Image.load_from_file("res://assets/game/tiles/pavement/cobble_16_cc0_SpringySpringo.png")
	_zelda = Image.load_from_file("res://assets/game/tiles/zelda/overworld.png")
	_pathmap = Image.load_from_file("res://assets/game/tiles/autumn_farming/Tile Sets 16x16_Grass and path.png")
	_analyze_pathmap()
	_img = Image.create(MAP_W, MAP_H, false, Image.FORMAT_RGBA8)
	_paint_grass()
	_mute_grass_tint(Color(0.80, 0.84, 0.68))
	_paint_house_yards()
	_paint_cobble_plaza()
	_paint_fountain()
	_paint_water_prefab()
	_paint_dirt_paths()
	_paint_path_lips()
	_paint_path_detail()
	_paint_waypoint()
	_paint_tram_rails()
	_paint_lamp_pools()
	_paint_doorsteps()
	_paint_foliage()
	var tex := ImageTexture.create_from_image(_img)
	print("[CityGround] path pools: in=", _pc_interior.size(), " t=", _pc_top.size(), " b=", _pc_bottom.size(), " l=", _pc_left.size(), " r=", _pc_right.size(), " tiles=", _pathset.size())
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.centered = false
	sprite.position = Vector2(-HW * T, -HH * T)
	sprite.z_index = -1
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)

func _stamp_masked(tx: int, ty: int, src: Image, sx: int, sy: int, sw: int = T, sh: int = T) -> void:
	if src == null or src.is_empty():
		return
	var dest_x := tx + OX
	var dest_y := ty + OY
	for px in range(sw):
		for py in range(sh):
			var src_x := sx + px
			var src_y := sy + py
			if src_x < 0 or src_x >= src.get_width() or src_y < 0 or src_y >= src.get_height():
				continue
			var c := src.get_pixel(src_x, src_y)
			if c.a > 0.5:
				var dx := dest_x + px
				var dy := dest_y + py
				if dx >= 0 and dx < MAP_W and dy >= 0 and dy < MAP_H:
					_img.set_pixel(dx, dy, c)

func _set_pixel(x: int, y: int, c: Color) -> void:
	if x >= 0 and x < MAP_W and y >= 0 and y < MAP_H:
		_img.set_pixel(x, y, c)

func _fill_rect(x: int, y: int, w: int, h: int, c: Color) -> void:
	var x0 := maxi(x, 0)
	var y0 := maxi(y, 0)
	var x1 := mini(x + w, MAP_W)
	var y1 := mini(y + h, MAP_H)
	for px in range(x0, x1):
		for py in range(y0, y1):
			_img.set_pixel(px, py, c)

func _paint_grass() -> void:
	# چمن زلدا: ۳ واریانت یکدست از Overworld
	for tx in range(HW * 2 + 1):
		for ty in range(HH * 2 + 1):
			var h := (tx * 73 + ty * 149) % 60
			var v: Vector2i = _zelda_grass[h % _zelda_grass.size()]
			_img.blit_rect(_zelda, Rect2i(v.x * T, v.y * T, T, T), Vector2i(tx * T, ty * T))
	# Sparse darker speckles for depth (deterministic).
	var dark := Color(0.30, 0.45, 0.23)
	for y in range(0, MAP_H, 4):
		for x in range(0, MAP_W, 4):
			if (x * 31 + y * 57) % 89 == 0:
				_img.set_pixel(x, y, dark)

func _paint_house_yards() -> void:
	# Dirt yard in front (south) of each house + soil-blob texture stamps.
	var yards := [
		Vector2(-550, -140), Vector2(-250, -140), Vector2(90, -140),
		Vector2(350, -140), Vector2(-430, 300), Vector2(460, 300),
	]
	var dirt := Color(0.47, 0.37, 0.24)
	var dirt_dark := Color(0.42, 0.33, 0.21)
	for yard in yards:
		var yx: int = int(yard.x) + OX - 72
		var yy: int = int(yard.y) + OY - 24
		_fill_rect(yx, yy, 144, 56, dirt)
		# Speckle the yard.
		for sy in range(yy, yy + 56, 3):
			for sx in range(yx, yx + 144, 3):
				if (sx * 17 + sy * 41) % 23 == 0:
					_set_pixel(sx, sy, dirt_dark)

func _mute_grass_tint(tint: Color) -> void:
	# Tame the neon-lime Sprout grass: desaturate toward olive + darken.
	for y in range(MAP_H):
		for x in range(MAP_W):
			var c := _img.get_pixel(x, y)
			var lum := 0.299 * c.r + 0.587 * c.g + 0.114 * c.b
			var flat := Color(lum, lum, lum)
			var d: Color = c.lerp(flat, 0.38)
			_img.set_pixel(x, y, Color(d.r * tint.r, d.g * tint.g, d.b * tint.b, 1.0))

func _paint_cobble_plaza() -> void:
	# Main square: running-bond cobblestones with mortar joints,
	# top highlight + bottom shade per stone, border ring, stone grain.
	var mortar := Color(0.30, 0.29, 0.32)
	var ring_col := Color(0.40, 0.39, 0.43)
	var shades := [
		Color(0.55, 0.54, 0.57), Color(0.58, 0.57, 0.60),
		Color(0.51, 0.50, 0.54), Color(0.60, 0.59, 0.62),
	]
	var r_out := 5 * T
	for dy in range(-r_out - 6, r_out + 7):
		for dx in range(-r_out - 6, r_out + 7):
			var d := Vector2(float(dx), float(dy)).length()
			if d <= float(r_out + 6):
				_set_pixel(OX + dx, OY + dy, ring_col if d > float(r_out) else mortar)
	var sw := 10
	var sh := 7
	var gap := 2
	var row := 0
	var y := OY - r_out
	while y < OY + r_out:
		var xoff: int = (sw + gap) / 2 if row % 2 == 1 else 0
		var x := OX - r_out - T + xoff
		while x < OX + r_out + T:
			var shade: Color = shades[absi(x * 13 + y * 29) % shades.size()]
			for py in range(y, y + sh):
				for px in range(x, x + sw):
					if Vector2(float(px - OX), float(py - OY)).length() <= float(r_out - 1):
						var c := shade
						if py == y:
							c = shade.lightened(0.14)
						elif py == y + sh - 1:
							c = shade.darkened(0.14)
						_set_pixel(px, py, c)
			x += sw + gap
		y += sh + gap
		row += 1
	# Stone grain from CC0 cobble tile, blended lightly.
	if _cobble != null and not _cobble.is_empty():
		for dy in range(-r_out, r_out + 1):
			for dx in range(-r_out, r_out + 1):
				if Vector2(float(dx), float(dy)).length() <= float(r_out - 1):
					var g := _cobble.get_pixel(absi(OX + dx) % 16, absi(OY + dy) % 16)
					var base := _img.get_pixel(OX + dx, OY + dy)
					_img.set_pixel(OX + dx, OY + dy, base.lerp(Color(g.r, g.g, g.b), 0.22))

func _paint_dirt_paths() -> void:
	# شبکه خلوت JRPG: صلیب مرکزی + یک شاخه برای هر ردیف خانه.
	# لبه‌ها از روی همسایه‌ها (اتوتایل) انتخاب می‌شوند تا یکدست باشند؛
	# تقاطع‌ها و کنار میدان سنگی خاکی ساده.
	_pathset.clear()
	_band_h(-1, 0)
	_band_h(-13, -12)
	_band_h(11, 12)
	_band_v(-1, 0)
	for t in _pathset.keys():
		var tx: int = t.x
		var ty: int = t.y
		_blit_path_raw(tx, ty, _path_cell(_path_role(tx, ty), tx, ty))

var _pathset := {}

func _has_path(tx: int, ty: int) -> bool:
	return _pathset.has(Vector2i(tx, ty))

func _try_add_path(tx: int, ty: int, orient: int) -> void:
	# orient: 1=افقی، 2=عمودی؛ ترکیب = تقاطع
	if absi(tx) > HW or absi(ty) > HH:
		return
	var dx := float(tx * T + T / 2)
	var dy := float(ty * T + T / 2)
	if Vector2(dx, dy).length() < float(5 * T + 8):
		return
	var k := Vector2i(tx, ty)
	_pathset[k] = int(_pathset.get(k, 0)) | orient

func _band_h(r0: int, r1: int) -> void:
	for tx in range(-HW, HW + 1):
		for r in range(r0, r1 + 1):
			_try_add_path(tx, r, 1)

func _band_v(c0: int, c1: int) -> void:
	for ty in range(-HH, HH + 1):
		for c in range(c0, c1 + 1):
			_try_add_path(c, ty, 2)

func _path_role(tx: int, ty: int) -> String:
	var o: int = _pathset[Vector2i(tx, ty)]
	var dx := float(tx * T + T / 2)
	var dy := float(ty * T + T / 2)
	if Vector2(dx, dy).length() < float(5 * T + 26):
		return "interior"
	if o == 3:
		return "interior"
	if o == 1:
		if not _has_path(tx, ty - 1):
			return "top"
		if not _has_path(tx, ty + 1):
			return "bottom"
		return "interior"
	if not _has_path(tx - 1, ty):
		return "left"
	if not _has_path(tx + 1, ty):
		return "right"
	return "interior"

func _is_green(c: Color) -> bool:
	return c.a > 0.5 and c.g > c.r + 0.06 and c.g >= c.b and c.g > 0.28

func _analyze_pathmap() -> void:
	# هر سلول ۱۶پیکسلی شیت را بر اساس سبز بودن لبه‌ها دسته‌بندی می‌کند.
	if _pathmap == null or _pathmap.is_empty():
		return
	for cy in range(6):
		for cx in range(10):
			var tot := 0
			var e_top := 0
			var e_bot := 0
			var e_left := 0
			var e_right := 0
			for py in range(T):
				for px in range(T):
					if _is_green(_pathmap.get_pixel(cx * T + px, cy * T + py)):
						tot += 1
						if py < 3:
							e_top += 1
						if py >= T - 3:
							e_bot += 1
						if px < 3:
							e_left += 1
						if px >= T - 3:
							e_right += 1
			var cell := Vector2i(cx, cy)
			var bright := _cell_brightness(cx, cy)
			if tot < 10:
				_insert_bright(_pc_interior, cell, bright)
			elif e_top > 18 and e_bot < 6 and e_left < 6 and e_right < 6:
				_insert_bright(_pc_top, cell, bright)
			elif e_bot > 18 and e_top < 6 and e_left < 6 and e_right < 6:
				_insert_bright(_pc_bottom, cell, bright)
			elif e_left > 18 and e_right < 6 and e_top < 6 and e_bot < 6:
				_insert_bright(_pc_left, cell, bright)
			elif e_right > 18 and e_left < 6 and e_top < 6 and e_bot < 6:
				_insert_bright(_pc_right, cell, bright)
	if _pc_interior.is_empty():
		_pc_interior.append(Vector2i(0, 0))

func _cell_brightness(cx: int, cy: int) -> float:
	var sum := 0.0
	for py in range(T):
		for px in range(T):
			var c := _pathmap.get_pixel(cx * T + px, cy * T + py)
			sum += 0.299 * c.r + 0.587 * c.g + 0.114 * c.b
	return sum / float(T * T)

func _insert_bright(pool: Array[Vector2i], cell: Vector2i, bright: float) -> void:
	# درج مرتب‌نزولی روشنایی تا pool[0] همیشه روشن‌ترین باشد
	var i := 0
	while i < pool.size() and _cell_brightness(pool[i].x, pool[i].y) > bright:
		i += 1
	pool.insert(i, cell)

func _path_cell(edge: String, tx: int, ty: int) -> Vector2i:
	# انتخاب پایدار: لبه‌ها همیشه روشن‌ترین؛ داخلی روشن‌ترین + تک‌لهجه تیره کم.
	var pool: Array[Vector2i] = _pc_interior
	if edge == "top" and not _pc_top.is_empty():
		pool = _pc_top
	elif edge == "bottom" and not _pc_bottom.is_empty():
		pool = _pc_bottom
	elif edge == "left" and not _pc_left.is_empty():
		pool = _pc_left
	elif edge == "right" and not _pc_right.is_empty():
		pool = _pc_right
	if edge == "interior" and pool.size() > 1 and absi(tx * 5 + ty * 11) % 9 == 0:
		return pool[1]
	return pool[0]

func _blit_path_raw(tx: int, ty: int, cell: Vector2i) -> void:
	if _pathmap == null or _pathmap.is_empty():
		return
	var dst := Vector2i(tx * T + OX, ty * T + OY)
	_img.blit_rect(_pathmap, Rect2i(cell.x * T, cell.y * T, T, T), dst)
	# گرم و روشن کردن خاک تیره شیت تا با چمن زیتونی ست شود
	var warm := Color(0.74, 0.62, 0.44)
	for py in range(T):
		for px in range(T):
			var c := _img.get_pixel(dst.x + px, dst.y + py)
			_img.set_pixel(dst.x + px, dst.y + py, c.lerp(warm, 0.22))

func _paint_path_lips() -> void:
	# لبه چمنی دور مسیر (شیت لبه واقعی نداشت): ۳ پیکسل از چمن اطراف کپی می‌شود
	for t in _pathset.keys():
		var tx: int = t.x
		var ty: int = t.y
		var role := _path_role(tx, ty)
		if role == "interior":
			continue
		var bx := tx * T + OX
		var by := ty * T + OY
		for i in range(T):
			for w in range(3):
				var dst := Vector2i(bx + i, by + w)
				var src := Vector2i(bx + i, by - 6 + w)
				if role == "bottom":
					dst = Vector2i(bx + i, by + T - 1 - w)
					src = Vector2i(bx + i, by + T + 5 - w)
				elif role == "left":
					dst = Vector2i(bx + w, by + i)
					src = Vector2i(bx - 6 + w, by + i)
				elif role == "right":
					dst = Vector2i(bx + T - 1 - w, by + i)
					src = Vector2i(bx + T + 5 - w, by + i)
				if src.x >= 0 and src.x < MAP_W and src.y >= 0 and src.y < MAP_H:
					_img.set_pixel(dst.x, dst.y, _img.get_pixel(src.x, src.y))

func _paint_path_detail() -> void:
	# جزئیات جاده خاکی: شیار چرخ در مسیرهای مستقیم، سنگ‌ریزه پراکنده، علف لبه
	var rut := Color(0.40, 0.31, 0.20)
	var peb_l := Color(0.66, 0.60, 0.50)
	var peb_d := Color(0.36, 0.29, 0.19)
	for t in _pathset.keys():
		var tx: int = t.x
		var ty: int = t.y
		var bx := tx * T + OX
		var by := ty * T + OY
		var straight_h := _has_path(tx - 1, ty) and _has_path(tx + 1, ty) and not _has_path(tx, ty - 1) and not _has_path(tx, ty + 1)
		var straight_v := _has_path(tx, ty - 1) and _has_path(tx, ty + 1) and not _has_path(tx - 1, ty) and not _has_path(tx + 1, ty)
		if straight_h:
			for px in range(T):
				for off in [3, 12]:
					var py: int = off + absi(tx * 7 + px * 13) % 3 - 1
					_set_pixel(bx + px, by + py, rut)
		elif straight_v:
			for py in range(T):
				for off in [3, 12]:
					var px: int = off + absi(ty * 7 + py * 13) % 3 - 1
					_set_pixel(bx + px, by + py, rut)
		if _path_role(tx, ty) == "interior":
			for i in range(5):
				var hx: int = absi(tx * 31 + ty * 57 + i * 17) % T
				var hy: int = absi(tx * 13 + ty * 91 + i * 29) % T
				_set_pixel(bx + hx, by + hy, peb_l if i % 2 == 0 else peb_d)
		else:
			_paint_edge_tufts(tx, ty, bx, by)

func _paint_edge_tufts(tx: int, ty: int, bx: int, by: int) -> void:
	# دسته‌های کوچک علف که از چمن همسایه به داخل لبه خاکی سرک می‌کشند
	var role := _path_role(tx, ty)
	for i in range(4):
		var along: int = absi(tx * 41 + ty * 67 + i * 23) % 12 + 2
		var src := Vector2i(0, 0)
		var dst := Vector2i(0, 0)
		match role:
			"top":
				src = Vector2i(bx + along, by - 5)
				dst = Vector2i(bx + along, by + 1 + (i % 2))
			"bottom":
				src = Vector2i(bx + along, by + T + 4)
				dst = Vector2i(bx + along, by + T - 2 - (i % 2))
			"left":
				src = Vector2i(bx - 5, by + along)
				dst = Vector2i(bx + 1 + (i % 2), by + along)
			"right":
				src = Vector2i(bx + T + 4, by + along)
				dst = Vector2i(bx + T - 2 - (i % 2), by + along)
			_:
				continue
		if src.x < 0 or src.x >= MAP_W or src.y < 0 or src.y >= MAP_H:
			continue
		var c := _img.get_pixel(src.x, src.y)
		if _is_green(c):
			_set_pixel(dst.x, dst.y, c.darkened(0.08))

func _paint_waypoint() -> void:
	# نقطه‌ی اسپاون در غرب شهر: سکوی سنگی گرد روی جاده (جای زمین خاکی گالری)
	var cx := OX - 500
	var cy := OY
	var r := 32.0
	var brick := Color(0.64, 0.62, 0.59)
	var brick_d := Color(0.55, 0.53, 0.51)
	var mortar := Color(0.38, 0.36, 0.34)
	var warm := Color(1.0, 0.88, 0.62)
	for dy in range(-34, 35):
		for dx in range(-34, 35):
			var d := Vector2(float(dx), float(dy)).length()
			if d > r:
				continue
			# آجرك‌های ۷×۵ با بند ۱px، مثل سنگ‌فرش میدان
			var row := int((dy + 40) / 6)
			var off := 3 if row % 2 == 1 else 0
			var bx := posmod(dx + off, 7)
			var c := mortar if bx == 0 or (dy + 40) % 6 == 0 else brick
			if c == brick and (bx * 3 + row) % 4 == 0:
				c = brick_d
			if d > r - 2.5:
				c = mortar
			elif d > 18.0:
				c = c.lerp(warm, 0.06 * (1.0 - d / r))
			_set_pixel(cx + dx, cy + dy, c)

func _paint_tram_rails() -> void:
	# ریل تراموا: بستر شنی + تراورس چوبی + دو ریل فولادی (جایگزین Polygon خام).
	var y0 := OY - 292
	var gravel := Color(0.45, 0.42, 0.38)
	var gravel_d := Color(0.38, 0.35, 0.32)
	for px in range(OX - 200, OX + 60):
		for py in range(y0 - 8, y0 + 9):
			_set_pixel(px, py, gravel_d if (px * 17 + py * 41) % 23 == 0 else gravel)
	for tx in range(OX - 200, OX + 60, 10):
		_fill_rect(tx, y0 - 3, 7, 7, Color(0.36, 0.27, 0.17))
		_fill_rect(tx, y0 - 3, 7, 2, Color(0.42, 0.32, 0.2))
	for ry in [y0 - 6, y0 + 5]:
		for px in range(OX - 200, OX + 60):
			_set_pixel(px, ry, Color(0.62, 0.63, 0.66))
			_set_pixel(px, ry + 1, Color(0.35, 0.36, 0.4))

func _paint_fountain() -> void:
	# فواره سنگی وسط میدان (جایگزین Polygon خام): لبه سنگی + آب دوتایی + سکو.
	var rim_l := Color(0.62, 0.61, 0.64)
	var rim_d := Color(0.40, 0.39, 0.43)
	var deep := Color(0.22, 0.40, 0.53)
	var shal := Color(0.38, 0.60, 0.68)
	var spark := Color(0.88, 0.96, 1.0)
	for dy in range(-36, 37):
		for dx in range(-36, 37):
			var d := Vector2(float(dx), float(dy)).length()
			if d > 36.0:
				continue
			var c: Color
			if d > 33.0:
				c = rim_l
			elif d > 30.0:
				c = rim_d
			else:
				c = deep.lerp(shal, (30.0 - d) / 30.0 * 0.55)
				if d < 26.0 and (dx * 13 + dy * 29) % 97 == 0:
					c = spark
			_set_pixel(OX + dx, OY + dy, c)
	_fill_rect(OX - 6, OY - 6, 12, 12, rim_d)
	_fill_rect(OX - 4, OY - 4, 8, 8, rim_l)
	_fill_rect(OX - 2, OY - 2, 4, 4, shal)

func _paint_water_prefab() -> void:
	# حوض شرقی: لبه شنی + آب دوتایی + برق سطح (زیر ChestPond و RockPondها)
	var rim := Color(0.62, 0.55, 0.40)
	var rim_d := Color(0.50, 0.43, 0.30)
	var deep := Color(0.24, 0.42, 0.55)
	var shal := Color(0.40, 0.62, 0.70)
	var cx := 590 + OX
	var cy := 185 + OY
	for dy in range(-38, 39):
		for dx in range(-58, 59):
			var d := Vector2(float(dx) / 58.0, float(dy) / 38.0).length()
			if d > 1.0:
				continue
			var c: Color
			if d > 0.90:
				c = rim
			elif d > 0.82:
				c = rim_d
			else:
				c = deep.lerp(shal, (0.82 - d) / 0.82 * 0.5)
				if d < 0.7 and (dx * 13 + dy * 29) % 89 == 0:
					c = Color(0.88, 0.96, 1.0)
			_set_pixel(cx + dx, cy + dy, c)

func _paint_lamp_pools() -> void:
	# هاله گرم نور روی زمین زیر هر چراغ.
	var warm := Color(1.0, 0.84, 0.55)
	for lp in [Vector2(-300, -60), Vector2(0, -220), Vector2(300, -60)]:
		var cx := int(lp.x) + OX
		var cy := int(lp.y) + OY
		for dy in range(-30, 31):
			for dx in range(-30, 31):
				var d := Vector2(float(dx), float(dy)).length()
				if d <= 30.0:
					var base := _img.get_pixel(cx + dx, cy + dy)
					_img.set_pixel(cx + dx, cy + dy, base.lerp(warm, 0.22 * (1.0 - d / 30.0)))

func _paint_doorsteps() -> void:
	var dc := Color(0.48, 0.38, 0.25)
	for hx in [-400, -130, 130, 350]:
		_fill_rect(hx + OX - T, OY - 8 * T, T * 3, T, dc)
	for hx in [-250, 460]:
		_fill_rect(hx + OX - T, OY + 16 * T, T * 3, T, dc)

func _paint_foliage() -> void:
	var bush_positions := [
		Vector2(-38, -15), Vector2(-36, -15), Vector2(-14, -15), Vector2(-12, -15),
		Vector2(12, -15), Vector2(14, -15), Vector2(36, -15), Vector2(38, -15),
		Vector2(-24, 15), Vector2(-22, 15), Vector2(22, 15), Vector2(24, 15),
		Vector2(-44, -2), Vector2(-44, 2), Vector2(44, -2), Vector2(44, 2),
		Vector2(-10, -20), Vector2(10, -20), Vector2(-10, 20), Vector2(10, 20),
	]
	for b in bush_positions:
		_stamp_masked(int(b.x * T), int(b.y * T), _foliage, 0, 0)
	for bx in range(-40, 41, 8):
		if _rng.randf() > 0.4:
			_stamp_masked(bx * T, -15 * T, _foliage, 0, 0)
		if _rng.randf() > 0.4:
			_stamp_masked(bx * T, 15 * T, _foliage, 0, 0)
	# Sprout Lands meadow detail: bushes/flowers/rocks scattered (masked).
	var biom_cells := [
		Vector2i(0, 0), Vector2i(4, 0), Vector2i(0, 2),
		Vector2i(4, 2), Vector2i(0, 4), Vector2i(6, 1),
	]
	for i in range(36):
		var fx: int = _rng.randi_range(-44, 44)
		var fy: int = _rng.randi_range(-23, 23)
		var cell: Vector2i = biom_cells[_rng.randi() % biom_cells.size()]
		_stamp_masked(fx * T, fy * T, _sprout_biom, cell.x * T, cell.y * T)
