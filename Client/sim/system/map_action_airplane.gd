# @orig_class: CMapActionAirplane
# @status: done
class_name MapActionAirplane
extends MapAction

var start_tile: Vector2i = Vector2i.ZERO
var end_tile: Vector2i = Vector2i.ZERO
var flight_duration_ms: int = 3000
var elapsed_ms: int = 0
var dropped_bombs: int = 0


# @orig_method: 0x007529F7 CMapActionAirplane::CMapActionAirplane
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	start_tile = Vector2i.ZERO
	end_tile = Vector2i.ZERO
	flight_duration_ms = 3000
	elapsed_ms = 0
	dropped_bombs = 0


# @orig_method: 0x00752A2D CMapActionAirplane::~CMapActionAirplane
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	elapsed_ms += maxi(delta_ms, 0)
	if elapsed_ms >= flight_duration_ms:
		dropped_bombs += 1
		is_bound_state = 2
		return true
	is_bound_state = 1
	return false
