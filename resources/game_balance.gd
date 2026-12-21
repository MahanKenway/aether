# فایل: game_balance.gd
# اعداد سراسری تعادل بازی در یک فایل .tres.
class_name GameBalanceData
extends Resource

# XP لازم برای رفتن از لول N به N+1: base * growth^(N-1)
# اوایل بازی سریع‌تر لول می‌شوی (تحقیق: 10–20 دقیقه اول باید احساس پیشرفت کند)
@export var xp_base_next: int = 80
@export var xp_growth: float = 1.28
@export var xp_max_next: int = 2500
# بونوس هر لول
@export var level_hp_bonus: int = 15
@export var level_stat_bonus: int = 2
# جایزه کمبوی کشتار (ضربات پشت‌سرهم بدون خوردن آسیب)
@export var combo_kill_bonus_gold: int = 3
@export var combo_kill_xp_mult: float = 1.15
# باس: سکه اضافه هنگام شکست
@export var boss_bonus_gold: int = 40
# پاداش کمبو: هر چند ضربه بدون آسیب
@export var combo_milestone_hits: int = 5
@export var combo_milestone_resonance: int = 20
@export var combo_buff_mult: float = 1.25
@export var combo_buff_sec: float = 4.0
# پری: پنجره بخشش، تبدیل به فشار، کول‌داون
@export var parry_window_sec: float = 0.15
@export var parry_siphon_mult: float = 0.8
@export var parry_cooldown_sec: float = 0.4
# فریب vent: حداقل knockback، ضریب جایزه، مدت گیجی
@export var vent_lure_min_knockback: float = 200.0
@export var vent_lure_bonus_mult: float = 1.5
@export var vent_lure_stagger_sec: float = 1.2
# شکاف اتر: مدت گیجی و ضریب خسارت در گیجی
@export var fracture_stagger_sec: float = 2.5
@export var fracture_bonus_mult: float = 1.5
# برد علامت‌گذاری همراه
@export var mark_range: float = 320.0
# جایزه پاک‌سازی اتاق (تحقیق: پاداش مهارت/ریسک، نه kill-spam)
@export var room_clear_xp: int = 25
@export var room_clear_gold: int = 8
# بافر ورودی (تحقیق: ~150ms)
@export var input_buffer_sec: float = 0.15
# نسبت i-frame دش به مدت دش (تحقیق: ~70%)
@export var dash_iframe_ratio: float = 0.7

# --- پک حس (فاز ۱) — منبع حقیقت واحد؛ کنترلر در _ready کش می‌کند ---
# بافر اکشن‌های عمومی (ضربه/دش/پری/بوست): عمداً بلندتر از input_buffer_sec تا
# ضربه‌های زنجیره‌ای وسط سینگ بلند حمله گم نشوند
@export var action_buffer_sec: float = 0.3
# پنجرهٔ زنجیره حمله سبک (۳ ضربه، سومی پایانی)
@export var chain_window_sec: float = 0.7
# بافر پرش: فشار کمی قبل از فرود هم پرش ثبت می‌شود
@export var jump_buffer_sec: float = 0.15
# حس پرش (پروفایل صحنه می‌تواند override کند)
@export var coyote_sec: float = 0.1
@export var variable_jump_sec: float = 0.2
@export var apex_hang: bool = true
# قوس پرش (قرارداد اسلایس: ~۲٫۵×قد بدن ۲۲px ⇒ هدف ~55px)
# متناسب: v0=323 و g=1.0× ⇒ امضای کمتر، سقوط سریع‌تر (Hollow-Knight lean)
@export var jump_velocity: float = -323.0
@export var gravity_mult: float = 1.0
# بوست وایسپ: کول‌داون با/بدون مصرف رزونانس + پنجرهٔ ضربهٔ دوم + یادداشت آموزشی
@export var boost_cd_resonant_sec: float = 0.8
@export var boost_cd_plain_sec: float = 2.5
@export var boost_active_window_sec: float = 0.45
@export var boost_fail_note_cd_sec: float = 0.8
# کول‌داون Vent (تخلیهٔ اورهیت)
@export var vent_cooldown_sec: float = 12.0

func xp_for_level(level: int) -> int:
	var n := float(maxi(1, level))
	var need := float(xp_base_next) * pow(xp_growth, n - 1.0)
	return clampi(int(need), xp_base_next, xp_max_next)
