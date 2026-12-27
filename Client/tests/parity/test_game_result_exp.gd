# Parity test for CGameResultDocument EXP / bonus logic
# @c_ref: sub_6F7DC1 @ 0x006F7DC1, sub_6F703D @ 0x006F703D, sub_6F7532 @ 0x006F7532, sub_6F6CE4 @ 0x006F6CE4
extends SceneTree

const GameResultDocument := preload("res://sim/hud/game_result_document.gd")

var _failures: int = 0
var _checks: int = 0


func _init() -> void:
	_test_clamp_exp_permille()
	_test_exp_anim_value()
	_test_exp_bar_width_and_slices()
	_test_format_exp_percent()
	_test_bonus_value()
	_test_normalize_player_slot_result()
	_test_slot_badges_and_outcome()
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


func _test_clamp_exp_permille() -> void:
	_expect_eq(GameResultDocument.clamp_exp_permille(-5), 0, "clamp_neg")
	_expect_eq(GameResultDocument.clamp_exp_permille(0), 0, "clamp_zero")
	_expect_eq(GameResultDocument.clamp_exp_permille(500), 500, "clamp_mid")
	_expect_eq(GameResultDocument.clamp_exp_permille(999), 999, "clamp_max")
	_expect_eq(GameResultDocument.clamp_exp_permille(1200), 999, "clamp_over")


func _test_exp_anim_value() -> void:
	# Unicorn emu-1 verified cases:
	_expect_eq(GameResultDocument.compute_exp_anim_value(200, 450, 100, false), 300, "emu_case1_normal")
	_expect_eq(GameResultDocument.compute_exp_anim_value(900, 150, 150, false), 50, "emu_case2_wrap_past_1000")
	_expect_eq(GameResultDocument.compute_exp_anim_value(200, 450, 100, true), 250, "emu_case3_badge3_half")
	# Boundary cases from asm (sub_6F703D @ 0x006F703D):
	_expect_eq(GameResultDocument.compute_exp_anim_value(400, 450, 100, false), 450, "clamp_at_new_exp")
	_expect_eq(GameResultDocument.compute_exp_anim_value(900, 150, 50, false), 950, "wrap_before_1000")
	_expect_eq(GameResultDocument.compute_exp_anim_value(900, 150, 300, false), 150, "wrap_clamp_at_new_exp")
	_expect_eq(GameResultDocument.compute_exp_anim_value(900, 150, 100, false), 0, "wrap_exact_1000")
	_expect_eq(GameResultDocument.compute_exp_anim_value(100, 200, -3, true), 99, "odd_neg_step_trunc_zero")


func _test_exp_bar_width_and_slices() -> void:
	_expect_eq(GameResultDocument.compute_exp_bar_width(0), 0, "bar_w_0")
	_expect_eq(GameResultDocument.compute_exp_bar_width(500), 30, "bar_w_500")
	_expect_eq(GameResultDocument.compute_exp_bar_width(999), 60, "bar_w_999")

	var s1 := GameResultDocument.compute_exp_bar_slices(500) # w = 30 -> 1 slice
	_expect_eq(s1.size(), 1, "slices_w30_count")
	_expect_eq(s1[0]["width"], 30, "slices_w30_0")

	var s2 := GameResultDocument.compute_exp_bar_slices(600) # w = 36 -> 2 slices
	_expect_eq(s2.size(), 2, "slices_w36_count")
	_expect_eq(s2[1]["offset_x"], 30, "slices_w36_1_x")
	_expect_eq(s2[1]["width"], 6, "slices_w36_1_w")

	var s3 := GameResultDocument.compute_exp_bar_slices(850) # w = 51 -> 3 slices
	_expect_eq(s3.size(), 3, "slices_w51_count")
	_expect_eq(s3[2]["offset_x"], 45, "slices_w51_2_x")
	_expect_eq(s3[2]["width"], 6, "slices_w51_2_w")

	var s4 := GameResultDocument.compute_exp_bar_slices(999) # w = 60 -> 4 slices
	_expect_eq(s4.size(), 4, "slices_w60_count")
	_expect_eq(s4[3]["offset_x"], 55, "slices_w60_3_x")
	_expect_eq(s4[3]["width"], 5, "slices_w60_3_w")


