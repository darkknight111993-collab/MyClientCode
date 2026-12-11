# @orig_class: CGOTileDecorator
class_name TestGOTileDecorator
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_with_name()
	_test_ctor_empty_name()
	_test_clone_decorator()
	return _failures


func _test_ctor_with_name() -> void:
	var d := GOTileDecorator.new("Tile00_Deco/Bush01", 1, 2, 3, 4)
	_expect_eq(d.deco_param_c, 1, "ctor.param_c")
	_expect_eq(d.deco_param_d, 2, "ctor.param_d")
	_expect_eq(d.deco_param_a, 3, "ctor.param_a")
	_expect_eq(d.deco_param_b, 4, "ctor.param_b")
	_expect_eq(d.deco_name, "Tile00_Deco/Bush01", "ctor.deco_name")
	_expect_eq(d.template_name, "Tile00_Deco/Bush01", "ctor.template_name")
	_expect_eq(d.has_template(), true, "ctor.has_template")


func _test_ctor_empty_name() -> void:
	var d := GOTileDecorator.new("", 10, 20, 30, 40)
	_expect_eq(d.has_template(), false, "empty.has_template_false")
	_expect_eq(d.deco_name, "", "empty.deco_name")
	_expect_eq(d.deco_param_a, 30, "empty.param_a")
	_expect_eq(d.deco_param_b, 40, "empty.param_b")
	_expect_eq(d.deco_param_c, 10, "empty.param_c")
	_expect_eq(d.deco_param_d, 20, "empty.param_d")


func _test_clone_decorator() -> void:
	var states: Array = [{"frames": [{"delay": 2}]}]
	var d := GOTileDecorator.new("Tile00_Deco/Bush01", 1, 2, 3, 4, states)
	d.set_pos(160, 239)
	d.set_valid(true)
	d.set_state(0)
	var d2: GOTileDecorator = d.clone_decorator()
	_expect_eq(d2.pos_x, 160, "clone.pos_x")
	_expect_eq(d2.pos_y, 239, "clone.pos_y")
	_expect_eq(d2.is_valid, true, "clone.is_valid")
	_expect_eq(d2.deco_param_a, 3, "clone.param_a")
	_expect_eq(d2.deco_param_b, 4, "clone.param_b")
	_expect_eq(d2.deco_param_c, 1, "clone.param_c")
	_expect_eq(d2.deco_param_d, 2, "clone.param_d")
	_expect_eq(d2.deco_name, "Tile00_Deco/Bush01", "clone.deco_name")
	_expect_eq(d2.template_name, "Tile00_Deco/Bush01", "clone.template_name")
	_expect_eq(d2.has_template(), true, "clone.has_template")
