# فایل: character_data.gd
# این کلاس داده‌های یک شخصیت (عضو تیم یا NPC) را نگه می‌دارد.
# تمام داده‌های بازی به صورت Resource تعریف می‌شوند تا در ویرایشگر قابل ساخت باشند.
class_name CharacterData
extends Resource

@export var display_name: String = "کاراکتر"
@export var max_hp: int = 100
@export var max_mp: int = 30
@export var level: int = 1

# آمارهای پایه
@export var strength: int = 10
@export var defense: int = 5
@export var magic: int = 8
@export var speed: int = 6
@export var luck: int = 5

# مسیر صحنه نمایش کاراکتر (در فازهای بعدی استفاده می‌شود)
@export var scene_path: String = ""

# --- فاز ۲: سامانه نبرد (فشار بخار و رزونانس) ---
# حداکثر فشار بخار این شخصیت
@export var max_pressure: int = 100
# سهم این شخصیت در افزایش رزونانس مشترک تیم
@export var max_resonance_contribution: int = 15
# شانس ضربه بحرانی (۰ تا ۱)
@export var crit_chance: float = 0.1
# ضریب خسارت ضربه بحرانی
@export var crit_multiplier: float = 2.0
# خسارت به خود هنگام داغ شدن بیش از حد (Overheat)
@export var overheat_self_damage: int = 12
# ضریب تقویت اقدام بعدی پس از داغ شدن
@export var overheat_boost_mult: float = 1.5

# --- فاز ۲ بازبینی‌شده: مبارزه ریل‌تایم ---
# سرعت حرکت (پیکسل بر ثانیه)
@export var move_speed: float = 200.0
# هزینه فشار برای دش
@export var dash_pressure_cost: int = 20
# مسافت دش (پیکسل)
@export var dash_distance: float = 130.0
# کول‌داون دش (ثانیه)
@export var dash_cooldown_sec: float = 0.6
# مدت مصونیت هنگام دش (ثانیه)
@export var dash_iframe_sec: float = 0.3
# مهلت خرج کردن فشار قبل از داغ‌شدن (ثانیه)
@export var overheat_window_sec: float = 3.0
# برد حمله سبک و سنگین (پیکسل)
@export var light_attack_range: float = 55.0
@export var heavy_attack_range: float = 70.0
# شیت اسپرایت کاراکتر (خالی یعنی placeholder)
@export var sprite_sheet: Texture2D = null
# سبک انیمیشن: "adventurer" (ست Dotmancer) یا "rm" (ست ۳فریمه چندجهته ۲۴×۳۲)
@export var anim_style: String = "adventurer"
# اندازه سلول ست rm (سطرها: روبرو/چپ/راست/پشت؛ فریم میانی = ایستاده)
@export var anim_cell: Vector2 = Vector2(24, 32)
# Optional native SpriteFrames resource. Used by the production Hero/Wisp atlases.
@export_file("*.tres") var animation_resource_path: String = ""
@export var animation_scale: Vector2 = Vector2.ONE

@export var idle_life_enabled: bool = false
