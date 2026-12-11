# @orig_class: CMapActionTriggerOption
# @status: done
class_name MapActionTriggerOption
extends MapAction

var option_key: int = 0
var option_enabled: bool = false
var applied: bool = false


# @orig_method: 0x00777422 CMapActionTriggerOption::CMapActionTriggerOption
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	option_key = 0
	option_enabled = false
	applied = false


# @orig_method: 0x00777392 CMapActionTriggerOption::~CMapActionTriggerOption
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	applied = true
	is_bound_state = 2
	return true
