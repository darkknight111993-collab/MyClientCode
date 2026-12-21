# @orig_class: CLagLogger
# @c_ref: game_screen_matrix.md (CLagLogger)
# @status: done
class_name LagLogger
extends RefCounted

var samples_ms: Array[int] = []
var spike_threshold_ms: int = 120


# @c_ref: CLagLogger::CLagLogger
func _init(p_threshold_ms: int = 120) -> void:
	spike_threshold_ms = maxi(1, p_threshold_ms)
	samples_ms = []


func record_tick(delta_ms: int) -> bool:
	samples_ms.append(delta_ms)
	return delta_ms >= spike_threshold_ms
