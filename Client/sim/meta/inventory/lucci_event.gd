# @orig_class: CLucciEvent
# @status: done
class_name LucciEvent
extends RefCounted

var delta_lucci: int = 0
var new_balance: int = 0
var reason: String = ""
var tick_index: int = 0


# @orig_method: 0x009BAAB0 CLucciEvent::CLucciEvent
func _init(p_delta: int = 0, p_balance: int = 0, p_reason: String = "", p_tick: int = 0) -> void:
	delta_lucci = p_delta
	new_balance = maxi(p_balance, 0)
	reason = p_reason
	tick_index = p_tick
