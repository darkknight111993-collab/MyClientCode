# @orig_class: CMapActionRabbitAppear
# @status: done
class_name MapActionRabbitAppear
extends MapAction

var rabbit_id: int = -1
var spawn_tile: Vector2i = Vector2i.ZERO
var appeared: bool = false


# @orig_method: 0x0077F92F CMapActionRabbitAppear::CMapActionRabbitAppear
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	rabbit_id = -1
	spawn_tile = Vector2i.ZERO
	appeared = false


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	appeared = true
	is_bound_state = 2
	return true
