# @orig_class: CGameObject
class_name TestGameObject
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_defaults()
	_test_state_changes()
	_test_pos_and_interpolation()
	_test_set_valid_resets_last_update()
	_test_step_anim()
	return _failures


func _test_ctor_defaults() -> void:
	var obj := GameObject.new()
	_expect_eq(obj.pos_x, -1, "ctor.pos_x")
	_expect_eq(obj.pos_y, -1, "ctor.pos_y")
	_expect_eq(obj.state, 0, "ctor.state")
	_expect_eq(obj.anim_index, 0, "ctor.anim_index")
	_expect_eq(obj.anim_counter, 0, "ctor.anim_counter")
	_expect_eq(obj.last_update_x, 0, "ctor.last_update_x")
	_expect_eq(obj.last_update_y, 0, "ctor.last_update_y")
	_expect_eq(obj.is_valid, false, "ctor.is_valid")
	_expect_eq(obj.do_not_repeat_flag, 0, "ctor.do_not_repeat_flag")
	_expect_eq(obj.has_template(), false, "ctor.has_template")


func _test_state_changes() -> void:
	var obj := GameObject.new()
	obj.anim_index = 3
	obj.anim_counter = 12
	_expect_eq(obj.set_state(2), 2, "set_state.ret")
	_expect_eq(obj.get_state(), 2, "set_state.state")
	_expect_eq(obj.anim_index, 3, "set_state.keeps_index")
	_expect_eq(obj.anim_counter, 12, "set_state.keeps_counter")

	_expect_eq(obj.set_state_and_reset(4), 4, "set_state_and_reset.ret")
	_expect_eq(obj.get_state(), 4, "set_state_and_reset.state")
	_expect_eq(obj.anim_index, 0, "set_state_and_reset.resets_index")
	_expect_eq(obj.anim_counter, 0, "set_state_and_reset.resets_counter")


func _test_pos_and_interpolation() -> void:
	var obj := GameObject.new()
	obj.set_pos(160, 239)
	_expect_eq(obj.get_pos(), Vector2i(160, 239), "set_pos.get_pos")
	obj.sync_last_update_pos()
	_expect_eq(obj.last_update_x, 160, "sync.last_x")
	_expect_eq(obj.last_update_y, 239, "sync.last_y")

	obj.last_update_x = 100
	obj.pos_x = 140
	obj.last_update_y = 200
	obj.pos_y = 200
	_expect_eq(obj.get_interpolated_pos(15), Vector2i(120, 200), "interp.half")

	obj.pos_x = 135
	_expect_eq(obj.get_interpolated_pos(10).x, 111, "interp.trunc_zero")

	obj.last_update_x = GameObject.INTERP_SNAP_SENTINEL
	obj.pos_x = 200
	_expect_eq(obj.get_interpolated_pos(15).x, 200, "interp.sentinel_snap")


func _test_set_valid_resets_last_update() -> void:
	var obj := GameObject.new()
	obj.last_update_x = 160
	obj.last_update_y = 239
	obj.set_valid(true)
	_expect_eq(obj.is_valid, true, "set_valid.flag")
	_expect_eq(obj.last_update_x, 0, "set_valid.resets_last_x")
	_expect_eq(obj.last_update_y, 0, "set_valid.resets_last_y")


func _test_step_anim() -> void:
	var obj := GameObject.new()
	_expect_eq(obj.step_anim(), -1, "step_anim.no_template")

	var states: Array = [
		{"frames": [{"delay": 2}, {"delay": 2}]},
		{"frames": [{"delay": -1}]},
	]
	_expect_eq(obj.bind_template("TestObj", 1, states), true, "bind_template")

	_expect_eq(obj.step_anim(), 5, "step_anim.wait_1")
	_expect_eq(obj.anim_counter, 1, "step_anim.wait_1.counter")
	_expect_eq(obj.anim_index, 0, "step_anim.wait_1.index")

	_expect_eq(obj.step_anim(), 4, "step_anim.advance")
	_expect_eq(obj.anim_counter, 0, "step_anim.advance.counter")
	_expect_eq(obj.anim_index, 1, "step_anim.advance.index")

	_expect_eq(obj.step_anim(), 5, "step_anim.wait_2")
	_expect_eq(obj.step_anim(), 2, "step_anim.loop")
	_expect_eq(obj.anim_index, 0, "step_anim.loop.index")

	obj.do_not_repeat_flag = 1
	obj.anim_index = 1
	obj.anim_counter = 1
	_expect_eq(obj.step_anim(), 3, "step_anim.clamp_end")
	_expect_eq(obj.anim_index, 1, "step_anim.clamp_end.index")

	obj.set_state_and_reset(1)
	_expect_eq(obj.step_anim(), 1, "step_anim.infinite_frame")
