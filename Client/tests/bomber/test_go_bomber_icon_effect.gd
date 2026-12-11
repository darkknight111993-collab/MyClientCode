# @orig_class: CGOBomberIconEffect
class_name TestGOBomberIconEffect
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_init_and_draw_pos()
	return _failures


func _test_ctor_init_and_draw_pos() -> void:
	var owner := GameObject.new()
	owner.set_valid(true)
	owner.set_pos(100, 200)
	owner.sync_last_update_pos()

	var ie := GOBomberIconEffect.new(owner, "Game/Icon_BigReward")
	_expect_eq(ie is GameObject, true, "ctor.extends_game_object")
	_expect_eq(ie.icon_path, "Game/Icon_BigReward", "ctor.icon_path")
	_expect_eq(ie.owner == owner, true, "ctor.owner")
	_expect_eq(ie.icon_loaded, false, "ctor.icon_loaded_false")

	_expect_eq(ie.init_icon(false), false, "init.unresolved_false")
	_expect_eq(ie.is_valid, false, "init.unresolved_invalid")

	_expect_eq(ie.init_icon(true), true, "init.resolved_true")
	_expect_eq(ie.icon_loaded, true, "init.icon_loaded_true")
	_expect_eq(ie.is_valid, true, "init.valid_true")

	var d: Dictionary = ie.get_icon_draw_pos(0, 12, -8)
	_expect_eq(d.get("visible", false), true, "draw.visible_true")
	_expect_eq(d.get("x", 0), 112, "draw.x_112")
	_expect_eq(d.get("y", 0), 192, "draw.y_192")
	_expect_eq(d.get("icon_path", ""), "Game/Icon_BigReward", "draw.icon_path")

	owner.set_valid(false)
	var d_off: Dictionary = ie.get_icon_draw_pos(0, 12, -8)
	_expect_eq(d_off.get("visible", true), false, "draw.hidden_when_owner_invalid")
