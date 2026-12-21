# @orig_class: CQuestExtensiveDlg
# @c_ref: myinfo_dialog_matrix.md (CQuestExtensiveDlg)
# @status: done
class_name QuestExtensiveDlg
extends QuestDialog

var extensive_wnd: QuestExtensiveWnd = null


# @c_ref: CQuestExtensiveDlg::CQuestExtensiveDlg
func _init() -> void:
	super._init()
	extensive_wnd = QuestExtensiveWnd.new()
