# @orig_class: CMap
# @status: done
class_name TileGrid
extends RefCounted

const TILE_SIZE: int = 40

var cols: int = 15
var rows: int = 13
var ground_ids: PackedInt32Array = PackedInt32Array()
var object_ids: PackedInt32Array = PackedInt32Array()
var tile_types: PackedInt32Array = PackedInt32Array()
var box_movable: PackedByteArray = PackedByteArray()
var ground_names: PackedStringArray = PackedStringArray()
var object_names: PackedStringArray = PackedStringArray()
var ground_infos: Array[Dictionary] = []
var object_infos: Array[Dictionary] = []
var spawns: Array[Vector2i] = []
var _under_box_tiles: Dictionary = {} # Vector2i -> {tile_type, object_id, object_name, object_info}


func _init(p_cols: int = 15, p_rows: int = 13) -> void:
	resize(p_cols, p_rows)


func resize(p_cols: int, p_rows: int) -> void:
	cols = maxi(p_cols, 0)
	rows = maxi(p_rows, 0)
	var total: int = cols * rows
	ground_ids.resize(total)
	object_ids.resize(total)
	tile_types.resize(total)
	box_movable.resize(total)
	ground_names.resize(total)
	object_names.resize(total)
	ground_infos.resize(total)
	object_infos.resize(total)
	_under_box_tiles.clear()
	ground_ids.fill(-1)
	object_ids.fill(-1)
	tile_types.fill(MapEnums.ETileType.TILE_GROUND)
	box_movable.fill(0)
	for i in range(total):
		ground_names[i] = ""
		object_names[i] = ""
		ground_infos[i] = {}
		object_infos[i] = {}


static func _u32_le(bytes: PackedByteArray, offset: int) -> int:
	return (
		int(bytes[offset])
		| (int(bytes[offset + 1]) << 8)
		| (int(bytes[offset + 2]) << 16)
		| (int(bytes[offset + 3]) << 24)
	)


static func _s32_le(bytes: PackedByteArray, offset: int) -> int:
	var v: int = _u32_le(bytes, offset)
	return v - 0x100000000 if (v & 0x80000000) != 0 else v


static func _s16_le(bytes: PackedByteArray, offset: int) -> int:
	var v: int = int(bytes[offset]) | (int(bytes[offset + 1]) << 8)
	return v - 0x10000 if (v & 0x8000) != 0 else v


