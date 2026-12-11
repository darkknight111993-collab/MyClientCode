# @orig_class: CSessionStage
# @status: done
class_name SessionStage
extends ChatStage

var session_id: int = 0
var session_capacity: int = 8
var session_active: bool = false
var session_owner_id: int = -1


# @orig_method: 0x00690790 CSessionStage::CSessionStage
func _init(p_stage_id: int = StageEnums.EStageId.STAGE_SESSION, p_session_id: int = 0) -> void:
	super._init(p_stage_id)
	session_id = p_session_id
	session_capacity = 8
	session_active = false
	session_owner_id = -1


# @orig_method: 0x006907FB CSessionStage::~CSessionStage
func on_leave() -> void:
	session_active = false
	super.on_leave()


func open_session(p_session_id: int, p_owner_id: int, p_capacity: int = 8) -> void:
	session_id = p_session_id
	session_owner_id = p_owner_id
	session_capacity = maxi(p_capacity, 1)
	session_active = true


func close_session() -> void:
	session_active = false
	session_owner_id = -1
