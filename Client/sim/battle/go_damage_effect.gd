# @orig_class: CGODamageEffect
# @status: done
class_name GODamageEffect
extends GameObject

var damage_amount: int = 0
var is_critical: bool = false
var remaining_ticks: int = 24
var rise_speed_px: int = 1


# @orig_method: 0x0058255F CGODamageEffect::CGODamageEffect
func _init() -> void:
	damage_amount = 0
	is_critical = false
	remaining_ticks = 24
	rise_speed_px = 1
	set_draw_z_bias(950)
	bind_template("Effect/Damage", -1, [])


# @orig_method: 0x005825BE CGODamageEffect::Spawn
func spawn(x: int, y: int, amount: int, critical: bool = false, ttl_ticks: int = 24) -> void:
	damage_amount = amount
	is_critical = critical
	remaining_ticks = maxi(ttl_ticks, 1)
	set_pos(x, y)
	sync_last_update_pos()
	set_valid(true)
	set_state_and_reset(2 if critical else 1)


func step_damage() -> bool:
	if not is_valid:
		return false
	set_pos(pos_x, pos_y - rise_speed_px)
	step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid
