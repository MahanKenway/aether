# فایل: sprite_anim_builder.gd
# سازنده دسته‌ای SpriteFrames از روی شیت‌های گریدی.
# مختصات از دمو/مستندات پک‌ها استخراج شده، نه حدس.
class_name SpriteAnimBuilder
extends RefCounted

# ساخت SpriteFrames کامل ست adventurer (Dotmancer): Idle/Run/Attack × ۴ جهت
# نقشه فریم: Idle 8-23، Run 24-39، Attack 40-55 (هر جهت ۴ فریم، ترتیب down/left/right/top)
static func build_adventurer(tex: Texture2D) -> SpriteFrames:
	var frames := SpriteFrames.new()
	var cols := 4
	var cell := Vector2(128, 128)
	var kinds := {"Idle": 8, "Run": 24, "Attack": 40}
	var dirs := ["DOWN", "LEFT", "RIGHT", "TOP"]
	for kind in kinds.keys():
		var base: int = kinds[kind]
		for d in dirs.size():
			var anim_name := "%s_%s" % [kind, dirs[d]]
			var indices: Array = []
			for i in 4:
				indices.append(base + d * 4 + i)
			_add_anim(frames, tex, cols, cell, anim_name, indices, 8.0, kind != "Attack")
	return frames

# ست boar (Dotmancer): ردیف ۱ walk-down، ردیف ۱۲ back، ردیف ۲ side
static func build_boar(tex: Texture2D) -> SpriteFrames:
	var frames := SpriteFrames.new()
	_add_anim(frames, tex, 4, Vector2(128, 128), "run_DOWN", [4, 5, 6, 7], 8.0, true)
	_add_anim(frames, tex, 4, Vector2(128, 128), "run_TOP", [48, 49, 50, 51], 8.0, true)
	_add_anim(frames, tex, 4, Vector2(128, 128), "run_SIDE", [8, 9, 10, 11], 10.0, true)
	_add_anim(frames, tex, 4, Vector2(128, 128), "idle_DOWN", [0, 1, 2, 3], 4.0, true)
	return frames

# ست Serial ایستاده (ردیف ۰، ۴ فریم ۳۲px) + walk (همان فریم‌ها با bob)
static func build_serial_idle(tex: Texture2D) -> SpriteFrames:
	var frames := SpriteFrames.new()
	_add_anim(frames, tex, 4, Vector2(32, 32), "idle", [0, 1, 2, 3], 4.0, true)
	_add_anim(frames, tex, 4, Vector2(32, 32), "walk", [0, 1, 2, 3], 8.0, true)
	return frames

# ست NPC حیوانی autumn_farming (۳۲۰×۱۶۰): ردیف ۰ آیدل ۳ فریم ۴۰px
static func build_sheet_idle_3f(tex: Texture2D) -> SpriteFrames:
	var frames := SpriteFrames.new()
	_add_anim(frames, tex, 8, Vector2(40, 40), "idle", [0, 1, 2], 4.0, true)
	_add_anim(frames, tex, 8, Vector2(40, 40), "walk", [0, 1, 2], 8.0, true)
	return frames

# ست حیوان کامل: آیدل (ردیف ۰، ۳ فریم) + راه‌رفتن (ردیف ۱، ۸ فریم)
static func build_sheet_animal(tex: Texture2D) -> SpriteFrames:
	var frames := SpriteFrames.new()
	_add_anim(frames, tex, 8, Vector2(40, 40), "idle", [0, 1, 2], 4.0, true)
	var walk: Array = []
	for i in 8:
		walk.append(8 + i)
	_add_anim(frames, tex, 8, Vector2(40, 40), "walk", walk, 8.0, true)
	return frames

# ست repack چارلز گابریل (۲۴×۷۲): سطرها [پشت، نیمرخ، روبرو] — فقط روبرو (سطر ۲)
static func build_rep_idle(tex: Texture2D) -> SpriteFrames:
	var frames := SpriteFrames.new()
	_add_anim(frames, tex, 1, Vector2(24, 24), "idle", [2], 4.0, true)
	_add_anim(frames, tex, 1, Vector2(24, 24), "walk", [2], 10.0, true)
	return frames

