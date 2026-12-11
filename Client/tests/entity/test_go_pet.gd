# @orig_class: CGOPet
class_name TestGOPet
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_defaults()
	_test_draw_alpha_formulas()
	_test_passable_tile_concealment()
	_test_step_anim_and_state_transitions()
	_test_update_controller_and_helpers()
	return _failures


func _make_states(count: int = 16, delay: int = 1) -> Array:
	var arr: Array = []
	for _i in range(count):
		arr.append({"frames": [{"delay": delay}]})
	return arr


func _test_ctor_defaults() -> void:
	var p := GOPet.new()
	_expect_eq(p is GameObject, true, "ctor.extends_game_object")
	_expect_eq(p.pet_id, 0, "ctor.pet_id")
	_expect_eq(p.owner_slot, -1, "ctor.owner_slot")
	_expect_eq(p.active_toggle, true, "ctor.active_toggle")
	_expect_eq(p.perm_mask, [1, 1, 1, 1], "ctor.perm_mask")
	var grid := TileGrid.new()
	p.bind_map(grid)
	_expect_eq(p._tile_grid_ref == grid, true, "bind_map.stored")


func _test_draw_alpha_formulas() -> void:
	var p := GOPet.new()
	_expect_eq(p.compute_draw_alpha(), 255, "alpha.default_255")

	p.set_state(13)
	p.anim_index = 0
	_expect_eq(p.compute_draw_alpha(), 249, "alpha.state13_frame0")
	p.anim_index = 6
	_expect_eq(p.compute_draw_alpha(), 100, "alpha.state13_frame6")
	p.anim_index = 20
	_expect_eq(p.compute_draw_alpha(), 0, "alpha.state13_clamped_0")

	p.set_state(14)
	p.anim_index = 0
	_expect_eq(p.compute_draw_alpha(), 122, "alpha.state14_frame0")
	p.anim_index = 10
	_expect_eq(p.compute_draw_alpha(), 255, "alpha.state14_clamped_255")

	var owner := GameObject.new()
	p.owner = owner
	p.set_state(2)
	_expect_eq(p.compute_draw_alpha(false, false, false, false), 0, "alpha.owner_hidden")
	_expect_eq(p.compute_draw_alpha(true, true, false, false), 8, "alpha.owner_cloaked_enemy_8")
	_expect_eq(p.compute_draw_alpha(true, true, false, true), 128, "alpha.owner_cloaked_ally_cap_128")
	_expect_eq(p.compute_draw_alpha(true, false, true, false), 128, "alpha.owner_ghost_cap_128")


func _test_passable_tile_concealment() -> void:
	var p := GOPet.new()
	_expect_eq(p.is_hidden_by_passable_tile(null, null), false, "passable.none")
	_expect_eq(p.is_hidden_by_passable_tile({"valid": true, "tpl_19": 0}, null), true, "passable.dict_hidden")
	_expect_eq(p.is_hidden_by_passable_tile({"valid": true, "tpl_19": 1}, {"valid": false, "tpl_19": 0}), false, "passable.visible")

	var real_passable := GOTilePassable.new()
	real_passable.init_passable(null, "Tile01_Pass/Herb01", 2, 3, 0, 0, _make_states(4, 1), {"tile_attr_19": 0})
	_expect_eq(p.is_hidden_by_passable_tile(null, real_passable), true, "passable.real_tile_attr19_0_hidden")
	real_passable.tile_attr_19 = 1
	_expect_eq(p.is_hidden_by_passable_tile(null, real_passable), false, "passable.real_tile_attr19_1_visible")


