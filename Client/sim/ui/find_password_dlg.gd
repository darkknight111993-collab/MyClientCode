# @orig_class: CFindPasswordDlg
# @status: done
class_name FindPasswordDlg
extends UIDialog

var account_name: String = ""
var recovery_email: String = ""
var request_sent: bool = false


# @orig_method: 0x0063F2E5 CFindPasswordDlg::CFindPasswordDlg
func _init() -> void:
	super._init()
	account_name = ""
	recovery_email = ""
	request_sent = false


# @orig_method: 0x0063EFF0 CFindPasswordDlg::~CFindPasswordDlg
func close() -> void:
	request_sent = false
	super.close()


func submit_recovery(p_account: String, p_email: String) -> bool:
	if p_account.strip_edges().is_empty() or not p_email.contains("@"):
		return false
	account_name = p_account.strip_edges()
	recovery_email = p_email.strip_edges()
	request_sent = true
	return true