# @c_ref: sub_977FFB / sub_9779EB / sub_991C6D (52-byte CTileInfo hex layout)
static func decode_tile_info_hex(hex_str: String) -> Dictionary:
	var clean: String = hex_str.strip_edges()
	if clean.length() != 104:
		return {}
	var raw: PackedByteArray = clean.hex_decode()
	if raw.size() != 52:
		return {}
	var ttype: int = _s32_le(raw, 0)
	var u32_1: int = _u32_le(raw, 4)
	var u32_2: int = _u32_le(raw, 8)
	var s32_1: int = _s32_le(raw, 4)
	var s32_2: int = _s32_le(raw, 8)
	var s32_3: int = _s32_le(raw, 12)
	var s32_4: int = _s32_le(raw, 16)
	var s32_5: int = _s32_le(raw, 20)
	var s32_6: int = _s32_le(raw, 24)
	var s32_7: int = _s32_le(raw, 28)
	var s32_8: int = _s32_le(raw, 32)
	var s32_9: int = _s32_le(raw, 36)
	var s32_10: int = _s32_le(raw, 40)
	var s32_11: int = _s32_le(raw, 44)
	var s32_12: int = _s32_le(raw, 48)
	var pass_in_mask := PackedByteArray([raw[4], raw[5], raw[6], raw[7]])
	var pass_out_mask := PackedByteArray([raw[8], raw[9], raw[10], raw[11]])
	var blast_pass_mask := PackedByteArray([raw[12], raw[13], raw[14], raw[15]])
	var b16 := PackedByteArray([raw[16], raw[17], raw[18], raw[19]])
	var pin_dir_mask := PackedByteArray([raw[20], raw[21], raw[22], raw[23]])
	var has_pin_mask: bool = (
		ttype == MapEnums.ETileType.TILE_STATIC
		and (raw[20] != 0 or raw[21] != 0 or raw[22] != 0 or raw[23] != 0)
	)
	var ground_flag0: int = s32_3 if ttype == MapEnums.ETileType.TILE_GROUND else 0
	var ground_flag1: int = s32_4 if ttype == MapEnums.ETileType.TILE_GROUND else 0
	var ground_flag2: int = s32_5 if ttype == MapEnums.ETileType.TILE_GROUND else -1
	var ground_sub_flags: Array[int] = [0, 0, 0, 0]
	if ttype == MapEnums.ETileType.TILE_GROUND:
		ground_sub_flags[0] = s32_7
		ground_sub_flags[1] = s32_8
		ground_sub_flags[2] = s32_9
		ground_sub_flags[3] = int(raw[40])
	var extra_s16: int = _s16_le(raw, 42) if ttype == MapEnums.ETileType.TILE_GROUND else 0
	return {
		"tile_type": ttype,
		"u32_1": u32_1,
		"u32_2": u32_2,
		"width_tiles": maxi(s32_1, 1) if (ttype == MapEnums.ETileType.TILE_GROUND or ttype == MapEnums.ETileType.TILE_STATIC) else 1,
		"height_tiles": maxi(s32_2, 1) if (ttype == MapEnums.ETileType.TILE_GROUND or ttype == MapEnums.ETileType.TILE_STATIC) else 1,
		# Ground (type 0: CGOTileGround::InitGround 0x005C02AA + sub_5CA167 + sub_9779EB)
		"flag0": ground_flag0,
		"flag1": ground_flag1,
		"flag2": ground_flag2,
		"ground_blocked": ttype == MapEnums.ETileType.TILE_GROUND and s32_6 != 0,
		"sub_flags": ground_sub_flags,
		"is_hole_ground": ttype == MapEnums.ETileType.TILE_GROUND and s32_7 != 0,
		"is_ice_ground": ttype == MapEnums.ETileType.TILE_GROUND and s32_8 != 0,
		"is_water_ground": ttype == MapEnums.ETileType.TILE_GROUND and s32_9 != 0,
		"is_lap_ground": ttype == MapEnums.ETileType.TILE_GROUND and raw[40] != 0,
		"extra_s16": extra_s16,
		# Static (type 1: sub_9779EB + sub_5CA183 + sub_5C15DF + CGOTileStaticLucci 0x00752827)
		"static_flag_12": s32_3 if ttype == MapEnums.ETileType.TILE_STATIC else 0,
		"static_attr_16": s32_4 if ttype == MapEnums.ETileType.TILE_STATIC else 0,
		"pin_dir_mask": pin_dir_mask,
		"has_pin_dir_mask": has_pin_mask,
		"u8_24": int(raw[24]),
		"has_lucci_drop": ttype == MapEnums.ETileType.TILE_STATIC and int(raw[24]) == 1,
		"bronze_cnt": s32_7,
		"silver_cnt": s32_8,
		"gold_cnt": s32_9,
		"static_extra_40": s32_10 if ttype == MapEnums.ETileType.TILE_STATIC else 0,
		"static_extra_44": s32_11 if ttype == MapEnums.ETileType.TILE_STATIC else 0,
		"static_extra_48": s32_12 if ttype == MapEnums.ETileType.TILE_STATIC else 0,
		# Box (type 2: CGOTileFixedBox 0x005BF3C0 + CGOTileMoveAbleBox 0x005C0894 + sub_9779EB)
		"damage_count": s32_1 if ttype == MapEnums.ETileType.TILE_BOX else 0,
		"movable": ttype == MapEnums.ETileType.TILE_BOX and s32_2 == MapEnums.EBoxMovability.BOX_MOVABLE,
		"template_flag_68": int(raw[12]) if ttype == MapEnums.ETileType.TILE_BOX else 0,
		"drop_trigger_flag": int(raw[13]) if ttype == MapEnums.ETileType.TILE_BOX else 0,
		"box_extra_14": _s16_le(raw, 14) if ttype == MapEnums.ETileType.TILE_BOX else 0,
		# Passable (type 3: CGOTilePassable 0x005C0E98..0x005C14A0 + sub_9779EB)
		"pass_in_mask": pass_in_mask,
		"pass_out_mask": pass_out_mask,
		"blast_pass_mask": blast_pass_mask,
		"b16": b16,
		"show_flame_under": raw[16] != 0,
		"show_bomb_on_tile": raw[17] != 0,
		"show_item_on_tile": raw[18] != 0,
		"tile_attr_19": int(raw[19]),
		"draw_under_entities": ttype == MapEnums.ETileType.TILE_PASSABLE and s32_5 != 0,
		"dw6": s32_6,
		"pass_extra_28": s32_7 if ttype == MapEnums.ETileType.TILE_PASSABLE else 0,
		"tile_attr_32": s32_8,
		"tile_sub_type": s32_9,
		"rehide_ms": s32_10,
	}


