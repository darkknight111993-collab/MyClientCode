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
var cell_pin_masks: PackedByteArray = PackedByteArray()
var ground_names: PackedStringArray = PackedStringArray()
var object_names: PackedStringArray = PackedStringArray()
var ground_infos: Array[Dictionary] = []
var object_infos: Array[Dictionary] = []
var spawns: Array[Vector2i] = []
var _under_box_tiles: Dictionary = {} # Vector2i -> {tile_type, object_id, object_name, object_info}
var static_footprint_anchors: Dictionary = {} # Vector2i(covered) -> Vector2i(anchor)
var ground_footprint_anchors: Dictionary = {} # Vector2i(covered) -> Vector2i(anchor)
var _ground_blocked_footprints: Dictionary = {} # Vector2i(covered) -> true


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
	cell_pin_masks.resize(total)
	ground_names.resize(total)
	object_names.resize(total)
	ground_infos.resize(total)
	object_infos.resize(total)
	_under_box_tiles.clear()
	static_footprint_anchors.clear()
	ground_footprint_anchors.clear()
	_ground_blocked_footprints.clear()
	ground_ids.fill(-1)
	object_ids.fill(-1)
	tile_types.fill(MapEnums.ETileType.TILE_GROUND)
	box_movable.fill(0)
	cell_pin_masks.fill(0)
	for i in range(total):
		ground_names[i] = ""
		object_names[i] = ""
		ground_infos[i] = {}
		object_infos[i] = {}


# @c_ref: sub_977FFB / sub_9779EB / sub_991C6D (52-byte CTileInfo hex layout via MapObjToTileInfo)
static func decode_tile_info_hex(hex_str: String) -> Dictionary:
	return MapObjToTileInfo.decode_tile_info_hex(hex_str)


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


func get_static_anchor(col: int, row: int) -> Vector2i:
	var cp := Vector2i(col, row)
	if static_footprint_anchors.has(cp):
		return static_footprint_anchors[cp] as Vector2i
	return cp


func get_ground_anchor(col: int, row: int) -> Vector2i:
	var cp := Vector2i(col, row)
	if ground_footprint_anchors.has(cp):
		return ground_footprint_anchors[cp] as Vector2i
	return cp


func get_ground_info(col: int, row: int) -> Dictionary:
	if not is_in_bounds(col, row):
		return {}
	var info: Dictionary = ground_infos[_idx(col, row)]
	if not info.is_empty():
		return info
	var cp := Vector2i(col, row)
	if ground_footprint_anchors.has(cp):
		var anc: Vector2i = ground_footprint_anchors[cp] as Vector2i
		if is_in_bounds(anc.x, anc.y):
			return ground_infos[_idx(anc.x, anc.y)]
	return {}


# @c_ref: sub_5CA167 (tile_type == 0 && offset 24 != 0 marks blocked ground)
func is_ground_blocked(col: int, row: int) -> bool:
	if not is_in_bounds(col, row):
		return false
	var i: int = _idx(col, row)
	if tile_types[i] != MapEnums.ETileType.TILE_GROUND:
		return false
	var cp := Vector2i(col, row)
	if _ground_blocked_footprints.has(cp):
		return true
	var ginfo: Dictionary = get_ground_info(col, row)
	return bool(ginfo.get("ground_blocked", false)) or bool(object_infos[i].get("ground_blocked", false))


# @c_ref: sub_5CA167 / sub_729890 (indestructible solid blocker: TILE_STATIC or blocked TILE_GROUND)
func is_solid_blocked(col: int, row: int) -> bool:
	if not is_in_bounds(col, row):
		return false
	return is_static_blocked(col, row) or is_ground_blocked(col, row)


# @c_ref: sub_5BFDFE (CGOTileGround offset +204 / CTileInfo offset +32 marks rail/race track ground)
func is_rail_or_race_ground_tile(col: int, row: int) -> bool:
	if not is_in_bounds(col, row):
		return false
	var ginfo: Dictionary = get_ground_info(col, row)
	return bool(ginfo.get("is_rail_or_race_ground", false))


# Real slippery ice tiles are matched by ground name (s32_8 in data.xml is rail/race ground, NOT ice).
# IDA .rdata has no "/ice" or "Ice0" ground check (only Bomb/IceBubble, Mp3/Ice);
# Tile02_Ground/Ice00|Ice01 share identical TileInfoList/data.xml bytes with Grass00/Road00.
func is_ice_ground_tile(col: int, row: int) -> bool:
	if not is_in_bounds(col, row):
		return false
	return false


# @c_ref: sub_5BFE05 (CGOTileGround offset +208 / CTileInfo offset +36 marks water ground)
func is_water_ground_tile(col: int, row: int) -> bool:
	if not is_in_bounds(col, row):
		return false
	var ginfo: Dictionary = get_ground_info(col, row)
	if bool(ginfo.get("is_water_ground", false)):
		return true
	var anc: Vector2i = get_ground_anchor(col, row)
	var gname: String = ground_names[_idx(anc.x, anc.y)] if is_in_bounds(anc.x, anc.y) else ""
	if gname.is_empty():
		return false
	var lower: String = gname.to_lower()
	return "/water" in lower or "waterground" in lower


