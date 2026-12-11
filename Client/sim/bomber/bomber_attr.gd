# @orig_class: CBomberAttr
# @status: done
class_name BomberAttr
extends RefCounted

const MAX_CHAR_SLOTS: int = 43
const MAX_WATER_LEN_CAP: int = 10
const CATEGORY_COUNT_SIZE: int = 7
const CATEGORY_START_SIZE: int = 4
const MODE_TABLE_COUNT: int = 5
const DEFAULT_TIER_THRESHOLDS: Array[int] = [100, 1000, 5000, 7000]

var category_counts: Array[int] = []
var category_starts: Array[int] = []
var char_attrs: Array[Dictionary] = []
var extra_pair_tables: Array = []
var mode_tables: Array = []
var tier_thresholds: Array[int] = [100, 1000, 5000, 7000]
var upgrade_data: Array = []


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


# @orig_method: 0x00971B9A CBomberAttr::CBomberAttr
func _init() -> void:
	category_counts.resize(CATEGORY_COUNT_SIZE)
	category_counts.fill(0)
	category_starts.resize(CATEGORY_START_SIZE)
	category_starts.fill(-1)
	init_slot_table()
	init_extra_tables()
	init_mode_tables()
	init_upgrade_table()


# @orig_method: 0x009710C1 CBomberAttr::InitSlotTable
func init_slot_table() -> void:
	char_attrs.clear()
	for _i in range(MAX_CHAR_SLOTS):
		char_attrs.append({
			"prepare_path": "",
			"display_path": "",
			"portrait_path": "",
			"emotion_path": "",
			"category": 0,
			"base_bomb_count": 0,
			"max_bomb_count": 0,
			"base_water_len": 0,
			"max_water_len": 0,
			"base_speed": 0,
			"max_speed": 0,
			"extra_fields": [0, 0, 0],
			"loaded": false,
		})


# @orig_method: 0x0097111F CBomberAttr::InitExtraTables
func init_extra_tables() -> void:
	extra_pair_tables.clear()
	for _t in range(2):
		var table: Array = []
		for _i in range(MAX_CHAR_SLOTS):
			table.append({})
		extra_pair_tables.append(table)


# @orig_method: 0x0097CA23 CBomberAttr::InitStatEntry
static func make_stat_entry(slot_idx: int = 0, min_val: int = 0, max_val: int = 0, cap: int = 0) -> Dictionary:
	return {
		"slot_idx": _s32(slot_idx),
		"min_val": _s32(min_val),
		"max_val": _s32(max_val),
		"cap": _s32(cap),
	}


# @orig_method: 0x0097CD2A CBomberAttr::InitModeTables
func init_mode_tables() -> void:
	tier_thresholds = DEFAULT_TIER_THRESHOLDS.duplicate()
	mode_tables.clear()
	for _m in range(MODE_TABLE_COUNT):
		mode_tables.append([])


# @orig_method: 0x0096EEFB CBomberAttr::InitUpgradeTable
func init_upgrade_table() -> void:
	upgrade_data.clear()
	for _i in range(20):
		upgrade_data.append({})


func _reset_load_state() -> void:
	category_counts.fill(0)
	category_starts.fill(-1)
	init_slot_table()
	init_extra_tables()


func _apply_record(raw_name: String, vals: Array) -> bool:
	if vals.size() < 11:
		return false
	var char_id: int = _s32(int(vals[0]))
	if char_id < 0 or char_id >= MAX_CHAR_SLOTS:
		return false

	var short_name: String = raw_name
	var slash_pos: int = raw_name.find("/")
	if slash_pos >= 0:
		short_name = raw_name.substr(slash_pos + 1)

	var cat: int = _s32(int(vals[1]))
	var base_bomb: int = _s32(int(vals[2]))
	var max_bomb: int = _s32(int(vals[3]))
	var base_water: int = _s32(int(vals[4]))
	var max_water: int = mini(_s32(int(vals[5])), MAX_WATER_LEN_CAP)
	var base_speed: int = _s32(int(vals[6]))
	var max_speed: int = _s32(int(vals[7]))
	var extra0: int = _s32(int(vals[8]))
	var extra1: int = _s32(int(vals[9]))
	var extra2: int = _s32(int(vals[10]))

	char_attrs[char_id] = {
		"prepare_path": "Prepare/" + short_name,
		"display_path": raw_name + "_Display",
		"portrait_path": raw_name + "_Portrait",
		"emotion_path": raw_name + "_Emotion",
		"category": cat,
		"base_bomb_count": base_bomb,
		"max_bomb_count": max_bomb,
		"base_water_len": base_water,
		"max_water_len": max_water,
		"base_speed": base_speed,
		"max_speed": max_speed,
		"extra_fields": [extra0, extra1, extra2],
		"loaded": true,
	}

	match cat:
		1:
			if category_starts[0] < 0:
				category_starts[0] = category_counts[1] + 16
			category_counts[1] += 1
		2:
			if category_starts[1] < 0:
				category_starts[1] = 10
			category_counts[2] += 1
		3:
			if category_starts[2] < 0:
				category_starts[2] = 20
			category_counts[3] += 1
		4:
			category_counts[4] += 1
		5:
			if category_starts[3] < 0:
				category_starts[3] = 8
			category_counts[5] += 1
		6:
			category_counts[6] += 1
	category_counts[0] += 1
	return true


# @orig_method: 0x0097124A CBomberAttr::Load
func load_records(records: Array) -> int:
	_reset_load_state()
	var count: int = 0
	for rec in records:
		if not (rec is Dictionary):
			continue
		var d: Dictionary = rec as Dictionary
		var rname: String = str(d.get("name", ""))
		var vals: Variant = d.get("values", null)
		if vals is Array:
			if _apply_record(rname, vals as Array):
				count += 1
		else:
			var packed_vals: Array = [
				int(d.get("char_id", -1)),
				int(d.get("category", 0)),
				int(d.get("base_bomb_count", 0)),
				int(d.get("max_bomb_count", 0)),
				int(d.get("base_water_len", 0)),
				int(d.get("max_water_len", 0)),
				int(d.get("base_speed", 0)),
				int(d.get("max_speed", 0)),
				int(d.get("extra0", 0)),
				int(d.get("extra1", 0)),
				int(d.get("extra2", 0)),
			]
			if _apply_record(rname, packed_vals):
				count += 1
	return count


func load_binary(data: PackedByteArray) -> int:
	_reset_load_state()
	var offset: int = 0
	var count: int = 0
	var size: int = data.size()
	while offset + 4 <= size:
		var name_len: int = _u32_le(data, offset)
		offset += 4
		if name_len < 1 or name_len > 53 or offset + name_len + 44 > size:
			break
		var rname: String = data.slice(offset, offset + name_len).get_string_from_ascii()
		offset += name_len
		var vals: Array = []
		for _i in range(11):
			vals.append(_s32(_u32_le(data, offset)))
			offset += 4
		if _apply_record(rname, vals):
			count += 1
	return count


func get_char_attr(char_id: int) -> Dictionary:
	if char_id < 0 or char_id >= MAX_CHAR_SLOTS:
		return {}
	return char_attrs[char_id]
