# @orig_class: CSelectBoxDlg
# @c_ref: myinfo_dialog_matrix.md (CSelectBoxDlg)
# @status: done
class_name SelectBoxDlg
extends UIDialog

const SPRITE_SELECT_BOX: String = "MyInfo/MP_SelectBox"

var prompt_text: String = ""
var options: Array[String] = []
var selected_index: int = -1


# @c_ref: CSelectBoxDlg::CSelectBoxDlg
func _init(p_prompt: String = "", p_options: Array[String] = []) -> void:
	super._init()
	prompt_text = p_prompt
	options = p_options.duplicate()
	selected_index = -1


func choose(idx: int) -> String:
	if idx < 0 or idx >= options.size():
		return ""
	selected_index = idx
	close()
	return options[idx]
