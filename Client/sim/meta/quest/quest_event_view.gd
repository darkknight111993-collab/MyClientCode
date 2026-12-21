# @orig_class: CQuestEventView
# @c_ref: myinfo_dialog_matrix.md (CQuestEventView)
# @status: done
class_name QuestEventView
extends UIDialog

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
