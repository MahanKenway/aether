# فایل: interact_forward.gd
# Area2D تعامل: درخواست interact را به NPC والد فوروارد می‌کند.
extends Area2D

var owner_npc: Node = null

func interact() -> void:
	if owner_npc != null and owner_npc.has_method("interact"):
		owner_npc.call("interact")