# ست Pepper از روی فایل واقعی (‏۱۸۰×۱۲۸: بلوک ۷۲×۱۲۸ + پرتره):
# ۳ ستون ۲۴×۳۲، سطرها [روبرو، چپ، راست، پشت] — ستون چهارم خالی است
static func build_rm_companion(tex: Texture2D, cols: int, cell: Vector2) -> SpriteFrames:
	var frames := SpriteFrames.new()
	var rows := {"DOWN": 0, "TOP": 3, "LEFT": 1, "RIGHT": 2}
	for dir in rows.keys():
		var base: int = rows[dir] * cols
		var run_idx: Array = []
		for i in cols:
			run_idx.append(base + i)
		_add_anim(frames, tex, cols, cell, "Idle_%s" % dir, [base + 1], 4.0, true)
		_add_anim(frames, tex, cols, cell, "Run_%s" % dir, run_idx, 8.0, true)
		_add_anim(frames, tex, cols, cell, "Attack_%s" % dir, run_idx, 10.0, true)
	return frames

# انتخاب خودکار بیلدر NPC بر اساس حالت فریم
static func build_npc(tex: Texture2D, mode: String) -> SpriteFrames:
	match mode:
		"serial32":
			return build_serial_idle(tex)
		"strip16":
			return build_strip(tex, 4, Vector2(16, 20), 4.0, "idle")
		"strip18":
			return build_strip(tex, 3, Vector2(16, 18), 4.0, "idle")
		"rtp48":
			return build_rtp_idle(tex, Vector2(48, 64))
		"sheet40":
			return build_sheet_animal(tex)
		_:
			return build_rep_idle(tex)

# آیدل NPC از ست RTP: فقط فریم میانی سطر روبرو (بدون راه‌رفتن درجا)
static func build_rtp_idle(tex: Texture2D, cell: Vector2) -> SpriteFrames:
	var frames := SpriteFrames.new()
	var cols := maxi(1, int(tex.get_width() / cell.x))
	_add_anim(frames, tex, cols, cell, "idle", [1], 4.0, true)
	return frames

# ست دشمن RTP استاندارد (سطرها: down/left/right/up، هر سطر ۳ فریم)
static func build_rtp_enemy(tex: Texture2D, cell: Vector2) -> SpriteFrames:
	var frames := SpriteFrames.new()
	var rows := {"DOWN": 0, "LEFT": 1, "RIGHT": 2, "TOP": 3}
	for dir in rows.keys():
		var base: int = rows[dir] * 3
		_add_anim(frames, tex, 3, cell, "run_%s" % dir, [base, base + 1, base + 2], 8.0, true)
	_add_anim(frames, tex, 3, cell, "idle_DOWN", [1], 4.0, true)
	return frames

# نوار افقی ساده: count فریم کنار هم
static func build_strip(tex: Texture2D, count: int, cell: Vector2, fps: float, anim_name: String = "default") -> SpriteFrames:
	var frames := SpriteFrames.new()
	var indices: Array = []
	for i in count:
		indices.append(i)
	_add_anim(frames, tex, count, cell, anim_name, indices, fps, true)
	return frames

# افکت overlay تک‌اجرا (نوار افقی، بدون حلقه): تعداد فریم از روی عرض شیت
static func build_overlay(tex: Texture2D, cell: Vector2, fps: float) -> SpriteFrames:
	var frames := SpriteFrames.new()
	var count := maxi(1, int(tex.get_width() / cell.x))
	var indices: Array = []
	for i in count:
		indices.append(i)
	_add_anim(frames, tex, count, cell, "play", indices, fps, false)
	return frames

# شیت گرید pixelfx: cols ستون، count فریم، تک‌اجرا (یا حلقه) — انیمیشن همیشه "play" نام دارد
static func build_fx_grid(tex: Texture2D, cols: int, count: int, cell: Vector2, fps: float, loop: bool = false) -> SpriteFrames:
	var frames := SpriteFrames.new()
	var indices: Array = []
	for i in count:
		indices.append(i)
	_add_anim(frames, tex, cols, cell, "play", indices, fps, loop)
	return frames

static func _add_anim(frames: SpriteFrames, tex: Texture2D, cols: int, cell: Vector2, anim_name: String, indices: Array, fps: float, loop: bool) -> void:
	# Avoid the implicit empty default animation and keep names deterministic.
	if frames.has_animation("default") and frames.get_frame_count("default") == 0:
		frames.remove_animation("default")
	if not frames.has_animation(anim_name):
		frames.add_animation(anim_name)
		frames.set_animation_loop(anim_name, loop)
		frames.set_animation_speed(anim_name, fps)
	for i in indices.size():
		var idx: int = indices[i]
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2((idx % cols) * cell.x, int(idx / cols) * cell.y, cell.x, cell.y)
		frames.add_frame(anim_name, atlas)
