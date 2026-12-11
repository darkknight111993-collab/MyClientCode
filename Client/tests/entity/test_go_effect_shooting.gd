# @orig_class: CGOEffectShooting
class_name TestGOEffectShooting
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_direction_and_draw_offsets()
	_test_step_anim_completion_and_interp()
	return _failures


func _make_states(delay: int = 2) -> Array:
	return [{"frames": [{"delay": delay}]}]


func _test_direction_and_draw_offsets() -> void:
	var owner := GameObject.new()
	owner.set_valid(true)
	owner.set_pos(200, 300)
	owner.sync_last_update_pos()

	var fx_r := GOEffectShooting.new(owner, true)
	_expect_eq(fx_r is GOEffect, true, "ctor.extends_go_effect")
	_expect_eq(fx_r.init_shooting(null, null, _make_states(1)), true, "init_r.ok")
	_expect_eq(fx_r.effect_template, GOEffectShooting.TPL_SHOOT_RIGHT, "init_r.tpl")
	_expect_eq(fx_r.template_name, "Monster2nd/Effect_Shooting_R", "init_r.bound_tpl")
	_expect_eq(fx_r.is_valid, true, "init_r.valid")
	_expect_eq(fx_r.get_draw_position(0), Vector2i(260, 269), "draw_r.offset")

	var fx_l := GOEffectShooting.new(owner, false)
	_expect_eq(fx_l.init_shooting(null, null, _make_states(1)), true, "init_l.ok")
	_expect_eq(fx_l.effect_template, GOEffectShooting.TPL_SHOOT_LEFT, "init_l.tpl")
	_expect_eq(fx_l.template_name, "Monster2nd/Effect_Shooting_L", "init_l.bound_tpl")
	_expect_eq(fx_l.get_draw_position(0), Vector2i(177, 269), "draw_l.offset")


func _test_step_anim_completion_and_interp() -> void:
	var owner := GameObject.new()
	owner.set_valid(true)
	owner.last_update_x = 100
	owner.last_update_y = 200
	owner.set_pos(160, 260)

	var fx := GOEffectShooting.new(owner, true)
	fx.init_shooting(owner, true, _make_states(1))
	# At elapsed_ms=15 (half of 30ms), owner interp = (130, 230) => (190, 199)
	_expect_eq(fx.get_draw_position(15), Vector2i(190, 199), "draw.interpolated_owner")

	_expect_eq(fx.step_anim(), 2, "step.end_ret_2")
	_expect_eq(fx.is_valid, false, "step.invalidated_on_end")

	owner.set_valid(false)
	fx.set_pos(12, 34)
	_expect_eq(fx.get_draw_position(0), Vector2i(12, 34), "draw.invalid_owner_fallback")
