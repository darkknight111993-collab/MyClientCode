# @orig_class: CItemResourceMan
# @status: done
class_name ItemResourceMan
extends ItemAttrTableBase

const MAX_ITEMS: int = 1000
const MAX_SHIPS: int = 1000
const DROP_LUT_SIZE: int = 0x8000 # 32768 slots (sub_89F3DE ca_part2.c:70190, 70276)
const MAX_STR_LEN: int = 64

static var _singleton: ItemResourceMan = null

var resources_by_item: Dictionary = {}
var header_values: Array[int] = [0, 0]
var items: Array[ItemAttr] = []
var ships: Array[ShipAttr] = []
var ship_by_id: Dictionary = {}
var drop_lut: PackedByteArray = PackedByteArray()
var drop_lut_filled: int = 0
var is_loaded: bool = false
var loaded_source: String = ""

var _code_exact_to_id: Dictionary = {}
var _code_stripped_to_id: Dictionary = {}


static func _s32(v: int) -> int:
	var x: int = v & 0xFFFFFFFF
	return x - 0x100000000 if x >= 0x80000000 else x


static func _u32_le(bytes: PackedByteArray, offset: int) -> int:
	return (
		int(bytes[offset])
		| (int(bytes[offset + 1]) << 8)
		| (int(bytes[offset + 2]) << 16)
		| (int(bytes[offset + 3]) << 24)
	)


static func _decode_c_string(slice: PackedByteArray) -> String:
	var end_idx: int = slice.size()
	for i in range(slice.size()):
		if slice[i] == 0:
			end_idx = i
			break
	var trimmed: PackedByteArray = slice.slice(0, end_idx)
	var as_utf8: String = trimmed.get_string_from_utf8()
	if not as_utf8.is_empty() or trimmed.is_empty():
		return as_utf8
	return trimmed.get_string_from_ascii()


# @c_ref: sub_89EE86 (ca_part2.c:69941-69951) — strip leading "Item/Item" (9) or "Item/" (5)
static func strip_item_prefix(raw_name: String) -> String:
	var trimmed: String = raw_name.strip_edges()
	var lower: String = trimmed.to_lower()
	if lower.begins_with("item/item"):
		return trimmed.substr(9)
	if lower.begins_with("item/"):
		return trimmed.substr(5)
	return trimmed


# @orig_method: 0x0089F2D0 CItemResourceMan::CItemResourceMan
func _init() -> void:
	super._init()
	resources_by_item = {}
	_reset_tables()


# @orig_method: 0x0089F0E0 CItemResourceMan::~CItemResourceMan
func dispose() -> void:
	resources_by_item.clear()
	_reset_tables()


static func get_singleton() -> ItemResourceMan:
	if _singleton == null:
		_singleton = ItemResourceMan.new()
	return _singleton


func _reset_tables() -> void:
	clear_rows()
	header_values = [0, 0]
	for it: ItemAttr in items:
		if it != null:
			it.dispose()
	for sh: ShipAttr in ships:
		if sh != null:
			sh.dispose()
	items.clear()
	ships.clear()
	ship_by_id.clear()
	_code_exact_to_id.clear()
	_code_stripped_to_id.clear()
	drop_lut = PackedByteArray()
	drop_lut.resize(DROP_LUT_SIZE)
	drop_lut.fill(255)
	drop_lut_filled = 0
	is_loaded = false
	loaded_source = ""


