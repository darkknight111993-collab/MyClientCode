# @orig_class: CGameQuestWnd
# @status: done
class_name GameQuestWnd
extends UIDialog

var active_objectives: Array[String] = []


# @orig_method: 0x007E54F0 CGameQuestWnd::CGameQuestWnd
func _init() -> void:
	super._init()
	active_objectives = []


func sync_objectives(log: UserQuestLog) -> void:
	active_objectives.clear()
	if log == null:
		return
	for q: Dictionary in log.get_active_quests():
		active_objectives.append("%s %d/%d" % [str(q["title"]), int(q["progress"]), int(q["goal"])])
