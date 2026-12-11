# @orig_class: CGOMonsterStopEffect
class_name TestGOMonsterStopEffect
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_init_placement_and_guards()
	_test_step_tracking_and_completion()
	return _failures


func _make_states(delay: int = 2) -> Array:
	return [{"frames": [{"delay": delay}]}]


func _test_init_placement_and_guards() -> void:
	var target := GameObject.new()
	target.set_pos(100, 120)
	target.set_valid(true)

	var fx := GOMonsterStopEffect.new(target)
	fx.anim_index = 5
	fx.anim_counter = 9
	_expect_eq(fx is GOMonster, true, "ctor.extends_go_monster")
	_expect_eq(fx is GameObject, true, "ctor.extends_game_object")
	_expect_eq(fx.init_stop_effect(null, _make_states(2)), true, "init.ok")
	_expect_eq(fx.template_name, "Item/MonsterStopEffect", "init.tpl")
	_expect_eq(fx.get_pos(), Vector2i(120, 160), "init.pos_plus_20_40")
	_expect_eq(fx.state, 0, "init.state_0")
	_expect_eq(fx.anim_index, 0, "init.resets_anim_index")
	_expect_eq(fx.anim_counter, 0, "init.resets_anim_counter")
	_expect_eq(fx.is_valid, true, "init.valid_true")
	_expect_eq(fx.get_screen_draw_pos(10, -5), Vector2i(130, 155), "draw.screen_pos")

	var fx_null := GOMonsterStopEffect.new(null)
	fx_null.set_valid(true)
	_expect_eq(fx_null.init_stop_effect(null, _make_states(2)), false, "init.null_target_false")
	_expect_eq(fx_null.is_valid, false, "init.null_target_invalid")


func _test_step_tracking_and_completion() -> void:
	var target := GameObject.new()
	target.set_pos(100, 120)
	target.set_valid(true)

	var fx := GOMonsterStopEffect.new(target)
	fx.init_stop_effect(target, _make_states(2))

	target.set_pos(160, 200)
	_expect_eq(fx.step_anim(), 5, "step.wait_ret_5")
	_expect_eq(fx.get_pos(), Vector2i(160, 200), "step.tracks_valid_target")
	_expect_eq(fx.is_valid, true, "step.still_valid")

	target.set_valid(false)
	target.set_pos(999, 999)
	_expect_eq(fx.step_anim(), 2, "step.end_ret_2")
	_expect_eq(fx.is_valid, false, "step.invalid_on_end")
	_expect_eq(fx.get_pos(), Vector2i(160, 200), "step.ignores_invalid_target")
