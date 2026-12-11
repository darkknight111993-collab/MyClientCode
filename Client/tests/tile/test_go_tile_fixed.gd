# @orig_class: CGOTileFixed
class_name TestGOTileFixed
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_defaults()
	_test_init_fixed_tile()
	_test_anim_step_counter_and_shimmer()
	return _failures


func _test_ctor_defaults() -> void:
	var t := GOTileFixed.new()
	_expect_eq(t.fixed_flag, 0, "ctor.fixed_flag")
	_expect_eq(t.anim_step_counter, 0, "ctor.anim_step_counter")
	_expect_eq(t.grid_row, -1, "ctor.grid_row")
	_expect_eq(t.grid_col, -1, "ctor.grid_col")
	_expect_eq(t.draw_alpha_param, 0, "ctor.draw_alpha_param")


func _test_init_fixed_tile() -> void:
	var t := GOTileFixed.new()
	t.anim_step_counter = 9
	t.init_fixed_tile(null, "Tile00_Static/01", 3, 7, 0, 0)
	_expect_eq(t.grid_row, 3, "init.grid_row")
	_expect_eq(t.grid_col, 7, "init.grid_col")
	_expect_eq(t.pos_x, 280, "init.pos_x")
	_expect_eq(t.pos_y, 159, "init.pos_y")
	_expect_eq(t.anim_step_counter, 0, "init.resets_counter")
	_expect_eq(t.is_valid, true, "init.is_valid")


func _test_anim_step_counter_and_shimmer() -> void:
	var t := GOTileFixed.new()
	var states: Array = [{"frames": [{"delay": 2}, {"delay": 2}]}]
	t.init_fixed_tile(null, "Tile00_Static/01", 1, 2, 0, 0, states)

	# When anim_step_counter == 0, step_fixed_anim leaves it 0
	_expect_eq(t.step_fixed_anim(), 5, "step.ret_wait")
	_expect_eq(t.anim_step_counter, 0, "step.zero_stays_zero")
	_expect_eq(t.uses_shimmer_draw(), false, "shimmer.zero_false")

	# Shimmer at anim_step_counter % 64 in {7, 11}
	t.anim_step_counter = 6
	t.step_fixed_anim()
	_expect_eq(t.anim_step_counter, 7, "step.advances_to_7")
	_expect_eq(t.uses_shimmer_draw(), true, "shimmer.7_true")

	t.anim_step_counter = 10
	t.step_fixed_anim()
	_expect_eq(t.anim_step_counter, 11, "step.advances_to_11")
	_expect_eq(t.uses_shimmer_draw(), true, "shimmer.11_true")

	t.step_fixed_anim()
	_expect_eq(t.anim_step_counter, 12, "step.advances_to_12")
	_expect_eq(t.uses_shimmer_draw(), false, "shimmer.12_false")

	t.anim_step_counter = 71 # 71 % 64 == 7
	_expect_eq(t.uses_shimmer_draw(), true, "shimmer.71_true")
	t.anim_step_counter = 75 # 75 % 64 == 11
	_expect_eq(t.uses_shimmer_draw(), true, "shimmer.75_true")
