# @orig_class: CGOTilePassable
class_name TestGOTilePassable
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_defaults()
	_test_direction_mapping()
	_test_set_pass_state_and_sfx()
	_test_step_anim_and_rehide_counter()
	return _failures


func _make_states(count: int, delay: int = 1) -> Array:
	var arr: Array = []
	for _i in range(count):
		arr.append({"frames": [{"delay": delay}]})
	return arr


func _test_ctor_defaults() -> void:
	var p := GOTilePassable.new()
	_expect_eq(p.tile_name, "", "ctor.tile_name")
	_expect_eq(p.is_single_state, false, "ctor.single_state")
	_expect_eq(p.pass_in_mask, PackedByteArray([1, 1, 1, 1]), "ctor.pass_in_mask")
	_expect_eq(p.pass_out_mask, PackedByteArray([1, 1, 1, 1]), "ctor.pass_out_mask")
	_expect_eq(p.counter_active, false, "ctor.counter_active")
	_expect_eq(p.tile_attr_19, -1, "ctor.tile_attr_19")


func _test_direction_mapping() -> void:
	var p := GOTilePassable.new()
	p.init_passable(
		null,
		"Tile01_Pass/Herb01",
		2,
		3,
		0,
		0,
		_make_states(4),
		{
			"pass_in_mask": [1, 0, 0, 1],
			"pass_out_mask": [0, 1, 0, 1],
			"tile_attr_19": 0,
		}
	)
	_expect_eq(p.tile_attr_19, 0, "init.tile_attr_19_0")
	# 0 -> internal 2, 1 -> internal 3, 2 -> internal 0, 3 -> internal 1
	_expect_eq(p.can_enter_dir(0), false, "enter.dir0_maps_2")
	_expect_eq(p.can_enter_dir(1), true, "enter.dir1_maps_3")
	_expect_eq(p.can_enter_dir(2), true, "enter.dir2_maps_0")
	_expect_eq(p.can_enter_dir(3), false, "enter.dir3_maps_1")
	_expect_eq(p.can_enter_dir(4), false, "enter.dir4_oob")

	_expect_eq(p.can_exit_dir(0), false, "exit.dir0_maps_2")
	_expect_eq(p.can_exit_dir(1), true, "exit.dir1_maps_3")
	_expect_eq(p.can_exit_dir(2), false, "exit.dir2_maps_0")
	_expect_eq(p.can_exit_dir(3), true, "exit.dir3_maps_1")
	_expect_eq(p.can_exit_dir(-1), false, "exit.oob")

	# CanBlastPassDir (0x005C116C) does NOT remap dir
	_expect_eq(p.can_blast_pass_dir(0), false, "blast.raw0")
	_expect_eq(p.can_blast_pass_dir(1), true, "blast.raw1")
	_expect_eq(p.can_blast_pass_dir(2), false, "blast.raw2")
	_expect_eq(p.can_blast_pass_dir(3), true, "blast.raw3")

	var ungated := GOTilePassable.new()
	ungated.init_passable(
		null,
		"Tile16_Passble/Herb01",
		1,
		1,
		0,
		0,
		_make_states(4),
		{"blast_pass_mask": [0, 0, 0, 0], "dw6": 0}
	)
	_expect_eq(ungated.blast_gate, false, "herb.dw6_zero_disables_blast_gate")
	for d in range(4):
		_expect_eq(ungated.can_blast_pass_dir(d), true, "herb.dw6_zero_allows_blast_%d" % d)

	var spike_spaced := GOTilePassable.new()
	spike_spaced.init_passable(null, "Tile16_Passble/Pin Tile01", 2, 2, 0, 0, _make_states(1))
	_expect_eq(spike_spaced.is_spike_tile, true, "pin_tile_space.detected")


func _test_set_pass_state_and_sfx() -> void:
	var tent := GOTilePassable.new()
	tent.init_passable(null, "Tile02_Pass/Tent01", 1, 1, 0, 0, _make_states(4))
	_expect_eq(tent.set_pass_state(1, true), true, "tent.set1_ok")
	_expect_eq(tent.state, 1, "tent.state_1")
	_expect_eq(tent.emitted_sounds.has(158), true, "tent.sfx_158")

	var herb := GOTilePassable.new()
	herb.init_passable(null, "Tile01_Pass/Herb01", 1, 2, 0, 0, _make_states(4))
	_expect_eq(herb.set_pass_state(2, true), true, "herb.set2_ok")
	_expect_eq(herb.emitted_sounds.has(63), true, "herb.sfx_63")

	# Guard at state == 3 blocks state 1/2 (0x005C1197)
	_expect_eq(herb.set_pass_state(3, false), true, "herb.set3_ok")
	_expect_eq(herb.set_pass_state(1, true), false, "herb.guard_state3_blocks_1")
	_expect_eq(herb.set_pass_state(2, true), false, "herb.guard_state3_blocks_2")
	_expect_eq(herb.set_pass_state(4, true), false, "herb.oob_state_blocked")
	_expect_eq(herb.set_pass_state(0, false), true, "herb.set0_allowed_from_3")


func _test_step_anim_and_rehide_counter() -> void:
	var p := GOTilePassable.new()
	p.init_passable(
		null,
		"Tile01_Pass/Herb01",
		4,
		5,
		0,
		0,
		_make_states(4, 1),
		{"tile_sub_type": 1, "rehide_ms": 90, "tile_attr_32": 100}
	)
	_expect_eq(p.counter_active, true, "rehide.counter_active")
	_expect_eq(p.counter_target, 3, "rehide.counter_target_3")

	# Overlap returns 2 early and skips counter_ticks increment (sub_5C1380)
	p.set_pass_state(1, false)
	p.has_overlapping_bomber = true
	p.step_anim() # tick 1 -> loops, stays 1, counter_ticks remains 0
	_expect_eq(p.state, 1, "overlap.keeps_state_1")
	_expect_eq(p.counter_ticks, 0, "overlap.skips_rehide_counter")

	# Clearing overlap lets loop reset state 1 -> 0 (tick 2, counter_ticks -> 1)
	p.has_overlapping_bomber = false
	p.step_anim()
	_expect_eq(p.state, 0, "overlap.clears_to_0")
	_expect_eq(p.counter_ticks, 1, "rehide.tick_1")

	# Next two ticks hit counter_target == 3 -> transitions to state 3
	p.step_anim() # counter_ticks -> 2
	_expect_eq(p.state, 0, "rehide.tick_2_still_0")
	p.step_anim() # counter_ticks -> 3 -> state 3
	_expect_eq(p.state, 3, "rehide.transitions_to_3")
	_expect_eq(p.counter_ticks, 0, "rehide.resets_counter_ticks")

	# State 3 loops back to 0 on next step_anim
	p.step_anim()
	_expect_eq(p.state, 0, "state3.loops_to_0")