func _index_item(attr: ItemAttr) -> void:
	items.append(attr)
	put_row(attr.item_id, attr.to_dict())
	bind_resource(attr.item_id, attr.template_name, attr.template_name)

	var code_lower: String = attr.code.strip_edges().to_lower()
	if not code_lower.is_empty():
		if not _code_exact_to_id.has(code_lower):
			_code_exact_to_id[code_lower] = attr.item_id
		var stripped_lower: String = strip_item_prefix(attr.code).to_lower()
		if not stripped_lower.is_empty() and not _code_stripped_to_id.has(stripped_lower):
			_code_stripped_to_id[stripped_lower] = attr.item_id

	# Exact C drop LUT fill (sub_89F3DE ca_part2.c:70267-70274)
	if attr.drop_rate > 0 and drop_lut_filled < DROP_LUT_SIZE:
		var end_slot: int = mini(drop_lut_filled + attr.drop_rate, DROP_LUT_SIZE)
		var byte_id: int = attr.item_id & 0xFF
		for slot_i in range(drop_lut_filled, end_slot):
			drop_lut[slot_i] = byte_id
		drop_lut_filled = end_slot


func _index_ship(ship: ShipAttr) -> void:
	ships.append(ship)
	ship_by_id[ship.ship_id] = ship


# @c_ref: sub_89F3DE (ca_part2.c:70151-70343) — CItemResourceMan::Load binary parser for fx/Attr/ItemAttr
func load_binary(data: PackedByteArray, source_label: String = "binary") -> Dictionary:
	_reset_tables()
	var size: int = data.size()
	if size < 12:
		return {"ships": 0, "items": 0}

	header_values = [
		_s32(_u32_le(data, 0)),
		_s32(_u32_le(data, 4)),
	]
	var ship_count: int = _s32(_u32_le(data, 8))
	if ship_count < 0 or ship_count > MAX_SHIPS:
		return {"ships": 0, "items": 0}

	var offset: int = 12
	for s_idx in range(ship_count):
		if offset + 8 > size:
			break
		var sid: int = _s32(_u32_le(data, offset))
		var name_len: int = _s32(_u32_le(data, offset + 4))
		offset += 8
		if name_len <= 0 or name_len >= MAX_STR_LEN or offset + name_len + 32 > size:
			break
		var tpl_name: String = _decode_c_string(data.slice(offset, offset + name_len))
		offset += name_len
		var vals: Array[int] = []
		for _vi in range(8):
			vals.append(_s32(_u32_le(data, offset)))
			offset += 4
		var ship := ShipAttr.new(sid)
		ship.index = s_idx
		ship.template_name = tpl_name
		ship.set_values(vals)
		_index_ship(ship)

	var item_idx: int = 0
	while offset + 4 <= size and item_idx < MAX_ITEMS:
		var code_len: int = _s32(_u32_le(data, offset))
		offset += 4
		if code_len <= 0 or code_len >= MAX_STR_LEN or offset + code_len + 4 > size:
			break
		var code_str: String = _decode_c_string(data.slice(offset, offset + code_len))
		offset += code_len

		var name_len: int = _s32(_u32_le(data, offset))
		offset += 4
		if name_len <= 0 or name_len >= MAX_STR_LEN or offset + name_len + 32 > size:
			break
		var tpl_str: String = _decode_c_string(data.slice(offset, offset + name_len))
		offset += name_len

		var vals: Array[int] = []
		for _vi in range(8):
			vals.append(_s32(_u32_le(data, offset)))
			offset += 4

		var attr := ItemAttr.new(item_idx)
		attr.code = code_str
		attr.template_name = tpl_str
		attr.set_values(vals)
		_index_item(attr)
		item_idx += 1
		if drop_lut_filled >= DROP_LUT_SIZE:
			break

	is_loaded = (not items.is_empty() or not ships.is_empty())
	loaded_source = source_label
	return {"ships": ships.size(), "items": items.size()}


