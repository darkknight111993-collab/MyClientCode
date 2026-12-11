# @orig_class: CGOTileBoxMovable
class_name TestGOTileBoxMovable
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_and_target_pixel()
	return _failures


func _test_ctor_and_target_pixel() -> void:
	var m := GOTileBoxMovable.new()
	_expect_eq(m is GOTileBox, true, "ctor.inherits_box")
	_expect_eq(m.box_movability, MapEnums.EBoxMovability.BOX_MOVABLE, "ctor.movability")
	_expect_eq(m.box_id, -1, "ctor.box_id")
	_expect_eq(m.target_row, -1, "ctor.target_row")
	_expect_eq(m.target_col, -1, "ctor.target_col")
	_expect_eq(m.is_turn_box, false, "ctor.is_turn_box")

	m.target_row = 2
	m.target_col = 4
	_expect_eq(m.get_target_pixel_pos(), Vector2i(160, 119), "target_pixel_pos")
