# @orig_class: CGOBomber
class_name TestGOBomber
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_speed_and_ship_modifiers()
	_test_corner_slide_snap_and_spring_jump()
	_test_trap_overlap_pickup_snapshot_and_slow_sfx()
	_test_bomber_view_headless()
	return _failures


func _test_ctor_speed_and_ship_modifiers() -> void:
	var ctx := BomberExternalContextPreview.new()
	var b := GOBomber.new(null, ctx)
	_expect_eq(b is GOCharacter, true, "ctor.extends_go_character")
	_expect_eq(b.char_id, 255, "ctor.char_id_255")
	_expect_eq(b.ship_fuel, 168, "ctor.ship_fuel_168")
	_expect_eq(b.pos_history.size(), 18, "ctor.pos_history_18")
	_expect_eq(b.floor_blur_effects.size(), 10, "ctor.floor_blur_10")
	_expect_eq(b.shield_fx.size(), 4, "ctor.shield_fx_4")
	_expect_eq(b.external_ctx == ctx, true, "ctor.external_ctx")
	_expect_eq(b.is_normal_alive(), true, "ctor.normal_alive_true")

	# get_base_speed branches (0x0059EC93)
	b.base_speed = 5
	b.speed_cap = 9
	_expect_eq(b.get_base_speed(false), 5, "base_speed.default_5")
	b.speed_boost_active = true
	_expect_eq(b.get_base_speed(false), 9, "base_speed.boost_capped_9")
	b.slow_curse_active = true
	_expect_eq(b.get_base_speed(false), 2, "base_speed.slow_curse_2")
	b.curse_override_active = true
	b.max_speed_override = 8
	_expect_eq(b.get_base_speed(false), 8, "base_speed.curse_override_8")
	b.curse_override_active = false
	b.slow_curse_active = false
	b.speed_boost_active = false

	# Mounted ship base speed uses attr_speed[0] normal / attr_speed[1] on slow tile
	b.ship.init_ship(AssetEnums.EShipId.SHIP_AIRSHIP, 0, {"attr_speed": [7, 4]})
	b.is_mounted_ship = true
	_expect_eq(b.get_base_speed(false), 7, "base_speed.ship_normal_7")
	_expect_eq(b.get_base_speed(true), 4, "base_speed.ship_slow_4")
	b.is_mounted_ship = false

	# Speed tier bonus (0x00595CB6): +1 on anim_tick % 3 != 0 when char_id != 255 & char_speed_bonus & speed >= 6
	b.char_id = 0
	b.char_speed_bonus = true
	b.base_speed = 6
	b.anim_tick = 0
	_expect_eq(b.get_effective_speed(false), 6, "speed.tick0_6")
	b.anim_tick = 1
	_expect_eq(b.get_effective_speed(false), 7, "speed.tick1_7")
	b.anim_tick = 2
	_expect_eq(b.get_effective_speed(false), 7, "speed.tick2_7")
	b.anim_tick = 3
	_expect_eq(b.get_effective_speed(false), 6, "speed.tick3_6")

	# Ship fuel modifier (0x005A6509..42, guarded by sub_599C5D / ability 4): non-Kart ships keep full speed.
	b.is_mounted_ship = true
	b.ship_fuel = 100
	b.ship_turbo_override = false
	b.ship_ability_flags[4] = false
	_expect_eq(b.apply_ship_speed_modifiers(10), 10, "ship.non_kart_keeps_full_speed")
	b.ship_ability_flags[4] = true
	_expect_eq(b.apply_ship_speed_modifiers(6), 3, "ship.low_fuel_halves_3")
	b.ship_turbo_override = true
	_expect_eq(b.apply_ship_speed_modifiers(6), 6, "ship.low_fuel_plus_turbo_6")
	b.ship_fuel = 300
	_expect_eq(b.apply_ship_speed_modifiers(6), 12, "ship.full_fuel_turbo_12")


