# @orig_class: CGOTileBoxFixed
# @status: done
class_name GOTileBoxFixed
extends GOTileBox

# 12-byte obfuscated SecureBool/SecureByte at this+53 (`*(uint8*)(tpl + 68)` in 0x005BF445)
var template_flag_68: int = 0


# @orig_method: 0x005BF25F CGOTileFixedBox::CGOTileFixedBox
func _init() -> void:
	super._init()
	box_movability = MapEnums.EBoxMovability.BOX_FIXED
	template_flag_68 = 0


# @orig_method: 0x005BF3C0 CGOTileFixedBox::Init
func init_box_fixed(
	ctx: Variant,
	tpl_name: String,
	row: int,
	col: int,
	param_b: int = 0,
	param_a: int = 0,
	states: Array = [],
	p_tile_info: Dictionary = {},
	p_grid: TileGrid = null
) -> void:
	init_fixed_tile(ctx, tpl_name, row, col, param_b, param_a, states, MapEnums.ETileType.TILE_BOX)
	_tile_grid_ref = p_grid
	break_timer = -1
	drop_trigger_flag = s32(int(p_tile_info.get("drop_trigger_flag", p_tile_info.get("tpl_69", 0))))
	template_flag_68 = u8(int(p_tile_info.get("template_flag_68", p_tile_info.get("tpl_68", 0))))
	destroy_effect = str(p_tile_info.get("destroy_effect", p_tile_info.get("tpl_68", "")))
	damage_count = s32(int(p_tile_info.get("damage_count", p_tile_info.get("hp", 1))))
	if damage_count == 0:
		damage_count = 1
	broken = false
	set_state_and_reset(1)


# @orig_method: 0x005BF485 CGOTileFixedBox::SetHiddenItem
func set_hidden_item(p_slot_id: int, p_item_type_id: int, p_preview_icon_id: int = 0) -> void:
	item_drop_slot_id = s32(p_slot_id)
	item_type_id = s32(p_item_type_id)
	item_preview_icon_id = s32(p_preview_icon_id)


# @orig_method: 0x005BF104 CGOTileFixedBox::SetItemPeek
func set_item_peek(show: bool) -> void:
	if item_preview_icon_id == 0 or get_state() == 0 or broken:
		return
	if show:
		peek_visible = true
		peek_phase = 1
	else:
		peek_visible = false
		peek_phase = 2


# @orig_method: 0x005BF16B CGOTileFixedBox::ClearItem
func clear_item() -> void:
	if item_drop_slot_id > -1:
		cleared_item_slots.append(item_drop_slot_id)
	item_drop_slot_id = -1
	item_type_id = -1


# @orig_method: 0x005BF6F9 CGOTileFixedBox::IsMaxDamage
func is_max_damage() -> bool:
	return damage_count >= MAX_DAMAGE_THRESHOLD


# @orig_method: 0x005BF711 CGOTileFixedBox::Hit
func hit(immediate_break: bool = false) -> int:
	if immediate_break:
		damage_count = 0
	elif not is_max_damage():
		damage_count = s32(damage_count - 1)
	if damage_count != 0:
		break_timer = BREAK_TIMER_START
		return 0
	peek_phase = 0
	broken = true
	if _tile_grid_ref != null:
		_tile_grid_ref.destroy_box(grid_col, grid_row)
	set_state_and_reset(0)
	break_timer = -1
	if item_drop_slot_id > -1 and item_type_id > -1:
		spawned_items.append({
			"slot_id": item_drop_slot_id,
			"item_type_id": item_type_id,
			"row": grid_row,
			"col": grid_col,
		})
	break_events.append({
		"row": grid_row,
		"col": grid_col,
		"destroy_effect": destroy_effect,
	})
	return 1


# @orig_method: 0x005BF5BD CGOTileFixedBox::StepAnim
func step_anim() -> int:
	var v12: int = step_fixed_anim()
	_step_break_timer()
	if get_state() == 0 and v12 == 2:
		if _tile_grid_ref != null:
			_tile_grid_ref.destroy_box(grid_col, grid_row)
		set_valid(false)
		if drop_trigger_flag != 0:
			break_events.append({
				"row": grid_row,
				"col": grid_col,
				"drop_trigger": true,
			})
		return 2
	_step_peek_phase()
	return 4


# @orig_method: 0x005BF314 CGOTileFixedBox::Draw
func get_peek_alpha_norm() -> float:
	return float(mini(peek_alpha_step, PEEK_MAX_ALPHA_STEP)) / float(PEEK_MAX_ALPHA_STEP)
