# @orig_class: CGOTileGround
class_name TestGOTileGround
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_defaults()
	_test_init_ground()
	_test_apply_traps_and_clear_overlay()
	return _failures


func _test_ctor_defaults() -> void:
	var g := GOTileGround.new()
	_expect_eq(g.grid_row, -1, "ctor.grid_row")
	_expect_eq(g.grid_col, -1, "ctor.grid_col")
	_expect_eq(g.has_overlay, false, "ctor.has_overlay")
	_expect_eq(g.overlay_active, false, "ctor.overlay_active")
	_expect_eq(g.overlay_type, 0, "ctor.overlay_type")
	_expect_eq(g.overlay_owner_slot, 0, "ctor.overlay_owner_slot")


func _test_init_ground() -> void:
	var g := GOTileGround.new()
	g.grid_row = 5
	g.grid_col = 4
	var single_states: Array = [{"frames": [{"delay": -1}]}]
	g.init_ground(
		null,
		"Tile00_Ground/00",
		2,
		3,
		0,
		0,
		single_states,
		{"flag0": 0, "flag1": 99, "flag2": 77, "sub_flags": [1, 2, 3, 4], "extra_s16": -5}
	)
	_expect_eq(g.pos_x, 120, "init.pos_x")
	_expect_eq(g.pos_y, 119, "init.pos_y")
	_expect_eq(g.grid_row, -1, "init.resets_grid_row")
	_expect_eq(g.grid_col, -1, "init.resets_grid_col")
	_expect_eq(g.tile_info_flag0, 0, "init.flag0_zero")
	_expect_eq(g.tile_info_flag1, 0, "init.flag1_zero_when_flag0_zero")
	_expect_eq(g.tile_info_flag2, -1, "init.flag2_neg1_when_flag0_zero")
	_expect_eq(g.tile_sub_flags, [1, 2, 3, 4], "init.sub_flags")
	_expect_eq(g.tile_extra_s16, -5, "init.extra_s16")
	_expect_eq(g.is_single_static_frame, true, "init.single_static_frame")
	_expect_eq(g.is_valid, true, "init.is_valid")

	var multi_states: Array = [{"frames": [{"delay": 2}, {"delay": 2}]}]
	g.init_ground(null, "Tile00_Ground/Anim", 1, 1, 0, 0, multi_states, {"flag0": 1, "flag1": 8, "flag2": 9})
	_expect_eq(g.tile_info_flag0, 1, "init.nonzero_flag0")
	_expect_eq(g.tile_info_flag1, 8, "init.nonzero_flag1")
	_expect_eq(g.tile_info_flag2, 9, "init.nonzero_flag2")
	_expect_eq(g.is_single_static_frame, false, "init.multi_frame_not_single")


func _test_apply_traps_and_clear_overlay() -> void:
	var g := GOTileGround.new()
	g.init_ground(null, "Tile00_Ground/00", 1, 1)

	g.apply_item_trap(1, 0, 2, 0)
	_expect_eq(g.has_overlay, true, "trap1.has_overlay")
	_expect_eq(g.overlay_type, 1, "trap1.type")
	_expect_eq(g.overlay_owner_slot, 2, "trap1.owner")
	_expect_eq(g.overlay_sprite_name, "Item/BondGround", "trap1.sprite")
	_expect_eq(g.emitted_sounds.has(167), true, "trap1.sfx_167")

	g.clear_overlay(false)
	_expect_eq(g.has_overlay, false, "trap1.clear_has_overlay")
	_expect_eq(g.emitted_effects.back().get("type", ""), "bond_cleanup", "trap1.clear_emits_bond_cleanup")

	g.apply_item_trap(3, 0, 1, 0)
	_expect_eq(g.overlay_sprite_name, "Item/BananaGround", "trap3.sprite")
	_expect_eq(g.emitted_sounds.has(166), true, "trap3.sfx_166")

	g.apply_item_trap(4, 0, 1, 0)
	_expect_eq(g.overlay_sprite_name, "Item/PushpinGround", "trap4.sprite")

	g.apply_item_trap(2, 0, 0, 1)
	_expect_eq(g.overlay_active, true, "trap2.overlay_active")
	_expect_eq(g.emitted_sounds.has(172), true, "trap2.sfx_172")

	# Guard for overlay_type 5/6 when force_clear == true
	g.set_overlay_effect(5, 3, 1)
	_expect_eq(g.overlay_owner_slot, 0, "special5.clears_owner")
	_expect_eq(g.overlay_sub_state, 3, "special5.sub_state")
	g.clear_overlay(true)
	_expect_eq(g.has_overlay, true, "special5.preserved_when_force_clear")
	_expect_eq(g.overlay_type, 5, "special5.type_preserved")

	g.clear_overlay(false)
	_expect_eq(g.has_overlay, false, "special5.cleared_when_not_force")
	_expect_eq(g.overlay_active, false, "special5.cleared_active")
	_expect_eq(g.overlay_owner_slot, 0, "special5.cleared_owner")
	_expect_eq(g.overlay_type, 5, "special5.overlay_type_untouched")