# @c_ref: sub_5BFBFE (CGOTileGround offset +212 / CTileInfo offset +40 marks lap/racing ground)
func is_lap_ground_tile(col: int, row: int) -> bool:
	if not is_in_bounds(col, row):
		return false
	var ginfo: Dictionary = get_ground_info(col, row)
	return bool(ginfo.get("is_lap_ground", false))


# @orig_method: 0x005BFDF7 CGOTileGround::IsHole
# @c_ref: ca_part1.c:371261 (CGOTileGround offset +200 / CTileInfo offset +28 marks hole ground)
func is_hole_ground_tile(col: int, row: int) -> bool:
	if not is_in_bounds(col, row):
		return false
	var ginfo: Dictionary = get_ground_info(col, row)
	if not ginfo.is_empty():
		return bool(ginfo.get("is_hole_ground", false))
	var anc: Vector2i = get_ground_anchor(col, row)
	var gname: String = ground_names[_idx(anc.x, anc.y)] if is_in_bounds(anc.x, anc.y) else ""
	if gname.is_empty():
		return false
	return "hole" in gname.to_lower()


# @c_ref: 0x0071F913 (ca_part1.c:648798 — tile_type == 0 && extra_s16 >= 10000 marks pin ground)
func is_pin_ground_tile(col: int, row: int) -> bool:
	if not is_in_bounds(col, row):
		return false
	var ginfo: Dictionary = get_ground_info(col, row)
	if not ginfo.is_empty():
		return int(ginfo.get("extra_s16", 0)) >= 10000
	var anc: Vector2i = get_ground_anchor(col, row)
	var gname: String = ground_names[_idx(anc.x, anc.y)] if is_in_bounds(anc.x, anc.y) else ""
	if gname.is_empty():
		return false
	return "pinground" in gname.to_lower()



static func _pin_dir_to_bit(dir: int) -> int:
	# @c_ref: 0x0072964B / 0x007299A8 (ca_part1.c:658524..658562, 658714..658749)
	# dir == -1 -> 0x10 (center/floor pin on cell)
	# dir == 0 (bomb moving LEFT -X)  -> 0x04 (RIGHT face, b20[2])
	# dir == 1 (bomb moving UP -Y)    -> 0x08 (DOWN face,  b20[3])
	# dir == 2 (bomb moving RIGHT +X) -> 0x01 (LEFT face,  b20[0])
	# dir == 3 (bomb moving DOWN +Y)  -> 0x02 (UP face,    b20[1])
	match dir:
		-1:
			return 0x10
		0:
			return 0x04
		1:
			return 0x08
		2:
			return 0x01
		3:
			return 0x02
		_:
			return 0


# @orig_method: 0x0072964B CMap::SetCellPin
func set_cell_pin_dir(col: int, row: int, dir: int, enabled: bool) -> void:
	if not is_in_bounds(col, row):
		return
	var bit: int = _pin_dir_to_bit(dir)
	if bit == 0:
		return
	var i: int = _idx(col, row)
	if enabled:
		cell_pin_masks[i] = cell_pin_masks[i] | bit
	else:
		cell_pin_masks[i] = cell_pin_masks[i] & (~bit & 0xFF)


# @c_ref: 0x0073673A..0x007367E4 (sub_7354FD) — TILE_STATIC b20[0..3] pass dir 0..3 directly to sub_72964B(row, col, dir, 1).
func set_cell_pin_faces_mask(col: int, row: int, face_mask: PackedByteArray) -> void:
	if not is_in_bounds(col, row):
		return
	var i: int = _idx(col, row)
	cell_pin_masks[i] = cell_pin_masks[i] & 0x10
	for dir in range(mini(face_mask.size(), 4)):
		if face_mask[dir] != 0:
			set_cell_pin_dir(col, row, dir, true)


# @c_ref: 0x007366CD..0x00736738 (sub_7354FD) — TILE_BOX raw[12] bitmask maps 1:1 to cell pin bits 0x01..0x10.
func set_cell_pin_box_mask(col: int, row: int, raw_mask: int) -> void:
	if not is_in_bounds(col, row):
		return
	var i: int = _idx(col, row)
	cell_pin_masks[i] = (cell_pin_masks[i] & 0xE0) | (raw_mask & 0x1F)


# @orig_method: 0x007299A8 CMap::HasCellPin
func has_cell_pin_dir(col: int, row: int, dir: int) -> bool:
	if not is_in_bounds(col, row):
		return false
	var bit: int = _pin_dir_to_bit(dir)
	if bit == 0:
		return false
	return (cell_pin_masks[_idx(col, row)] & bit) != 0


