# فایل: ability_data.gd
# این کلاس یک توانایی/جادو را تعریف می‌کند.
class_name AbilityData
extends Resource

enum TargetType { SELF, ALLY, ENEMY, ALL_ENEMIES, ALL_ALLIES }

@export var display_name: String = "توانایی"
@export var description: String = ""
@export var mp_cost: int = 0
@export var power: int = 10
@export var target_type: TargetType = TargetType.ENEMY

# --- فاز ۲: نوع توانایی در سامانه فشار و رزونانس ---
enum AbilityType { STEAM, AETHER, PHYSICAL }

@export var ability_type: AbilityType = AbilityType.PHYSICAL
# فشار لازم برای استفاده (توانایی‌های بخار)
@export var pressure_cost: int = 0
# فشاری که با استفاده از این توانایی به دست می‌آید (حمله ساده و دفاع)
@export var pressure_gain: int = 0
# رزونانسی که با استفاده از این توانایی مصرف می‌شود
@export var resonance_cost: int = 0
# رزونانسی که با استفاده از این توانایی به دست می‌آید (توانایی‌های اتر)
@export var resonance_gain: int = 0
# کول‌داون استفاده مجدد (ثانیه) — برای توانایی ویژه همراه
@export var cooldown_sec: float = 0.0
# شعاع اثر توانایی‌های ناحیه‌ای (پیکسل)
@export var effect_radius: float = 0.0
# مدت hit-stop هنگام اصابت (ثانیه) — صفر یعنی بدون توقف برای حفظ تمپو
@export var hitstop_sec: float = 0.0
# ضریب خسارت ضربه پایانی زنجیره سبک
@export var chain_finisher_mult: float = 1.6
# پنجره ادامه زنجیره حمله سبک (ثانیه)
@export var chain_window_sec: float = 0.7
# قدرت پس‌زدگی این حمله
@export var knockback_power: float = 160.0
# مدت کل حمله و لحظه اصابت (برای سینک انیمیشن آینده)
@export var duration_sec: float = 0.28
@export var strike_at_sec: float = 0.12
