# @orig_class: CUserQuestLog
# @status: done
class_name UserQuestLog
extends RefCounted

const STATE_ACTIVE: int = 0
const STATE_COMPLETED: int = 1
const STATE_CLAIMED: int = 2

var quests: Dictionary = {} # quest_id -> Dictionary
var hud_tracker_map_1: Array = []
var hud_tracker_map_2: Array = []


# @orig_method: 0x009287D7 CUserQuestLog::CUserQuestLog
func _init() -> void:
	quests = {}
	hud_tracker_map_1 = []
	hud_tracker_map_2 = []


# @orig_method: 0x01522BD7 CUserQuestLog::AcceptQuest
func accept_quest(quest_id: int, title: String, goal_count: int = 1, reward_lucci: int = 200, is_daily: bool = false) -> void:
	quests[quest_id] = {
		"id": quest_id,
		"quest_id": quest_id,
		"title": title,
		"progress": 0,
		"goal": maxi(goal_count, 1),
		"reward_lucci": maxi(reward_lucci, 0),
		"is_daily": is_daily,
		"quest_type": 0 if is_daily else 1,
		"log_1_to_6": [0, 0, 0, 0, 0, 0],
		"state": STATE_ACTIVE,
	}


func advance_quest(quest_id: int, delta: int = 1) -> bool:
	if not quests.has(quest_id):
		return false
	var q: Dictionary = quests[quest_id]
	if int(q["state"]) != STATE_ACTIVE:
		return false
	var next_prog: int = mini(int(q["progress"]) + maxi(delta, 1), int(q["goal"]))
	q["progress"] = next_prog
	var logs: Array = q.get("log_1_to_6", [0, 0, 0, 0, 0, 0]) as Array
	if logs.size() < 6:
		logs.resize(6)
		for i in range(logs.size()):
			if logs[i] == null:
				logs[i] = 0
	logs[0] = next_prog
	q["log_1_to_6"] = logs
	if next_prog >= int(q["goal"]):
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


func load_from_account_quests(raw_q_container: Variant) -> void:
	quests.clear()
	hud_tracker_map_1.clear()
	hud_tracker_map_2.clear()
	var raw_q_list: Array = []
	var is_schema_q: bool = false
	if raw_q_container is Dictionary:
		is_schema_q = true
		var qcd: Dictionary = raw_q_container as Dictionary
		var recs: Variant = qcd.get("records", [])
		if recs is Array:
			raw_q_list = recs as Array
		var m1: Variant = qcd.get("hud_quest_tracker_map_1", [])
		if m1 is Array:
			hud_tracker_map_1 = (m1 as Array).duplicate(true)
		var m2: Variant = qcd.get("hud_quest_tracker_map_2", [])
		if m2 is Array:
			hud_tracker_map_2 = (m2 as Array).duplicate(true)
	elif raw_q_container is Array:
		raw_q_list = raw_q_container as Array

	for rq in raw_q_list:
		if not (rq is Dictionary):
			continue
		var qd: Dictionary = rq as Dictionary
		var qid: int = int(qd.get("quest_id", qd.get("id", 0)))
		var qtype: int = int(qd.get("quest_type", 0 if bool(qd.get("is_daily", true)) else 1))
		var is_daily: bool = bool(qd.get("is_daily", qtype == 0))
		var logs_arr: Array = [0, 0, 0, 0, 0, 0]
		var raw_logs: Variant = qd.get("log_1_to_6", [])
		if raw_logs is Array:
			for li: int in range(mini(6, (raw_logs as Array).size())):
				logs_arr[li] = int((raw_logs as Array)[li])
		var prog: int = int(logs_arr[0]) if (raw_logs is Array and not (raw_logs as Array).is_empty()) else int(qd.get("progress", 0))
		var goal_v: int = maxi(int(qd.get("goal", 1)), 1)
		var reward_v: int = maxi(int(qd.get("reward_lucci", 200)), 0)
		var title_v: String = str(qd.get("title", "Nhiệm vụ #%d" % qid))
		accept_quest(qid, title_v, goal_v, reward_v, is_daily)
		if quests.has(qid):
			var qref: Dictionary = quests[qid] as Dictionary
			qref["quest_type"] = qtype
			var clamped_prog: int = clampi(prog, 0, int(qref["goal"]))
			qref["progress"] = clamped_prog
			logs_arr[0] = clamped_prog
			qref["log_1_to_6"] = logs_arr
			if is_schema_q or qd.has("quest_state"):
				var wire_state: int = int(qd.get("quest_state", 1))
				if bool(qd.get("claimed", false)) or wire_state >= 3:
					qref["state"] = STATE_CLAIMED
				elif wire_state == 2:
					qref["state"] = STATE_COMPLETED
				else:
					qref["state"] = STATE_ACTIVE
			else:
				qref["state"] = clampi(int(qd.get("state", STATE_ACTIVE)), STATE_ACTIVE, STATE_CLAIMED)


func export_account_quests() -> Dictionary:
	var q_records: Array = []
	var qids: Array = quests.keys()
	qids.sort()
	for qid in qids:
		var qv: Variant = quests[qid]
		if not (qv is Dictionary):
			continue
		var qd: Dictionary = qv as Dictionary
		var st_log: int = int(qd.get("state", STATE_ACTIVE))
		var is_daily_q: bool = bool(qd.get("is_daily", true))
		var qtype: int = int(qd.get("quest_type", 0 if is_daily_q else 1))
		var logs_out: Array = [int(qd.get("progress", 0)), 0, 0, 0, 0, 0]
		var raw_logs: Variant = qd.get("log_1_to_6", [])
		if raw_logs is Array:
			for li: int in range(mini(6, (raw_logs as Array).size())):
				logs_out[li] = int((raw_logs as Array)[li])
		logs_out[0] = int(qd.get("progress", 0))
		q_records.append({
			"quest_id": int(qd.get("id", qid)),
			"log_1_to_6": logs_out,
			"quest_type": qtype,
			"quest_state": 2 if st_log >= STATE_COMPLETED else 1,
			"claimed": st_log == STATE_CLAIMED,
			"title": str(qd.get("title", "Nhiệm vụ")),
			"goal": int(qd.get("goal", 1)),
			"reward_lucci": int(qd.get("reward_lucci", 200)),
		})
	return {
		"records": q_records,
		"hud_quest_tracker_map_1": hud_tracker_map_1.duplicate(true),
		"hud_quest_tracker_map_2": hud_tracker_map_2.duplicate(true),
	}


func sync_to_quest_man(q_man: UserQuestMan) -> void:
	if q_man == null:
		return
	q_man.sync_from_quest_log(self)

