# @orig_class: CGOTileStaticReactive
class_name TestGOTileStaticReactive
extends RefCounted

var _failures: Array[String] = []
var _mock_ms: int = 0


func _now() -> int:
	return _mock_ms


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_defaults()
	_test_proximity_edge_trigger()
	_test_idle_timer_and_u32_wrap()
	return _failures


func _make_states(count: int, delay: int = 1) -> Array:
	var arr: Array = []
	for _i in range(count):
		arr.append({"frames": [{"delay": delay}]})
	return arr


func _test_ctor_defaults() -> void:
	var r := GOTileStaticReactive.new(1000)
	_expect_eq(r.player_near.size(), 16, "ctor.player_near_size")
	var all_zero: bool = true
	for v in r.player_near:
		if v != 0:
			all_zero = false
	_expect_eq(all_zero, true, "ctor.player_near_zeros")
	_expect_eq(r.idle_interval_ms >= 200 and r.idle_interval_ms <= 265, true, "ctor.idle_interval_range")
	_expect_eq(r.last_trigger_ms, 1000, "ctor.last_trigger_ms")


func _test_proximity_edge_trigger() -> void:
	_mock_ms = 1000
	var r := GOTileStaticReactive.new(1000, _now)
	r.init_static_tile(null, "Tile18_Static/RabbitStone", 5, 5, 0, 0, _make_states(4, 1))
	r.idle_interval_ms = 500

	# Player at (7, 5) -> dx=2 > 1, does not trigger
	r.step_reactive(1050, [Vector2i(7, 5)])
	_expect_eq(r.state, 0, "prox.outside_stays_0")
	_expect_eq(r.player_near[0], 0, "prox.outside_flag_0")

	# Player enters (6, 5) -> dx=1, dy=0 -> triggers state 3
	r.step_reactive(1060, [Vector2i(6, 5)])
	_expect_eq(r.state, 3, "prox.enter_triggers_3")
	_expect_eq(r.player_near[0], 1, "prox.enter_flag_1")
	_expect_eq(r.last_trigger_ms, 1060, "prox.updates_last_trigger")

	# Loop returns state 3 -> 0
	_expect_eq(r.step_reactive(1070, [Vector2i(6, 5)]), 2, "prox.loop_ret_2")
	_expect_eq(r.state, 0, "prox.loop_resets_to_0")

	# Staying inside (6, 5) does NOT re-trigger
	r.step_reactive(1090, [Vector2i(6, 5)])
	_expect_eq(r.state, 0, "prox.no_retrigger_while_inside")

	# Leaving clears player_near[0]=0, re-entering at (5, 4) re-triggers state 3
	r.step_reactive(1100, [Vector2i(8, 5)])
	_expect_eq(r.player_near[0], 0, "prox.leave_clears_flag")
	r.step_reactive(1110, [Vector2i(5, 4)])
	_expect_eq(r.state, 3, "prox.reenter_triggers_3")

	# Multi-slot same-tick: slot 0 leaves while slot 15 enters -> all 16 slots update
	var r16 := GOTileStaticReactive.new(1000, _now)
	r16.init_static_tile(null, "Tile18_Static/RabbitStone", 5, 5, 0, 0, _make_states(4, 1))
	r16.idle_interval_ms = 500
	var slots: Array[Vector2i] = []
	slots.resize(16)
	slots.fill(Vector2i(0, 0))
	slots[0] = Vector2i(5, 5)
	_expect_eq(r16.check_player_proximity(slots), true, "prox16.slot0_enter")
	_expect_eq(r16.player_near[0], 1, "prox16.slot0_near_1")
	_expect_eq(r16.player_near[15], 0, "prox16.slot15_near_0")

	# Same tick: slot 0 moves outside, slot 15 enters inside -> slot 0 cleared AND slot 15 set
	slots[0] = Vector2i(9, 9)
	slots[15] = Vector2i(4, 4)
	_expect_eq(r16.check_player_proximity(slots), true, "prox16.slot15_enter_same_tick")
	_expect_eq(r16.player_near[0], 0, "prox16.slot0_cleared_same_tick")
	_expect_eq(r16.player_near[15], 1, "prox16.slot15_set_same_tick")


func _test_idle_timer_and_u32_wrap() -> void:
	_mock_ms = 1000
	var r := GOTileStaticReactive.new(1000, _now)
	r.init_static_tile(null, "Tile19_Static/Coffee", 2, 2, 0, 0, _make_states(4, 1))
	r.idle_interval_ms = 220
	r.last_trigger_ms = 1000

	# At 1220: elapsed == 220 (> 220 is false) -> stays 0
	r.step_reactive(1220, [])
	_expect_eq(r.state, 0, "idle.boundary_220_stays_0")

	# At 1221: elapsed == 221 > 220 -> transitions to state 2
	r.step_reactive(1221, [])
	_expect_eq(r.state, 2, "idle.221_triggers_2")
	_expect_eq(r.last_trigger_ms, 1221, "idle.updates_last_trigger")
	_expect_eq(r.idle_interval_ms >= 200 and r.idle_interval_ms <= 265, true, "idle.refreshes_interval")

	# Loop returns state 2 -> 0, then test u32 wrap-around
	r.step_reactive(1230, [])
	_expect_eq(r.state, 0, "idle.loop_resets_0")
	r.last_trigger_ms = 0xFFFFFF9C # 0x100000000 - 100
	r.idle_interval_ms = 200
	r.step_reactive(101, []) # elapsed = 201 > 200
	_expect_eq(r.state, 2, "idle.u32_wrap_triggers_2")
