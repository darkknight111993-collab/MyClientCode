# @orig_class: CAutoReviveContext
# @c_ref: game_screen_matrix.md (CAutoReviveContext)
# @status: done
class_name AutoReviveContext
extends RefCounted

var player_slot: int = -1
var remaining_ms: int = ComponentAddOnRevival.REVIVAL_DELAY_MS
var completed: bool = false


func _init(p_slot: int = -1, p_delay_ms: int = ComponentAddOnRevival.REVIVAL_DELAY_MS) -> void:
	player_slot = p_slot
	remaining_ms = maxi(0, p_delay_ms)
	completed = false


func tick(delta_ms: int) -> bool:
	if completed:
		return true
	remaining_ms = maxi(0, remaining_ms - maxi(0, delta_ms))
	if remaining_ms == 0:
		completed = true
		return true
	return false
