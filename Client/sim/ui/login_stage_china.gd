# @orig_class: CLoginStageChina
# @status: done
class_name LoginStageChina
extends Stage

var sdo_ticket: String = ""
var region_server_index: int = 0
var auth_in_progress: bool = false
var auth_succeeded: bool = false


# @orig_method: 0x0084A444 CLoginStageChina::CLoginStageChina
func _init() -> void:
	super._init(StageEnums.EStageId.STAGE_LOGIN)
	sdo_ticket = ""
	region_server_index = 0
	auth_in_progress = false
	auth_succeeded = false


# @orig_method: 0x0084A61B CLoginStageChina::~CLoginStageChina
func on_leave() -> void:
	auth_in_progress = false
	super.on_leave()


func begin_sdo_login(ticket: String, region_idx: int = 0) -> bool:
	if ticket.is_empty() or auth_in_progress:
		return false
	sdo_ticket = ticket
	region_server_index = region_idx
	auth_in_progress = true
	return true


func finish_sdo_login(success: bool) -> void:
	auth_in_progress = false
	auth_succeeded = success
	if success:
		request_transition(StageEnums.EStageId.STAGE_SELECT_SERVER)
