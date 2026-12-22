# @orig_class: CMapObjToTileInfo
# @status: done
class_name MapObjToTileInfo
extends RefCounted

const DEFAULT_XML_PATH: String = "res://Assets/fx/TileInfo/TileInfoList/data.xml"
const TILE_INFO_BYTE_SIZE: int = 52
const TILE_INFO_HEX_LEN: int = 104

static var _cached_default_by_name: Dictionary = {}
static var _cached_default_by_lower: Dictionary = {}
static var _attempted_default_load: bool = false

var mappings: Dictionary = {}
var tile_info_by_name: Dictionary = {}
var _tile_info_by_lower_name: Dictionary = {}


# @orig_method: 0x0097829D CMapObjToTileInfo::CMapObjToTileInfo
func _init() -> void:
	mappings = {}
	tile_info_by_name = {}
	_tile_info_by_lower_name = {}


# @orig_method: 0x00977D94 CMapObjToTileInfo::~CMapObjToTileInfo
func dispose() -> void:
	mappings.clear()
	tile_info_by_name.clear()
	_tile_info_by_lower_name.clear()


func set_mapping(obj_id: int, tile_type: int = MapEnums.ETileType.TILE_GROUND, flags: int = 0) -> void:
	mappings[obj_id] = {"tile_type": tile_type, "flags": flags}


func get_mapping(obj_id: int) -> Dictionary:
	return mappings.get(obj_id, {})


static func normalize_name(raw_name: String) -> String:
	return raw_name.replace("\\", "/").strip_edges()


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
	if clean.length() != TILE_INFO_HEX_LEN:
		return {}
	var raw: PackedByteArray = clean.hex_decode()
	if raw.size() != TILE_INFO_BYTE_SIZE:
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
		"is_rail_or_race_ground": ttype == MapEnums.ETileType.TILE_GROUND and s32_8 != 0,
		"is_ice_ground": false,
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


# @c_ref: 0x005CA183 CTileInfo::GetExtraAttr (ca_part1.c:380282)
# Returns static_flag_12 (+12) for TILE_STATIC, pass_extra_28 (+28) for TILE_PASSABLE,
# 0 for TILE_GROUND / TILE_BOX / TILE_DECORATOR, and 1 for unknown tile types.
static func get_tile_info_attr_5ca183(info: Dictionary) -> int:
	var ttype: int = int(info.get("tile_type", 0))
	match ttype:
		MapEnums.ETileType.TILE_GROUND, MapEnums.ETileType.TILE_BOX, MapEnums.ETileType.TILE_DECORATOR:
			return 0
		MapEnums.ETileType.TILE_STATIC:
			return int(info.get("static_flag_12", 0))
		MapEnums.ETileType.TILE_PASSABLE:
			return int(info.get("pass_extra_28", 0))
		_:
			return 1



static func infer_tile_info_from_name(obj_name: String) -> Dictionary:
	var norm: String = normalize_name(obj_name)
	var lower: String = norm.to_lower()
	if "_box/" in lower or "/box" in lower or "/block" in lower:
		return {
			"tile_name": norm,
			"tile_type": MapEnums.ETileType.TILE_BOX,
			"movable": false,
		}
	if "_passable" in lower or "_passble" in lower:
		return {
			"tile_name": norm,
			"tile_type": MapEnums.ETileType.TILE_PASSABLE,
			"movable": false,
		}
	if "_static/" in lower or "_event/" in lower:
		return {
			"tile_name": norm,
			"tile_type": MapEnums.ETileType.TILE_STATIC,
			"movable": false,
		}
	return {
		"tile_name": norm,
		"tile_type": MapEnums.ETileType.TILE_GROUND,
		"movable": false,
	}


