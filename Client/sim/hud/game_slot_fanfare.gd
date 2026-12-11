# @orig_class: CGameSlotFanfare
# @status: done
class_name GameSlotFanfare
extends RefCounted

var active: bool = false
var fanfare_type: int = 0
var remaining_ticks: int = 0


# @orig_method: 0x00651965 CGameSlotFanfare::CGameSlotFanfare
func _init() -> void:
	active = false
	fanfare_type = 0
	remaining_ticks = 0


# @orig_method: 0x006519FD CGameSlotFanfare::PlayFanfare
func play_fanfare(p_type: int = 1, duration_ticks: int = 60) -> void:
	active = true
	fanfare_type = p_type
	remaining_ticks = maxi(duration_ticks, 1)


func step_tick() -> void:
	if not active:
		return
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		active = false
		fanfare_type = 0
