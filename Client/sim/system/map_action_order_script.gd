# @orig_class: CMapActionOrderScript
# @status: done
class_name MapActionOrderScript
extends MapAction

var script_command: String = ""
var executed: bool = false


# @orig_method: 0x00773FFE CMapActionOrderScript::CMapActionOrderScript
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	script_command = ""
	executed = false


# @orig_method: 0x00774038 CMapActionOrderScript::~CMapActionOrderScript
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	executed = not script_command.is_empty()
	is_bound_state = 2
	return true
