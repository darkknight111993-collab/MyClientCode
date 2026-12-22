# @orig_class: CGOTileGround
# @status: done
class_name GOTileGround
extends GOTile

const SFX_BANANA_GROUND: int = 166
const SFX_BOND_GROUND: int = 167
const SFX_TRAP_GROUND: int = 172

var grid_row: int = -1
var grid_col: int = -1
var tile_info_flag0: int = 0
var tile_info_flag1: int = 0
var tile_info_flag2: int = 0
var ground_blocked: bool = false
var is_single_static_frame: bool = false
var overlay_sprite_name: String = ""
var has_overlay: bool = false
var overlay_active: bool = false
var overlay_type: int = 0
var overlay_owner_slot: int = 0
var tile_sub_flags: Array[int] = [0, 0, 0, 0]
var tile_extra_s16: int = 0
var overlay_sub_state: int = 0

var emitted_sounds: Array[int] = []
var emitted_effects: Array[Dictionary] = []


# @orig_method: 0x005C0095 CGOTileGround::CGOTileGround
func _init() -> void:
	super._init()
	grid_row = -1
	grid_col = -1
	tile_info_flag0 = 0
	tile_info_flag1 = 0
	tile_info_flag2 = 0
	ground_blocked = false
	is_single_static_frame = false
	overlay_sprite_name = ""
	has_overlay = false
	overlay_active = false
	overlay_type = 0
	overlay_owner_slot = 0
	tile_sub_flags = [0, 0, 0, 0]
	tile_extra_s16 = 0
	overlay_sub_state = 0


# @orig_method: 0x005BFE98 CGOTileGround::ApplyItemTrap
func apply_item_trap(trap_type: int, _a3: int = 0, owner_slot: int = 0, variant: int = 0) -> void:
	overlay_type = s32(trap_type)
	has_overlay = true
	overlay_owner_slot = s32(owner_slot)
	match overlay_type:
		1:
			emitted_sounds.append(SFX_BOND_GROUND)
			overlay_sprite_name = "Item/BondGround"
		2:
			overlay_active = true
			emitted_sounds.append(SFX_TRAP_GROUND)
			emitted_effects.append({"type": "trap2", "variant": variant, "pos": get_pos()})
		3:
			emitted_sounds.append(SFX_BANANA_GROUND)
			overlay_sprite_name = "Item/BananaGround"
		4:
			overlay_sprite_name = "Item/PushpinGround"


# @orig_method: 0x005C0138 CGOTileGround::SetOverlayEffect
func set_overlay_effect(p_type: int, sub_state: int = 0, variant: int = 0) -> void:
	overlay_owner_slot = 0
	overlay_type = s32(p_type)
	has_overlay = true
	overlay_sub_state = s32(sub_state)
	if overlay_type == 5 or overlay_type == 6:
		emitted_effects.append({
			"type": "special_%d" % overlay_type,
			"variant": variant,
			"pos": get_pos(),
		})


# @orig_method: 0x005C01FD CGOTileGround::ClearOverlay
func clear_overlay(force_clear: bool = false) -> void:
	if overlay_type == 1:
		emitted_effects.append({"type": "bond_cleanup", "pos": get_pos()})
	elif (overlay_type == 5 or overlay_type == 6) and force_clear:
		return
	overlay_sprite_name = ""
	has_overlay = false
	overlay_active = false
	overlay_owner_slot = 0
	overlay_sub_state = 0


# @orig_method: 0x005C02AA CGOTileGround::InitGround
func init_ground(
	ctx: Variant,
	tpl_name: String,
	row: int,
	col: int,
	param_b: int = 0,
	param_a: int = 0,
	states: Array = [],
	p_tile_info: Dictionary = {}
) -> void:
	init_tile(ctx, tpl_name, row, col, param_b, param_a, states, MapEnums.ETileType.TILE_GROUND)
	tile_info_flag0 = s32(int(p_tile_info.get("flag0", 0)))
	if tile_info_flag0 == 0:
		tile_info_flag1 = 0
		tile_info_flag2 = -1
	else:
		tile_info_flag1 = s32(int(p_tile_info.get("flag1", 0)))
		tile_info_flag2 = s32(int(p_tile_info.get("flag2", -1)))
	ground_blocked = bool(p_tile_info.get("ground_blocked", false))
	var raw_sub: Variant = p_tile_info.get("sub_flags", [])
	if raw_sub is Array:
		var arr: Array = raw_sub as Array
		for i in range(4):
			tile_sub_flags[i] = s32(int(arr[i])) if i < arr.size() else 0
	tile_extra_s16 = s16(int(p_tile_info.get("extra_s16", 0)))
	grid_row = -1
	grid_col = -1
	set_state_and_reset(0)
	is_single_static_frame = false
	if states.size() == 1 and states[0] is Dictionary:
		var frames: Variant = (states[0] as Dictionary).get("frames", [])
		if frames is Array and (frames as Array).size() <= 1:
			is_single_static_frame = true
	set_valid(true)
	sync_last_update_pos()


# @orig_method: 0x005BFA0A CGOTileGround::GetConveyorDir
func get_conveyor_dir() -> int:
	if tile_info_flag0 <= 0:
		return -1
	if (tile_info_flag1 & 1) != 0:
		return 0
	if (tile_info_flag1 & 2) != 0:
		return 1
	if (tile_info_flag1 & 4) != 0:
		return 2
	if (tile_info_flag1 & 8) != 0:
		return 3
	return tile_info_flag2


# @orig_method: 0x005BFDF7 CGOTileGround::IsHoleGround
func is_hole_ground() -> bool:
	return tile_sub_flags[0] != 0


# @orig_method: 0x005BFDFE CGOTileGround::IsRailOrRaceGround (s32_8 / CGOTTile+88 -> tile[51])
func is_rail_or_race_ground() -> bool:
	return tile_sub_flags[1] != 0


func is_ice_ground() -> bool:
	var lower: String = template_name.to_lower()
	return "/ice" in lower and not "icehouse" in lower


# @orig_method: 0x005BFE05 CGOTileGround::IsWaterGround
func is_water_ground() -> bool:
	return tile_sub_flags[2] != 0


# @orig_method: 0x005BFBFE CGOTileGround::IsLapGround
func is_lap_ground() -> bool:
	return tile_sub_flags[3] != 0
