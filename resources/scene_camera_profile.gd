# فایل: scene_camera_profile.gd
# پروفایل دوربین هر صحنه: حالت دوربین و تنظیمات مرتبط.
class_name SceneCameraProfile
extends Resource

enum CameraMode { TOP_DOWN, SIDE_SCROLL, BEHIND_FOLLOW }

@export var camera_mode: CameraMode = CameraMode.TOP_DOWN

# SIDE_SCROLL تنظیمات
@export_group("Side Scroll")
## ضریب گرانش (1.0 = استاندارد)
@export var gravity_scale: float = 1.0
## سرعت پرش
@export var jump_velocity: float = -420.0
## آیا در هوا می‌توان دش کرد؟
@export var air_dash: bool = true

# فاز ۱: پارامترهای حس پرش (research/platformer-companion)
@export_group("Jump Feel")
## فرصت پرش بعد از ترک لبه (ثانیه)
@export var coyote_sec: float = 0.1
## نگه‌داشتن دکمه تا این مدت اوج را کامل می‌کند
@export var variable_jump_sec: float = 0.2
## گرانش نصفه نزدیک اوج
@export var apex_hang: bool = true
## بافر پرش پیش از فرود (ثانیه)
@export var jump_buffer_sec: float = 0.15

# BEHIND_FOLLOW تنظیمات
@export_group("Behind Follow")
## سرعت اسکرول خودکار
@export var scroll_speed: float = 200.0
## عرض مسیر حرکت بازیکن
@export var lane_width: float = 120.0
