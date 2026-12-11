# @orig_class: CMapActionState
# @status: done
class_name MapActionState
extends MapAction

var state_key: int = 0
var state_value: int = 0
var applied: bool = false


# @orig_method: 0x00752EEB CMapActionState::CMapActionState
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	state_key = 0
	state_value = 0
	applied = false


# @orig_method: 0x00752F37 CMapActionState::~CMapActionState
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	applied = true
	is_bound_state = 2
	return true
