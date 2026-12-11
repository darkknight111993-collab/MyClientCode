# @orig_class: CGOSeedZombieEffect
# @status: done
class_name GOSeedZombieEffect
extends GameObject

var target_slot: int = -1
var remaining_ticks: int = 30


# @orig_method: 0x00581649 CGOSeedZombieEffect::CGOSeedZombieEffect
func _init() -> void:
	target_slot = -1
	remaining_ticks = 30
	do_not_repeat_flag = 1
	set_draw_z_bias(120)
	bind_template("Zombie/SeedEffect", -1, [])


# @orig_method: 0x0058167C CGOSeedZombieEffect::TriggerAt
func trigger_at(p_slot: int, x: int, y: int, ttl_ticks: int = 30) -> void:
	target_slot = p_slot
	remaining_ticks = maxi(ttl_ticks, 1)
	set_pos(x, y)
	sync_last_update_pos()
	set_valid(true)
	set_state_and_reset(1)


func step_effect() -> bool:
	if not is_valid:
		return false
	step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid
