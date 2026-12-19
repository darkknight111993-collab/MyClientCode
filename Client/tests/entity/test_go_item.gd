# @orig_class: CGOItem
class_name TestGOItem
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_defaults()
	_test_can_spawn_and_init()
	_test_expire_blink_and_invalidation()
	_test_step_anim_delay_arc_and_idle()
	_test_step_bounce_phases_and_wall_stop()
	_test_arc_draw_pos_truncation_and_y_sort_bias()
	_test_outline_and_field_item_bobbing()
	return _failures


func _make_states(count: int, delay: int = 2) -> Array:
	var arr: Array = []
	for _i in range(count):
		arr.append({"frames": [{"delay": delay}]})
	return arr


func _test_ctor_defaults() -> void:
	var item := GOItem.new()
	_expect_eq(item is GameObject, true, "ctor.extends_game_object")
	_expect_eq(item.alpha, 255, "ctor.alpha")
	_expect_eq(item.slot_id, -1, "ctor.slot_id")
	_expect_eq(item.item_code, -1, "ctor.item_code")
	_expect_eq(item.drop_param, -1, "ctor.drop_param")
	_expect_eq(item.is_bouncing, false, "ctor.is_bouncing")
	_expect_eq(item.expire_timer, -1, "ctor.expire_timer")


func _test_can_spawn_and_init() -> void:
	var item := GOItem.new()
	_expect_eq(item.can_spawn_item(), true, "spawn.invalid_item_always_true")
	item.set_valid(true)
	item.item_code = AssetEnums.EItemCode.ITEM_ITEM_CLOVER # 209
	_expect_eq(item.can_spawn_item(), false, "spawn.valid_clover_209_false")
	_expect_eq(item.spawn_item(null, 5, AssetEnums.EItemCode.ITEM_BOMB), false, "spawn.blocked_returns_false")

	item.item_code = AssetEnums.EItemCode.ITEM_BOMB
	_expect_eq(item.can_spawn_item(), true, "spawn.valid_bomb_0_true")

	var states := _make_states(2, 1)
	var ok := item.spawn_item(null, 3, AssetEnums.EItemCode.ITEM_BOMB, 2, -1, -1, 7, 120, 159, "Item/Bomb", states, false, 170)
	_expect_eq(ok, true, "spawn.ok")
	_expect_eq(item.slot_id, 3, "spawn.slot_id")
	_expect_eq(item.item_code, AssetEnums.EItemCode.ITEM_BOMB, "spawn.item_code")
	_expect_eq(item.arc_duration, 5, "spawn.arc_no_src")
	_expect_eq(item.src_pos_x, 120, "spawn.src_x_fallback")
	_expect_eq(item.src_pos_y, 159, "spawn.src_y_fallback")
	_expect_eq(item.state, -1, "spawn.state_drop")
	_expect_eq(item.is_valid, true, "spawn.valid")

	item.init_item(null, 4, 1, 0, 40, 79, -1, 120, 159)
	_expect_eq(item.arc_duration, 15, "init.arc_with_src")
	_expect_eq(item.src_pos_x, 40, "init.src_x")
	_expect_eq(item.src_pos_y, 79, "init.src_y")


func _test_expire_blink_and_invalidation() -> void:
	var item := GOItem.new()
	item.bind_icon(1)
	item.set_valid(true)

	# 170 -> 169 (> 166) => alpha 255
	item.expire_timer = 170
	item.update_expire_blink()
	_expect_eq(item.expire_timer, 169, "expire.170_to_169")
	_expect_eq(item.alpha, 255, "expire.alpha_255")

	# 100 -> 99 (67..166) => alpha 170
	item.expire_timer = 100
	item.update_expire_blink()
	_expect_eq(item.alpha, 170, "expire.alpha_170_mid")

	# 67 -> 66 (66 & 3 == 2 >= 2) => alpha 50; 66 -> 65 (65 & 3 == 1 < 2) => alpha 170
	item.expire_timer = 67
	item.update_expire_blink()
	_expect_eq(item.expire_timer, 66, "expire.67_to_66")
	_expect_eq(item.alpha, 50, "expire.alpha_50_blink")
	item.update_expire_blink()
	_expect_eq(item.expire_timer, 65, "expire.66_to_65")
	_expect_eq(item.alpha, 170, "expire.alpha_170_blink")

	# 1 -> 0 => expired, step_anim sets valid = false, state = 0, and returns 4
	item.expire_timer = 1
	item.state = -1
	_expect_eq(item.step_anim(), 4, "expire.step_ret_4")
	_expect_eq(item.is_expired(), true, "expire.is_expired_true")
	_expect_eq(item.is_valid, false, "expire.invalidated")
	_expect_eq(item.state, 0, "expire.resets_state_0")


