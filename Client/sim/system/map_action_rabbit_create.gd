# @orig_class: CMapActionRabbitCreate
# @status: done
class_name MapActionRabbitCreate
extends MapAction

var rabbit_id: int = -1
var spawn_tile: Vector2i = Vector2i.ZERO
var created: bool = false


# @orig_method: 0x0077FAEE CMapActionRabbitCreate::CMapActionRabbitCreate
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	rabbit_id = -1
	spawn_tile = Vector2i.ZERO
	created = false


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	created = true
	is_bound_state = 2
	return true
