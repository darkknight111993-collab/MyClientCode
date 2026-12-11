# @orig_class: CGOShipEffect
class_name TestGOShipEffect
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_and_inheritance()
	return _failures


func _test_ctor_and_inheritance() -> void:
	var se_default := GOShipEffect.new()
	_expect_eq(se_default is GameObject, true, "ctor.extends_game_object")
	_expect_eq(se_default.owner_ship, null, "ctor.default_null")

	var ship := GOShip.new()
	var se := GOShipEffect.new(ship)
	_expect_eq(se.owner_ship == ship, true, "ctor.owner_ship")
	se.set_pos(40, 100)
	se.set_draw_z_bias(0x64)
	_expect_eq(se.get_y_sort_key(), 200, "z_bias.y_sort_key")