func _test_step_anim_delay_arc_and_idle() -> void:
	var item := GOItem.new()
	_expect_eq(item.step_anim(), 0, "step.no_sprite_0")

	item.spawn_item(null, 1, 0, 2, -1, -1, -1, 80, 119, "Item/Bomb", _make_states(2, 1), false, -1)
	# Tick 1: spawn_delay_ticks 2 -> 1 -> early return 4, no SFX yet
	_expect_eq(item.step_anim(), 4, "step.delay_tick1_ret_4")
	_expect_eq(item.spawn_delay_ticks, 1, "step.delay_1")
	_expect_eq(item.emitted_sounds.size(), 0, "step.delay_1_no_sfx")
	_expect_eq(item.anim_index, 0, "step.delay_1_early_ret_no_arc")

	# Tick 2: spawn_delay_ticks 1 -> 0 -> emits SFX 69 and advances arc anim_index 0 -> 1
	_expect_eq(item.step_anim(), 4, "step.delay_tick2_ret_4")
	_expect_eq(item.spawn_delay_ticks, 0, "step.delay_0")
	_expect_eq(item.emitted_sounds, [GOItem.SFX_ITEM_SPAWN], "step.delay_0_sfx_69")
	_expect_eq(item.anim_index, 1, "step.delay_0_advances_arc_1")

	# Arc duration is 5; ticks 3..6 reach 5 -> state = 0
	for _i in range(4):
		_expect_eq(item.step_anim(), 4, "step.arc_ret_4")
	_expect_eq(item.state, 0, "step.arc_done_state_0")
	_expect_eq(item.anim_index, 0, "step.arc_done_non_anim_frame_0")

	# Idle with !is_animated_template returns 4 (0x005B6352)
	item.anim_counter = -3
	_expect_eq(item.step_anim(), 4, "step.non_anim_idle_ret_4")
	_expect_eq(item.anim_counter, 0, "step.non_anim_clamps_neg_counter")

	# Bobbing Y offset cycles between -3 and +3 over 60 ticks (sub_5B5940)
	item.idle_bob_tick = 0
	var min_bob: int = item.get_bob_y_offset()
	var max_bob: int = min_bob
	for _bt in range(60):
		item.step_anim()
		var by: int = item.get_bob_y_offset()
		min_bob = mini(min_bob, by)
		max_bob = maxi(max_bob, by)
	_expect_eq(min_bob, -3, "bob.min_minus_3")
	_expect_eq(max_bob, 3, "bob.max_plus_3")
	_expect_eq(item.get_bob_y_offset(), -3, "bob.wraps_60_ticks")


