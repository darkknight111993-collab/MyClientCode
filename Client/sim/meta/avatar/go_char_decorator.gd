# @orig_class: CGOCharDecorator
# @c_ref: shop_emote_matrix.md §3, game_slot_matrix.md §5.1, UNK_02 (dword_C4890C @ 0x00C4890C..0x00C48933)
# @status: done
class_name GOCharDecorator
extends GameObject

# Resolved .rdata int32[10] table at 0x00C4890C (default variant/team-color index for char_id 0..9)
# Passed to CGOEmotionActor+156 & CGOCharDecoratorSet; appends "/%d" only when variant_id != -1.
const CHAR_VARIANT_TABLE_C4890C: Array[int] = [5, 6, 2, 2, 6, 0, 1, 3, 0, 0]

var deco_item_id: int = -1
var offset_x: int = 0
var offset_y: int = -24
var owner_slot: int = -1
var back_flag: int = 0 # state_entry+20: 1 = back pass / 'U' UNDER (sub_5A96B1 @ +0x9C), 0 = front pass / no 'U' (sub_5A9601 @ +0xA4)
var dir_state: int = 0
var item_char_id: int = -1
var slot_cat: int = 0
var item_num: int = 0


# @c_ref: dword_C4890C (0x00C4890C..0x00C48933)
static func get_default_variant_for_char(p_char_id: int) -> int:
	if p_char_id >= 0 and p_char_id < CHAR_VARIANT_TABLE_C4890C.size():
		return CHAR_VARIANT_TABLE_C4890C[p_char_id]
	return -1


static func format_variant_suffix(p_variant_id: int) -> String:
	return "/%d" % p_variant_id if p_variant_id != -1 else ""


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
		var dir_names: Array[String] = ["Left", "Up", "Right", "Down"]
		var face_key: String = dir_names[clampi(dir_state, 0, 3)]
		back_flag = 0 if CosmeticRegistry.is_char_deco_front(template_name, face_key) else 1


# @orig_method: 0x005A96B1 CGOCharDecorator::DrawBack (sub_5A9BE6 -> [vtable+0x9C] 0x00C11450, state_entry+20 == 1, 'U' = UNDER)
func should_draw_back() -> bool:
	return is_valid and not template_name.is_empty() and back_flag == 1


# @orig_method: 0x005A9601 CGOCharDecorator::DrawFront (sub_5A9CCC -> [vtable+0xA4] 0x00C11458, state_entry+20 == 0, no 'U' = OVER)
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
