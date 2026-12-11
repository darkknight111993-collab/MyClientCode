# @orig_class: CMapActionWriggleState
# @status: done
class_name MapActionWriggleState
extends MapAction

var wriggle_state: int = 0
var applied: bool = false


# @orig_method: 0x007A75B3 CMapActionWriggleState::CMapActionWriggleState
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	wriggle_state = 0
	applied = false


# @orig_method: 0x007A7620 CMapActionWriggleState::~CMapActionWriggleState
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	applied = true
	is_bound_state = 2
	return true
