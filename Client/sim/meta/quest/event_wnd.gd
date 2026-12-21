# @orig_class: CEventWnd
# @c_ref: myinfo_dialog_matrix.md (CEventWnd)
# @status: done
class_name EventWnd
extends UIDialog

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