func _test_step_bounce_phases_and_wall_stop() -> void:
	# Path 1: Clear path phase 0 -> 1 -> 3 -> 4 -> stop on dest cell
	var item := GOItem.new()
	item.bind_icon(1)
	item.set_valid(true)
	item.is_bouncing = true
	item.bounce_phase = 0
	item.bounce_tick = 0
	item.move_dir = 2 # +X (dx = +1)
	item.bounce_pos_x = 0
	item.bounce_pos_y = 39
	item.dest_row = 0
	item.dest_col = 11 # 11 * 40 = 440

	# Phase 0: ticks 1 & 2 stay in phase 0; tick 3 transitions to phase 1 (bounce_tick=0) and moves +16px
	item.step_bounce()
	_expect_eq(item.bounce_phase, 0, "bounce.p0_tick1")
	item.step_bounce()
	_expect_eq(item.bounce_phase, 0, "bounce.p0_tick2")
	item.step_bounce()
	_expect_eq(item.bounce_phase, 1, "bounce.p0_to_p1_tick3")
	_expect_eq(item.bounce_events.has("bounce_start"), true, "bounce.emits_start")
	_expect_eq(item.bounce_pos_x, 16, "bounce.p1_tick0_px_16")

	# Phase 1: ticks 1..14 stay in phase 1 (+16 each => 15 * 16 = 240); tick 15 -> phase 3 (bounce_tick=0, +10 => 250)
	for _i in range(14):
		item.step_bounce()
	_expect_eq(item.bounce_phase, 1, "bounce.p1_tick14")
	_expect_eq(item.bounce_pos_x, 240, "bounce.p1_pos_240")
	item.step_bounce()
	_expect_eq(item.bounce_phase, 3, "bounce.p1_to_p3")
	_expect_eq(item.bounce_pos_x, 250, "bounce.p3_tick0_px_250")

	# Phase 3: ticks 1..11 stay in phase 3 (+10 each => 360); tick 12 -> phase 4 (bounce_tick=0, +10 => 370)
	for _i in range(11):
		item.step_bounce()
	_expect_eq(item.bounce_phase, 3, "bounce.p3_tick11")
	item.step_bounce()
	_expect_eq(item.bounce_phase, 4, "bounce.p3_to_p4")
	_expect_eq(item.bounce_pos_x, 370, "bounce.p4_tick0_px_370")

	# Phase 4 continues until aligned on dest (440, 39) -> stops bouncing
	for _i in range(6):
		item.step_bounce()
		_expect_eq(item.is_bouncing, true, "bounce.still_bouncing_before_dest")
	item.step_bounce() # 430 + 10 = 440 == 40 * 11
	_expect_eq(item.bounce_pos_x, 440, "bounce.dest_x_440")
	_expect_eq(item.is_bouncing, false, "bounce.stops_at_dest")
	_expect_eq(item.get_pos(), Vector2i(440, 39), "bounce.snaps_dest_pos")

	# Path 2: Wall collision during phase 1 -> snaps cell & enters phase 2
	var grid := TileGrid.new(15, 13)
	grid.set_cell(2, 1, MapEnums.ETileType.TILE_BOX, 100, 1, false) # blocked at row=1, col=2 (x=80..119)
	var item2 := GOItem.new()
	item2.set_map_grid(grid)
	item2.bind_icon(1)
	item2.set_valid(true)
	item2.is_bouncing = true
	item2.bounce_phase = 1
	item2.bounce_tick = 0
	item2.move_dir = 2 # +X
	item2.bounce_pos_x = 70
	item2.bounce_pos_y = 79 # row 1 (40*1 + 39)
	item2.step_bounce() # 70 + 16 = 86 -> cell_col = 2, cell_row = 1 (blocked!)
	_expect_eq(item2.bounce_phase, 2, "bounce_wall.enters_phase_2")
	_expect_eq(item2.bounce_tick, 0, "bounce_wall.resets_tick")
	_expect_eq(item2.bounce_pos_x, 80, "bounce_wall.snap_x_80")
	_expect_eq(item2.bounce_pos_y, 79, "bounce_wall.snap_y_79")
	_expect_eq(item2.pos_y, 49, "bounce_wall.pos_y_49")


func _test_arc_draw_pos_truncation_and_y_sort_bias() -> void:
	var item := GOItem.new()
	item.init_item(null, 0, 0, 0, 0, 100, -1, 100, 100)
	# d=15, d2=225, half_d=7
	# anim_index=0: u=-15, v4=225 -> dx = 100 + 225*(-100)/225 = 0; h_diff=-7 -> 4*int(70*49/225)-40 = 4*15-40 = 20 -> dy = 120
	item.anim_index = 0
	_expect_eq(item.get_arc_draw_pos(), Vector2i(0, 120), "arc.t0_int_trunc")

	# anim_index=1: u=-14, v4=196 -> dx = 100 + int(196*(-100)/225) = 100 - 87 = 13; h_diff=-6 -> 4*int(70*36/225)-40 = 4*11-40 = 4 -> dy = 104
	item.anim_index = 1
	_expect_eq(item.get_arc_draw_pos(), Vector2i(13, 104), "arc.t1_int_trunc")

	item.state = 0
	_expect_eq(item.get_arc_draw_pos(), Vector2i(100, 100), "arc.idle_pos")

	# CGameObject+0x64 draw_z_bias Y-sort (0x0071FAFF)
	item.set_pos(80, 120)
	item.set_draw_z_bias(0x64)
	_expect_eq(item.get_draw_z_bias(), 100, "z_bias.get")
	_expect_eq(item.get_y_sort_key(), 220, "z_bias.y_sort_key")
	item.set_draw_z_bias(-10)
	_expect_eq(item.get_y_sort_key(), 110, "z_bias.negative")


