# @orig_class: CBomberExternalContextFC
class_name TestBomberExternalContextFC
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_slot_delegation_and_bounds()
	return _failures


class _MockGameInfo extends RefCounted:
	func get_player_slot(player_idx: int) -> Dictionary:
		if player_idx == 1:
			return {"char_code": 7, "name": "Dao", "slot_520": 99}
		return {}


func _test_slot_delegation_and_bounds() -> void:
	var fc := BomberExternalContextFC.new([
		{
			"equip_a": [10, 11],
			"equip_b": [20, 21],
			"char_code": 2,
			"user_ptr": 12345,
			"slot_112": 1,
			"slot_496": 4,
			"slot_508": 5,
			"slot_520": 6,
			"name": "Bazzi",
		},
	])
	_expect_eq(fc is IBomberExternalContext, true, "ctor.extends_iface")
	_expect_eq(fc.get_equip_slot_a(0, 0), 10, "fc.equip_a0")
	_expect_eq(fc.get_equip_slot_a(0, 1), 11, "fc.equip_a1")
	_expect_eq(fc.get_equip_slot_a(0, 9), 0, "fc.equip_a_oob")
	_expect_eq(fc.get_equip_slot_b(0, 1), 21, "fc.equip_b1")
	_expect_eq(fc.get_char_code(0), 2, "fc.char_code")
	_expect_eq(fc.get_user_ptr(0), 12345, "fc.user_ptr")
	_expect_eq(fc.get_slot_field_112(0), 1, "fc.slot_112")
	_expect_eq(fc.get_slot_field_496(0), 4, "fc.slot_496")
	_expect_eq(fc.get_slot_field_508(0), 5, "fc.slot_508")
	_expect_eq(fc.get_slot_field_520(0), 6, "fc.slot_520")
	_expect_eq(fc.get_player_name(0), "Bazzi", "fc.player_name")

	# Out-of-bounds / negative
	_expect_eq(fc.get_char_code(5), 0, "fc.oob_char_code")
	_expect_eq(fc.get_char_code(-1), 0, "fc.neg_char_code")
	_expect_eq(fc.get_player_name(5), "", "fc.oob_name")

	# Object provider
	var fc_obj := BomberExternalContextFC.new(_MockGameInfo.new())
	_expect_eq(fc_obj.get_char_code(1), 7, "obj.char_code")
	_expect_eq(fc_obj.get_player_name(1), "Dao", "obj.name")
	_expect_eq(fc_obj.get_slot_field_520(1), 99, "obj.slot_520")

	# Null safety
	var fc_null := BomberExternalContextFC.new(null)
	_expect_eq(fc_null.get_char_code(0), 0, "null.safe")