static func pixel_to_grid(px: int, py: int) -> Vector2i:
	return Vector2i(int(px / TILE_SIZE), int(py / TILE_SIZE))


static func grid_to_pixel_anchor(col: int, row: int) -> Vector2i:
	return Vector2i(TILE_SIZE * col, TILE_SIZE * row + 39)


func _idx(col: int, row: int) -> int:
	return row * cols + col


# @orig_method: 0x00726BA7 CMap::GetCols
func get_cols() -> int:
	return cols


# @orig_method: 0x00726BB2 CMap::GetRows
func get_rows() -> int:
	return rows


# @orig_method: 0x00726BBD CMap::IsInBounds
func is_in_bounds(col: int, row: int) -> bool:
	return col >= 0 and col < cols and row >= 0 and row < rows


# @orig_method: 0x00726BFB CMap::ClampGridCoord
func clamp_grid(col: int, row: int) -> Vector2i:
	if cols <= 0 or rows <= 0:
		return Vector2i.ZERO
	return Vector2i(clampi(col, 0, cols - 1), clampi(row, 0, rows - 1))


func set_cell(
	col: int,
	row: int,
	tile_type: int,
	obj_id: int = -1,
	ground_id: int = -1,
	movable: bool = false,
	obj_name: String = "",
	ground_name: String = "",
	obj_info: Dictionary = {},
	ground_info: Dictionary = {}
) -> void:
	if not is_in_bounds(col, row):
		return
	var i: int = _idx(col, row)
	tile_types[i] = tile_type
	object_ids[i] = obj_id
	ground_ids[i] = ground_id
	box_movable[i] = 1 if movable else 0
	object_names[i] = obj_name
	ground_names[i] = ground_name
	object_infos[i] = obj_info
	ground_infos[i] = ground_info


func get_tile_type(col: int, row: int) -> int:
	if not is_in_bounds(col, row):
		return MapEnums.ETileType.TILE_STATIC
	return tile_types[_idx(col, row)]


# @orig_method: 0x00729890 CMap::IsStaticBlocked
func is_static_blocked(col: int, row: int) -> bool:
	if not is_in_bounds(col, row):
		return false
	return tile_types[_idx(col, row)] == MapEnums.ETileType.TILE_STATIC


func get_object_id(col: int, row: int) -> int:
	if not is_in_bounds(col, row):
		return -1
	return object_ids[_idx(col, row)]


func get_object_name(col: int, row: int) -> String:
	if not is_in_bounds(col, row):
		return ""
	return object_names[_idx(col, row)]


func get_ground_name(col: int, row: int) -> String:
	if not is_in_bounds(col, row):
		return ""
	return ground_names[_idx(col, row)]


func get_object_info(col: int, row: int) -> Dictionary:
	if not is_in_bounds(col, row):
		return {}
	return object_infos[_idx(col, row)]


