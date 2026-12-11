# @orig_class: CMapActionEventMessage
# @status: done
class_name MapActionEventMessage
extends MapAction

var message_id: int = 0
var message_text: String = ""
var display_ms: int = 2000
var elapsed_ms: int = 0


# @orig_method: 0x00771603 CMapActionEventMessage::CMapActionEventMessage
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	message_id = 0
	message_text = ""
	display_ms = 2000
	elapsed_ms = 0


# @orig_method: 0x007715CF CMapActionEventMessage::~CMapActionEventMessage
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	elapsed_ms += maxi(delta_ms, 0)
	if elapsed_ms >= display_ms:
		is_bound_state = 2
		return true
	is_bound_state = 1
	return false
