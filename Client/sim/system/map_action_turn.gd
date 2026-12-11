# @orig_class: CMapActionTurn
# @status: done
class_name MapActionTurn
extends MapAction

var target_object_id: int = -1
var facing_dir: int = GameplayEnums.EDirection.DIR_DOWN
var applied: bool = false


# @orig_method: 0x00777AE5 CMapActionTurn::CMapActionTurn
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	target_object_id = -1
	facing_dir = GameplayEnums.EDirection.DIR_DOWN
	applied = false


# @orig_method: 0x00777B15 CMapActionTurn::~CMapActionTurn
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	applied = true
	is_bound_state = 2
	return true
