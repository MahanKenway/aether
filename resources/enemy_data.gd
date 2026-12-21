# فایل: enemy_data.gd
# این کلاس داده‌های یک دشمن در نبرد را تعریف می‌کند.
class_name EnemyData
extends Resource

@export var display_name: String = "دشمن"
@export var max_hp: int = 50
@export var max_mp: int = 0
@export var strength: int = 8
@export var defense: int = 4
@export var speed: int = 5
@export var experience_reward: int = 20
@export var gold_reward: int = 10

# مسیر صحنه نمایش دشمن
@export var scene_path: String = ""

# --- فاز ۲: آمارهای نبرد دشمن ---
# قدرت پایه حمله دشمن
@export var attack_power: int = 8
# سهم دشمن در رزونانس (وقتی ضربه بحرانی می‌زند یا کم‌جان می‌ماند)
@export var resonance_contribution: int = 8
# شانس ضربه بحرانی (۰ تا ۱)
@export var crit_chance: float = 0.05
# ضریب خسارت ضربه بحرانی
@export var crit_multiplier: float = 1.5

# --- فاز ۲ بازبینی‌شده: هوش دشمن ریل‌تایم ---
# سرعت حرکت (پیکسل بر ثانیه)
@export var move_speed: float = 90.0
# برد شناسایی هدف (پیکسل)
@export var detect_range: float = 240.0
# برد حمله (پیکسل)
@export var attack_range: float = 44.0
# کول‌داون بین حمله‌ها (ثانیه)
@export var attack_cooldown_sec: float = 1.2
# شانس انداختن قلب (سلامتی) و سلول فشار هنگام مرگ
@export var heart_drop_chance: float = 0.35
@export var pressure_drop_chance: float = 0.4

# --- فاز ۴: سبک‌های مبارزه دشمن ---
# حمله دوربرد (پرتابه) به‌جای ضربه نزدیک
@export var is_ranged: bool = false
@export var projectile_speed: float = 220.0
@export var preferred_range: float = 200.0
@export var volley_count: int = 1
# یورش (جهش سریع به سمت هدف)
@export var has_lunge: bool = false
@export var lunge_speed: float = 420.0
@export var lunge_cooldown_sec: float = 2.5
# احضار نیرو در نیمه جان + خشم در ربع پایانی (مینی‌باس)
@export var can_summon: bool = false
@export var summon_data: EnemyData = null
@export var enrages: bool = false
# باس ماموریت: شکستش پیشرفت کوئست را جلو می‌برد
@export var quest_boss: bool = false
# شدت ضربه دشمن (trauma دوربین و hit-stop هنگام اصابت به بازیکن)
@export var attack_trauma: float = 0.2
@export var attack_hitstop: float = 0.0
# سقف شکاف اتر (۰ یعنی ندارد)؛ نقطه ضعف قابل رویت
@export var fracture_max: float = 0.0
# ست انیمیشن ("boar"/"rtp" یا خالی یعنی placeholder)
@export var anim_set: String = ""
@export var sprite_sheet: Texture2D = null
# اندازه سلول برای ست متحرک rtp (مثل ۲۴×۳۲)
@export var anim_cell: Vector2 = Vector2.ZERO
# ناحیه اسپرایت ثابت در شیت (برای دشمنان تک‌فریمی) + مقیاس نمایش
@export var sprite_rect: Rect2 = Rect2(0, 0, 0, 0)
@export var visual_scale: float = 1.0

# Aether deterministic layer. Off means the original controller/states remain in charge.
@export_group("Aether opt-in")
@export var emergent_enabled: bool = false
@export var morale_enabled: bool = false
@export_range(0, 100) var starting_courage: float = 70.0
@export var pack_tactics: bool = false
@export var heavy_telegraph: bool = false
@export var adaptive_pressure: bool = false
@export var hazard_awareness: bool = false
@export var brute_knockback: bool = false
@export var loot_enabled: bool = false
@export_range(0, 2) var elite_affix_count: int = 0
@export var slime_split_allowed: bool = false
@export var boss_profile: String = ""
@export var summon_rotation: Array[EnemyData] = []
@export var common_loot: Array[ItemData] = []
@export var rare_loot: Array[ItemData] = []
@export var epic_loot: Array[ItemData] = []
@export_range(1, 100) var director_cost: int = 1

# --- AI Brain (opt-in): مغز IAUS سه‌عاملی — فقط وقتی ai_brain_enabled خاموش باشد رفتار فعلی حفظ می‌شود
@export_group("AI Brain opt-in")
@export var ai_brain_enabled: bool = false
# میل به نبرد ۰..۱ — بالا: تعقیب/درگیری بیشتر
@export_range(0.0, 1.0) var ai_aggression: float = 0.7
# احتیاط در برابر بازیکن ماهر ۰..۱ — بالا: فرار/زانو زدن زودتر
@export_range(0.0, 1.0) var ai_caution: float = 0.3
