# @orig_class: IGachaponHandler
# @status: done
class_name IGachaponHandler
extends RefCounted

var received_rewards: Array[Dictionary] = []


# @orig_method: 0x005CA36A IGachaponHandler::IGachaponHandler
func _init() -> void:
	received_rewards = []


# @orig_method: 0x015114FF IGachaponHandler::OnGachaponResult
func on_gachapon_result(item_id: int, item_name: String, grade: int) -> void:
	received_rewards.append({
		"item_id": item_id,
		"item_name": item_name,
		"grade": grade,
	})
