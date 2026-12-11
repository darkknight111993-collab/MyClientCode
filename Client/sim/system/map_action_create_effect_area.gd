# @orig_class: CMapActionCreateEffectArea
# @status: done
class_name MapActionCreateEffectArea
extends MapAction

var area_rect: Rect2i = Rect2i()
var effect_id: int = 0
var duration_ms: int = 1000
var elapsed_ms: int = 0


# @orig_method: 0x0076ED4E CMapActionCreateEffectArea::CMapActionCreateEffectArea
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	area_rect = Rect2i()
	effect_id = 0
	duration_ms = 1000
	elapsed_ms = 0


# @orig_method: 0x0076ED82 CMapActionCreateEffectArea::~CMapActionCreateEffectArea
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	elapsed_ms += maxi(delta_ms, 0)
	if elapsed_ms >= duration_ms:
		is_bound_state = 2
		return true
	is_bound_state = 1
	return false
