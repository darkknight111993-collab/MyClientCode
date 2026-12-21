# @orig_class: CAirPlaneEvent
# @c_ref: game_screen_matrix.md (CAirPlaneEvent — Unknown server drop rate game_unknown_08)
# @status: done
class_name AirPlaneEvent
extends RefCounted

const UNKNOWN_SERVER_DROP_RATES: String = "game_unknown_08_UNKNOWN_SERVER_AIRPLANE_RATES"
const MAX_AIRPLANE_COUNT: int = 3

var active_airplanes: Array[GOAirplaneUnknownC3601C] = []
var santa_mode: bool = false


# @c_ref: CAirPlaneEvent::CAirPlaneEvent
func _init() -> void:
	active_airplanes = []
	santa_mode = false


func spawn_airplanes(count: int, p_santa: bool = false) -> int:
	santa_mode = p_santa
	var clamped: int = clampi(count, 0, MAX_AIRPLANE_COUNT)
	for i in range(clamped):
		var plane: GOAirplaneUnknownC3601C = GOAirplaneUnknownC3601C.new(0, 120 + i * 80, 1, p_santa)
		active_airplanes.append(plane)
	return clamped
