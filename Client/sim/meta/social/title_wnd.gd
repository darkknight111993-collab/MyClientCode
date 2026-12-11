# @orig_class: CTitleWnd
# @status: done
class_name TitleWnd
extends UIDialog

var titles: Array[TitleMissionView] = []
var equipped_title_id: int = -1


# @orig_method: 0x0050DCFF CTitleWnd::CTitleWnd
func _init() -> void:
	super._init()
	titles = []
	equipped_title_id = -1


func register_title(view: TitleMissionView) -> void:
	if view != null:
		titles.append(view)


func equip_title(p_title_id: int, profile: ProfileMgr = null) -> bool:
	for t: TitleMissionView in titles:
		if t.title_id == p_title_id and t.unlocked:
			equipped_title_id = p_title_id
			if profile != null:
				profile.equipped_title_id = p_title_id
			return true
	return false
