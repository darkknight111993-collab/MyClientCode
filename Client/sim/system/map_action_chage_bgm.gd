# @orig_class: CMapActionChageBGM
# @status: done
class_name MapActionChageBGM
extends MapAction

var bgm_name: String = ""
var fade_ms: int = 0
var applied: bool = false


# @orig_method: 0x0076E248 CMapActionChageBGM::CMapActionChageBGM
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	bgm_name = ""
	fade_ms = 0
	applied = false


# @orig_method: 0x0076E28A CMapActionChageBGM::~CMapActionChageBGM
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	applied = not bgm_name.is_empty()
	is_bound_state = 2
	return true
