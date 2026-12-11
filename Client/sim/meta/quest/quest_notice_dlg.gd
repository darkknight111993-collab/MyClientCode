# @orig_class: CQuestNoticeDlg
# @status: done
class_name QuestNoticeDlg
extends UIDialog

var notice_title: String = ""
var reward_lucci: int = 0


# @orig_method: 0x004F3C20 CQuestNoticeDlg::CQuestNoticeDlg
func _init() -> void:
	super._init()
	notice_title = ""
	reward_lucci = 0


func show_quest_complete(p_title: String, p_lucci: int) -> void:
	notice_title = p_title
	reward_lucci = maxi(p_lucci, 0)
	create({"modal": true}, true)
