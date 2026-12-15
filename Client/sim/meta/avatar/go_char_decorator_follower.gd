# @orig_class: CGOCharDecoratorFollower
# @status: done
class_name GOCharDecoratorFollower
extends GOCharDecorator

var trail_delay: int = 4
var lag_x: int = 0
var lag_y: int = 0
var is_directional: bool = false
var _initialized_pos: bool = false


# @orig_method: 0x0041BBAA CGOCharDecoratorFollower::CGOCharDecoratorFollower
func _init(p_item_id: int = -1, p_delay: int = 4, p_template: String = "", p_directional: bool = false) -> void:
	super._init(p_item_id, 0, 0)
	trail_delay = maxi(p_delay, 1)
	lag_x = 0
	lag_y = 0
	is_directional = p_directional
	_initialized_pos = false
	if not p_template.is_empty():
		bind_template(p_template, -1, [])


func follow_bomber(bomber: GOBomber) -> void:
	if bomber == null or bomber.is_dead or not bomber.is_valid:
		set_valid(false)
		return
	var tx: int = bomber.pos_x + offset_x
	var ty: int = bomber.pos_y + offset_y
	if not is_valid:
		set_valid(true)
		_initialized_pos = false
	if not _initialized_pos:
		lag_x = tx
		lag_y = ty
		_initialized_pos = true
		set_pos(lag_x, lag_y)
		sync_last_update_pos()
	else:
		sync_last_update_pos()
		lag_x += int((tx - lag_x) / trail_delay)
		lag_y += int((ty - lag_y) / trail_delay)
		set_pos(lag_x, lag_y)
	if is_directional:
		var dir_idx: int = clampi(bomber.get_facing_dir(), 0, 3)
		if state != dir_idx:
			set_state_and_reset(dir_idx)
	step_anim()
