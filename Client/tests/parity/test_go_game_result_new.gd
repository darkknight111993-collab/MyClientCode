# Parity test for CGOGameResultNew layout, timing, and cell logic
# @c_ref: sub_5B29DE @ 0x005B29DE, sub_5B370C @ 0x005B370C, sub_5B33FB @ 0x005B33FB, sub_6F5FC6 @ 0x006F5FC6, sub_6F605F @ 0x006F605F
extends SceneTree

const GOGameResultNew := preload("res://sim/hud/go_game_result_new.gd")
const GameResultDocument := preload("res://sim/hud/game_result_document.gd")
const GameResultBoardView := preload("res://view/ui/game_result_board_view.gd")

var _failures: int = 0
var _checks: int = 0


func _init() -> void:
	_test_layout_lookup()
	_test_phase_thresholds()
	_test_self_panel_coords()
	_test_exp_and_score_cells()
	_test_board_view_smoke()
	_test_mode_profiles_and_sorting()
	if _failures > 0:
		printerr("FAIL: %d/%d checks failed" % [_failures, _checks])
		quit(1)
		return
	print("PASS: %d/%d checks passed" % [_checks, _checks])
	quit(0)


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	_checks += 1
	if actual != expected:
		_failures += 1
		printerr("MISMATCH [%s]: actual=%s expected=%s" % [label, str(actual), str(expected)])


func _test_layout_lookup() -> void:
	var col_ids: Array[int] = [1, 3, 5]
	var col_xs: Array[int] = [30, 100, 250]
	# Matches Unicorn emu-1 check on sub_6F5FC6 (col 5 -> 250)
	_expect_eq(GOGameResultNew.lookup_column_x(col_ids, col_xs, 5), 250, "col_x_emu_hit_5")
	_expect_eq(GOGameResultNew.lookup_column_x(col_ids, col_xs, 1), 30, "col_x_hit_1")
	_expect_eq(GOGameResultNew.lookup_column_x(col_ids, col_xs, 9), 0, "col_x_miss")

	var row_ys: Array[int] = [120, 150, 180]
	_expect_eq(GOGameResultNew.lookup_row_y(row_ys, 1), 150, "row_y_hit")
	_expect_eq(GOGameResultNew.lookup_row_y(row_ys, 5), 0, "row_y_oob")


func _test_phase_thresholds() -> void:
	_expect_eq(GOGameResultNew.is_bonus_phase(0), false, "bonus_phase_0")
	_expect_eq(GOGameResultNew.is_bonus_phase(32), false, "bonus_phase_32")
	_expect_eq(GOGameResultNew.is_bonus_phase(33), true, "bonus_phase_33")
	_expect_eq(GOGameResultNew.is_bonus_phase(65), true, "bonus_phase_65")
	_expect_eq(GOGameResultNew.is_bonus_phase(66), false, "bonus_phase_66")

	_expect_eq(GOGameResultNew.are_badges_visible(65), false, "badges_hidden_65")
	_expect_eq(GOGameResultNew.are_badges_visible(66), true, "badges_visible_66")


func _test_self_panel_coords() -> void:
	var p1 := GOGameResultNew.get_self_panel_layout(1, 0)
	_expect_eq(p1["exp"], Vector2i(232, 258), "self_1p_exp_pos")
	_expect_eq(p1["lucci"], Vector2i(402, 258), "self_1p_lucci_pos")

	var p2_0 := GOGameResultNew.get_self_panel_layout(2, 0)
	_expect_eq(p2_0["exp"], Vector2i(117, 270), "self_2p_p0_exp_pos")
	var p2_1 := GOGameResultNew.get_self_panel_layout(2, 1)
	_expect_eq(p2_1["lucci"], Vector2i(477, 270), "self_2p_p1_lucci_pos")


func _test_exp_and_score_cells() -> void:
	var row := {"prev_exp": 900, "new_exp": 150, "bonus_exp": 250, "is_self": true}
	var c_gauge := GOGameResultNew.build_exp_cell(row, 150, false) # tick 150 % 66 = 18 < 33 -> gauge, wrap -> 50
	_expect_eq(c_gauge["mode"], "gauge", "cell_gauge_mode")
	_expect_eq(c_gauge["value"], 50, "cell_gauge_val_wrap")
	_expect_eq(c_gauge["text"], "5.0%", "cell_gauge_text")

	var c_bonus := GOGameResultNew.build_exp_cell(row, 33, false) # bonus phase
	_expect_eq(c_bonus["mode"], "bonus", "cell_bonus_mode")
	_expect_eq(c_bonus["value"], 250, "cell_bonus_val")

	_expect_eq(GOGameResultNew.format_score_cell(120, 20, true, 10), "120", "score_normal")
	_expect_eq(GOGameResultNew.format_score_cell(120, 20, true, 40), "100 + 20", "score_bonus")
	_expect_eq(GOGameResultNew.format_score_cell(120, 20, false, 40), "120", "score_other_no_split")


func _test_board_view_smoke() -> void:
	var doc := GameResultDocument.new()
	doc.populate_result([
		{
			"slot_type": GameResultDocument.SLOT_TYPE_PLAYER,
			"name": "Hero",
			"level": 10,
			"prev_exp": 900,
			"new_exp": 150,
			"bonus_exp": 250,
			"lucci_reward": 500,
			"score_total": 120,
			"score_bonus": 20,
			"badge_mask": 0b101,
			"is_self": true,
		},
	], 0)
	var view := GameResultBoardView.new()
	view.auto_advance = false
	_expect_eq(view.assets_loaded(), true, "view_real_assets_loaded")
	_expect_eq(view.result_img_res.get_frame_count(), 196, "view_result_img_valid_frames")
	_expect_eq(view.result_img_res.get_frame_texture(0x4D) != null, true, "view_exp_bg_frame_77")
	_expect_eq(view.result_img_res.get_frame_texture(0x52) != null, true, "view_lucci_bg_frame_82")
	_expect_eq(view.pat_dlg_res.get_frame_count(), 11, "view_pat_dlg_frames")
	view.set_document(doc, 0, 1)
	_expect_eq(view.elapsed_ticks, 0, "view_init_tick")
	view.step_ticks(66)
	_expect_eq(view.elapsed_ticks, 66, "view_step_66")
	_expect_eq(GOGameResultNew.are_badges_visible(view.elapsed_ticks), true, "view_badges_visible")
	view.free()


func _test_mode_profiles_and_sorting() -> void:
	_expect_eq(GOGameResultNew.MODE_PROFILES.size(), 19, "mode_profile_count_19")
	_expect_eq(GOGameResultNew.get_mode_profile("ai_battle")["show_bonus_alt"], false, "ai_battle_no_bonus_alt")
	_expect_eq(GOGameResultNew.get_mode_profile("confused_fight")["show_top_banner"], false, "confused_no_banner")
	_expect_eq(GOGameResultNew.get_mode_profile("zombie")["row_limit"], 8, "zombie_limit_8")
	var ordered := GOGameResultNew.order_rows_for_mode([
		{"name": "A", "zombie_score": 10},
		{"name": "B", "zombie_score": 50},
		{"name": "C", "zombie_score": 30},
	], "zombie")
	_expect_eq(ordered[0]["name"], "B", "zombie_sort_first")
	_expect_eq(ordered[1]["name"], "C", "zombie_sort_second")
	_expect_eq(ordered[2]["name"], "A", "zombie_sort_third")
