# @orig_class: CMapActionSay
# @status: done
class_name MapActionSay
extends MapAction

var speaker_id: int = -1
var dialogue_text: String = ""
var duration_ms: int = 2000
var elapsed_ms: int = 0


# @orig_method: 0x00774F83 CMapActionSay::CMapActionSay
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	speaker_id = -1
	dialogue_text = ""
	duration_ms = 2000
	elapsed_ms = 0


# @orig_method: 0x00774FB9 CMapActionSay::~CMapActionSay
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	elapsed_ms += maxi(delta_ms, 0)
	if elapsed_ms >= duration_ms:
		is_bound_state = 2
		return true
	is_bound_state = 1
	return false
