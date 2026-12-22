# @orig_class: CQuestEventView
# @c_ref: myinfo_dialog_matrix.md §2.8 (CEventWnd / CQuestEventView)
# @status: done
class_name QuestEventView
extends UIDialog

const SPRITE_BACK_EVENT_EVENT: String = EventWnd.SPRITE_BACK_EVENT_EVENT
const SPRITE_BACK_EVENT_QUEST: String = EventWnd.SPRITE_BACK_EVENT_QUEST
const SPRITE_EVENT_SEL_LOADING: String = EventWnd.SPRITE_EVENT_SEL_LOADING
const SPRITE_EVENT_SEL_000: String = EventWnd.SPRITE_EVENT_SEL_000
const SPRITE_ICON_NEW: String = EventWnd.SPRITE_ICON_NEW
const SPRITE_BT_CHECKBOX_ON: String = EventWnd.SPRITE_BT_CHECKBOX_ON

var event_id: int = -1
var progress: int = 0
var goal: int = 1


# @c_ref: CQuestEventView::CQuestEventView
func _init(p_event_id: int = -1, p_goal: int = 1) -> void:
	super._init()
	event_id = p_event_id
	progress = 0
	goal = maxi(1, p_goal)


func is_completed() -> bool:
	return progress >= goal
