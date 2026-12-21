# @orig_class: CUserPasswordDlg
# @c_ref: myinfo_dialog_matrix.md (CUserPasswordDlg)
# @status: done
class_name UserPasswordDlg
extends UIDialog

var input_password: String = ""
var confirmed: bool = false
var max_length: int = 16


# @c_ref: CUserPasswordDlg::CUserPasswordDlg
func _init() -> void:
	super._init()
	input_password = ""
	confirmed = false


func submit_password(p_password: String) -> bool:
	if p_password.is_empty() or p_password.length() > max_length:
		return false
	input_password = p_password
	confirmed = true
	close()
	return true
