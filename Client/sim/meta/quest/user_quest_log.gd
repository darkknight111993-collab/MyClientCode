# @orig_class: CUserQuestLog
# @status: done
class_name UserQuestLog
extends RefCounted

const STATE_ACTIVE: int = 0
const STATE_COMPLETED: int = 1
const STATE_CLAIMED: int = 2

var quests: Dictionary = {} # quest_id -> Dictionary


# @orig_method: 0x009287D7 CUserQuestLog::CUserQuestLog
func _init() -> void:
	quests = {}


# @orig_method: 0x01522BD7 CUserQuestLog::AcceptQuest
func accept_quest(quest_id: int, title: String, goal_count: int = 1, reward_lucci: int = 200, is_daily: bool = false) -> void:
	quests[quest_id] = {
		"id": quest_id,
		"title": title,
		"progress": 0,
		"goal": maxi(goal_count, 1),
		"reward_lucci": maxi(reward_lucci, 0),
		"is_daily": is_daily,
		"state": STATE_ACTIVE,
	}


func advance_quest(quest_id: int, delta: int = 1) -> bool:
	if not quests.has(quest_id):
		return false
	var q: Dictionary = quests[quest_id]
	if int(q["state"]) != STATE_ACTIVE:
		return false
	q["progress"] = mini(int(q["progress"]) + maxi(delta, 1), int(q["goal"]))
	if int(q["progress"]) >= int(q["goal"]):
		q["state"] = STATE_COMPLETED
		return true
	return false


func claim_reward(quest_id: int, inventory: ItemInventoryNew) -> int:
	if not quests.has(quest_id):
		return 0
	var q: Dictionary = quests[quest_id]
	if int(q["state"]) != STATE_COMPLETED:
		return 0
	q["state"] = STATE_CLAIMED
	var lucci: int = int(q["reward_lucci"])
	if inventory != null and lucci > 0:
		inventory.lucci_balance += lucci
	return lucci


func get_active_quests() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for q_val in quests.values():
		var q: Dictionary = q_val as Dictionary
		if int(q.get("state", STATE_CLAIMED)) < STATE_CLAIMED:
			out.append(q)
	return out
