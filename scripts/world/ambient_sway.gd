# فایل: ambient_sway.gd
# تکونِ ملایمِ محیطی: چرخش حولِ پایهٔ شیء (+ بالا-پایینِ اختیاری).
# برای درخت/تختهٔ راهنما و هر پرچمِ گروه «swayable» — تا شهر کاملاً بی‌جان نباشد.
#
# چرخش حولِ پایه، نه مرکزِ اسپرایت: با Sprite2Dِ centered، مبدأ وسطِ تصویر است و
# چرخشِ ساده نوکِ درخت را با تنهٔ درخت قاطی می‌کند. اینجا موقعیت دور نقطهٔ پایه
# می‌چرخد و همان زاویه هم به rotation داده می‌شود ⇒ تنه روی زمین ثابت می‌ماند.
class_name AmbientSway
extends Node

const AMPLITUDE_DEG := 2.2      # دامنهٔ پیش‌فرض؛ بی‌سروصدا ولی دیده‌شدنی
const PERIOD_SEC := 3.4         # دورهٔ موجِ اصلی (بادی آرام)
const SECOND_WAVE := 0.28       # سهم موجِ دومِ سریع‌تر = حسِ وزشِ نامنظم
const BOB_PX := 0.0             # بالا-پایین ملایم (برای اجسامِ شناور)

## کلیدِ کلّی — اگر false باشد attach برای هیچ شیئی تکون نمی‌سازد.
static var enabled: bool = true

var _target: Node2D = null
var _base_pos := Vector2.ZERO
var _base_rot := 0.0
var _pivot := Vector2.ZERO
var _amp := 0.0
var _phase := 0.0
var _t := 0.0

## افزودن تکون به یک شیءِ صحنه. اگر قبلاً «Sway» داشته باشد همان برگردانده می‌شود.
static func attach(target: Node2D) -> AmbientSway:
	if not enabled:
		return null
	if target == null or not is_instance_valid(target):
		return null
	var existing := target.get_node_or_null("Sway")
	if existing is AmbientSway:
		return existing as AmbientSway
	if existing != null:
		existing.free()
	var sway := AmbientSway.new()
	sway.name = "Sway"
	target.add_child(sway)
	return sway

func _ready() -> void:
	_target = get_parent() as Node2D
	if _target == null:
		return
	_base_pos = _target.position
	_base_rot = _target.rotation
	# محور = پای شیء در همان فضایی که _base_pos در آن است (نه yِ محلیِ خام)
	_pivot = _base_pos + Vector2(0.0, _pivot_y())
	add_to_group("ambient_sway")
	# فاز و دامنهٔ اختصاصیِ هر شیء از هشِ مسیرش: همه با هم تکان نمی‌خورند، ولی تکرارپذیر است
	var h: int = absi(hash(String(_target.get_path())))
	_phase = float(h % 1000) / 1000.0 * TAU
	_amp = deg_to_rad(AMPLITUDE_DEG) * (0.75 + float((h / 1000) % 100) / 100.0 * 0.5)

## محورِ چرخش در فضای محلیِ هدف: لبهٔ پایینِ اسپرایت (= پای درخت/تخته).
func _pivot_y() -> float:
	if _target is Sprite2D:
		return (_target as Sprite2D).get_rect().end.y
	return 0.0

## خاموش/روشن کردن بی‌از‌دست‌دادنِ حالت: خاموش = برگشت به شکلِ اصلی.
func set_enabled(value: bool) -> void:
	set_process(value)
	if value or _target == null or not is_instance_valid(_target):
		return
	_target.rotation = _base_rot
	_target.position = _base_pos

func _process(delta: float) -> void:
	if _target == null or not is_instance_valid(_target):
		return
	# delta جمع می‌شود (نه زمانِ مطلق) تا با توقفِ بازی، تکون هم بایستد
	_t += delta
	var w := TAU / maxf(0.6, PERIOD_SEC)
	var angle := _amp * (sin(_t * w + _phase) + SECOND_WAVE * sin(_t * w * 2.3 + _phase * 1.7))
	_target.rotation = _base_rot + angle
	_target.position = _pivot + (_base_pos - _pivot).rotated(angle) + Vector2(0.0, BOB_PX * sin(_t * w))