func _test_format_exp_percent() -> void:
	_expect_eq(GameResultDocument.format_exp_percent(0), "0.0%", "fmt_0")
	_expect_eq(GameResultDocument.format_exp_percent(453), "45.3%", "fmt_453")
	_expect_eq(GameResultDocument.format_exp_percent(999), "99.9%", "fmt_999")
	_expect_eq(GameResultDocument.format_exp_percent(1000), "100%", "fmt_1000")


func _test_bonus_value() -> void:
	_expect_eq(GameResultDocument.compute_bonus_value(0, 100), 0, "bonus_zero_rate")
	_expect_eq(GameResultDocument.compute_bonus_value(20, 0), 0, "bonus_zero_base")
	_expect_eq(GameResultDocument.compute_bonus_value(50, 200, 100, true), 100, "bonus_bypass")
	_expect_eq(GameResultDocument.compute_bonus_value(50, 200, 50, false), 50, "bonus_scaled_50pct")


func _test_normalize_player_slot_result() -> void:
	var doc := GameResultDocument.new()
	doc.populate_result([
		{
			"slot_type": GameResultDocument.SLOT_TYPE_PLAYER,
			"prev_exp": 1200,
			"new_exp": 150,
			"sub_exp": -10,
			"level": 12,
			"bonus_exp": 40,
			"lucci_reward": 350,
		},
		{
			"slot_type": 99,
		},
	], 1)
	_expect_eq(doc.winning_team, 1, "doc_win_team")
	_expect_eq(doc.player_rows.size(), 2, "doc_row_count")
	_expect_eq(doc.player_rows[0]["prev_exp"], 999, "doc_prev_clamped")
	_expect_eq(doc.player_rows[0]["new_exp"], 150, "doc_new_kept")
	_expect_eq(doc.player_rows[0]["sub_exp"], 0, "doc_sub_clamped")
	_expect_eq(doc.player_rows[0]["leveled_up"], true, "doc_leveled_up")
	_expect_eq(doc.player_rows[1]["slot_type"], GameResultDocument.SLOT_TYPE_EMPTY, "doc_invalid_slot_reset")


func _test_slot_badges_and_outcome() -> void:
	# Bit 0 -> badge 1, bit 2 -> badge 3, delta > 0 -> 32, champ == 1 -> 34, MVP -> 41
	var b := GameResultDocument.compute_slot_badges({
		"slot_type": GameResultDocument.SLOT_TYPE_PLAYER,
		"badge_mask": 0b101,
		"delta_flag": 2,
		"champ_flag": 1,
	}, 3, 3, true)
	_expect_eq(b, [1, 3, 32, 34, 41], "badges_full_positive")

	var b_neg := GameResultDocument.compute_slot_badges({
		"slot_type": GameResultDocument.SLOT_TYPE_PLAYER,
		"badge_mask": 0,
		"delta_flag": -1,
		"champ_flag": -1,
	}, 0, 1, true)
	_expect_eq(b_neg, [33, 35], "badges_negative_flags")

	var b_empty := GameResultDocument.compute_slot_badges({"slot_type": GameResultDocument.SLOT_TYPE_AI, "badge_mask": 0xFF}, 0, 0, true)
	_expect_eq(b_empty.size(), 0, "badges_skip_non_player")

	# sub_6F77B5 outcome resolution (field_5230, field_5229)
	_expect_eq(GameResultDocument.resolve_local_outcome(true, 1, 2, 0), {"result_status": 0, "winner_local_idx": -1}, "outcome_spectator")
	_expect_eq(GameResultDocument.resolve_local_outcome(false, 1, 1, 0), {"result_status": 1, "winner_local_idx": -1}, "outcome_1p")
	_expect_eq(GameResultDocument.resolve_local_outcome(false, 2, 0, 2), {"result_status": 0, "winner_local_idx": 0}, "outcome_2p_p0_primary")
	_expect_eq(GameResultDocument.resolve_local_outcome(false, 2, 2, 1), {"result_status": 1, "winner_local_idx": 1}, "outcome_2p_p1_primary")
	_expect_eq(GameResultDocument.resolve_local_outcome(false, 2, 0, 1), {"result_status": 0, "winner_local_idx": -1}, "outcome_2p_both_primary")
	_expect_eq(GameResultDocument.resolve_local_outcome(false, 2, 3, 2), {"result_status": 3, "winner_local_idx": -1}, "outcome_2p_neither_primary")