func get_ground_info(col: int, row: int) -> Dictionary:
	if not is_in_bounds(col, row):
		return {}
	return ground_infos[_idx(col, row)]


# @c_ref: sub_5CA167 (tile_type == 0 && offset 24 != 0 marks blocked ground)
func is_ground_blocked(col: int, row: int) -> bool:
	if not is_in_bounds(col, row):
		return false
	var i: int = _idx(col, row)
	return tile_types[i] == MapEnums.ETileType.TILE_GROUND and (
		bool(ground_infos[i].get("ground_blocked", false))
		or bool(object_infos[i].get("ground_blocked", false))
	)


# @c_ref: sub_5CA167 / sub_729890 (indestructible solid blocker: TILE_STATIC or blocked TILE_GROUND)
func is_solid_blocked(col: int, row: int) -> bool:
	if not is_in_bounds(col, row):
		return false
	return is_static_blocked(col, row) or is_ground_blocked(col, row)


# @c_ref: sub_5BFDFE (CGOTileGround offset +204 / CTileInfo offset +32 marks ice/slippery ground)
func is_ice_ground_tile(col: int, row: int) -> bool:
	if not is_in_bounds(col, row):
		return false
	var i: int = _idx(col, row)
	if bool(ground_infos[i].get("is_ice_ground", false)):
		return true
	var gname: String = ground_names[i]
	if gname.is_empty():
		return false
	var lower: String = gname.to_lower()
	return "/ice" in lower and not "icehouse" in lower


# @orig_method: 0x00729B30 CMap::IsBoxBlocked
func is_box_blocked(col: int, row: int) -> bool:
	if not is_in_bounds(col, row):
		return false
	return tile_types[_idx(col, row)] == MapEnums.ETileType.TILE_BOX


func is_box_movable(col: int, row: int) -> bool:
	if not is_box_blocked(col, row):
		return false
	return box_movable[_idx(col, row)] != 0


# @orig_method: 0x007293B4 CMap::GetPassableTile
func is_passable_tile(col: int, row: int) -> bool:
	if not is_in_bounds(col, row):
		return false
	return tile_types[_idx(col, row)] == MapEnums.ETileType.TILE_PASSABLE


# @orig_method: 0x0072C18E CMap::IsBlocked
func is_blocked(
	col: int,
	row: int,
	check_boxes: bool = true,
	has_dynamic_blocker: bool = false,
	entity_and_box: bool = false,
	has_aux_blocker: bool = false,
	has_bomb_blocker: bool = false
) -> bool:
	if not is_in_bounds(col, row) or is_solid_blocked(col, row):
		return true
	if entity_and_box:
		if is_box_blocked(col, row):
			return true
		return has_dynamic_blocker
	if has_dynamic_blocker:
		return true
	if not check_boxes:
		return has_aux_blocker
	return is_box_blocked(col, row) or has_bomb_blocker


func destroy_box(col: int, row: int) -> bool:
	if not is_box_blocked(col, row):
		return false
	var i: int = _idx(col, row)
	var cp := Vector2i(col, row)
	box_movable[i] = 0
	if _under_box_tiles.has(cp):
		var prev: Dictionary = _under_box_tiles[cp] as Dictionary
		_under_box_tiles.erase(cp)
		tile_types[i] = int(prev.get("tile_type", MapEnums.ETileType.TILE_GROUND))
		object_ids[i] = int(prev.get("object_id", -1))
		object_names[i] = str(prev.get("object_name", ""))
		object_infos[i] = (prev.get("object_info", {}) as Dictionary).duplicate(true)
	else:
		tile_types[i] = MapEnums.ETileType.TILE_GROUND
		object_ids[i] = -1
		object_names[i] = ""
		object_infos[i] = {}
	return true