# @c_ref: sub_89F3DE — loads decoded JSON representation of fx/Attr/ItemAttr preserving all values[0..7]
func load_json_dict(parsed: Dictionary, source_label: String = "json") -> Dictionary:
	_reset_tables()
	var hdr: Variant = parsed.get("header", null)
	if hdr is Array and (hdr as Array).size() >= 2:
		header_values = [int((hdr as Array)[0]), int((hdr as Array)[1])]

	var raw_ships: Variant = parsed.get("ships", [])
	if raw_ships is Array:
		var s_idx: int = 0
		for entry in (raw_ships as Array):
			if not (entry is Dictionary):
				continue
			var d: Dictionary = entry as Dictionary
			var sid: int = int(d.get("ship_id", d.get("id", -1)))
			if sid <= 0:
				continue
			var vals_v: Variant = d.get("values", [])
			var vals: Array = vals_v as Array if (vals_v is Array) else []
			var ship := ShipAttr.new(sid)
			ship.index = s_idx
			ship.template_name = str(d.get("name", d.get("template", ""))).strip_edges()
			ship.set_values(vals)
			_index_ship(ship)
			s_idx += 1

	var raw_items: Variant = parsed.get("items", [])
	if raw_items is Array:
		var idx_counter: int = 0
		for entry in (raw_items as Array):
			if not (entry is Dictionary):
				continue
			var d: Dictionary = entry as Dictionary
			var item_id: int = int(d.get("id", idx_counter))
			var vals_v: Variant = d.get("values", [])
			var vals: Array = vals_v as Array if (vals_v is Array) else []
			if vals.size() < 3:
				idx_counter += 1
				continue
			var attr := ItemAttr.new(item_id)
			attr.code = str(d.get("code", "")).strip_edges()
			attr.template_name = str(d.get("name", d.get("template", ""))).strip_edges()
			attr.set_values(vals)
			_index_item(attr)
			idx_counter += 1
	elif raw_items is Dictionary:
		for k in (raw_items as Dictionary).keys():
			var val: Variant = (raw_items as Dictionary)[k]
			if not (val is Dictionary):
				continue
			var d: Dictionary = val as Dictionary
			var item_id: int = int(str(k))
			var vals_v: Variant = d.get("values", [])
			var vals: Array = vals_v as Array if (vals_v is Array) else []
			if vals.size() < 3:
				continue
			var attr := ItemAttr.new(item_id)
			attr.code = str(d.get("code", "")).strip_edges()
			attr.template_name = str(d.get("name", d.get("template", ""))).strip_edges()
			attr.set_values(vals)
			_index_item(attr)

	is_loaded = (not items.is_empty() or not ships.is_empty())
	loaded_source = source_label
	return {"ships": ships.size(), "items": items.size()}


static func _resolve_assets_root(explicit_root: String = "") -> String:
	if not explicit_root.is_empty():
		return explicit_root
	var env_root: String = OS.get_environment("CA_ASSETS_ROOT")
	if not env_root.is_empty():
		return env_root
	if OS.has_feature("editor"):
		return ProjectSettings.globalize_path("res://Assets")
	var exe_assets: String = OS.get_executable_path().get_base_dir().path_join("Assets")
	if DirAccess.dir_exists_absolute(exe_assets):
		return exe_assets
	return ProjectSettings.globalize_path("res://Assets")


func _try_load_file(path: String) -> bool:
	if path.is_empty() or not FileAccess.file_exists(path):
		return false
	if path.to_lower().ends_with(".json"):
		var raw_txt: String = FileAccess.get_file_as_string(path)
		if raw_txt.is_empty():
			return false
		var parsed: Variant = JSON.parse_string(raw_txt)
		if parsed is Dictionary:
			var res: Dictionary = load_json_dict(parsed as Dictionary, path)
			return int(res.get("items", 0)) > 0 or int(res.get("ships", 0)) > 0
		return false
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	if bytes.size() < 12:
		return false
	# Distinguish JSON stored without extension vs raw binary CItemResourceMan payload
	var first_b: int = int(bytes[0])
	if first_b == 0x7B or first_b == 0x5B: # '{' or '['
		var txt: String = StageClearScriptParser._strip_nul_bytes(bytes).get_string_from_utf8()
		var parsed_txt: Variant = JSON.parse_string(txt)
		if parsed_txt is Dictionary:
			var jres: Dictionary = load_json_dict(parsed_txt as Dictionary, path)
			return int(jres.get("items", 0)) > 0 or int(jres.get("ships", 0)) > 0
	var bres: Dictionary = load_binary(bytes, path)
	return int(bres.get("items", 0)) > 0 or int(bres.get("ships", 0)) > 0


