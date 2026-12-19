# @orig_class: CGOTilePassable
# @status: done
class_name GOTilePassable
extends GOTileFixed

const SFX_PASS_HERB: int = 63
const SFX_PASS_TENT: int = 158

var pass_in_mask: PackedByteArray = PackedByteArray([1, 1, 1, 1])
var pass_out_mask: PackedByteArray = PackedByteArray([1, 1, 1, 1])
var blast_pass_mask: PackedByteArray = PackedByteArray([1, 1, 1, 1])
var blast_gate: bool = true
var has_opaque_cover: bool = false
var draw_under_entities: bool = false
var show_flame_under: bool = true
var show_bomb_on_tile: bool = true
var show_item_on_tile: bool = true
var is_conveyor_pass: bool = false
var conveyor_dir: int = -1
var is_spike_tile: bool = false
var tile_attr_19: int = -1
var tile_attr_32: int = 0
var tile_sub_type: int = 0
var rehide_ms: int = 0
var is_single_state: bool = false
var tile_name: String = ""
var counter_active: bool = false
var counter_ticks: int = 0
var counter_target: int = 0
var has_overlapping_bomber: bool = false

var _overlap_check_callback: Callable = Callable()
var emitted_sounds: Array[int] = []


static func _remap_dir(dir: int) -> int:
	match dir:
		0:
			return 2
		1:
			return 3
		2:
			return 0
		3:
			return 1
		_:
			return -1


static func is_name_opaque_cover(p_name: String) -> bool:
	var lower: String = p_name.to_lower()
	if lower.is_empty():
		return false
	for non_cover in ["woodroad", "basicblock_pass", "r_basicblock_pass", "mons2_pass", "pintile", "line", "pass_left", "pass_right", "pass_up", "pass_down", "transparent"]:
		if non_cover in lower:
			return false
	for cover_kw in ["herb", "tent", "bombproof", "shower", "plant02", "plant03", "building", "icehouse", "gasright", "tornado", "coral", "snowboom", "z_passb", "bush", "tree"]:
		if cover_kw in lower:
			return true
	return false


# @orig_method: 0x005C12BF CGOTilePassable::CGOTilePassable
func _init() -> void:
	super._init()
	pass_in_mask = PackedByteArray([1, 1, 1, 1])
	pass_out_mask = PackedByteArray([1, 1, 1, 1])
	blast_pass_mask = PackedByteArray([1, 1, 1, 1])
	blast_gate = true
	has_opaque_cover = false
	draw_under_entities = false
	show_flame_under = true
	show_bomb_on_tile = true
	show_item_on_tile = true
	is_conveyor_pass = false
	conveyor_dir = -1
	is_spike_tile = false
	tile_attr_19 = -1
	tile_attr_32 = 0
	tile_sub_type = 0
	rehide_ms = 0
	is_single_state = false
	tile_name = ""
	counter_active = false
	counter_ticks = 0
	counter_target = 0
	has_overlapping_bomber = false


func set_overlap_check_callback(cb: Callable) -> void:
	_overlap_check_callback = cb


func _is_bomber_overlapping() -> bool:
	if _overlap_check_callback.is_valid():
		return bool(_overlap_check_callback.call(grid_row, grid_col))
	return has_overlapping_bomber


