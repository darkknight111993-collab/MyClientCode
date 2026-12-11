# @orig_class: CBomberAttr
class_name TestBomberAttr
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_defaults()
	_test_load_records_and_water_clamp()
	_test_load_binary_le_parsing()
	return _failures


func _test_ctor_defaults() -> void:
	var attr := BomberAttr.new()
	_expect_eq(attr.char_attrs.size(), 43, "ctor.char_attrs_43")
	_expect_eq(attr.extra_pair_tables.size(), 2, "ctor.extra_pair_tables_2")
	_expect_eq(attr.extra_pair_tables[0].size(), 43, "ctor.extra_pair_table_43")
	_expect_eq(attr.mode_tables.size(), 5, "ctor.mode_tables_5")
	_expect_eq(attr.tier_thresholds, [100, 1000, 5000, 7000], "ctor.tier_thresholds")
	_expect_eq(attr.upgrade_data.size(), 20, "ctor.upgrade_data_20")
	_expect_eq(attr.get_char_attr(-1).is_empty(), true, "attr.oob_neg")
	_expect_eq(attr.get_char_attr(43).is_empty(), true, "attr.oob_43")

	var se := BomberAttr.make_stat_entry(2, 1, 8, 32)
	_expect_eq(se.get("slot_idx", -1), 2, "stat_entry.slot")
	_expect_eq(se.get("cap", -1), 32, "stat_entry.cap")


func _test_load_records_and_water_clamp() -> void:
	var attr := BomberAttr.new()
	var loaded_cnt: int = attr.load_records([
		{
			"name": "Char/C00",
			"values": [0, 1, 1, 6, 1, 15, 5, 9, 10, 20, 30],
		},
		{
			"name": "Char/Bazzi",
			"values": [1, 2, 1, 7, 1, 8, 6, 8, 0, 0, 0],
		},
		{
			"name": "Char/Cat3",
			"values": [2, 3, 1, 5, 1, 5, 4, 7, 0, 0, 0],
		},
		{
			"name": "Char/Cat5",
			"values": [3, 5, 1, 5, 1, 5, 4, 7, 0, 0, 0],
		},
		{
			"name": "Char/Invalid",
			"values": [99, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0],
		},
	])
	_expect_eq(loaded_cnt, 4, "load.count_4")

	var c0: Dictionary = attr.get_char_attr(0)
	_expect_eq(c0.get("loaded", false), true, "c0.loaded")
	_expect_eq(c0.get("prepare_path", ""), "Prepare/C00", "c0.prepare_path")
	_expect_eq(c0.get("display_path", ""), "Char/C00_Display", "c0.display_path")
	_expect_eq(c0.get("portrait_path", ""), "Char/C00_Portrait", "c0.portrait_path")
	_expect_eq(c0.get("emotion_path", ""), "Char/C00_Emotion", "c0.emotion_path")
	_expect_eq(c0.get("max_water_len", 0), 10, "c0.max_water_clamped_10")
	_expect_eq(c0.get("extra_fields", []), [10, 20, 30], "c0.extra_fields")

	_expect_eq(attr.category_counts[0], 4, "cat.total_records_4")
	_expect_eq(attr.category_counts[1], 1, "cat.cat1_count_1")
	_expect_eq(attr.category_starts[0], 16, "cat1.start_16")
	_expect_eq(attr.category_starts[1], 10, "cat2.start_10")
	_expect_eq(attr.category_starts[2], 20, "cat3.start_20")
	_expect_eq(attr.category_starts[3], 8, "cat5.start_8")


func _append_u32_le(buf: PackedByteArray, v: int) -> void:
	buf.append(v & 0xFF)
	buf.append((v >> 8) & 0xFF)
	buf.append((v >> 16) & 0xFF)
	buf.append((v >> 24) & 0xFF)


func _test_load_binary_le_parsing() -> void:
	var attr := BomberAttr.new()
	var buf := PackedByteArray()
	var cname := "Char/Dao".to_ascii_buffer()
	_append_u32_le(buf, cname.size())
	buf.append_array(cname)
	for v in [4, 1, 2, 8, 2, 14, 5, 10, 1, 2, 3]:
		_append_u32_le(buf, v)

	_expect_eq(attr.load_binary(buf), 1, "bin.count_1")
	var c4: Dictionary = attr.get_char_attr(4)
	_expect_eq(c4.get("prepare_path", ""), "Prepare/Dao", "bin.prepare_path")
	_expect_eq(c4.get("display_path", ""), "Char/Dao_Display", "bin.display_path")
	_expect_eq(c4.get("max_water_len", 0), 10, "bin.max_water_clamped_10")
	_expect_eq(c4.get("base_bomb_count", 0), 2, "bin.base_bomb")
