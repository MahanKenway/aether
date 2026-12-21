# فایل: quest_step.gd
# یک گام کوئست داده‌محور.
class_name QuestStep
extends Resource

@export var id: String = ""
@export var title: String = ""
@export var description: String = ""
@export var required_flag: String = ""
@export var required_kills: int = 0
@export var reward_xp: int = 0
@export var reward_gold: int = 0
@export var unlocks_flag: String = ""

func is_complete() -> bool:
	if not required_flag.is_empty() and not WorldState.get_flag(required_flag):
		return false
	if required_kills > 0 and int(WorldState.stats.get("kills", 0)) < required_kills:
		return false
	return true

func grant() -> void:
	PartyManager.add_gold(reward_gold)
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var leader := tree.get_first_node_in_group("leader")
	if leader != null and leader.has_method("get_runtime"):
		var rt: Variant = leader.call("get_runtime")
		if rt != null:
			PartyManager.add_xp(str(rt.get("combatant_id")), reward_xp)
	if not unlocks_flag.is_empty():
		WorldState.set_flag(unlocks_flag, true)
