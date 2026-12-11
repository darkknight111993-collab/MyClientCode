# @orig_class: CMapActionCreateScriptObj
# @status: done
class_name MapActionCreateScriptObj
extends MapAction

var script_obj_id: int = -1
var script_name: String = ""
var spawn_tile: Vector2i = Vector2i.ZERO
var created: bool = false


# @orig_method: 0x007705C7 CMapActionCreateScriptObj::CMapActionCreateScriptObj
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	script_obj_id = -1
	script_name = ""
	spawn_tile = Vector2i.ZERO
	created = false


# @orig_method: 0x0077060B CMapActionCreateScriptObj::~CMapActionCreateScriptObj
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	created = true
	is_bound_state = 2
	return true
