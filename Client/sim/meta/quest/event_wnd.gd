# @orig_class: CEventWnd
# @c_ref: myinfo_dialog_matrix.md §2.8 (sub_662AEF, sub_661B82, sub_6624B5)
# @status: done
class_name EventWnd
extends UIDialog

const SPRITE_BACK_EVENT_DECO: String = "MyInfo/MP_Back_EventDeco"
const SPRITE_BACK_EVENT_EVENT: String = "MyInfo/MP_Back_Event_Event"
const SPRITE_BACK_EVENT_QUEST: String = "MyInfo/MP_Back_Event_Quest"
const SPRITE_EVENT_BACK: String = "MyInfo/Event_Back"
const SPRITE_EVENT_SEL_LOADING: String = "MyInfo/EventSelImg_Loading"
const SPRITE_EVENT_SEL_000: String = "MyInfo/EventSelImg_000"
const SPRITE_TOOLTIP_BACK: String = "MyInfo/MP_Tooltip_Back"
const SPRITE_TOOLTIP_ON_TEXT: String = "MyInfo/MP_Tooltip_OnText"
const SPRITE_ICON_NEW: String = "MyInfo/MP_Icon_New"
const SPRITE_EVENT_BT_END: String = "MyInfo/EventBt_End"
const SPRITE_BT_EVENT_LEFT: String = "MyInfo/MP_BtEventLeft"
const SPRITE_BT_EVENT_RIGHT: String = "MyInfo/MP_BtEventRight"
const SPRITE_BT_CHECKBOX_ON: String = "MyInfo/MP_BtCheckBox_On"

var active_events: Array[Dictionary] = []
var selected_event_id: int = -1


# @c_ref: CEventWnd::CEventWnd
func _init() -> void:
	super._init()
	active_events = []
	selected_event_id = -1


func set_events(p_events: Array[Dictionary]) -> void:
	active_events = p_events.duplicate(true)
	selected_event_id = int(active_events[0].get("id", -1)) if not active_events.is_empty() else -1
