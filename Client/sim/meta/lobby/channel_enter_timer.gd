# @orig_class: CChannelEnterTimer
# @status: done
class_name ChannelEnterTimer
extends RefCounted

var cooldown_ms: int = 0
var pending_channel_id: int = -1


# @orig_method: 0x008F879E CChannelEnterTimer::CChannelEnterTimer
func _init() -> void:
	cooldown_ms = 0
	pending_channel_id = -1


# @orig_method: 0x014F2B9E CChannelEnterTimer::StartEnter
func start_enter(channel_id: int, p_cooldown_ms: int = 1500) -> bool:
	if cooldown_ms > 0:
		return false
	pending_channel_id = channel_id
	cooldown_ms = maxi(p_cooldown_ms, 0)
	return true


func step_ms(delta_ms: int) -> bool:
	if cooldown_ms <= 0:
		return false
	cooldown_ms = maxi(cooldown_ms - maxi(delta_ms, 0), 0)
	return cooldown_ms == 0
