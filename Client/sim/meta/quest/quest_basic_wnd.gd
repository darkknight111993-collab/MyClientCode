# @orig_class: CQuestBasicWnd
# @status: done
class_name QuestBasicWnd
extends UIDialog

var listed_quests: Array[Dictionary] = []
var selected_quest_id: int = -1


# @orig_method: 0x00667B9D CQuestBasicWnd::CQuestBasicWnd
func _init() -> void:
	super._init()
	listed_quests = []
	selected_quest_id = -1


func refresh_from_log(log: UserQuestLog) -> void:
	listed_quests = log.get_active_quests() if log != null else []
	if not listed_quests.is_empty() and selected_quest_id < 0:
		selected_quest_id = int(listed_quests[0]["id"])
