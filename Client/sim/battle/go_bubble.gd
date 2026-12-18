# @orig_class: CGOBubble
# @status: done
class_name GOBubble
extends GameObject

const UNBOUND_EXP_DURATION_TICKS: int = 12

var target_slot: int = -1
var duration_ticks: int = 150
var remaining_ticks: int = 150
var is_popped: bool = false
var is_rescued: bool = false
var help_fx: GameObject = null
var _exp_ticks: int = 0


# @orig_method: 0x00574370 CGOBubble::CGOBubble
func _init(p_slot: int = -1, p_duration: int = 150) -> void:
	target_slot = p_slot
	duration_ticks = maxi(p_duration, 1)
	remaining_ticks = duration_ticks
	is_popped = false
	is_rescued = false
	_exp_ticks = 0
	set_draw_z_bias(40)
	bind_template("Bomb/Bubble", -1, [])
	help_fx = GameObject.new()
	help_fx.bind_template("Bomb/Help", -1, [])
	help_fx.set_valid(false)


# @orig_method: 0x005743F0 CGOBubble::AttachToBomber
func attach_to_bomber(bomber: GOBomber, p_duration: int = 150) -> void:
	if bomber == null:
		return
	target_slot = bomber.player_slot
	duration_ticks = maxi(p_duration, 1)
	remaining_ticks = duration_ticks
	is_popped = false
	is_rescued = false
	_exp_ticks = 0
	set_pos(bomber.pos_x, bomber.pos_y)
	set_valid(true)
	sync_last_update_pos()
	set_state_and_reset(0) # 00 Lock
	if help_fx != null:
		help_fx.set_pos(bomber.pos_x, bomber.pos_y - 40)
		help_fx.sync_last_update_pos()
		help_fx.set_state_and_reset(0)
		help_fx.set_valid(true)


# @orig_method: 0x0057443A CGOBubble::PlayState(..., 1=ExpLive)
func begin_rescue_anim(x: int, y: int) -> void:
	is_rescued = true
	is_popped = false
	_exp_ticks = 0
	set_pos(x, y)
	sync_last_update_pos()
	set_state_and_reset(1) # 01 ExpLive
	set_valid(true)
	if help_fx != null:
		help_fx.set_valid(false)


# @orig_method: 0x0057443A CGOBubble::PlayState(..., 2=ExpKill)
func begin_pop_anim(x: int, y: int) -> void:
	is_popped = true
	is_rescued = false
	_exp_ticks = 0
	set_pos(x, y)
	sync_last_update_pos()
	set_state_and_reset(2) # 02 ExpKill
	set_valid(true)
	if help_fx != null:
		help_fx.set_valid(false)


# @orig_method: 0x005744D6 CGOBubble::StepAnim
func step_bubble(bomber: GOBomber = null) -> int:
	if not is_valid:
		return 0
	if state == 1 or state == 2:
		var exp_res: int = step_anim()
		_exp_ticks += 1
		if exp_res == 2 or exp_res == ANIM_FINISHED or (exp_res <= 0 and _exp_ticks >= UNBOUND_EXP_DURATION_TICKS):
			set_valid(false)
			return 0
		return 1
	if bomber != null:
		set_pos(bomber.pos_x, bomber.pos_y)
	var step_res: int = step_anim()
	if step_res <= 0:
		anim_counter = s32(anim_counter + 1)
	if help_fx != null and help_fx.is_valid:
		help_fx.set_pos(pos_x, pos_y - 40)
		help_fx.step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		pop()
		return 2
	return 1


func pop() -> void:
	is_popped = true
	set_valid(false)
	set_state_and_reset(2) # 02 ExpKill
	if help_fx != null:
		help_fx.set_valid(false)


func rescue() -> void:
	is_rescued = true
	set_valid(false)
	set_state_and_reset(1) # 01 ExpLive
	if help_fx != null:
		help_fx.set_valid(false)
