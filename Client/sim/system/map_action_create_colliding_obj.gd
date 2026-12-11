# @orig_class: CMapActionCreateCollidingObj
# @status: done
class_name MapActionCreateCollidingObj
extends MapAction

var object_id: int = -1
var spawn_tile: Vector2i = Vector2i.ZERO
var blocking: bool = true
var created: bool = false


# @orig_method: 0x0076E414 CMapActionCreateCollidingObj::CMapActionCreateCollidingObj
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	object_id = -1
	spawn_tile = Vector2i.ZERO
	blocking = true
	created = false


# @orig_method: 0x0076E3CD CMapActionCreateCollidingObj::~CMapActionCreateCollidingObj
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	created = true
	is_bound_state = 2
	return true
