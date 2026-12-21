# @orig_class: CGOCharDecorator
# @status: done
class_name GOCharDecorator
extends GameObject

var deco_item_id: int = -1
var offset_x: int = 0
var offset_y: int = -24
var owner_slot: int = -1
var back_flag: int = 0
var dir_state: int = 0


# @orig_method: 0x0041A341 CGOCharDecorator::CGOCharDecorator
func _init(p_item_id: int = -1, p_ox: int = 0, p_oy: int = -24) -> void:
	super._init()
	deco_item_id = p_item_id
	offset_x = p_ox
	offset_y = p_oy
	owner_slot = -1
	back_flag = 0
	dir_state = 0
	set_valid(p_item_id >= 0)


# @orig_method: 0x005A9B85 CGOCharDecorator::SetDirState
func set_dir_state(p_dir: int, p_force: bool = false) -> void:
	if not is_valid or template_name.is_empty():
		return
	var next_dir: int = s32(p_dir)
	if p_force or dir_state != next_dir:
		dir_state = next_dir
		set_state_and_reset(dir_state)


# @orig_method: 0x005A96B1 CGOCharDecorator::DrawBack
func should_draw_back() -> bool:
	return is_valid and not template_name.is_empty() and back_flag == 1


# @orig_method: 0x005A9601 CGOCharDecorator::DrawFront
func should_draw_front() -> bool:
	return is_valid and not template_name.is_empty() and back_flag == 0


func attach_to_bomber(bomber: GOBomber) -> void:
	if bomber == null:
		set_valid(false)
		return
	owner_slot = bomber.player_slot
	sync_last_update_pos()
	set_pos(bomber.pos_x + offset_x, bomber.pos_y + offset_y)
	if bomber.is_dead:
		set_valid(false)
	elif not is_valid:
		set_valid(true)
		sync_last_update_pos()
