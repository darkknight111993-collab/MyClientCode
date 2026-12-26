# @orig_class: CWinningItemSelectDlg
# @c_ref: sub_516D96 (ctor), RTTI 0xE2902C
# @status: partial
class_name WinningItemSelectDlg
extends UIDialog

const DIALOG_TITLE: String = "ItemSelect Dialog" # 0x00C28414
const DIALOG_WIDTH: int = 800                    # v9[11] = 800
const DIALOG_HEIGHT: int = 600                   # v9[12] = 600
const MAX_MODE_INDEX: int = 3                    # if (a2 <= 3)

var mode_index: int = 0   # this[52] = a2 (when <= 3)
var field_53: int = 0     # this[53] = 0
var field_54: int = 0     # this[54] = 0
var title_text: String = DIALOG_TITLE
var selected_items: Array = [] # this+1124 vector


# @orig_method: 0x00516D96 CWinningItemSelectDlg::CWinningItemSelectDlg
func _init(p_mode_index: int = 0) -> void:
	super._init()
	field_53 = 0
	field_54 = 0
	selected_items = []
	title_text = DIALOG_TITLE
	if p_mode_index >= 0 and p_mode_index <= MAX_MODE_INDEX:
		mode_index = p_mode_index