func _test_step_anim_and_state_transitions() -> void:
	var owner := GameObject.new()
	owner.set_valid(true)
	var p := GOPet.new()
	p.owner = owner
	p.bind_template("Pet/Test", 1, _make_states(16, 2))
	p.set_valid(true)
	p.play_spawn_sfx = true
	p.cooldown_a = 2
	p.cooldown_b = 1

	# State 0 with delay=2: tick 1 returns anim_res=5 (not 2) -> SFX 294 emitted immediately, play_spawn_sfx cleared,
	# and only cooldown_a decrements (else-if keeps cooldown_b == 1)
	p.set_state_and_reset(0)
	_expect_eq(p.step_anim(), 5, "step.state0_tick1_wait_5")
	_expect_eq(p.state, 0, "step.state0_stays_0_before_end")
	_expect_eq(p.emitted_sounds, [GOPet.SFX_PET_SPAWN], "step.spawn_sfx_294_on_non_end")
	_expect_eq(p.play_spawn_sfx, false, "step.play_spawn_sfx_cleared")
	_expect_eq(p.cooldown_a, 1, "step.cooldown_a_2_to_1")
	_expect_eq(p.cooldown_b, 1, "step.cooldown_b_kept_by_else_if")

	# Tick 2: anim_res=2 -> state 0 transitions to 8; cooldown_a 1 -> 0, cooldown_b still 1
	_expect_eq(p.step_anim(), 2, "step.state0_tick2_end_2")
	_expect_eq(p.state, 8, "step.state0_to_8")
	_expect_eq(p.emitted_sounds.size(), 1, "step.no_duplicate_spawn_sfx")
	_expect_eq(p.cooldown_a, 0, "step.cooldown_a_1_to_0")
	_expect_eq(p.cooldown_b, 1, "step.cooldown_b_still_1")

	# Use delay=1 states for remaining transitions; cooldown_b now decrements when cooldown_a == 0
	p.bind_template("Pet/Test", 1, _make_states(16, 1))
	p.set_state_and_reset(8)
	_expect_eq(p.step_anim(), 2, "step.state8_end")
	_expect_eq(p.state, 2, "step.state8_to_2")
	_expect_eq(p.cooldown_b, 0, "step.cooldown_b_1_to_0")

	# State 13 -> 14 -> 2
	p.set_state_and_reset(13)
	p.step_anim()
	_expect_eq(p.state, 14, "step.state13_to_14")
	p.step_anim()
	_expect_eq(p.state, 2, "step.state14_to_2")

	# State 1 -> valid = false
	p.set_state_and_reset(1)
	p.step_anim()
	_expect_eq(p.is_valid, false, "step.state1_invalid")


class _MockPetProxy extends RefCounted:
	var cmd: int = 0
	var dir: int = 2
	var dist: int = 4
	var target_col: int = 3
	var target_row: int = 4
	var cmd_calls: int = 0
	var move_calls: int = 0

	func get_pet_command(_pet: GOPet) -> int:
		cmd_calls += 1
		return cmd

	func get_pet_move_step(_pet: GOPet) -> Dictionary:
		move_calls += 1
		return {"ok": true, "dir": dir, "dist": dist}

	func get_pet_jump_target(_pet: GOPet) -> Array:
		return [true, target_col, target_row]


