# @orig_class: CStringDlg
# @c_ref: myinfo_dialog_matrix.md (CStringDlg)
# @status: done
class_name StringDlg
extends UIDialog

const SPRITE_DLG: String = "MyInfo/Dlg_MI-Dialog"

var title_text: String = ""
var input_value: String = ""
var confirmed: bool = false


# @c_ref: CStringDlg::CStringDlg
func _init(p_title: String = "") -> void:
	super._init()
	title_text = p_title
	input_value = ""
	confirmed = false


func submit(val: String) -> void:
	input_value = val
	confirmed = true
	close()
