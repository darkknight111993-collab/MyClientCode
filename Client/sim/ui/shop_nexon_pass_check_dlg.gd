# @orig_class: CShopNexonPassCheckDlg
# @status: done
class_name ShopNexonPassCheckDlg
extends UIDialog

var password_verified: bool = false
var failed_attempts: int = 0
var max_attempts: int = 5


# @orig_method: 0x006368E4 CShopNexonPassCheckDlg::CShopNexonPassCheckDlg
func _init() -> void:
	super._init()
	password_verified = false
	failed_attempts = 0


# @orig_method: 0x00633EFC CShopNexonPassCheckDlg::~CShopNexonPassCheckDlg
func close() -> void:
	password_verified = false
	super.close()


func verify_pass(entered: String, expected: String) -> bool:
	if failed_attempts >= max_attempts:
		return false
	if not entered.is_empty() and entered == expected:
		password_verified = true
		return true
	failed_attempts += 1
	return false
