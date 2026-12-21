# فایل: resonance_meter.gd
# رزونانس مشترک کل تیم در مبارزه ریل‌تایم.
# یک نمونه واحد ساخته می‌شود و بین رهبر و همراهان به اشتراک گذاشته می‌شود.
class_name ResonanceMeter
extends RefCounted

var value: int = 0
var max_value: int = 100

func add(amount: int) -> void:
	if amount <= 0:
		return
	value = mini(max_value, value + amount)

func spend(amount: int) -> void:
	value = maxi(0, value - amount)

func fraction() -> float:
	if max_value <= 0:
		return 0.0
	return float(value) / float(max_value)
