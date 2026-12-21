# @orig_class: CGOCharDecorator
# @status: done
class_name GOCharDecorator
extends GameObject

# Unknown: static variant int table at 0x00C4890C (dword_C4890C) requires IDA dump.
const UNKNOWN_VARIANT_TABLE_C4890C: String = "unknown_dword_C4890C"

var deco_item_id: int = -1
var offset_x: int = 0
var offset_y: int = -24
var owner_slot: int = -1
var back_flag: int = 0
var dir_state: int = 0
var item_char_id: int = -1
var slot_cat: int = 0
var item_num: int = 0


# @c_ref: sub_5A9F4D, sub_5AA4B6 (ca_part1.c:352608)
static func format_char_deco_template(p_char_id: int, p_slot_cat: int, p_item_num: int) -> String:
	var cat_char: String = char(65 + clampi(p_slot_cat, 0, 25))
	if p_char_id < 0:
		return "CharDeco/CharDeco_%s%04d" % [cat_char, p_item_num]
	return "CharDeco/C%02d_CharDeco_%s%04d" % [p_char_id, cat_char, p_item_num]


# @orig_method: 0x0041A341 CGOCharDecorator::CGOCharDecorator
func _init(p_item_id: int = -1, p_ox: int = 0, p_oy: int = -24) -> void:
	super._init()
	deco_item_id = p_item_id
	offset_x = p_ox
	offset_y = p_oy
	owner_slot = -1
	back_flag = 0
	dir_state = 0
	item_char_id = -1
	slot_cat = 0
	item_num = 0
	set_valid(p_item_id >= 0)


# @c_ref: sub_5AA70A
func bind_from_tuple(p_char_id: int, p_slot_cat: int, p_item_num: int) -> String:
	item_char_id = p_char_id
	slot_cat = p_slot_cat
	item_num = p_item_num
	template_name = format_char_deco_template(p_char_id, p_slot_cat, p_item_num)
	set_valid(true)
	return template_name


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
