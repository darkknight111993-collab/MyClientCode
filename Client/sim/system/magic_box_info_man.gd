# @orig_class: CMagicBoxInfoMan
# @status: done
class_name MagicBoxInfoMan
extends RefCounted

var box_rewards: Dictionary = {}


# @orig_method: 0x009965E7 CMagicBoxInfoMan::CMagicBoxInfoMan
func _init() -> void:
	box_rewards = {}


# @orig_method: 0x00996578 CMagicBoxInfoMan::~CMagicBoxInfoMan
func dispose() -> void:
	box_rewards.clear()


func register_box(box_id: int, reward_ids: Array[int]) -> void:
	box_rewards[box_id] = reward_ids.duplicate()


func get_box_rewards(box_id: int) -> Array:
	return box_rewards.get(box_id, [])
