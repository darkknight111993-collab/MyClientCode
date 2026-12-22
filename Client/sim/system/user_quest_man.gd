# @orig_class: CUserQuestMan
# @status: done
class_name UserQuestMan
extends RefCounted

var active_quests: Dictionary = {}
var completed_quest_ids: Array[int] = []
var hud_tracker_map_1: Array = []
var hud_tracker_map_2: Array = []


# @orig_method: 0x0092B284 CUserQuestMan::CUserQuestMan
func _init() -> void:
	active_quests = {}
	completed_quest_ids = []
	hud_tracker_map_1 = []
	hud_tracker_map_2 = []


# @orig_method: 0x0092AFE0 CUserQuestMan::~CUserQuestMan
func dispose() -> void:
	active_quests.clear()
	completed_quest_ids.clear()
	hud_tracker_map_1.clear()
	hud_tracker_map_2.clear()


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


func sync_from_quest_log(q_log: UserQuestLog) -> void:
	active_quests.clear()
	completed_quest_ids.clear()
	hud_tracker_map_1.clear()
	hud_tracker_map_2.clear()
	if q_log == null:
		return
	hud_tracker_map_1 = q_log.hud_tracker_map_1.duplicate(true)
	hud_tracker_map_2 = q_log.hud_tracker_map_2.duplicate(true)
	for qid in q_log.quests.keys():
		var qv: Variant = q_log.quests[qid]
		if not (qv is Dictionary):
			continue
		var qd: Dictionary = qv as Dictionary
		var int_id: int = int(qd.get("id", qid))
		var st: int = int(qd.get("state", UserQuestLog.STATE_ACTIVE))
		if st == UserQuestLog.STATE_ACTIVE:
			active_quests[int_id] = {
				"progress": int(qd.get("progress", 0)),
				"goal": maxi(int(qd.get("goal", 1)), 1),
				"quest_type": int(qd.get("quest_type", 0)),
			}
		else:
			if not completed_quest_ids.has(int_id):
				completed_quest_ids.append(int_id)

