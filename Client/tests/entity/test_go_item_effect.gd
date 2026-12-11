# @orig_class: CGOItemEffect
class_name TestGOItemEffect
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func _expect_approx(actual: float, expected: float, tol: float, label: String) -> void:
	if absf(actual - expected) > tol:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_and_init_switch()
	_test_rise_kinematics_and_end()
	_test_draw_offset_and_null_owner()
	return _failures


func _make_states(delay: int = 2) -> Array:
	return [
		{"frames": [{"delay": delay}, {"delay": delay}]},
		{"frames": [{"delay": delay}]},
	]


func _test_ctor_and_init_switch() -> void:
	var owner := GameObject.new()
	owner.set_pos(200, 300)
	owner.set_valid(true)

	var fx6 := GOItemEffect.new(owner, "Item/Icon01", 6)
	_expect_eq(fx6 is GameObject, true, "ctor.extends_game_object")
	_expect_eq(fx6.init_item_effect(owner, "Item/Icon01", 6, _make_states()), true, "init.kind6_ok")
	_expect_eq(fx6.template_name, "Item/BattleRewardEffect", "init.kind6_tpl")
	_expect_eq(fx6.state, 0, "init.kind6_state")
	_expect_eq(fx6.use_rect_draw, true, "init.kind6_rect")
	_expect_approx(fx6.draw_scale, 2.0 / 3.0, 0.0001, "init.kind6_scale_f32")
	_expect_eq(fx6.get_pos(), Vector2i(200, 290), "init.pos_offset_y_minus_10")
	_expect_eq(fx6.has_icon_sprite, true, "init.has_icon_sprite")

	var fx2 := GOItemEffect.new()
	_expect_eq(fx2.init_item_effect(owner, "", 2, _make_states()), true, "init.kind2_ok")
	_expect_eq(fx2.template_name, "Item/LiquidMedicine", "init.kind2_tpl")
	_expect_eq(fx2.state, 1, "init.kind2_state_1")
	_expect_eq(fx2.draw_scale, 1.0, "init.kind2_scale")
	_expect_eq(fx2.use_rect_draw, false, "init.kind2_rect_false")

	for kind in [0, 1, 3, 4, 5, 7, 8, 9]:
		var f := GOItemEffect.new()
		_expect_eq(f.init_item_effect(owner, "", kind, _make_states()), true, "init.kind_%d_ok" % kind)

	var fx_bad := GOItemEffect.new()
	fx_bad.set_valid(true)
	_expect_eq(fx_bad.init_item_effect(owner, "", 10, _make_states()), false, "init.kind10_invalid")
	_expect_eq(fx_bad.is_valid, false, "init.kind10_valid_false")

	var fx_no_owner := GOItemEffect.new(null, "", 0)
	fx_no_owner.set_valid(true)
	_expect_eq(fx_no_owner.init_item_effect(null, "", 0, _make_states()), false, "init.null_owner_false")
	_expect_eq(fx_no_owner.is_valid, false, "init.null_owner_valid_false")


func _test_rise_kinematics_and_end() -> void:
	var owner := GameObject.new()
	owner.set_pos(100, 200)
	owner.set_valid(true)

	# Long animation so we observe full rise phase 0 -> 1 -> clamp -20
	var long_frames: Array = []
	for _i in range(30):
		long_frames.append({"delay": 1})
	var fx := GOItemEffect.new()
	fx.init_item_effect(owner, "icon", 0, [{"frames": long_frames}])

	# Tick 1 (phase 0): rise_offset_y = 10, rise_step = 9, rise_phase = 0
	fx.step_anim()
	_expect_eq(fx.rise_offset_y, 10, "rise.tick1_y")
	_expect_eq(fx.rise_step, 9, "rise.tick1_step")
	_expect_eq(fx.rise_phase, 0, "rise.tick1_phase")
	_expect_eq(fx.get_pos(), Vector2i(100, 200), "rise.tracks_owner")

	# Ticks 2..10: 10+9+8+7+6+5+4+3+2+1 = 55, rise_step = 0, rise_phase = 1
	for _i in range(9):
		fx.step_anim()
	_expect_eq(fx.rise_offset_y, 55, "rise.tick10_peak_55")
	_expect_eq(fx.rise_step, 0, "rise.tick10_step_0")
	_expect_eq(fx.rise_phase, 1, "rise.tick10_phase_1")

	# Remaining ticks drive phase 1 downward until clamped at -20, then ANIM_END -> valid = false
	for _i in range(19):
		fx.step_anim()
	_expect_eq(fx.rise_offset_y, -20, "rise.phase1_clamp_neg20")
	_expect_eq(fx.is_valid, true, "rise.still_valid_before_end")
	var end_res := fx.step_anim()
	_expect_eq(end_res, 2, "rise.anim_end_ret_2")
	_expect_eq(fx.is_valid, false, "rise.invalid_on_end")


func _test_draw_offset_and_null_owner() -> void:
	var owner := GameObject.new()
	owner.set_pos(50, 100)
	var fx := GOItemEffect.new()
	fx.init_item_effect(owner, "icon", 0, _make_states(1))
	fx.rise_offset_y = 15
	# init_item_effect places pos_y = owner.pos_y - 10 = 90 => 90 - 15 - 20 = 55
	_expect_eq(fx.get_icon_draw_pos(), Vector2i(50, 55), "draw.icon_pos_init")
	fx.step_anim()
	# After step_anim: pos_y tracks owner.pos_y (100), rise_offset_y = 25 => 100 - 25 - 20 = 55
	_expect_eq(fx.get_icon_draw_pos(), Vector2i(50, 55), "draw.icon_pos_step")
	_expect_eq(fx.should_draw_icon(), true, "draw.visible_phase0")
	fx.rise_phase = 1
	fx.rise_step = 25
	_expect_eq(fx.should_draw_icon(), true, "draw.visible_250_le_255")
	fx.rise_step = 26
	_expect_eq(fx.should_draw_icon(), false, "draw.hidden_260_gt_255")

	var fx_null := GOItemEffect.new(null, "", 0)
	fx_null.set_valid(true)
	_expect_eq(fx_null.step_anim(), 0, "null_owner.ret_0")
	_expect_eq(fx_null.is_valid, false, "null_owner.invalid")