func move_box(from_col: int, from_row: int, to_col: int, to_row: int) -> bool:
	if not is_box_movable(from_col, from_row):
		return false
	if not is_in_bounds(to_col, to_row):
		return false
	var dst_type: int = get_tile_type(to_col, to_row)
	if (
		(dst_type != MapEnums.ETileType.TILE_GROUND
		and dst_type != MapEnums.ETileType.TILE_PASSABLE
		and dst_type != MapEnums.ETileType.TILE_DECORATOR)
		or is_ground_blocked(to_col, to_row)
	):
		return false
	var src: int = _idx(from_col, from_row)
	var dst: int = _idx(to_col, to_row)
	var src_cp := Vector2i(from_col, from_row)
	var dst_cp := Vector2i(to_col, to_row)
	if dst_type == MapEnums.ETileType.TILE_PASSABLE or dst_type == MapEnums.ETileType.TILE_DECORATOR:
		_under_box_tiles[dst_cp] = {
			"tile_type": dst_type,
			"object_id": object_ids[dst],
			"object_name": object_names[dst],
			"object_info": (object_infos[dst] as Dictionary).duplicate(true),
		}
	else:
		_under_box_tiles.erase(dst_cp)
	tile_types[dst] = MapEnums.ETileType.TILE_BOX
	object_ids[dst] = object_ids[src]
	box_movable[dst] = 1
	object_names[dst] = object_names[src]
	object_infos[dst] = object_infos[src]
	box_movable[src] = 0
	if _under_box_tiles.has(src_cp):
		var prev_src: Dictionary = _under_box_tiles[src_cp] as Dictionary
		_under_box_tiles.erase(src_cp)
		tile_types[src] = int(prev_src.get("tile_type", MapEnums.ETileType.TILE_GROUND))
		object_ids[src] = int(prev_src.get("object_id", -1))
		object_names[src] = str(prev_src.get("object_name", ""))
		object_infos[src] = (prev_src.get("object_info", {}) as Dictionary).duplicate(true)
	else:
		tile_types[src] = MapEnums.ETileType.TILE_GROUND
		object_ids[src] = -1
		object_names[src] = ""
		object_infos[src] = {}
	return true


func load_from_map_dict(map_data: Dictionary, tile_info_by_id: Dictionary = {}) -> void:
	var p_cols: int = int(map_data.get("cols", 15))
	var p_rows: int = int(map_data.get("rows", 13))
	resize(p_cols, p_rows)

	spawns.clear()
	var raw_spawns: Variant = map_data.get("spawns", [])
	if raw_spawns is Array:
		for sp in (raw_spawns as Array):
			if sp is Array and (sp as Array).size() >= 2:
				spawns.append(Vector2i(int(sp[0]), int(sp[1])))

	var grid_rows: Variant = map_data.get("grid", [])
	if not (grid_rows is Array):
		return
	for r in range(mini((grid_rows as Array).size(), rows)):
		var row_arr: Variant = (grid_rows as Array)[r]
		if not (row_arr is Array):
			continue
		for c in range(mini((row_arr as Array).size(), cols)):
			var cell: Variant = (row_arr as Array)[c]
			if not (cell is Dictionary):
				continue
			var cdict: Dictionary = cell as Dictionary
			var g_id: int = int(cdict.get("ground", -1))
			var o_id: int = int(cdict.get("object", -1))
			var ttype: int = MapEnums.ETileType.TILE_GROUND
			var movable: bool = false
			var obj_name: String = ""
			var ground_name: String = ""
			var obj_info: Dictionary = {}
			var ground_info: Dictionary = {}
			if g_id != -1 and tile_info_by_id.has(g_id):
				ground_info = (tile_info_by_id[g_id] as Dictionary)
				ground_name = str(ground_info.get("tile_name", ""))
			if o_id != -1 and tile_info_by_id.has(o_id):
				obj_info = tile_info_by_id[o_id] as Dictionary
				ttype = int(obj_info.get("tile_type", MapEnums.ETileType.TILE_GROUND))
				movable = bool(obj_info.get("movable", false))
				obj_name = str(obj_info.get("tile_name", ""))
			if cdict.has("movable") and ttype == MapEnums.ETileType.TILE_BOX:
				movable = bool(cdict["movable"])
			set_cell(c, r, ttype, o_id, g_id, movable, obj_name, ground_name, obj_info, ground_info)
