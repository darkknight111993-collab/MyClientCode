# @orig_class: CRPGQuestDlg
# @status: done
class_name RPGQuestDlg
extends QuestDialog

var required_stage_level: int = 1


# @orig_method: 0x006044F7 CRPGQuestDlg::CRPGQuestDlg
func _init(p_stage_lvl: int = 1) -> void:
	super._init()
	required_stage_level = maxi(p_stage_lvl, 1)
