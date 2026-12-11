# @orig_class: CMapActionShowEffect
# @status: done
class_name MapActionShowEffect
extends MapAction

var effect_name: String = ""
var tile_pos: Vector2i = Vector2i.ZERO
var triggered: bool = false


# @orig_method: 0x007762A7 CMapActionShowEffect::CMapActionShowEffect
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	effect_name = ""
	tile_pos = Vector2i.ZERO
	triggered = false


# @orig_method: 0x0077529E CMapActionShowEffect::~CMapActionShowEffect
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	triggered = true
	is_bound_state = 2
	return true
