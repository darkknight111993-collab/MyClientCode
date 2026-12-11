# @orig_class: CMapActionWait
# @status: done
class_name MapActionWait
extends MapAction

var wait_duration_ms: int = 0
var elapsed_ms: int = 0


# @orig_method: 0x00777C29 CMapActionWait::CMapActionWait
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	wait_duration_ms = 0
	elapsed_ms = 0


# @orig_method: 0x00777C5F CMapActionWait::~CMapActionWait
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	elapsed_ms += maxi(delta_ms, 0)
	if elapsed_ms >= wait_duration_ms:
		is_bound_state = 2
		return true
	is_bound_state = 1
	return false
