# @orig_class: CTitleMissionView
# @status: done
class_name TitleMissionView
extends UIDialog

var title_id: int = 0
var title_name: String = ""
var progress: int = 0
var goal: int = 1
var unlocked: bool = false


# @orig_method: 0x0050C5A6 CTitleMissionView::CTitleMissionView
func _init(p_id: int = 0, p_name: String = "", p_goal: int = 1) -> void:
	super._init()
	title_id = p_id
	title_name = p_name
	progress = 0
	goal = maxi(p_goal, 1)
	unlocked = false


func advance(delta: int = 1) -> bool:
	if unlocked:
		return false
	progress = mini(progress + maxi(delta, 1), goal)
	if progress >= goal:
		unlocked = true
		return true
	return false
