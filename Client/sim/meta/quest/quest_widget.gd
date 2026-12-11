# @orig_class: CQuestWidget
# @status: done
class_name QuestWidget
extends UIDialog

var tracked_quest_id: int = -1
var summary_text: String = ""
var has_claimable: bool = false


# @orig_method: 0x00926514 CQuestWidget::CQuestWidget
func _init() -> void:
	super._init()
	tracked_quest_id = -1
	summary_text = ""
	has_claimable = false


# @orig_method: 0x01520956 CQuestWidget::SyncFromLog
func sync_from_log(log: UserQuestLog) -> void:
	has_claimable = false
	summary_text = ""
	if log == null:
		return
	var active: Array[Dictionary] = log.get_active_quests()
	for q: Dictionary in active:
		if int(q["state"]) == UserQuestLog.STATE_COMPLETED:
			has_claimable = true
		if tracked_quest_id < 0 or int(q["id"]) == tracked_quest_id:
			tracked_quest_id = int(q["id"])
			summary_text = "%s (%d/%d)" % [str(q["title"]), int(q["progress"]), int(q["goal"])]
			break
