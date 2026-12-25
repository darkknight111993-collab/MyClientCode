# @orig_class: CGOTileBoxFixed
class_name TestGOTileBoxFixed
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_and_init()
	_test_multi_hit_and_break_countdown()
	_test_immediate_break_and_max_damage()
	_test_peek_visibility_and_clear_item()
	return _failures


func _make_states(count: int, delay: int = 1) -> Array:
	var arr: Array = []
	for _i in range(count):
		arr.append({"frames": [{"delay": delay}]})
	return arr


func _test_ctor_and_init() -> void:
	var b := GOTileBoxFixed.new()
	_expect_eq(b is GOTileBox, true, "ctor.inherits_box")
	_expect_eq(b.box_movability, MapEnums.EBoxMovability.BOX_FIXED, "ctor.movability")

	b.init_box_fixed(null, "Tile00_Box/Box01", 1, 2, 0, 0, _make_states(4, 1), {"hp": 0, "template_flag_68": 0x107})
	_expect_eq(b.damage_count, 1, "init.hp0_defaults_to_1")
	_expect_eq(b.template_flag_68, 7, "init.template_flag_68_u8")
	_expect_eq(b.state, 1, "init.state_1")
	_expect_eq(b.break_timer, -1, "init.break_timer_neg1")
	_expect_eq(b.broken, false, "init.broken_false")


func _test_multi_hit_and_break_countdown() -> void:
	var grid := TileGrid.new(15, 13)
	grid.set_cell(3, 2, MapEnums.ETileType.TILE_BOX, 200, 1, false)
	var b := GOTileBoxFixed.new()
	b.init_box_fixed(
		null,
		"Tile00_Box/Box02",
		2,
		3,
		0,
		0,
		_make_states(5, 1),
		{"hp": 2, "drop_trigger_flag": 1, "destroy_effect": "Fx/BoxBreak"},
		grid
	)
	b.set_hidden_item(5, AssetEnums.EItemCode.ITEM_BOMB, 10)

	# First hit: damaged, not broken
	_expect_eq(b.hit(false), 0, "hit1.ret_0")
	_expect_eq(b.damage_count, 1, "hit1.damage_count_1")
	_expect_eq(b.break_timer, 14, "hit1.break_timer_14")
	_expect_eq(b.broken, false, "hit1.not_broken")

	# Step through countdown 14 -> 0
	b.step_anim() # break_timer == 14 -> state = step_hit_state(1) = 2, break_timer = 13
	_expect_eq(b.state, 2, "hit1.step14_state_2")
	_expect_eq(b.break_timer, 13, "hit1.step14_timer_13")
	for _i in range(13):
		b.step_anim()
	_expect_eq(b.break_timer, 0, "hit1.timer_reaches_0")
	b.step_anim() # break_timer == 0 -> max(1 - 2*1 + 5, 1) = 4
	_expect_eq(b.state, 4, "hit1.step0_state_4")
	_expect_eq(b.break_timer, -1, "hit1.timer_neg1")

	# Second hit: breaks box and spawns hidden item
	_expect_eq(b.hit(false), 1, "hit2.ret_1")
	_expect_eq(b.damage_count, 0, "hit2.damage_count_0")
	_expect_eq(b.broken, true, "hit2.broken_true")
	_expect_eq(b.state, 0, "hit2.state_0")
	_expect_eq(b.break_timer, -1, "hit2.timer_neg1")
	_expect_eq(grid.is_box_blocked(3, 2), false, "hit2.clears_grid_box")
	_expect_eq(b.spawned_items.size(), 1, "hit2.spawns_item")
	_expect_eq(b.spawned_items[0].get("slot_id", -1), 5, "hit2.spawn_slot")

	# Break animation completion clears valid and records drop_trigger
	_expect_eq(b.step_anim(), 2, "break_end.ret_2")
	_expect_eq(b.is_valid, false, "break_end.valid_false")
	_expect_eq(b.break_events.back().get("drop_trigger", false), true, "break_end.drop_trigger")


func _test_immediate_break_and_max_damage() -> void:
	var b := GOTileBoxFixed.new()
	b.init_box_fixed(null, "Tile00_Box/Box03", 1, 1, 0, 0, _make_states(3, 1), {"hp": 3})
	_expect_eq(b.hit(true), 1, "immediate.ret_1")
	_expect_eq(b.damage_count, 0, "immediate.damage_0")
	_expect_eq(b.broken, true, "immediate.broken_true")

	# Max damage threshold (255) prevents decrement on non-immediate hit
	b.init_box_fixed(null, "Tile00_Box/Max", 1, 1, 0, 0, _make_states(3, 1), {"hp": 255})
	_expect_eq(b.is_max_damage(), true, "max_dmg.true")
	_expect_eq(b.hit(false), 0, "max_dmg.hit_ret_0")
	_expect_eq(b.damage_count, 255, "max_dmg.stays_255")


func _test_peek_visibility_and_clear_item() -> void:
	var b := GOTileBoxFixed.new()
	b.init_box_fixed(null, "Tile00_Box/Peek", 2, 2, 0, 0, _make_states(3, 1), {"hp": 1})

	# No preview icon -> set_item_peek ignored
	b.set_hidden_item(4, 1, 0)
	b.set_item_peek(true)
	_expect_eq(b.peek_visible, false, "peek.no_icon_ignored")

	# With preview icon -> 16 ticks up to phase 2, then 16 ticks down to phase 0
	b.set_hidden_item(4, 1, 99)
	b.set_item_peek(true)
	_expect_eq(b.peek_visible, true, "peek.visible_true")
	_expect_eq(b.peek_phase, 1, "peek.phase_1")
	for _i in range(16):
		b.step_anim()
	_expect_eq(b.peek_alpha_step, 16, "peek.alpha_16")
	_expect_eq(b.get_peek_alpha_norm(), 128.0 / 255.0, "peek.alpha_norm_128_255")
	_expect_eq(b.peek_visible, false, "peek.visible_flips_false")
	_expect_eq(b.peek_phase, 2, "peek.phase_2")

	for _i in range(16):
		b.step_anim()
	_expect_eq(b.peek_alpha_step, 0, "peek.alpha_0")
	_expect_eq(b.get_peek_alpha_norm(), 0.0, "peek.alpha_norm_0")
	_expect_eq(b.peek_phase, 0, "peek.phase_0")

	b.clear_item()
	_expect_eq(b.cleared_item_slots, [4], "clear_item.records_slot")
	_expect_eq(b.item_drop_slot_id, -1, "clear_item.resets_slot")
	_expect_eq(b.item_type_id, -1, "clear_item.resets_type")
