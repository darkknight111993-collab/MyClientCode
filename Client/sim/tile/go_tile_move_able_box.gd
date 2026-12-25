# @orig_class: CGOTileMoveAbleBox
# @status: done
class_name GOTileMoveAbleBox
extends GOTileBoxMovable

const SLIDE_STEP_PX: int = 4

var just_snapped: int = 0
var prev_snapped: int = 0
# 12-byte obfuscated SecureBool/SecureByte at this+45 (`*(uint8*)(tpl + 68)` in 0x005C092B)
var template_flag_68: int = 0

var _passable_lookup: Callable = Callable()


# @c_ref: CGOTileMoveAbleBox::CGOTileMoveAbleBox (dtor 0x005C0798; ctor inlined/unindexed in ca.exe)
func _init() -> void:
	super._init()
	just_snapped = 0
	prev_snapped = 0
	template_flag_68 = 0


func set_passable_lookup(cb: Callable) -> void:
	_passable_lookup = cb


# @orig_method: 0x005C0894 CGOTileMoveAbleBox::Init
func init_move_able_box(
	ctx: Variant,
	tpl_name: String,
	row: int,
	col: int,
	param_b: int = 0,
	param_a: int = 0,
	p_box_id: int = -1,
	states: Array = [],
	p_tile_info: Dictionary = {},
	p_grid: TileGrid = null
) -> void:
	init_tile(ctx, tpl_name, row, col, param_b, param_a, states, MapEnums.ETileType.TILE_BOX)
	_tile_grid_ref = p_grid
	grid_row = s32(row)
	grid_col = s32(col)
	break_timer = -1
	box_id = s32(p_box_id)
	target_row = s32(row)
	target_col = s32(col)
	just_snapped = 0
	prev_snapped = 0
	template_flag_68 = u8(int(p_tile_info.get("template_flag_68", p_tile_info.get("tpl_68", 0))))
	destroy_effect = str(p_tile_info.get("destroy_effect", ""))
	damage_count = s32(int(p_tile_info.get("damage_count", p_tile_info.get("hp", 1))))
	if damage_count == 0:
		damage_count = 1
	broken = false
	set_state_and_reset(1)
	is_turn_box = tpl_name.contains("TurnBox")


# @orig_method: 0x005C0985 CGOTileMoveAbleBox::SetHiddenItem
func set_hidden_item(p_slot_id: int, p_item_type_id: int, p_preview_icon_id: int = 0) -> void:
	item_drop_slot_id = s32(p_slot_id)
	item_type_id = s32(p_item_type_id)
	item_preview_icon_id = s32(p_preview_icon_id)


# @orig_method: 0x005C0634 CGOTileMoveAbleBox::SetItemPeek
func set_item_peek(show: bool) -> void:
	if item_preview_icon_id == 0 or get_state() == 0 or broken:
		return
	if show:
		peek_visible = true
		peek_phase = 1
	else:
		peek_visible = false
		peek_phase = 2


# @orig_method: 0x005C071D CGOTileMoveAbleBox::ClearItem
func clear_item() -> void:
	if item_drop_slot_id > -1:
		cleared_item_slots.append(item_drop_slot_id)
	item_drop_slot_id = -1
	item_type_id = -1


# @orig_method: 0x005C0C2E CGOTileMoveAbleBox::Draw
func is_occluded_by_passable(passable_tile: Variant = null) -> bool:
	if is_turn_box:
		return false
	var p_pass: Variant = passable_tile
	if p_pass == null and _passable_lookup.is_valid():
		p_pass = _passable_lookup.call(target_row, target_col)
	if p_pass is GameObject:
		return (p_pass as GameObject).is_valid
	if p_pass is bool:
		return bool(p_pass)
	return false


# @orig_method: 0x005C06C2 CGOTileMoveAbleBox::CheckOcclusionAndUpdate
func check_occlusion_and_update(passable_tile: Variant = null) -> bool:
	return not is_occluded_by_passable(passable_tile)


# @orig_method: 0x005C0CF1 CGOTileMoveAbleBox::IsMaxDamage
func is_max_damage() -> bool:
	return damage_count >= MAX_DAMAGE_THRESHOLD


# @orig_method: 0x005C0D09 CGOTileMoveAbleBox::Hit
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
		_tile_grid_ref.destroy_box(target_col, target_row)
	set_state_and_reset(0)
	break_timer = -1
	if item_drop_slot_id > -1 and item_type_id > -1:
		spawned_items.append({
			"slot_id": item_drop_slot_id,
			"item_type_id": item_type_id,
			"row": target_row,
			"col": target_col,
		})
	break_events.append({
		"row": target_row,
		"col": target_col,
		"box_id": box_id,
		"destroy_effect": destroy_effect,
	})
	return 1


# @orig_method: 0x005C0B81 CGOTileMoveAbleBox::SnapOnArrive (tail-split fragment inside sub_5C0A24)
func _snap_on_arrive(tx: int, ty: int) -> void:
	set_pos(tx, ty)
	just_snapped = 1


# @orig_method: 0x005C0A24 CGOTileMoveAbleBox::StepAnim
func step_anim() -> int:
	sync_last_update_pos()
	var v22: int = super.step_anim()
	_step_break_timer()
	prev_snapped = just_snapped
	if get_state() < 1:
		if get_state() == 0 and v22 == 2:
			if _tile_grid_ref != null:
				_tile_grid_ref.destroy_box(target_col, target_row)
			set_valid(false)
		return v22

	var target_px: Vector2i = get_target_pixel_pos()
	var dist: int = absi(target_px.x - pos_x) + absi(target_px.y - pos_y)
	if dist > SLIDE_STEP_PX:
		if target_px.x != pos_x:
			pos_x = s32(pos_x + (-SLIDE_STEP_PX if target_px.x < pos_x else SLIDE_STEP_PX))
		elif target_px.y != pos_y:
			pos_y = s32(pos_y + (-SLIDE_STEP_PX if target_px.y < pos_y else SLIDE_STEP_PX))
		just_snapped = 1
	elif dist > 0:
		_snap_on_arrive(target_px.x, target_px.y)
	else:
		just_snapped = 0
	var active_peek: bool = peek_phase == 1 or peek_phase == 2
	_step_peek_phase()
	if active_peek:
		return 4
	return v22
