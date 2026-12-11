# @orig_class: CMapActionMove
# @status: done
class_name MapActionMove
extends MapAction

var target_object_id: int = -1
var destination_tile: Vector2i = Vector2i.ZERO
var move_speed: int = 120
var arrived: bool = false


# @orig_method: 0x007722D6 CMapActionMove::CMapActionMove
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	target_object_id = -1
	destination_tile = Vector2i.ZERO
	move_speed = 120
	arrived = false


# @orig_method: 0x0077229B CMapActionMove::~CMapActionMove
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	arrived = true
	is_bound_state = 2
	return true
