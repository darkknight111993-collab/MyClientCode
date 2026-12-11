# @orig_class: CSeedZombieState
# @status: done
class_name SeedZombieState
extends ZombieState

var host_hp_bonus: int = 2


# @orig_method: 0x007A7C1B CSeedZombieState::CSeedZombieState
func _init(p_slot: int = -1) -> void:
	super._init(p_slot, ROLE_HOST_ZOMBIE)
	speed_bonus = 2
	host_hp_bonus = 2


# @orig_method: 0x007A7EDB CSeedZombieState::EmpowerHost
func empower_host(bomber: GOBomber) -> void:
	apply_to_bomber(bomber)
	if bomber != null:
		bomber.buff_timers["seed_zombie"] = 9999
