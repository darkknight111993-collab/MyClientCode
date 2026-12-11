# @orig_class: CLoginImgAuthConfirmDlg
# @status: done
class_name LoginImgAuthConfirmDlg
extends UIDialog

var challenge_url: String = ""
var entered_code: String = ""
var confirmed: bool = false


# @orig_method: 0x00645663 CLoginImgAuthConfirmDlg::CLoginImgAuthConfirmDlg
func _init() -> void:
	super._init()
	challenge_url = ""
	entered_code = ""
	confirmed = false


# @orig_method: 0x00645525 CLoginImgAuthConfirmDlg::~CLoginImgAuthConfirmDlg
func close() -> void:
	entered_code = ""
	confirmed = false
	super.close()


func submit_auth_code(code: String) -> bool:
	entered_code = code.strip_edges()
	confirmed = not entered_code.is_empty()
	return confirmed
