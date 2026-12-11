# @orig_class: CFindItemPasswordDlg
# @status: done
class_name FindItemPasswordDlg
extends UIDialog

var answer_input: String = ""
var question_id: int = -1
var verified: bool = false
var error_message: String = ""


# @orig_method: 0x005D96DC CFindItemPasswordDlg::CFindItemPasswordDlg
func _init() -> void:
	super._init()
	answer_input = ""
	question_id = -1
	verified = false
	error_message = ""


# @orig_method: 0x005D98D9 CFindItemPasswordDlg::~CFindItemPasswordDlg
func close() -> void:
	answer_input = ""
	error_message = ""
	super.close()


func submit_answer(answer: String, expected_answer: String) -> bool:
	answer_input = answer.strip_edges()
	verified = not answer_input.is_empty() and answer_input == expected_answer
	error_message = "" if verified else "invalid_answer"
	return verified
