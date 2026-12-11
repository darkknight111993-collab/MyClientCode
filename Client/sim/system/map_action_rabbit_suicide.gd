# @orig_class: CMapActionRabbitSuicide
# @status: done
class_name MapActionRabbitSuicide
extends MapAction

var rabbit_id: int = -1
var detonated: bool = false


# @orig_method: 0x0077FE0A CMapActionRabbitSuicide::CMapActionRabbitSuicide
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	rabbit_id = -1
	detonated = false


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	detonated = true
	is_bound_state = 2
	return true
