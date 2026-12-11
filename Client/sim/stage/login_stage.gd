# @orig_class: CLoginStage
# @status: done
class_name LoginStage
extends Stage

var login_state: int = 0
var account_id: String = ""
var auth_pending: bool = false
var auth_error_code: int = 0
var save_account_id: bool = false
var retry_count: int = 0


# @orig_method: 0x0084F724 CLoginStage::CLoginStage
func _init() -> void:
	super._init(StageEnums.EStageId.STAGE_LOGIN)
	login_state = 0
	auth_pending = false
	auth_error_code = 0
	retry_count = 0


# @orig_method: 0x0084F4A7 CLoginStage::~CLoginStage
func on_leave() -> void:
	auth_pending = false
	super.on_leave()


func begin_login(p_account_id: String) -> bool:
	if auth_pending or p_account_id.is_empty():
		return false
	account_id = p_account_id
	auth_pending = true
	auth_error_code = 0
	login_state = 1
	return true


func complete_login(success: bool, error_code: int = 0) -> void:
	auth_pending = false
	auth_error_code = error_code
	if success:
		login_state = 2
		request_transition(StageEnums.EStageId.STAGE_SELECT_SERVER)
	else:
		login_state = 0
		retry_count += 1