func _test_corner_slide_snap_and_spring_jump() -> void:
	var grid := TileGrid.new(15, 13)
	grid.set_cell(2, 2, MapEnums.ETileType.TILE_STATIC, 100, 1, false)
	var b := GOBomber.new()
	b.set_map_grid(grid)
	b.set_valid(true)

	# Horizontal corner slide: pos=(40, 90) -> top_y = 51 (top_row=1 open, bot_row=2 blocked)
	b.set_pos(40, 90)
	var slid_h: int = b.move_in_direction(GOBomberBase.DIR_RIGHT, 5)
	_expect_eq(slid_h, 5, "slide_h.moved_5")
	_expect_eq(b.pos_y, 85, "slide_h.nudged_up_85")

	# Vertical corner slide: block col 2 row 0; pos=(70, 79) -> left_col=1 open, right_col=2 blocked
	var grid2 := TileGrid.new(15, 13)
	grid2.set_cell(2, 0, MapEnums.ETileType.TILE_STATIC, 100, 1, false)
	b.set_map_grid(grid2)
	b.set_pos(70, 79)
	var slid_v: int = b.move_in_direction(GOBomberBase.DIR_UP, 5)
	_expect_eq(slid_v, 5, "slide_v.moved_5")
	_expect_eq(b.pos_x, 65, "slide_v.nudged_left_65")

	# Reverse curse swaps LEFT(0) -> RIGHT(2)
	b.set_map_grid(TileGrid.new(15, 13))
	b.set_pos(80, 79)
	b.buff_timers["reverse_curse"] = 5
	b.move_in_direction(GOBomberBase.DIR_LEFT, 4)
	_expect_eq(b.pos_x, 84, "curse.left_moves_right")
	_expect_eq(b.move_dir, GOBomberBase.DIR_RIGHT, "curse.move_dir_right")

	# Snap to tile center (0x00598C9F) returns step_x + step_y, or 0 when !is_normal_alive()
	b.is_snapping = true
	b.snap_target_x = 80
	b.snap_target_y = 79
	b.set_pos(77, 76) # dx=3, dy=3, total=6, budget=int(5*5/4)=6 -> step_x=3, step_y=3 -> ret=6
	_expect_eq(b.snap_to_tile_center(5), 6, "snap.returns_step_sum_6")
	_expect_eq(b.get_pos(), Vector2i(80, 79), "snap.reached_target")
	_expect_eq(b.is_snapping, false, "snap.cleared")

	b.is_snapping = true
	b.set_pos(77, 76)
	b.trap_bubble_state = 0
	_expect_eq(b.is_normal_alive(), false, "alive.trapped_false")
	_expect_eq(b.snap_to_tile_center(5), 0, "snap.blocked_when_not_normal_alive")
	b.trap_bubble_state = -1
	b.is_snapping = false

	# Spring jump (0x00598B26): computes jump_peak & intermediate +/-4px steps before final snap
	b.set_pos(40, 79)
	b.start_spring_jump(4, 1, 3, GOBomberBase.DIR_RIGHT)
	_expect_eq(b.jump_duration > 0, true, "jump.duration_positive")
	_expect_eq(b.jump_peak > 0, true, "jump.peak_positive")
	_expect_eq(b.jump_target_x, 160, "jump.target_x_160")
	_expect_eq(b.jump_target_y, 79, "jump.target_y_79")
	b.step_anim()
	_expect_eq(b.pos_x, 44, "jump.intermediate_step_plus_4px")
	for _i in range(b.jump_duration - 1):
		b.step_anim()
	_expect_eq(b.get_pos(), Vector2i(160, 79), "jump.landed_col4_row1")
	_expect_eq(b.jump_duration, 0, "jump.duration_cleared")


