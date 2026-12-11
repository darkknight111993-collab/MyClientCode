# @orig_class: CQuestWnd
# @status: done
class_name QuestWnd
extends UIDialog

var basic_wnd: QuestBasicWnd = null
var extensive_wnd: QuestExtensiveWnd = null
var active_tab: int = 0


# @orig_method: 0x00817811 CQuestWnd::CQuestWnd
func _init() -> void:
	super._init()
	basic_wnd = QuestBasicWnd.new()
	extensive_wnd = QuestExtensiveWnd.new()
	active_tab = 0


func sync_all(log: UserQuestLog) -> void:
	basic_wnd.refresh_from_log(log)
	extensive_wnd.refresh_filtered(log, false)
