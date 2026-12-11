# @orig_class: CQuestExtensiveWnd
# @status: done
class_name QuestExtensiveWnd
extends QuestBasicWnd

var show_completed_only: bool = false


# @orig_method: 0x00925738 CQuestExtensiveWnd::CQuestExtensiveWnd
func _init() -> void:
	super._init()
	show_completed_only = false


# @orig_method: 0x0151FB38 CQuestExtensiveWnd::RefreshFiltered
func refresh_filtered(log: UserQuestLog, completed_only: bool = false) -> void:
	show_completed_only = completed_only
	listed_quests.clear()
	if log == null:
		return
	for q: Dictionary in log.get_active_quests():
		if not show_completed_only or int(q["state"]) == UserQuestLog.STATE_COMPLETED:
			listed_quests.append(q)