func _test_trap_overlap_pickup_snapshot_and_slow_sfx() -> void:
	var a := GOBomber.new()
	var ally := GOBomber.new()
	var enemy := GOBomber.new()
	a.set_valid(true)
	ally.set_valid(true)
	enemy.set_valid(true)
	a.team_color = GameplayEnums.ETeamColor.TEAM_RED
	ally.team_color = GameplayEnums.ETeamColor.TEAM_RED
	enemy.team_color = GameplayEnums.ETeamColor.TEAM_BLUE

	# Overlap area 19x20 = 380 < 400 -> no trigger
	a.set_pos(40, 79)
	enemy.set_pos(61, 99)
	enemy.is_trapped = true
	_expect_eq(a.check_trap_overlap(enemy), 0, "trap.380_no_trigger")
	_expect_eq(enemy.is_trapped, true, "trap.enemy_still_trapped")

	# Overlap area 20x20 = 400 >= 400 -> enemy killed (2), ally rescued (1)
	enemy.set_pos(60, 99)
	_expect_eq(a.check_trap_overlap(enemy), 2, "trap.400_enemy_pop_2")
	_expect_eq(enemy.is_dead, true, "trap.enemy_dead")
	_expect_eq(enemy.is_popped, true, "trap.enemy_popped")
	_expect_eq(enemy.is_trapped, false, "trap.enemy_untrapped")
	_expect_eq(enemy.is_normal_alive(), false, "trap.enemy_not_normal_alive")

	ally.set_pos(60, 99)
	ally.is_trapped = true
	_expect_eq(a.check_trap_overlap(ally), 1, "trap.400_ally_rescue_1")
	_expect_eq(ally.is_trapped, false, "trap.ally_rescued")
	_expect_eq(ally.is_dead, false, "trap.ally_alive")

	# Item pickup (0x0059AF45): trapped rejection, callback check, active_item_charges decrement
	a.trap_bubble_state = 0
	_expect_eq(a.on_pickup_item(AssetEnums.EItemCode.ITEM_BOMB), false, "pickup.trapped_rejected")
	_expect_eq(a.emitted_events.back().get("reason", -1), 5, "pickup.trapped_reason_5")
	a.trap_bubble_state = -1

	a.set_item_pickup_callback(func(id: int, _amt: int) -> bool: return id != AssetEnums.EItemCode.ITEM_SHIELD)
	_expect_eq(a.on_pickup_item(AssetEnums.EItemCode.ITEM_SHIELD), false, "pickup.callback_reject")
	a.set_item_pickup_callback(Callable())

	a.active_item_id = AssetEnums.EItemCode.ITEM_NIDDLE
	a.active_item_charges = 1
	a.active_item_aux = 9
	_expect_eq(a.on_pickup_item(AssetEnums.EItemCode.ITEM_NIDDLE, 1, 0), true, "pickup.charge_consume_ok")
	_expect_eq(a.active_item_id, -1, "pickup.charges_zero_clears_id")
	_expect_eq(a.active_item_charges, 0, "pickup.charges_zero")
	_expect_eq(a.active_item_aux, 0, "pickup.charges_zero_clears_aux")

	a.active_item_id = AssetEnums.EItemCode.ITEM_NIDDLE
	a.active_item_charges = 0
	_expect_eq(a.on_pickup_item(AssetEnums.EItemCode.ITEM_NIDDLE, 1, 0), false, "pickup.underflow_fails")
	_expect_eq(a.emitted_events.back().get("reason", -1), 7, "pickup.underflow_reason_7")

	_expect_eq(a.trigger_bomb_or_action(), true, "bomb.trigger_ok")
	a.clamp_pos_and_set_bound(80, 119, 13)
	_expect_eq(a.max_height_bound, 520, "clamp.bound_520")

	# Snapshot (0x005C2141): 15 keys, hitbox rect, trap_protected gated on is_popped
	a.trap_protected = true
	a.is_popped = false
	var snap: Dictionary = a.capture_state_snapshot()
	_expect_eq(snap.size(), 15, "snapshot.15_fields")
	_expect_eq(snap.get("is_null", true), false, "snapshot.is_null_false")
	_expect_eq((snap.get("hitbox", Rect2i()) as Rect2i).position.x, 80, "snapshot.hitbox_x_80")
	_expect_eq(snap.get("trap_protected", true), false, "snapshot.trap_protected_false_until_popped")
	a.is_popped = true
	_expect_eq(a.capture_state_snapshot().get("trap_protected", false), true, "snapshot.trap_protected_true_when_popped")
	a.set_pos(80, 119)
	_expect_eq(a.get_tile_hitbox(), Rect2i(80, 80, 40, 40), "hitbox.sub_594B68_40x40")
	_expect_eq(a.get_body_hitbox(), Rect2i(84, 104, 32, 15), "hitbox.sub_594B2D_32x15")
	_expect_eq(a.get_core_hitbox(false), Rect2i(90, 90, 20, 20), "hitbox.sub_5A0083_core_20x20")
	_expect_eq(a.get_core_hitbox(true), Rect2i(90, 75, 20, 35), "hitbox.sub_5A02DF_pickup_20x35")

	# Swept trap overlap (sub_716B75): trapped enemy moved fast across tiles still triggers rescue/pop on swept span
	var swept_enemy := GOBomber.new()
	swept_enemy.set_valid(true)
	swept_enemy.team_color = GameplayEnums.ETeamColor.TEAM_BLUE
	swept_enemy.is_trapped = true
	swept_enemy.set_pos(60, 119)
	swept_enemy.sync_last_update_pos()
	swept_enemy.set_pos(120, 119) # current pos alone doesn't reach area>=400, but swept rect [60..160] overlaps [80..120] completely
	_expect_eq(a.check_trap_overlap(swept_enemy), 2, "trap.sub_716B75_swept_overlap_400")

	# Flame hit (sub_702AA6 + sub_6EC9E0): 32x15 feet hitbox (sub_594B2D) vs 40x40 flame tile >= 66% (316 px^2, sub_5951F6)
	var hb_ctx := AppContext.new()
	var hb_router := StageRouter.new(hb_ctx)
	var hb_rows: Array = []
	for _r in range(5):
		var rrow: Array = []
		for _c in range(5):
			rrow.append({"ground": 0, "object": -1})
		hb_rows.append(rrow)
	var hb_mc: MatchController = hb_router.start_quick_match({"cols": 5, "rows": 5, "spawns": [[1, 1], [3, 3]], "grid": hb_rows, "items": [], "item_drop_rate": 0}, {}, "HitboxTest", 1, 100, 1)
	var tb: GOBomber = hb_mc.bombers[0]
	# Flame at (2, 1) -> tile rect (80, 40, 40, 40).
	# Grazing horizontally at x=55, y=79 -> body_hitbox (59, 64, 32, 15): inter width=11, height=15 -> 165 < 316 -> safe
	tb.set_pos(55, 79)
	tb.sync_last_update_pos()
	hb_mc._apply_blast_to_bombers(2, 1)
	_expect_eq(tb.is_trapped, false, "blast.graze_165_no_trap")
	# Just below 66% threshold at x=65, y=79 -> body_hitbox (69, 64, 32, 15): 21*15 = 315 < 316 -> safe
	tb.set_pos(65, 79)
	tb.sync_last_update_pos()
	hb_mc._apply_blast_to_bombers(2, 1)
	_expect_eq(tb.is_trapped, false, "blast.area_315_no_trap")
	# At >= 66% threshold x=66, y=79 -> body_hitbox (70, 64, 32, 15): 22*15 = 330 >= 316 -> trapped
	tb.set_pos(66, 79)
	tb.sync_last_update_pos()
	hb_mc._apply_blast_to_bombers(2, 1)
	_expect_eq(tb.is_trapped, true, "blast.area_330_traps")
	tb.trap_bubble_state = -1
	# Vertical grazing from below (x=80, y=90): feet rect (84, 75, 32, 15) only overlaps row 1 by 5px (160 < 316) -> safe
	tb.set_pos(80, 90)
	tb.sync_last_update_pos()
	hb_mc._apply_blast_to_bombers(2, 1)
	_expect_eq(tb.is_trapped, false, "blast.vertical_graze_160_no_trap")
	# Stepping deeper into row 1 (x=80, y=85): feet rect (84, 70, 32, 15) overlaps by 10px (320 >= 316) -> trapped
	tb.set_pos(80, 85)
	tb.sync_last_update_pos()
	hb_mc._apply_blast_to_bombers(2, 1)
	_expect_eq(tb.is_trapped, true, "blast.vertical_320_traps")
	tb.trap_bubble_state = -1
	# Multi-cell sum (sub_6EC9E0): straddling (1,1) and (2,1) at x=60, y=79 (240 + 240 = 480 >= 316) -> trapped
	tb.set_pos(60, 79)
	tb.sync_last_update_pos()
	hb_mc._check_flames_against_bombers({Vector2i(1, 1): true, Vector2i(2, 1): true})
	_expect_eq(tb.is_trapped, true, "blast.multi_cell_sum_480_traps")
	tb.trap_bubble_state = -1
	# Item at (2, 1) -> rect (80, 40, 40, 40). Bomber at x=52 -> core_hitbox(true) x=[62..82] intersects [80..120] -> picks up item
	tb.set_pos(52, 79)
	hb_mc.field_items.append({"col": 2, "row": 1, "item_code": AssetEnums.EItemCode.ITEM_FIRE})
	hb_mc._check_item_pickup_for_bomber(0)
	_expect_eq(hb_mc.field_items.is_empty(), true, "pickup.core_hitbox_true_collects_item")

	# Boundary bomb placement & 10x10 core blocking (sub_5950BB / sub_594AE3 / sub_59DA6F)
	tb.set_pos(59, 94)
	_expect_eq(tb.get_grid_cell(), Vector2i(1, 1), "grid_cell.boundary_59_94_is_1_1")
	tb.set_pos(60, 95)
	_expect_eq(tb.get_grid_cell(), Vector2i(2, 2), "grid_cell.boundary_60_95_is_2_2")
	tb.set_pos(59, 95)
	_expect_eq(tb.get_grid_cell(), Vector2i(1, 2), "grid_cell.boundary_59_95_is_1_2")
	_expect_eq(tb.get_bomb_core_hitbox(), Rect2i(74, 71, 10, 10), "hitbox.sub_59DA6F_bomb_core_10x10")
	_expect_eq(hb_mc.try_place_bomb(0), true, "bomb.place_at_boundary_1_2")
	_expect_eq(hb_mc.bombs[0].grid_col == 1 and hb_mc.bombs[0].grid_row == 2, true, "bomb.snapped_to_1_2")
	# Walk right off bomb until 10x10 core exits col 1 (pos_x=65 -> core=[80..89]), then walking left is blocked at 65
	tb.move_in_direction(GOBomberBase.DIR_RIGHT, 6)
	_expect_eq(tb.pos_x, 65, "bomb.walk_off_to_65")
	tb.move_in_direction(GOBomberBase.DIR_LEFT, 5)
	_expect_eq(tb.pos_x, 65, "bomb.reentry_blocked_at_core_edge_65")
	# Walking down from (1, 1) toward bomb at (1, 2) stops at core bottom edge (pos_y=94 -> 94-15=79)
	tb.set_pos(40, 79)
	tb.move_in_direction(GOBomberBase.DIR_DOWN, 20)
	_expect_eq(tb.pos_y, 94, "bomb.approach_down_stops_at_94")
	hb_mc.bombs.clear()
	hb_mc.bomb_fuses.clear()

	# Slow-tile SFX: 49 on enter, 48 on exit
	a.is_popped = false
	a.emitted_sounds.clear()
	a.set_slow_tile_callback(func(_c: int, _r: int) -> bool: return true)
	a.step_anim()
	a.set_slow_tile_callback(func(_c: int, _r: int) -> bool: return false)
	a.step_anim()
	_expect_eq(a.emitted_sounds, [GOBomber.SFX_SLOW_TILE_ENTER, GOBomber.SFX_SLOW_TILE_EXIT], "slow.sfx_49_enter_48_exit")


