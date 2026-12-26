# @orig_class: CChangeItemPasswordDlg
# @c_ref: sub_5CC558 (ctor)
# @status: partial
class_name ChangeItemPasswordDlg
extends UIDialog

const DIALOG_TEMPLATE: String = "Dialog/DlgPwCheck_LockRevision" # 0x00C383E4
const DIALOG_TITLE: String = "Enable Item Lock Dialog"          # 0x00C383CC

var template_name: String = DIALOG_TEMPLATE
var title_text: String = DIALOG_TITLE
var parent_handle: int = 0


# @orig_method: 0x005CC558 CChangeItemPasswordDlg::CChangeItemPasswordDlg
func _init(p_parent: int = 0) -> void:
	super._init()
	template_name = DIALOG_TEMPLATE
	title_text = DIALOG_TITLE
	parent_handle = p_parent
