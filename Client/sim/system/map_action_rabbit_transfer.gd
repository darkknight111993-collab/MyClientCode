# @orig_class: CMapActionRabbitTransfer
# @status: done
class_name MapActionRabbitTransfer
extends MapAction

var rabbit_id: int = -1
var destination_tile: Vector2i = Vector2i.ZERO
var transferred: bool = false


# @orig_method: 0x0077FFDF CMapActionRabbitTransfer::CMapActionRabbitTransfer
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	rabbit_id = -1
	destination_tile = Vector2i.ZERO
	transferred = false


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	transferred = true
	is_bound_state = 2
	return true
