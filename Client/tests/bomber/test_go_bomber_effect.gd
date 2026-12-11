# @orig_class: CGOBomberEffect
class_name TestGOBomberEffect
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_init_tracking_and_lifetime()
	return _failures


func _make_states(delay: int = 2) -> Array:
	return [{"frames": [{"delay": delay}]}]


func _test_init_tracking_and_lifetime() -> void:
	var owner := GameObject.new()
	owner.set_pos(40, 80)
	owner.set_valid(true)

	# Null owner guard
	var fx_null := GOBomberEffect.new(null, "Effect/Hit", false)
	fx_null.set_valid(true)
	_expect_eq(fx_null.init_bomber_effect(null, "", _make_states(1)), false, "init.null_owner_false")
	_expect_eq(fx_null.is_valid, false, "init.null_owner_invalid")

	# One-shot mode (persist_on_end = false)
	var fx := GOBomberEffect.new(owner, "Effect/Hit", false)
	_expect_eq(fx is GameObject, true, "ctor.extends_game_object")
	_expect_eq(fx.init_bomber_effect(null, "", _make_states(2)), true, "init.ok")
	_expect_eq(fx.get_pos(), Vector2i(40, 80), "init.snaps_40_80")
	_expect_eq(fx.is_valid, true, "init.valid_true")

	owner.set_pos(80, 120)
	_expect_eq(fx.step_anim(), 5, "step.tick1_ret_5")
	_expect_eq(fx.get_pos(), Vector2i(80, 120), "step.tracks_owner")
	_expect_eq(fx.get_screen_draw_pos(10, -5), Vector2i(90, 115), "draw.screen_pos")

	_expect_eq(fx.step_anim(), 2, "step.tick2_end_ret_2")
	_expect_eq(fx.is_valid, false, "step.one_shot_invalidated")

	# Looping mode (persist_on_end = true)
	var fx_loop := GOBomberEffect.new(owner, "Effect/Aura", true)
	fx_loop.init_bomber_effect(owner, "", _make_states(1))
	owner.set_pos(120, 160)
	_expect_eq(fx_loop.step_anim(), 2, "loop.end_ret_2")
	_expect_eq(fx_loop.is_valid, true, "loop.stays_valid")
	_expect_eq(fx_loop.get_pos(), Vector2i(120, 160), "loop.tracks_owner")
