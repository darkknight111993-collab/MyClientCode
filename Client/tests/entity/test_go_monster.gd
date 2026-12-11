# @orig_class: CGOMonster
class_name TestGOMonster
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_base_defaults_and_y_sort()
	return _failures


func _test_base_defaults_and_y_sort() -> void:
	var m := GOMonster.new()
	_expect_eq(m is GameObject, true, "ctor.extends_game_object")
	_expect_eq(m.hp, 0, "ctor.hp")
	_expect_eq(m.max_hp, 0, "ctor.max_hp")
	_expect_eq(m.ai_state, 0, "ctor.ai_state")
	_expect_eq(m.move_speed, 0.0, "ctor.move_speed")

	# Y-sort depth bias CGameObject+0x64 (0x0058D464 / 0x0058D57D / 0x0071FAFF)
	m.set_pos(80, 120)
	m.set_draw_z_bias(10)
	_expect_eq(m.get_draw_z_bias(), 10, "y_sort.bias_10")
	_expect_eq(m.get_y_sort_key(), 130, "y_sort.key_130")

	m.set_draw_z_bias(0x64)
	_expect_eq(m.get_y_sort_key(), 220, "y_sort.bias_0x64")

	# 32-bit signed overflow boundary
	m.set_pos(0, 0x7FFFFFF0)
	m.set_draw_z_bias(0x20)
	_expect_eq(m.get_y_sort_key(), -2147483632, "y_sort.s32_wrap")
