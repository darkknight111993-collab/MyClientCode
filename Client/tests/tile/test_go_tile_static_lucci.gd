# @orig_class: CGOTileStaticLucci
class_name TestGOTileStaticLucci
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_defaults()
	_test_weighted_loot_table()
	_test_trigger_drop_and_loop_reset()
	return _failures


func _make_states(count: int, delay: int = 1) -> Array:
	var arr: Array = []
	for _i in range(count):
		arr.append({"frames": [{"delay": delay}]})
	return arr


func _count_value(arr: Array[int], target: int) -> int:
	var n: int = 0
	for v in arr:
		if v == target:
			n += 1
	return n


func _test_ctor_defaults() -> void:
	var l := GOTileStaticLucci.new()
	_expect_eq(l.lucci_ready_flag, 1, "ctor.lucci_ready_flag")
	_expect_eq(l.return_state, 0, "ctor.return_state")
	_expect_eq(l.has_lucci_drop, false, "ctor.has_lucci_drop")
	_expect_eq(l.loot_table.size(), 100, "ctor.loot_table_size")


func _test_weighted_loot_table() -> void:
	var l := GOTileStaticLucci.new()
	l.build_loot_table(50, 35, 15, 101, 102, 103)
	_expect_eq(_count_value(l.loot_table, 101), 50, "loot.bronze_50")
	_expect_eq(_count_value(l.loot_table, 102), 35, "loot.silver_35")
	_expect_eq(_count_value(l.loot_table, 103), 15, "loot.gold_15")
	_expect_eq(l.roll_lucci_item_id(0), 101, "loot.roll_0")
	_expect_eq(l.roll_lucci_item_id(50), 102, "loot.roll_50")
	_expect_eq(l.roll_lucci_item_id(85), 103, "loot.roll_85")

	# Overflow clamp (80 + 40 + 20 -> 80, 20, 0)
	l.build_loot_table(80, 40, 20, 1, 2, 3)
	_expect_eq(_count_value(l.loot_table, 1), 80, "clamp.bronze_80")
	_expect_eq(_count_value(l.loot_table, 2), 20, "clamp.silver_20")
	_expect_eq(_count_value(l.loot_table, 3), 0, "clamp.gold_0")


func _test_trigger_drop_and_loop_reset() -> void:
	var l := GOTileStaticLucci.new()
	l.init_lucci(
		null,
		"Tile17_Static/Lucci",
		3,
		4,
		0,
		0,
		_make_states(3, 1),
		{"has_lucci_drop": 1, "bronze_cnt": 50, "silver_cnt": 30, "gold_cnt": 20}
	)
	_expect_eq(l.has_lucci_drop, true, "init.has_lucci_drop")
	_expect_eq(l.state, 0, "init.state_0")

	# Ignored when state != 1
	_expect_eq(l.trigger_lucci_drop(true, [], 0), -1, "trigger.requires_state_1")

	l.set_state_and_reset(1)
	var cells: Array[Vector2i] = [Vector2i(4, 4)]
	var dropped: int = l.trigger_lucci_drop(true, cells, 85)
	_expect_eq(dropped, AssetEnums.EItemCode.ITEM_COIN_GOLD, "trigger.rolled_gold")
	_expect_eq(l.state, 2, "trigger.state_2")
	_expect_eq(l.emitted_sounds.has(146), true, "trigger.sfx_146")
	_expect_eq(l.emitted_packets.size(), 1, "trigger.host_packet_emitted")
	_expect_eq(l.emitted_packets[0].get("packet_id", -1), 144, "trigger.packet_144")

	# StepAnim loops (ret == 2) from state 2 -> returns to state 1
	_expect_eq(l.step_anim(), 2, "step.loop_ret_2")
	_expect_eq(l.state, 1, "step.returns_to_state_1")

	# Non-host emits SFX but no packet
	var dropped_client: int = l.trigger_lucci_drop(false, [], 0)
	_expect_eq(dropped_client, AssetEnums.EItemCode.ITEM_COIN_BRONZE, "trigger_client.rolled_bronze")
	_expect_eq(l.emitted_packets.size(), 1, "trigger_client.no_packet")

	# Fallback to return_state when lucci_ready_flag == 0
	l.step_anim()
	l.has_lucci_drop = false
	l.return_state = 0
	l.lucci_ready_flag = 0
	l.set_state(2)
	l.anim_index = 0
	l.anim_counter = 0
	_expect_eq(l.step_anim(), 2, "fallback.loop_ret_2")
	_expect_eq(l.state, 0, "fallback.returns_to_return_state")