# Loads fx/Attr/ItemAttr from raw binary (Client/Assets) or decoded JSON (data/ or Assets/)
# Compatible with .gdignore via FileAccess (never calls ResourceLoader/load on Assets/).
func load_from_default_paths(assets_root: String = "", data_root: String = "res://data") -> bool:
	var a_root: String = _resolve_assets_root(assets_root)
	var candidates: Array[String] = [
		a_root.path_join("fx/Attr/ItemAttr/item_attr.json"),
		a_root.path_join("fx/Attr/ItemAttr/ItemAttr"),
		a_root.path_join("fx/Attr/ItemAttr/data.bin"),
		a_root.path_join("fx/Attr/ItemAttr"),
		data_root.path_join("item_attr.json"),
		"res://Assets/fx/Attr/ItemAttr/item_attr.json",
		"res://Assets/fx/Attr/ItemAttr",
	]
	for p: String in candidates:
		if _try_load_file(p):
			return true
	return false


# @orig_method: 0x0089EE86 CItemResourceMan::FindItemIdByName
func find_item_id_by_name(raw_name: String) -> int:
	var exact: String = raw_name.strip_edges().to_lower()
	if exact.is_empty():
		return -1
	if _code_exact_to_id.has(exact):
		return int(_code_exact_to_id[exact])
	var stripped: String = strip_item_prefix(raw_name).to_lower()
	if not stripped.is_empty() and _code_stripped_to_id.has(stripped):
		return int(_code_stripped_to_id[stripped])
	return -1


# @orig_method: 0x0089EF9B CItemResourceMan::GetShipAttr
func get_ship_attr(ship_id: int) -> ShipAttr:
	if ship_by_id.has(ship_id):
		return ship_by_id[ship_id] as ShipAttr
	return null


func get_item_attr(item_id: int) -> ItemAttr:
	if item_id >= 0 and item_id < items.size() and items[item_id].item_id == item_id:
		return items[item_id]
	for it: ItemAttr in items:
		if it.item_id == item_id:
			return it
	return null


# @orig_method: 0x0089F7AB CItemResourceMan::GetItemTemplate
func get_item_template(item_id: int) -> String:
	var attr: ItemAttr = get_item_attr(item_id)
	return attr.template_name if attr != null else ""


# @orig_method: 0x0089F755 CItemResourceMan::GetItemTemplateByName
func get_item_template_by_name(raw_name: String) -> String:
	var idx: int = find_item_id_by_name(raw_name)
	if idx < 0:
		return ""
	return get_item_template(idx)


# @c_ref: sub_89B521 / sub_89F3DE — 32768-slot base drop LUT
func roll_drop_item_id(rand_slot: int) -> int:
	if drop_lut.size() < DROP_LUT_SIZE:
		return -1
	var v: int = int(drop_lut[rand_slot & (DROP_LUT_SIZE - 1)])
	return -1 if v == 255 else v


func get_base_drop_weights() -> Dictionary:
	var out: Dictionary = {}
	for it: ItemAttr in items:
		if it.drop_rate > 0:
			out[it.item_id] = it.drop_rate
	return out


func get_item_count() -> int:
	return items.size() if not items.is_empty() else super.get_item_count()


func get_drop_weight(item_id: int) -> int:
	var attr: ItemAttr = get_item_attr(item_id)
	if attr != null:
		return attr.drop_rate
	return super.get_drop_weight(item_id)


func bind_resource(item_id: int, sprite_key: String, icon_key: String = "") -> void:
	resources_by_item[item_id] = {"sprite": sprite_key, "icon": icon_key}


func get_resource(item_id: int) -> Dictionary:
	return resources_by_item.get(item_id, {})
