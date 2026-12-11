# @orig_class: CMapActionSetGameArea
# @status: done
class_name MapActionSetGameArea
extends MapAction

var playable_rect: Rect2i = Rect2i(0, 0, 15, 13)
var applied: bool = false


# @orig_method: 0x00775108 CMapActionSetGameArea::CMapActionSetGameArea
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	playable_rect = Rect2i(0, 0, 15, 13)
	applied = false


# @orig_method: 0x00775138 CMapActionSetGameArea::~CMapActionSetGameArea
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	applied = true
	is_bound_state = 2
	return true
