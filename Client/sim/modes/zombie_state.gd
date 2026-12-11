# @orig_class: CZombieState
# @status: done
class_name ZombieState
extends RefCounted

const ROLE_HUMAN: int = 0
const ROLE_ZOMBIE: int = 1
const ROLE_HOST_ZOMBIE: int = 2

var slot: int = -1
var role: int = ROLE_HUMAN
var speed_bonus: int = 1
var infections_caused: int = 0


# @orig_method: 0x007A7ADC CZombieState::CZombieState
func _init(p_slot: int = -1, p_role: int = ROLE_ZOMBIE) -> void:
	slot = p_slot
	role = p_role
	speed_bonus = 1 if p_role >= ROLE_ZOMBIE else 0
	infections_caused = 0


# @orig_method: 0x007A7D6F CZombieState::ApplyToBomber
func apply_to_bomber(bomber: GOBomber) -> void:
	if bomber == null:
		return
	bomber.base_speed = mini(bomber.base_speed + speed_bonus, bomber.speed_cap)
	bomber.buff_timers["zombie_role"] = role
