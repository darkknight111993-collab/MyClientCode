# @orig_class: CMapActionRabbitWait
# @status: done
class_name MapActionRabbitWait
extends MapAction

var rabbit_id: int = -1
var wait_ms: int = 1000
var elapsed_ms: int = 0


# @orig_method: 0x007801F3 CMapActionRabbitWait::CMapActionRabbitWait
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	rabbit_id = -1
	wait_ms = 1000
	elapsed_ms = 0


func execute(delta_ms: int) -> bool:
	elapsed_ms += maxi(delta_ms, 0)
	if elapsed_ms >= wait_ms:
		is_bound_state = 2
		return true
	is_bound_state = 1
	return false
