# @orig_class: CMapActionWrigglePattern
# @status: done
class_name MapActionWrigglePattern
extends MapAction

var wriggle_pattern_id: int = 0
var step_index: int = 0
var step_count: int = 1


# @orig_method: 0x007A6C04 CMapActionWrigglePattern::CMapActionWrigglePattern
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	wriggle_pattern_id = 0
	step_index = 0
	step_count = 1


# @orig_method: 0x007A6C49 CMapActionWrigglePattern::~CMapActionWrigglePattern
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	step_index += 1
	if step_index >= step_count:
		is_bound_state = 2
		return true
	is_bound_state = 1
	return false