func _test_outline_and_field_item_bobbing() -> void:
	# 1. sub_89F9E0: only "SItem/*" templates are animated ObjectTable items.
	_expect_eq(GOItem.is_animated_item_template_name("SItem/TestAnim"), true, "outline.sitem_animated")
	_expect_eq(GOItem.is_animated_item_template_name("sitem/"), false, "outline.sitem_prefix_only_false")
	_expect_eq(GOItem.is_animated_item_template_name("Item/Bomb"), false, "outline.item_bomb_not_animated")
	_expect_eq(GOItem.is_animated_item_template_name("Item/Lucci"), false, "outline.item_lucci_predicate_false")

	# 2. sub_5B5940: 3-frame outline index cycles 0,0,0,1,1,1,2,2,2,0 every 9 ticks.
	var item := GOItem.new()
	item.bind_icon(GOItem.OUTLINE_FRAME_COUNT)
	item.set_valid(true)
	item.state = 0
	var seq: Array[int] = []
	for t in range(10):
		item.idle_bob_tick = t
		seq.append(item.get_outline_frame_index(GOItem.OUTLINE_FRAME_COUNT))
	_expect_eq(seq, [0, 0, 0, 1, 1, 1, 2, 2, 2, 0], "outline.cycle_3ticks_per_color")
	item.is_bouncing = true
	_expect_eq(item.get_outline_frame_index(GOItem.OUTLINE_FRAME_COUNT), 0, "outline.zero_while_bouncing")
	item.is_bouncing = false
	item.state = -1
	_expect_eq(item.get_outline_frame_index(GOItem.OUTLINE_FRAME_COUNT), 0, "outline.zero_while_arc")

	# 3. sub_8D650F / sub_8D661F: 1px 4-cardinal-neighbor outline (padded and tightly cropped).
	var padded := Image.create(3, 3, false, Image.FORMAT_RGBA8)
	padded.fill(Color(0, 0, 0, 0))
	var core_col := Color8(51, 102, 230, 255)
	padded.set_pixel(1, 1, core_col)
	var built_pad: Dictionary = CatalogDB.build_outlined_item_image(padded, GOItem.OUTLINE_COLORS[1])
	_expect_eq(int(built_pad.get("pad", -1)), 0, "outline.padded_no_expand")
	var out_pad: Image = built_pad.get("image", null) as Image
	_expect_eq(out_pad.get_pixel(1, 1), core_col, "outline.padded_preserves_center")
	_expect_eq(out_pad.get_pixel(0, 1), GOItem.OUTLINE_COLORS[1], "outline.padded_left_yellow")
	_expect_eq(out_pad.get_pixel(2, 1), GOItem.OUTLINE_COLORS[1], "outline.padded_right_yellow")
	_expect_eq(out_pad.get_pixel(1, 0), GOItem.OUTLINE_COLORS[1], "outline.padded_up_yellow")
	_expect_eq(out_pad.get_pixel(1, 2), GOItem.OUTLINE_COLORS[1], "outline.padded_down_yellow")
	_expect_eq(out_pad.get_pixel(0, 0).a, 0.0, "outline.padded_corner_transparent")

	var tight := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	tight.set_pixel(0, 0, core_col)
	var built_tight: Dictionary = CatalogDB.build_outlined_item_image(tight, GOItem.OUTLINE_COLORS[2])
	_expect_eq(int(built_tight.get("pad", -1)), 1, "outline.tight_expands_1px")
	var out_tight: Image = built_tight.get("image", null) as Image
	_expect_eq(out_tight.get_width(), 3, "outline.tight_w_3")
	_expect_eq(out_tight.get_height(), 3, "outline.tight_h_3")
	_expect_eq(out_tight.get_pixel(1, 1), core_col, "outline.tight_center")
	_expect_eq(out_tight.get_pixel(1, 0), GOItem.OUTLINE_COLORS[2], "outline.tight_up_orange")
	_expect_eq(out_tight.get_pixel(0, 0).a, 0.0, "outline.tight_corner_transparent")

	# 4. MatchController spawns regular items with is_animated_template == false (bob + outline enabled),
	# while keeping multi-state Item/Lucci coins animated to preserve Bronze/Silver/Gold states.
	var ctx := AppContext.new()
	var mc := MatchController.new(ctx)
	var bomb_it: GOItem = mc._create_field_item_obj(1, 1, AssetEnums.EItemCode.ITEM_BOMB, "Item/Bomb")
	_expect_eq(bomb_it.is_animated_template, false, "mc.bomb_item_not_animated")
	_expect_eq(bomb_it.sprite_anim_count, GOItem.OUTLINE_FRAME_COUNT, "mc.bomb_item_3_outline_frames")
	for _i in range(30):
		bomb_it.step_anim()
	_expect_eq(bomb_it.get_bob_y_offset(), 3, "mc.bomb_item_bobs_plus_3_at_t30")
	var arc_it: GOItem = mc._create_field_item_obj_arc(2, 1, AssetEnums.EItemCode.ITEM_SHOE, "Item/Shoe", 40, 79)
	_expect_eq(arc_it.is_animated_template, false, "mc.arc_shoe_not_animated")
	var coin_it: GOItem = mc._create_field_item_obj(3, 1, AssetEnums.EItemCode.ITEM_COIN_SILVER, "LucciSilver")
	_expect_eq(coin_it.is_animated_template, true, "mc.lucci_coin_keeps_animated_states")
	_expect_eq(coin_it.default_idle_state, 1, "mc.lucci_silver_state_1")

