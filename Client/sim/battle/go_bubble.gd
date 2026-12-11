# @orig_class: CGOBubble
# @status: done
class_name GOBubble
extends GameObject

var target_slot: int = -1
var duration_ticks: int = 150
var remaining_ticks: int = 150
var is_popped: bool = false
var is_rescued: bool = false


# @orig_method: 0x00574370 CGOBubble::CGOBubble
func _init(p_slot: int = -1, p_duration: int = 150) -> void:
	target_slot = p_slot
	duration_ticks = maxi(p_duration, 1)
	remaining_ticks = duration_ticks
	is_popped = false
	is_rescued = false
	set_draw_z_bias(40)
	bind_template("Bomb/Bubble", -1, [])


# @orig_method: 0x005743F0 CGOBubble::AttachToBomber
func attach_to_bomber(bomber: GOBomber, p_duration: int = 150) -> void:
	if bomber == null:
		return
	target_slot = bomber.player_slot
	duration_ticks = maxi(p_duration, 1)
	remaining_ticks = duration_ticks
	is_popped = false
	is_rescued = false
	set_pos(bomber.pos_x, bomber.pos_y)
	sync_last_update_pos()
	set_valid(true)
	set_state_and_reset(0) # 00 Lock


func step_bubble(bomber: GOBomber = null) -> int:
	if not is_valid:
		return 0
	if bomber != null:
		set_pos(bomber.pos_x, bomber.pos_y)
	step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		pop()
		return 2
	return 1


func pop() -> void:
	is_popped = true
	set_valid(false)
	set_state_and_reset(2) # 02 ExpKill


func rescue() -> void:
	is_rescued = true
	set_valid(false)
	set_state_and_reset(1) # 01 ExpLive
