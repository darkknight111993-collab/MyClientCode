# @orig_class: CTakeCareOfEventComponent
# @c_ref: game_screen_matrix.md (CTakeCareOfEventComponent)
# @status: done
class_name TakeCareOfEventComponent
extends GameComponent

const UNKNOWN_EVENT_THRESHOLDS: String = "UNKNOWN_SERVER_TAKECAREOFEVENT_THRESHOLDS"
var protected_target_hp: int = 100


func _init() -> void:
	super._init(11, "CTakeCareOfEventComponent")
	protected_target_hp = 100