# @orig_method: 0x00977FFB CMapObjToTileInfo::LoadXML
func load_xml_text(xml_text: String) -> int:
	tile_info_by_name.clear()
	_tile_info_by_lower_name.clear()
	var count: int = 0
	var tile_tag_re := RegEx.new()
	tile_tag_re.compile("<Tile\\b([^>]*)>")
	var name_re := RegEx.new()
	name_re.compile("\\bName\\s*=\\s*[\"']([^\"']+)[\"']")
	var data_re := RegEx.new()
	data_re.compile("\\bData\\s*=\\s*[\"']([0-9a-fA-F\\s]+)[\"']")
	var tags: Array[RegExMatch] = tile_tag_re.search_all(xml_text)
	for tag_m: RegExMatch in tags:
		var attrs: String = tag_m.get_string(1)
		var nm: RegExMatch = name_re.search(attrs)
		var dm: RegExMatch = data_re.search(attrs)
		if nm == null or dm == null:
			continue
		var tname: String = normalize_name(nm.get_string(1))
		var hex_data: String = dm.get_string(1).replace(" ", "").replace("\t", "").replace("\r", "").replace("\n", "")
		var decoded: Dictionary = decode_tile_info_hex(hex_data)
		if not decoded.is_empty():
			decoded["tile_name"] = tname
			tile_info_by_name[tname] = decoded
			_tile_info_by_lower_name[tname.to_lower()] = decoded
			count += 1
	return count


# @orig_method: 0x0097818D CMapObjToTileInfo::LoadDefaultXML
func load_xml_file(path: String = DEFAULT_XML_PATH) -> int:
	if not FileAccess.file_exists(path):
		return 0
	var xml_text: String = FileAccess.get_file_as_string(path)
	if xml_text.is_empty():
		return 0
	return load_xml_text(xml_text)


func ensure_loaded(path: String = DEFAULT_XML_PATH) -> int:
	if not tile_info_by_name.is_empty():
		return tile_info_by_name.size()
	if path == DEFAULT_XML_PATH:
		if not _attempted_default_load:
			_attempted_default_load = true
			if load_xml_file(path) > 0:
				_cached_default_by_name = tile_info_by_name.duplicate(true)
				_cached_default_by_lower = _tile_info_by_lower_name.duplicate(true)
				return tile_info_by_name.size()
		if not _cached_default_by_name.is_empty():
			tile_info_by_name = _cached_default_by_name.duplicate(true)
			_tile_info_by_lower_name = _cached_default_by_lower.duplicate(true)
		return tile_info_by_name.size()
	return load_xml_file(path)


# @orig_method: 0x00977786 CMapObjToTileInfo::FindByName
func has_tile_info(obj_name: String) -> bool:
	var norm: String = normalize_name(obj_name)
	return tile_info_by_name.has(norm) or _tile_info_by_lower_name.has(norm.to_lower())


# @orig_method: 0x0097798C CMapObjToTileInfo::GetTileInfo
func get_tile_info_by_name(obj_name: String) -> Dictionary:
	var norm: String = normalize_name(obj_name)
	if tile_info_by_name.has(norm):
		var info: Dictionary = (tile_info_by_name[norm] as Dictionary).duplicate()
		info["tile_name"] = norm
		return info
	var lower: String = norm.to_lower()
	if _tile_info_by_lower_name.has(lower):
		var info_ci: Dictionary = (_tile_info_by_lower_name[lower] as Dictionary).duplicate()
		info_ci["tile_name"] = norm
		return info_ci
	return {}


func resolve_tile_info(obj_name: String) -> Dictionary:
	var found: Dictionary = get_tile_info_by_name(obj_name)
	if not found.is_empty():
		return found
	return infer_tile_info_from_name(obj_name)


func rebuild_lower_index() -> void:
	_tile_info_by_lower_name.clear()
	for raw_k in tile_info_by_name.keys():
		var k: String = normalize_name(str(raw_k))
		var v: Variant = tile_info_by_name[raw_k]
		if v is Dictionary:
			_tile_info_by_lower_name[k.to_lower()] = v


func build_tile_info_by_id(id_to_name: Dictionary) -> Dictionary:
	ensure_loaded()
	mappings.clear()
	var out: Dictionary = {}
	for raw_id in id_to_name.keys():
		var oid: int = int(raw_id)
		var obj_name: String = normalize_name(str(id_to_name[raw_id]))
		var info: Dictionary = resolve_tile_info(obj_name)
		out[oid] = info
		mappings[oid] = info
	return out
