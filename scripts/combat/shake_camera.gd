# فایل: shake_camera.gd
# دوربین با لرزش مبتنی بر trauma (الگوی استاندارد game-feel).
# رویدادها trauma اضافه می‌کنند؛ لرزش واقعی متناسب با مجذور آن است
# تا ضربه‌های کوچک ظریف و ضربه‌های بزرگ کوبنده باشند.
extends Camera2D

@export var decay_per_sec: float = 3.0
@export var max_offset_px: float = 14.0

var _trauma: float = 0.0
var _noise: FastNoiseLite = null
var _noise_t: float = 0.0
# نواحی فعال دوربین (مرتب‌سازی با اولویت)
var _zones: Array = []
var _base_limits := {"left": -1000000, "top": -1000000, "right": 1000000, "bottom": 1000000}

func _ready() -> void:
	add_to_group("shake_camera")
	_noise = FastNoiseLite.new()
	_noise.seed = randi()
	_noise.frequency = 0.08
	_base_limits["left"] = limit_left
	_base_limits["top"] = limit_top
	_base_limits["right"] = limit_right
	_base_limits["bottom"] = limit_bottom

# ورود/خروج ناحیه (اولویت بالاتر می‌برد)
func enter_zone(zone: CameraZone) -> void:
	if not _zones.has(zone):
		_zones.append(zone)
	_apply_zone()

func exit_zone(zone: CameraZone) -> void:
	_zones.erase(zone)
	_apply_zone()

func _apply_zone() -> void:
	var best: CameraZone = null
	for zone in _zones:
		if not is_instance_valid(zone):
			continue
		if best == null or zone.zone_priority > best.zone_priority:
			best = zone
	if best == null:
		limit_left = _base_limits["left"]
		limit_top = _base_limits["top"]
		limit_right = _base_limits["right"]
		limit_bottom = _base_limits["bottom"]
		zoom = Vector2.ONE
		return
	var rect: Rect2 = best.zone_rect()
	limit_left = int(rect.position.x)
	limit_top = int(rect.position.y)
	limit_right = int(rect.end.x)
	limit_bottom = int(rect.end.y)
	if best.use_zoom:
		zoom = best.zone_zoom

func add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)

func _process(delta: float) -> void:
	if _trauma <= 0.0:
		offset = Vector2.ZERO
		return
	_trauma = maxf(0.0, _trauma - decay_per_sec * delta)
	_noise_t += delta * 60.0
	var shake := _trauma * _trauma
	offset = Vector2(
		_noise.get_noise_1d(_noise_t) * max_offset_px * shake,
		_noise.get_noise_1d(_noise_t + 1000.0) * max_offset_px * shake)
