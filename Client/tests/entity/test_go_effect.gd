# @orig_class: CGOEffect
class_name TestGOEffect
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_init_guards_and_tracking()
	_test_persist_on_end_and_y_sort()
	return _failures


func _make_states(delay: int = 2) -> Array:
	return [{"frames": [{"delay": delay}]}]


func _test_init_guards_and_tracking() -> void:
	var owner := GameObject.new()
	owner.set_pos(80, 120)
	owner.set_valid(true)

	var fx := GOEffect.new(owner, "Effect/Test", false)
	_expect_eq(fx is GameObject, true, "ctor.extends_game_object")
	_expect_eq(fx.init_effect(null, "", _make_states(2)), true, "init.ok")
	_expect_eq(fx.get_pos(), Vector2i(80, 120), "init.snaps_to_owner")
	_expect_eq(fx.is_valid, true, "init.valid_true")

	owner.set_pos(120, 120)
	_expect_eq(fx.step_anim(), 5, "step.tick1_ret_5")
	_expect_eq(fx.get_pos(), Vector2i(120, 120), "step.tracks_owner")
	_expect_eq(fx.is_valid, true, "step.still_valid")
	_expect_eq(fx.get_screen_draw_pos(-10, 5), Vector2i(110, 125), "draw.screen_pos")

	_expect_eq(fx.step_anim(), 2, "step.tick2_end_ret_2")
	_expect_eq(fx.is_valid, false, "step.one_shot_invalidated")

	# Guard: invalid owner or empty template
	var bad_owner := GameObject.new()
	bad_owner.set_valid(false)
	var fx_bad := GOEffect.new(bad_owner, "Effect/Test", false)
	fx_bad.set_valid(true)
	_expect_eq(fx_bad.init_effect(null, "", _make_states(1)), false, "init.invalid_owner_false")
	_expect_eq(fx_bad.is_valid, false, "init.invalid_owner_valid_false")


func _test_persist_on_end_and_y_sort() -> void:
	var owner := GameObject.new()
	owner.set_pos(40, 80)
	owner.set_valid(true)

	var fx := GOEffect.new(owner, "Effect/Loop", true)
	fx.init_effect(owner, "", _make_states(1))
	owner.set_pos(60, 90)
	_expect_eq(fx.step_anim(), 2, "persist.end_ret_2")
	_expect_eq(fx.is_valid, true, "persist.stays_valid")
	_expect_eq(fx.get_pos(), Vector2i(60, 90), "persist.tracks_owner")

	# CGameObject+0x64 draw_z_bias Y-sort (0x0071FAFF)
	fx.set_draw_z_bias(0x64)
	_expect_eq(fx.get_draw_z_bias(), 100, "z_bias.get")
	_expect_eq(fx.get_y_sort_key(), 190, "z_bias.y_sort_key")
