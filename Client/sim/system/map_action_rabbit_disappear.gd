# @orig_class: CMapActionRabbitDisappear
# @status: done
class_name MapActionRabbitDisappear
extends MapAction

var rabbit_id: int = -1
var disappeared: bool = false


# @orig_method: 0x0077FD11 CMapActionRabbitDisappear::CMapActionRabbitDisappear
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	rabbit_id = -1
	disappeared = false


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	disappeared = true
	is_bound_state = 2
	return true
