# @orig_class: CSensorTrigger
# @status: done
class_name SensorTrigger
extends RefCounted

var trigger_type: int = 0
var suppress_flag: int = GameplayEnums.ESensorSuppressFlag.SENSOR_ACTIVE


# @orig_method: 0x0089FBC3 CSensorTrigger::CSensorTrigger
func _init(p_trigger_type: int = 0) -> void:
	trigger_type = p_trigger_type


# @orig_method: 0x0089FC1B CSensorTrigger::GetTriggerType
func get_trigger_type() -> int:
	return trigger_type


# @orig_method: 0x0059114D CSensorTrigger::IsSuppressed
func is_suppressed() -> bool:
	return (
		suppress_flag == GameplayEnums.ESensorSuppressFlag.SENSOR_SUPPRESSED_1
		or suppress_flag == GameplayEnums.ESensorSuppressFlag.SENSOR_SUPPRESSED_2
	)


# @orig_method: 0x00591B38 CSensorTrigger::GetEffectiveTriggerType
func get_effective_trigger_type() -> int:
	if is_suppressed():
		return 0
	return trigger_type


# Pure-virtual slot +0x0C (overridden by host subclasses such as CGOBomb).
func get_grid_row() -> int:
	return 0


# Pure-virtual slot +0x10 (overridden by host subclasses such as CGOBomb).
func get_grid_col() -> int:
	return 0


# Pure-virtual slot +0x14 (overridden by host subclasses such as CGOBomb::GetPower).
func get_power() -> int:
	return 0


# Backward-compatibility alias for virtual slot +0x14.
func get_sensor_sub_state() -> int:
	return get_power()
