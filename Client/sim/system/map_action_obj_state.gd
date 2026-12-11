# @orig_class: CMapActionObjState
# @status: done
class_name MapActionObjState
extends MapAction

var target_object_id: int = -1
var new_state: int = 0
var applied: bool = false


# @orig_method: 0x007739BC CMapActionObjState::CMapActionObjState
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	target_object_id = -1
	new_state = 0
	applied = false


# @orig_method: 0x00773A50 CMapActionObjState::~CMapActionObjState
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	applied = true
	is_bound_state = 2
	return true
