# @orig_class: CPetHelper
# @status: done
class_name PetHelper
extends RefCounted

const SKILL_AUTO_RESCUE: int = 1
const SKILL_SHIELD_GUARD: int = 2
const SKILL_ITEM_MAGNET: int = 3

var pet_level: int = 1
var pet_exp: int = 0
var rescue_cooldown_ticks: int = 0
var shield_cooldown_ticks: int = 0
var auto_rescue_enabled: bool = false # real pet auto-rescue is server-triggered / unknown; off by default


# @orig_method: 0x009CD2D2 CPetHelper::CPetHelper
func _init(p_level: int = 1) -> void:
	pet_level = maxi(p_level, 1)
	pet_exp = 0
	rescue_cooldown_ticks = 0
	shield_cooldown_ticks = 0
	auto_rescue_enabled = false


# @orig_method: 0x015C76D2 CPetHelper::StepTimers
func step_timers() -> void:
	if rescue_cooldown_ticks > 0:
		rescue_cooldown_ticks -= 1
	if shield_cooldown_ticks > 0:
		shield_cooldown_ticks -= 1


func add_exp(amount: int) -> bool:
	pet_exp += maxi(amount, 0)
	var needed: int = pet_level * 100
	if pet_exp >= needed:
		pet_exp -= needed
		pet_level += 1
		return true
	return false


func can_trigger_rescue() -> bool:
	return auto_rescue_enabled and rescue_cooldown_ticks <= 0


func consume_rescue(cooldown: int = 300) -> void:
	rescue_cooldown_ticks = maxi(cooldown, 1)


func can_trigger_shield() -> bool:
	return shield_cooldown_ticks <= 0


func consume_shield(cooldown: int = 360) -> void:
	shield_cooldown_ticks = maxi(cooldown, 1)
