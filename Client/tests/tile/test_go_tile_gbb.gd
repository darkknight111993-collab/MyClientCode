# @orig_class: CGOTileGBB
class_name TestGOTileGBB
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_and_init()
	_test_step_anim_state_machine()
	return _failures


func _make_states(count: int, delay: int = 1) -> Array:
	var arr: Array = []
	for _i in range(count):
		arr.append({"frames": [{"delay": delay}]})
	return arr


func _test_ctor_and_init() -> void:
	var g := GOTileGBB.new()
	_expect_eq(g is GOTileGround, true, "ctor.inherits_ground")
	_expect_eq(g.pad_index, 0, "ctor.pad_index")
	_expect_eq(g.return_state, 0, "ctor.return_state")
	_expect_eq(g.get_gbb_active_flag(), 0, "ctor.active_flag_0")

	g.init_gbb_tile(
		null,
		"TileSquare_Ground/SquareGroundGBB",
		3,
		4,
		0,
		0,
		_make_states(6, 1),
		{"gbb_pad_index": 2}
	)
	_expect_eq(g.pad_index, 2, "init.pad_index_2")
	_expect_eq(g.get_gbb_active_flag(), 1, "init.active_flag_1")
	_expect_eq(g.is_single_frame(), false, "init.multi_state_not_single")


func _test_step_anim_state_machine() -> void:
	var g := GOTileGBB.new()
	g.init_gbb_tile(null, "TileSquare_Ground/SquareGroundGBB", 3, 4, 0, 0, _make_states(6, 1))

	# State 2 + loop (ret == 2) -> transitions to state 4
	g.set_state_and_reset(2)
	_expect_eq(g.step_anim(), 2, "state2.loop_ret_2")
	_expect_eq(g.state, 4, "state2.transitions_to_4")

	# State 3 + loop (ret == 2) -> transitions to return_state (1)
	g.return_state = 1
	g.set_state_and_reset(3)
	_expect_eq(g.step_anim(), 2, "state3.loop_ret_2")
	_expect_eq(g.state, 1, "state3.returns_to_1")

	# State 5 + loop (ret == 2) -> transitions to return_state (1)
	g.set_state_and_reset(5)
	_expect_eq(g.step_anim(), 2, "state5.loop_ret_2")
	_expect_eq(g.state, 1, "state5.returns_to_1")
