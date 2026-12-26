# @orig_class: CItemLockPassCheckDlg
# @c_ref: sub_5E61C7 (ctor), RTTI 0xE30D2C
# @status: partial
class_name ItemLockPassCheckDlg
extends UIDialog

const DIALOG_TEMPLATE: String = "Dialog/DlgPwCheck" # 0x00C3A618
const DIALOG_TITLE: String = "Item Lock Check Dlg"  # 0x00C3A604

var template_name: String = DIALOG_TEMPLATE
var title_text: String = DIALOG_TITLE
var parent_handle: int = 0


# @orig_method: 0x005E61C7 CItemLockPassCheckDlg::CItemLockPassCheckDlg
func _init(p_parent: int = 0) -> void:
	super._init()
	template_name = DIALOG_TEMPLATE
	title_text = DIALOG_TITLE
	parent_handle = p_parent
