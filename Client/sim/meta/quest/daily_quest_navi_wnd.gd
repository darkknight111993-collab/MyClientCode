# @orig_class: CDailyQuestNaviWnd
# @status: done
class_name DailyQuestNaviWnd
extends UIDialog

var pending_daily_count: int = 0
var banner_text: String = ""


# @orig_method: 0x004BB7C2 CDailyQuestNaviWnd::CDailyQuestNaviWnd
func _init() -> void:
	super._init()
	pending_daily_count = 0
	banner_text = ""


func update_badge(log: UserQuestLog) -> void:
	pending_daily_count = 0
	if log != null:
		for q: Dictionary in log.get_active_quests():
			if bool(q.get("is_daily", false)):
				pending_daily_count += 1
	banner_text = "DAILY:%d" % pending_daily_count