# @orig_method: 0x005C14A0 CGOTilePassable::InitPassable
func init_passable(
	ctx: Variant,
	tpl_name: String,
	row: int,
	col: int,
	param_b: int = 0,
	param_a: int = 0,
	states: Array = [],
	p_tile_info: Dictionary = {}
) -> void:
	init_fixed_tile(ctx, tpl_name, row, col, param_b, param_a, states, MapEnums.ETileType.TILE_PASSABLE)
	tile_name = tpl_name
	var lower: String = tpl_name.to_lower()
	is_spike_tile = ("pintile" in lower) or ("pin tile" in lower)
	conveyor_dir = -1
	if "pass_left" in lower:
		conveyor_dir = GOBomberBase.DIR_LEFT
	elif "pass_up" in lower:
		conveyor_dir = GOBomberBase.DIR_UP
	elif "pass_right" in lower:
		conveyor_dir = GOBomberBase.DIR_RIGHT
	elif "pass_down" in lower:
		conveyor_dir = GOBomberBase.DIR_DOWN
	is_conveyor_pass = conveyor_dir >= 0

	is_single_state = false
	if states.size() == 1 and states[0] is Dictionary:
		var frames: Variant = (states[0] as Dictionary).get("frames", [])
		if frames is Array and (frames as Array).size() <= 1:
			is_single_state = true

	var raw_in: Variant = p_tile_info.get("pass_in_mask", null)
	if raw_in is PackedByteArray and (raw_in as PackedByteArray).size() >= 4:
		var b_in: PackedByteArray = raw_in as PackedByteArray
		for i in range(4):
			pass_in_mask[i] = u8(b_in[i])
	elif raw_in is Array and (raw_in as Array).size() >= 4:
		var a_in: Array = raw_in as Array
		for i in range(4):
			pass_in_mask[i] = u8(int(a_in[i]))
	else:
		pass_in_mask = PackedByteArray([1, 1, 1, 1])

	var raw_out: Variant = p_tile_info.get("pass_out_mask", null)
	if raw_out is PackedByteArray and (raw_out as PackedByteArray).size() >= 4:
		var b_out: PackedByteArray = raw_out as PackedByteArray
		for i in range(4):
			pass_out_mask[i] = u8(b_out[i])
	elif raw_out is Array and (raw_out as Array).size() >= 4:
		var a_out: Array = raw_out as Array
		for i in range(4):
			pass_out_mask[i] = u8(int(a_out[i]))
	else:
		pass_out_mask = PackedByteArray([1, 1, 1, 1])

	var raw_blast: Variant = p_tile_info.get("blast_pass_mask", null)
	if raw_blast is PackedByteArray and (raw_blast as PackedByteArray).size() >= 4:
		var b_bl: PackedByteArray = raw_blast as PackedByteArray
		for i in range(4):
			blast_pass_mask[i] = u8(b_bl[i])
	elif raw_blast is Array and (raw_blast as Array).size() >= 4:
		var a_bl: Array = raw_blast as Array
		for i in range(4):
			blast_pass_mask[i] = u8(int(a_bl[i]))
	else:
		blast_pass_mask = pass_out_mask.duplicate()

	blast_gate = (int(p_tile_info.get("dw6", 1)) != 0)
	var has_attr_19: bool = p_tile_info.has("tile_attr_19") or p_tile_info.has("u8_19") or p_tile_info.has("tpl_19")
	tile_attr_19 = u8(int(p_tile_info.get("tile_attr_19", p_tile_info.get("u8_19", p_tile_info.get("tpl_19", 0)))))
	# @c_ref: 0x0059F04D (ca_part1.c:344305) — `!*(uint8*)(tile_info + 19)` marks opaque cover that hides bombers.
	if has_attr_19:
		has_opaque_cover = (tile_attr_19 == 0)
	else:
		has_opaque_cover = is_name_opaque_cover(tpl_name)
	# @c_ref: ca_part1.c:661370 / 661491 — `*(uint32*)(tile_info + 20) != 0` renders passable in ground pass below entities.
	draw_under_entities = bool(p_tile_info.get("draw_under_entities", not has_opaque_cover))
	show_flame_under = bool(p_tile_info.get("show_flame_under", not has_opaque_cover))
	show_bomb_on_tile = bool(p_tile_info.get("show_bomb_on_tile", not has_opaque_cover))
	show_item_on_tile = bool(p_tile_info.get("show_item_on_tile", not has_opaque_cover))
	tile_attr_32 = s32(int(p_tile_info.get("tile_attr_32", p_tile_info.get("u32_8", 0))))
	tile_sub_type = s32(int(p_tile_info.get("tile_sub_type", p_tile_info.get("u32_9", 0))))
	rehide_ms = s32(int(p_tile_info.get("rehide_ms", p_tile_info.get("u32_10", 0))))
	if tile_sub_type > 0 and tile_sub_type < 2:
		counter_target = int(u32(rehide_ms) / TICK_MS)
		counter_ticks = 0
		counter_active = true
	else:
		counter_target = 0
		counter_ticks = 0
		counter_active = false


# @orig_method: 0x005C0E98 CGOTilePassable::CanWalkExitDir
# @c_ref: 0x005C1027 (CTileInfo+4..7 pass_in_mask = entity walk/push/rest mask; exit raw dir)
func can_walk_exit_dir(dir: int) -> bool:
	if dir < 0 or dir >= 4:
		return false
	return pass_in_mask[dir] != 0


# @orig_method: 0x005C0EE2 CGOTilePassable::CanWalkEnterDir
# @c_ref: ca_part1.c:372310 (CTileInfo+4..7 pass_in_mask[opposite(dir)])
func can_walk_enter_dir(dir: int) -> bool:
	return can_walk_exit_dir(_remap_dir(dir))


