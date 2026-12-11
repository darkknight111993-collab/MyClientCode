# @orig_class: CMapActionPattern
# @status: done
class_name MapActionPattern
extends MapAction

var pattern_id: int = 0
var step_index: int = 0
var repeat_count: int = 1


# @orig_method: 0x0077426F CMapActionPattern::CMapActionPattern
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	pattern_id = 0
	step_index = 0
	repeat_count = 1


# @orig_method: 0x007742B4 CMapActionPattern::~CMapActionPattern
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	step_index += 1
	if step_index >= repeat_count:
		is_bound_state = 2
		return true
	is_bound_state = 1
	return false
