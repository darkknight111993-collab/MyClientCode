# @orig_class: CGOBodyEffect
# @status: done
class_name GOBodyEffect
extends GameObject

var effect_kind: int = 0
var target_slot: int = -1
var remaining_ticks: int = 0


# @orig_method: 0x0051A6EF CGOBodyEffect::CGOBodyEffect
func _init(p_kind: int = 0) -> void:
	effect_kind = p_kind
	target_slot = -1
	remaining_ticks = 0
	set_draw_z_bias(35)


# @orig_method: 0x0051A71B CGOBodyEffect::Attach
func attach(bomber: GOBomber, duration_ticks: int = 120) -> void:
	if bomber == null:
		return
	target_slot = bomber.player_slot
	remaining_ticks = maxi(duration_ticks, 1)
	set_pos(bomber.pos_x, bomber.pos_y)
	sync_last_update_pos()
	set_valid(true)
	set_state_and_reset(1)


func step_body_effect(bomber: GOBomber = null) -> bool:
	if not is_valid:
		return false
	if bomber != null:
		set_pos(bomber.pos_x, bomber.pos_y)
	step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid
