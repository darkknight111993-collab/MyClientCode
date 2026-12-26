# @orig_class: CUserItemLockDlg
# @c_ref: sub_610A18 (draw labels/colors), RTTI 0xE31D44
# @status: partial
class_name UserItemLockDlg
extends UIDialog

const KEY_PW: String = "UserItemLockDlgPW"               # 0x00C38468
const KEY_PW_CONFIRM: String = "UserItemLockDlgPWConfirm" # 0x00C3844C
const KEY_FIND_PW: String = "UserItemLockDlgFindPW"      # 0x00C4042C
const KEY_QUESTION: String = "UserItemLockDlgQuestion"   # 0x00C38FDC
const KEY_ANSWER: String = "UserItemLockDlgAnswer"       # 0x00C38FC4

const LABEL_COLOR: Color = Color8(119, 236, 255)         # sub_610A18: sub_A2A5E0(119, 236, 255)
const LABEL_OUTLINE: Color = Color8(0, 86, 161)          # sub_610A18: sub_A2A5E0(0, 86, 161)
const FIND_PW_COLOR: Color = Color8(0, 121, 217)         # sub_610A18: sub_A2A5E0(0, 121, 217)

static var _instance: UserItemLockDlg = null

var password_text: String = ""
var password_confirm_text: String = ""
var question_text: String = ""
var answer_text: String = ""


func _init() -> void:
	super._init()
	_instance = self


static func get_instance() -> UserItemLockDlg:
	if _instance == null:
		_instance = UserItemLockDlg.new()
	return _instance


func close() -> void:
	password_text = ""
	password_confirm_text = ""
	question_text = ""
	answer_text = ""
	super.close()
