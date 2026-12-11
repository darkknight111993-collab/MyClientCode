# @orig_class: CDailyQuestDlg
# @status: done
class_name DailyQuestDlg
extends UIDialog

var daily_quests: Array[Dictionary] = []
var claimed_today: int = 0


# @orig_method: 0x004BD7B3 CDailyQuestDlg::CDailyQuestDlg
func _init() -> void:
	super._init()
	daily_quests = []
	claimed_today = 0


# @orig_method: 0x004BE24A CDailyQuestDlg::RefreshDaily
func refresh_daily(log: UserQuestLog) -> void:
	daily_quests.clear()
	if log == null:
		return
	for q: Dictionary in log.get_active_quests():
		if bool(q.get("is_daily", false)):
			daily_quests.append(q)
