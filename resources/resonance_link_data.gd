# فایل: resonance_link_data.gd
# این کلاس حمله ترکیبی رزونانس (Resonance Burst) بین رهبر و یک همراه را تعریف می‌کند.
# در فاز ریل‌تایم، پیوند یک حمله ناحیه‌ای است که با ورودی مخصوص اجرا می‌شود.
class_name ResonanceLinkData
extends Resource

@export var link_name: String = "Twin Strike"
@export var description: String = ""
# قدرت پایه حمله ترکیبی
@export var power: int = 40
# حداقل رزونانس لازم برای فعال شدن پیوند
@export var required_resonance: int = 50
# مقدار رزونانسی که با استفاده از پیوند مصرف می‌شود
@export var resonance_cost: int = 80
# سقف رزونانس مشترک تیم
@export var max_resonance: int = 100
# شعاع اثر حمله ترکیبی (پیکسل)
@export var effect_radius: float = 130.0
# مدت hit-stop هنگام انفجار (ثانیه)
@export var hitstop_sec: float = 0.12
# قانون پوسیدگی اتر ریل‌تایم: این تعداد انفجار در این پنجره زمانی
@export var rot_burst_limit: int = 3
@export var rot_window_sec: float = 60.0
# ضریب خسارت هنگام پوسیدگی
@export var rot_damage_mult: float = 0.75
# قدرت پس‌زدگی انفجار
@export var knockback_power: float = 320.0
