# @orig_class: CZombieBoosterGaugeUI
# @status: done
class_name ZombieBoosterGaugeUI
extends RefCounted

var charge: int = 0
var max_charge: int = 100
var boost_active_ticks: int = 0


# @orig_method: 0x007DDC05 CZombieBoosterGaugeUI::CZombieBoosterGaugeUI
func _init(p_max: int = 100) -> void:
	charge = 0
	max_charge = maxi(p_max, 1)
	boost_active_ticks = 0


# @orig_method: 0x007DDD91 CZombieBoosterGaugeUI::StepAndTryBoost
func step_charge(gain: int = 2) -> void:
	if boost_active_ticks > 0:
		boost_active_ticks -= 1
	else:
		charge = mini(charge + maxi(gain, 0), max_charge)


func activate_boost(duration_ticks: int = 45) -> bool:
	if charge < max_charge:
		return false
	charge = 0
	boost_active_ticks = maxi(duration_ticks, 1)
	return true


func get_ratio() -> float:
	return clampf(float(charge) / float(maxi(max_charge, 1)), 0.0, 1.0)
