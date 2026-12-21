# فایل: item_data.gd
# این کلاس یک آیتم مصرفی (مثل معجون) یا یک pickup داخل مرحله را تعریف می‌کند.
class_name ItemData
extends Resource

enum PickupKind { NONE, HEALTH, PRESSURE, RESONANCE, COIN, KEY }

@export var display_name: String = "Item"
@export var description: String = ""
@export var heal_hp: int = 0
@export var heal_mp: int = 0
@export var quantity: int = 1
# نوع pickup داخل مرحله (NONE یعنی فقط آیتم موجودی، نه pickup)
@export var pickup_kind: PickupKind = PickupKind.NONE
# مقدار اثر pickup (جان/فشار/رزونانس بسته به نوع)
@export var pickup_amount: int = 0
