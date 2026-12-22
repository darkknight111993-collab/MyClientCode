# @orig_class: CQuestWnd
# @c_ref: myinfo_dialog_matrix.md §2.8 (sub_817A31)
# @status: done
class_name QuestWnd
extends UIDialog

const BTN_ID_LEFT: int = 1001
const BTN_ID_RIGHT: int = 1002
const SPRITE_BT_EVENT_LEFT: String = "MyInfo/MP_BtEventLeft"
const SPRITE_BT_EVENT_RIGHT: String = "MyInfo/MP_BtEventRight"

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
