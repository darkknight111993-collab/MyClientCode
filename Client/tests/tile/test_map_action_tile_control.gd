# @orig_class: CMapActionTileControl
class_name TestMapActionTileControl
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_defaults()
	_test_parse_attributes()
	_test_execute_and_update()
	return _failures


func _test_ctor_defaults() -> void:
	var a := MapActionTileControl.new()
	_expect_eq(a is MapAction, true, "ctor.inherits_map_action")
	_expect_eq(a.tile_type, -1, "ctor.tile_type")
	_expect_eq(a.col, -1, "ctor.col")
	_expect_eq(a.row, -1, "ctor.row")
	_expect_eq(a.target_state, -1, "ctor.target_state")
	_expect_eq(a.repeat, 0, "ctor.repeat")


func _test_parse_attributes() -> void:
	var a := MapActionTileControl.new()
	var grid := TileGrid.new(17, 13)
	var ok: bool = a.parse_attributes(
		{"tiletype": "static", "col": "5", "row": "3", "state": "2", "repeat": "1"},
		grid
	)
	_expect_eq(ok, true, "parse.static_ok")
	_expect_eq(a.tile_type, 1, "parse.tile_type_1")
	_expect_eq(a.col, 5, "parse.col_5")
	_expect_eq(a.row, 3, "parse.row_3")
	_expect_eq(a.target_state, 2, "parse.state_2")
	_expect_eq(a.repeat, 1, "parse.repeat_1")
	_expect_eq(a.map_cols, 17, "parse.bound_grid_cols")

	var a2 := MapActionTileControl.new()
	var ok_other: bool = a2.parse_attributes({"tiletype": "other", "col": "1", "row": "2", "state": "0"})
	_expect_eq(ok_other, false, "parse_other.returns_false")
	_expect_eq(a2.tile_type, -1, "parse_other.tile_type_neg1")
	_expect_eq(a2.repeat, 0, "parse_other.repeat_default_0")

	var a3 := MapActionTileControl.new()
	_expect_eq(a3.parse_attributes({"tiletype": "static", "col": "1", "row": "2"}), false, "parse_missing_state.false")
	_expect_eq(a3.parse_attributes({"col": "1", "row": "2", "state": "0"}), false, "parse_missing_tiletype.false")


func _test_execute_and_update() -> void:
	var a := MapActionTileControl.new()
	a.parse_attributes({"tiletype": "static", "col": "5", "row": "3", "state": "2", "repeat": "1"})

	var pkt: Variant = a.execute(42, true)
	_expect_eq(pkt is Dictionary, true, "exec.host_returns_dict")
	var d: Dictionary = pkt as Dictionary
	_expect_eq(d.get("opcode", -1), 125, "exec.opcode_125")
	_expect_eq(d.get("subcode", -1), 36, "exec.subcode_36")
	_expect_eq(d.get("npc_id", -1), 42, "exec.npc_id_42")
	_expect_eq(d.get("tile_type", -1), 1, "exec.tile_type_1")
	_expect_eq(d.get("col", -1), 5, "exec.col_5")
	_expect_eq(d.get("row", -1), 3, "exec.row_3")
	_expect_eq(d.get("target_state", -1), 2, "exec.target_state_2")
	_expect_eq(d.get("repeat", -1), 1, "exec.repeat_1")
	_expect_eq(a.emitted_packets.size(), 1, "exec.appends_packet")

	_expect_eq(a.execute(42, false), null, "exec.non_host_null")
	_expect_eq(a.execute(-1, true), null, "exec.invalid_npc_null")
	_expect_eq(a.emitted_packets.size(), 1, "exec.no_extra_packets")
	_expect_eq(a.update(), 0, "update.returns_0")
