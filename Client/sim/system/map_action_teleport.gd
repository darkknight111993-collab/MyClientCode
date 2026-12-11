# @orig_class: CMapActionTeleport
# @status: done
class_name MapActionTeleport
extends MapAction

var target_object_id: int = -1
var destination_tile: Vector2i = Vector2i.ZERO
var teleported: bool = false


# @orig_method: 0x0077675C CMapActionTeleport::CMapActionTeleport
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	target_object_id = -1
	destination_tile = Vector2i.ZERO
	teleported = false


# @orig_method: 0x00776796 CMapActionTeleport::~CMapActionTeleport
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	teleported = true
	is_bound_state = 2
	return true