# @orig_method: 0x00729701 CMap::MoveCellPins
# NOTE: C sub_729701 copies the full byte (including floor pin bit 0x10) and zeroes src; Godot intentionally preserves 0x10 and uses (col, row) instead of C (row, col).
func move_cell_pins(from_col: int, from_row: int, to_col: int, to_row: int) -> void:
	if not is_in_bounds(from_col, from_row) or not is_in_bounds(to_col, to_row):
		return
	var src: int = _idx(from_col, from_row)
	var dst: int = _idx(to_col, to_row)
	var src_dir_bits: int = cell_pin_masks[src] & 0x0F
	if src_dir_bits != 0:
		cell_pin_masks[dst] = (cell_pin_masks[dst] & 0x10) | src_dir_bits
		cell_pin_masks[src] = cell_pin_masks[src] & 0x10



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


func destroy_passable(col: int, row: int) -> bool:
	if not is_in_bounds(col, row):
		return false
	var i: int = _idx(col, row)
	var cp := Vector2i(col, row)
	if tile_types[i] == MapEnums.ETileType.TILE_PASSABLE:
		tile_types[i] = MapEnums.ETileType.TILE_GROUND
		object_ids[i] = -1
		object_names[i] = ""
		object_infos[i] = {}
		return true
	if _under_box_tiles.has(cp):
		var prev: Dictionary = _under_box_tiles[cp] as Dictionary
		if int(prev.get("tile_type", -1)) == MapEnums.ETileType.TILE_PASSABLE:
			_under_box_tiles.erase(cp)
			return true
	return false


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
	# @c_ref: 0x00730EF4 -> 0x00729701 — move box pin bits alongside movable box
	move_cell_pins(from_col, from_row, to_col, to_row)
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
	expand_multi_tile_footprints()


# @c_ref: 0x004C37CF / 0x004C37F1 / 0x007291C1 / CMap::Draw (ca_part1.c:658271..658328, 661324..661355, ca_part2.c:37438..37447)
# Bottom-left anchor (c, r) spans cols [c, c + width_tiles - 1] and rows [r - height_tiles + 1, r].
func expand_multi_tile_footprints() -> void:
	static_footprint_anchors.clear()
	ground_footprint_anchors.clear()
	_ground_blocked_footprints.clear()
	for r in range(rows):
		for c in range(cols):
			var i: int = _idx(c, r)
			var anchor := Vector2i(c, r)
			# 1. Multi-tile TILE_STATIC (object layer): block all covered cells without duplicating object_ids/names.
			var oinfo: Dictionary = object_infos[i]
			if tile_types[i] == MapEnums.ETileType.TILE_STATIC and not oinfo.is_empty():
				var sw: int = maxi(int(oinfo.get("width_tiles", 1)), 1)
				var sh: int = maxi(int(oinfo.get("height_tiles", 1)), 1)
				if sw > 1 or sh > 1:
					for dr in range(sh):
						for dc in range(sw):
							if dr == 0 and dc == 0:
								continue
							var fc: int = c + dc
							var fr: int = r - dr
							if not is_in_bounds(fc, fr):
								continue
							var fcp := Vector2i(fc, fr)
							var fi: int = _idx(fc, fr)
							static_footprint_anchors[fcp] = anchor
							if tile_types[fi] == MapEnums.ETileType.TILE_GROUND and object_ids[fi] == -1:
								tile_types[fi] = MapEnums.ETileType.TILE_STATIC
			# 2. Multi-tile ground-blocked object prop (tile_type == 0, ground_blocked == true).
			elif tile_types[i] == MapEnums.ETileType.TILE_GROUND and not oinfo.is_empty() and bool(oinfo.get("ground_blocked", false)):
				var ow: int = maxi(int(oinfo.get("width_tiles", 1)), 1)
				var oh: int = maxi(int(oinfo.get("height_tiles", 1)), 1)
				if ow > 1 or oh > 1:
					for dr in range(oh):
						for dc in range(ow):
							if dr == 0 and dc == 0:
								continue
							var fc: int = c + dc
							var fr: int = r - dr
							if is_in_bounds(fc, fr):
								_ground_blocked_footprints[Vector2i(fc, fr)] = true
			# 3. Multi-tile TILE_GROUND (ground layer): propagate ground info anchor across covered cells.
			var ginfo: Dictionary = ground_infos[i]
			if not ginfo.is_empty():
				var gw: int = maxi(int(ginfo.get("width_tiles", 1)), 1)
				var gh: int = maxi(int(ginfo.get("height_tiles", 1)), 1)
				if gw > 1 or gh > 1:
					var g_blocked: bool = bool(ginfo.get("ground_blocked", false))
					for dr in range(gh):
						for dc in range(gw):
							if dr == 0 and dc == 0:
								continue
							var fc: int = c + dc
							var fr: int = r - dr
							if not is_in_bounds(fc, fr):
								continue
							var fcp := Vector2i(fc, fr)
							var fi: int = _idx(fc, fr)
							if ground_ids[fi] == -1 or ground_infos[fi].is_empty():
								ground_footprint_anchors[fcp] = anchor
							if g_blocked:
								_ground_blocked_footprints[fcp] = true

