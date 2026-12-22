# @orig_class: CRPGQuestDlg
# @c_ref: myinfo_dialog_matrix.md §2.8 (sub_60558B)
# @status: done
class_name RPGQuestDlg
extends QuestDialog

const SPRITE_ICON_NEW: String = "MyInfo/MP_Icon_New"

var required_stage_level: int = 1


# @orig_method: 0x006044F7 CRPGQuestDlg::CRPGQuestDlg
func _init(p_stage_lvl: int = 1) -> void:
	super._init()
	required_stage_level = maxi(p_stage_lvl, 1)