func _test_update_controller_and_helpers() -> void:
	var grid := TileGrid.new(15, 13)
	var owner := GameObject.new()
	owner.set_valid(true)

	# Null proxy safety
	var p := GOPet.new()
	p.owner = owner
	p.bind_map(grid)
	p.set_valid(true)
	p.set_pos(40, 79)
	p.set_state_and_reset(10)
	p.update_controller()
	_expect_eq(p.state, 10, "ctrl.null_proxy_safe")

	# Dictionary of Callables: cmd == 0 (StopMove) unmounted & mounted
	var dict_state := {"cmd": 0, "dir": 2, "dist": 4, "col": 3, "row": 4, "cmd_calls": 0, "move_calls": 0}
	p.behavior_proxy = {
		"get_pet_command": func(_pet: GOPet) -> int:
			dict_state["cmd_calls"] = int(dict_state["cmd_calls"]) + 1
			return int(dict_state["cmd"]),
		"get_pet_move_step": func(_pet: GOPet) -> Dictionary:
			dict_state["move_calls"] = int(dict_state["move_calls"]) + 1
			return {"ok": true, "dir": int(dict_state["dir"]), "dist": int(dict_state["dist"])},
		"get_pet_jump_target": func(_pet: GOPet) -> Array:
			return [true, int(dict_state["col"]), int(dict_state["row"])],
	}

	# cmd == 0 while state == 10 (dir = 1) -> state = 1 + 5 = 6
	p.set_state_and_reset(10)
	p.update_controller()
	_expect_eq(p.state, 6, "ctrl.cmd0_unmounted_10_to_6")

	# cmd == 0 while state == 20 (mounted, dir = 1) -> state = 1 + 15 = 16, sub_layer_1.state = 1 + 4 = 5
	p.set_state_and_reset(20)
	p.update_controller()
	_expect_eq(p.state, 16, "ctrl.cmd0_mounted_20_to_16")
	_expect_eq(p.sub_layer_1.state, 5, "ctrl.cmd0_mounted_sublayer_5")

	# cmd == 1 (MoveStep): blocked by cooldown_a > 0 or cooldown_b > 0
	dict_state["cmd"] = 1
	p.set_state_and_reset(2)
	p.cooldown_a = 1
	p.update_controller()
	_expect_eq(p.state, 2, "ctrl.cmd1_blocked_by_cooldown_a")
	_expect_eq(p.get_pos(), Vector2i(40, 79), "ctrl.cmd1_blocked_no_move")

	p.cooldown_a = 0
	p.cooldown_b = 1
	p.update_controller()
	_expect_eq(p.state, 2, "ctrl.cmd1_blocked_by_cooldown_b")

	# cmd == 1 with clear cooldowns: dir=2 (+X), dist=4 -> state = 11 (2+9), pos = (44, 79)
	p.cooldown_b = 0
	p.update_controller()
	_expect_eq(p.state, 11, "ctrl.cmd1_sets_state_11")
	_expect_eq(p.move_dir, 2, "ctrl.cmd1_move_dir_2")
	_expect_eq(p.get_pos(), Vector2i(44, 79), "ctrl.cmd1_moves_4px_right")

	# Object proxy: cmd == 2 (jump target) normal vs mounted, plus state 13/14 early skip
	var obj_proxy := _MockPetProxy.new()
	p.behavior_proxy = obj_proxy

	# Normal state == 2 -> cmd == 2 -> sets jump_target=(3, 4), state=13 without SetMountedOrHiddenMode(0)
	obj_proxy.cmd = 2
	p.set_state_and_reset(2)
	p.fade_hide_pending = 0
	p.cooldown_b = 0
	p.update_controller()
	_expect_eq(p.jump_target_col, 3, "ctrl.cmd2_col_3")
	_expect_eq(p.jump_target_row, 4, "ctrl.cmd2_row_4")
	_expect_eq(p.state, 13, "ctrl.cmd2_normal_state_13")
	_expect_eq(p.cooldown_b, 0, "ctrl.cmd2_normal_no_cooldown_b")

	# state == 13 skips cmd branches in update_controller() (get_pet_command called, move_step skipped)
	obj_proxy.cmd = 1
	var before_cmd_calls: int = obj_proxy.cmd_calls
	var before_move_calls: int = obj_proxy.move_calls
	p.update_controller()
	_expect_eq(obj_proxy.cmd_calls, before_cmd_calls + 1, "ctrl.state13_polled_cmd")
	_expect_eq(obj_proxy.move_calls, before_move_calls, "ctrl.state13_skipped_move")
	_expect_eq(p.state, 13, "ctrl.state13_unchanged")

	# state 13 -> 14 via step_anim() (ANIM_END == 2) teleports to (40*3, 40*4+39) = (120, 199)
	p.bind_template("Pet/Test", 1, _make_states(24, 1))
	p.last_update_x = 44
	p.last_update_y = 79
	p.step_anim()
	_expect_eq(p.state, 14, "ctrl.state13_to_14")
	_expect_eq(p.get_pos(), Vector2i(120, 199), "ctrl.teleport_120_199")
	_expect_eq(p.last_update_x, 0, "ctrl.teleport_resets_last_x")
	_expect_eq(p.last_update_y, 0, "ctrl.teleport_resets_last_y")

	# state == 14 also skips cmd branches in update_controller()
	p.update_controller()
	_expect_eq(obj_proxy.move_calls, before_move_calls, "ctrl.state14_skipped_move")
	_expect_eq(p.state, 14, "ctrl.state14_unchanged")

	# Mounted state == 16 with fade_hide_pending == 1 -> cmd == 2 calls set_mounted_or_hidden_mode(0) then state=13
	p.set_mounted_or_hidden_mode(1)
	_expect_eq(p.fade_hide_pending, 1, "ctrl.mounted_fade_pending_1")
	_expect_eq(p.cooldown_a, 20, "ctrl.mounted_cooldown_a_20")
	_expect_eq(p.perm_mask, [0, 1, 0, 1], "ctrl.mounted_perm_mask")
	_expect_eq(p.sub_layer_1.is_valid, true, "ctrl.mounted_sublayer_valid")

	p.set_state_and_reset(16)
	p.cooldown_b = 0
	obj_proxy.cmd = 2
	obj_proxy.target_col = 5
	obj_proxy.target_row = 6
	p.update_controller()
	_expect_eq(p.fade_hide_pending, 0, "ctrl.cmd2_mounted_clears_fade_pending")
	_expect_eq(p.cooldown_b, 20, "ctrl.cmd2_mounted_sets_cooldown_b_20")
	_expect_eq(p.perm_mask, [1, 1, 0, 1], "ctrl.cmd2_mounted_perm_mask")
	_expect_eq(p.sub_layer_1.is_valid, false, "ctrl.cmd2_mounted_hides_sublayer")
	_expect_eq(p.state, 13, "ctrl.cmd2_mounted_state_13")
	_expect_eq(p.jump_target_col, 5, "ctrl.cmd2_mounted_col_5")
	_expect_eq(p.jump_target_row, 6, "ctrl.cmd2_mounted_row_6")
