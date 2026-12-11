# @orig_class: CUserQuestMan
# @status: done
class_name UserQuestMan
extends RefCounted

var active_quests: Dictionary = {}
var completed_quest_ids: Array[int] = []


# @orig_method: 0x0092B284 CUserQuestMan::CUserQuestMan
func _init() -> void:
	active_quests = {}
	completed_quest_ids = []


# @orig_method: 0x0092AFE0 CUserQuestMan::~CUserQuestMan
func dispose() -> void:
	active_quests.clear()
	completed_quest_ids.clear()


func accept_quest(quest_id: int, goal: int = 1) -> void:
	active_quests[quest_id] = {"progress": 0, "goal": maxi(goal, 1)}


func advance_quest(quest_id: int, delta: int = 1) -> bool:
	if not active_quests.has(quest_id):
		return false
	var q: Dictionary = active_quests[quest_id]
	q["progress"] = mini(int(q["progress"]) + maxi(delta, 0), int(q["goal"]))
	if int(q["progress"]) >= int(q["goal"]):
		active_quests.erase(quest_id)
		if not completed_quest_ids.has(quest_id):
			completed_quest_ids.append(quest_id)
		return true
	return false
