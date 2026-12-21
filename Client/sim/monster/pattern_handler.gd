# @orig_class: CPatternHandler
# @c_ref: game_screen_matrix.md (CPatternHandler, game_unknown_13 sub-code v3)
# @status: done
class_name PatternHandler
extends RefCounted

const UNKNOWN_SUBCODE_V3: String = "game_unknown_13"

var current_pattern_id: int = -1
var pattern_timer_ms: int = 0


func start_pattern(pattern_id: int, duration_ms: int = 2000) -> void:
	current_pattern_id = pattern_id
	pattern_timer_ms = maxi(0, duration_ms)


func step(delta_ms: int) -> bool:
	if current_pattern_id < 0:
		return false
	pattern_timer_ms = maxi(0, pattern_timer_ms - maxi(0, delta_ms))
	if pattern_timer_ms == 0:
		current_pattern_id = -1
		return false
	return true