# @c_ref: 0x0072EE99 (ca_part1.c:663255 — entity/bomb can rest on tile only if any b4[0..3] != 0)
func can_entity_rest_on_tile() -> bool:
	return (
		pass_in_mask[0] != 0
		or pass_in_mask[1] != 0
		or pass_in_mask[2] != 0
		or pass_in_mask[3] != 0
	)


# @orig_method: 0x005C1030 CGOTilePassable::CanBombExitDir
# @c_ref: 0x005C10B0 (CTileInfo+8..11 pass_out_mask = bomb kick/throw pass mask; exit raw dir)
func can_bomb_exit_dir(dir: int) -> bool:
	if dir < 0 or dir >= 4:
		return false
	return pass_out_mask[dir] != 0


# @orig_method: 0x005C107A CGOTilePassable::CanBombEnterDir
# @c_ref: ca_part1.c:372377 (CTileInfo+8..11 pass_out_mask[opposite(dir)])
func can_bomb_enter_dir(dir: int) -> bool:
	return can_bomb_exit_dir(_remap_dir(dir))


# @c_ref: 0x0058F9A6 (ca_part1.c:331579 — thrown bomb landing requires both sub_5C107A (b8) and sub_5C0EE2 (b4))
func can_bomb_land_dir(dir: int) -> bool:
	return can_bomb_enter_dir(dir) and can_walk_enter_dir(dir)


# @orig_method: 0x005C10E1 CGOTilePassable::CanBlastExitDir
# @c_ref: 0x005C116C (CTileInfo+12..15 blast_pass_mask gated by dw6; exit raw dir)
func can_blast_exit_dir(dir: int) -> bool:
	if dir < 0 or dir >= 4:
		return false
	if not blast_gate:
		return true
	return blast_pass_mask[dir] != 0


# @orig_method: 0x005C1136 CGOTilePassable::CanBlastEnterDir
# @c_ref: ca_part1.c:372427 (CTileInfo+12..15 blast_pass_mask[opposite(dir)] gated by dw6)
func can_blast_enter_dir(dir: int) -> bool:
	var opp: int = _remap_dir(dir)
	if opp < 0 or opp >= 4:
		return false
	if not blast_gate:
		return true
	return blast_pass_mask[opp] != 0


# Compatibility aliases matching raw mask layout (b4=pass_in_mask, b8=pass_out_mask, b12=blast_pass_mask)
func can_pass_in_raw(raw_dir: int) -> bool:
	return can_walk_exit_dir(raw_dir)


func can_enter_dir(dir: int) -> bool:
	return can_walk_enter_dir(dir)


func can_pass_out_raw(raw_dir: int) -> bool:
	return can_bomb_exit_dir(raw_dir)


func can_exit_dir(dir: int) -> bool:
	return can_bomb_enter_dir(dir)


func can_blast_pass_dir(dir: int) -> bool:
	return can_blast_exit_dir(dir)


# @orig_method: 0x005C1175 CGOTilePassable::SetPassState
func set_pass_state(new_state: int, play_sfx: bool = true) -> bool:
	if new_state > 0 and new_state <= 2 and get_state() == 3:
		return false
	if new_state < 0 or _template_states.size() <= new_state:
		return false
	set_state_and_reset(new_state)
	if play_sfx and new_state != 0:
		if tile_name.contains("Tent") or tile_name.contains("BombProof") or tile_name.contains("Building"):
			emitted_sounds.append(SFX_PASS_TENT)
		elif (
			tile_name.contains("Herb")
			or tile_name.contains("BasicBlock_pass")
			or tile_name.contains("Plant")
			or tile_name.contains("Z_PassA")
			or tile_name.contains("Z_PassB")
			or tile_name.contains("MonS2_Pass")
			or tile_name.contains("Shower")
		):
			emitted_sounds.append(SFX_PASS_HERB)
	return true


# @orig_method: 0x005C1380 CGOTilePassable::StepAnim
func step_anim() -> int:
	var ret: int = step_fixed_anim()
	var st: int = get_state()
	if st == 3:
		if ret == 2:
			set_state_and_reset(0)
	elif (st == 1 or st == 2) and ret == 2 and not is_single_state:
		var keep_hidden: bool = tile_attr_32 == 100 and _is_bomber_overlapping()
		if not keep_hidden:
			set_state_and_reset(0)
	if counter_active:
		counter_ticks = s32(counter_ticks + 1)
		if counter_ticks >= counter_target:
			counter_ticks = 0
			set_state_and_reset(3)
	return ret
