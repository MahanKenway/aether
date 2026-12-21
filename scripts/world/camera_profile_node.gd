# فایل: camera_profile_node.gd
# گره نگهدارنده پروفایل دوربین صحنه.
# در صحنه به عنوان فرزند ریت قرار می‌گیرد و SceneManager آن را تشخیص می‌دهد.
class_name CameraProfileNode
extends Node

@export var profile: SceneCameraProfile
