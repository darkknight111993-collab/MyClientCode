# @orig_class: CGOCharacter
class_name TestGOCharacter
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_passthrough_inheritance()
	return _failures


func _test_passthrough_inheritance() -> void:
	var c := GOCharacter.new()
	_expect_eq(c is GOBomberBase, true, "ctor.extends_go_bomber_base")
	_expect_eq(c is GameObject, true, "ctor.extends_game_object")
	_expect_eq(c.avatar_layer_ids.size(), 13, "ctor.inherits_13_layers")
	c.set_pos(80, 159)
	_expect_eq(c.is_aligned_to_move_axis(0), true, "inherits.aligned_horiz")
	_expect_eq(c.is_aligned_to_move_axis(1), true, "inherits.aligned_vert")