func _test_bomber_view_headless() -> void:
	var b := GOBomber.new()
	b.set_valid(true)
	b.set_pos(120, 159)
	b.sync_last_update_pos()
	b.invuln_timer = 3 # odd -> invuln_blink true (alpha 0.5)
	b.buff_timers["shield"] = 10

	var view := GOBomberView.new()
	view._ready()
	view.bind_bomber(b, null)
	view.sync_from_sim(0)
	_expect_eq(view.visible, true, "view.visible_true")
	_expect_eq(is_equal_approx(view.modulate.a, 0.5), true, "view.invuln_alpha_0_5")
	_expect_eq(view._shield_sprite.visible, false, "view.shield_hidden_without_catalog")

	b.overlay_hidden = true
	view.sync_from_sim(0)
	_expect_eq(view.visible, false, "view.overlay_hidden_false")
	view.free()

	# MotionBlur trail counts, AdvMotionBlur +1 speed tier, and FloorEffect101 trigger
	var mb_b := GOBomber.new()
	mb_b.set_valid(true)
	mb_b.char_id = 0
	mb_b.set_pos(80, 119)
	mb_b.blur_type = GOMotionBlur.BLUR_RAINBOW
	mb_b.base_speed = 5
	_expect_eq(mb_b.get_motion_blur_trail_count(5), 0, "blur.speed5_0")
	_expect_eq(mb_b.get_motion_blur_trail_count(6), 3, "blur.speed6_normal_3")
	_expect_eq(mb_b.get_motion_blur_trail_count(8), 4, "blur.speed8_normal_4")
	mb_b.adv_motion_blur = true
	mb_b.base_speed = 6
	mb_b.anim_tick = 1
	_expect_eq(mb_b.get_effective_speed(false), 7, "blur.adv_speed6_tick1_7")
	_expect_eq(mb_b.get_motion_blur_trail_count(6), 10, "blur.speed6_adv_10")
	_expect_eq(mb_b.get_motion_blur_trail_count(8), 12, "blur.speed8_adv_12")
	mb_b.blur_type = GOMotionBlur.BLUR_FLOOR_FOOTPRINT
	mb_b.move_input_dir = GOBomberBase.DIR_RIGHT
	mb_b.step_anim()
	var any_floor: bool = false
	for fl in mb_b.floor_blur_effects:
		if fl.is_valid:
			any_floor = true
			break
	_expect_eq(any_floor, true, "blur.floor101_triggered_on_move")

