# Test for MockMatchRewardServer -> GameResultDocument -> GameResultBoardView flow.
extends SceneTree

const MockMatchRewardServer := preload("res://sim/hud/mock_match_reward_server.gd")
const GameResultDocument := preload("res://sim/hud/game_result_document.gd")
const GameResultBoardView := preload("res://view/ui/game_result_board_view.gd")
const GameStageScript := preload("res://sim/game_stage.gd")

var _failures: int = 0
var _checks: int = 0


func _init() -> void:
	_test_normal_match()
	_test_level_up_wrap()
	_test_multi_level_up()
	_test_lucci_cap()
	_test_doc_and_view_integration()
	_test_game_stage_wire()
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


func _test_normal_match() -> void:
	var acc := {"user_id": "Bazzi", "level": 1, "exp": 10, "lucci": 100, "lucci_limit_multiplier": 1}
	var row := MockMatchRewardServer.settle_player_match(acc, {"is_win": false, "kills": 1, "deaths": 2, "is_self": true})
	# Lv.1 req=100; gain = 25 + 15 = 40; raw 10 -> 50 => permille 100 -> 500
	_expect_eq(row["prev_exp"], 100, "normal_prev_exp")
	_expect_eq(row["new_exp"], 500, "normal_new_exp")
	_expect_eq(row["level"], 1, "normal_level")
	_expect_eq(row["leveled_up"], false, "normal_no_levelup")
	_expect_eq(row["lucci_reward"], 130, "normal_lucci_reward")
	_expect_eq(acc["lucci"], 230, "normal_acc_lucci")


func _test_level_up_wrap() -> void:
	var acc := {"user_id": "Dao", "level": 1, "exp": 85, "lucci": 0}
	var row := MockMatchRewardServer.settle_player_match(acc, {"is_win": true, "kills": 0, "is_self": true})
	# Lv.1 req=100; gain=60 -> raw 145 -> Lv.2 req=150, remain=45 => prev=850, new=300
	_expect_eq(row["prev_exp"], 850, "lvup_prev_exp")
	_expect_eq(row["new_exp"], 300, "lvup_new_exp")
	_expect_eq(row["level"], 2, "lvup_new_level")
	_expect_eq(row["leveled_up"], true, "lvup_flag")
	_expect_eq(GameResultDocument.is_level_up_row(row["prev_exp"], row["new_exp"]), true, "lvup_triggers_wrap")


func _test_multi_level_up() -> void:
	var acc := {"user_id": "Marid", "level": 1, "exp": 0, "lucci": 0}
	# win(60) + 10 kills(150) = 210, +50% bonus = 315; Lv1(100) + Lv2(150) = 250 -> Lv3 remain 65 (req 200) => 325
	var row := MockMatchRewardServer.settle_player_match(acc, {"is_win": true, "kills": 10, "bonus_exp_pct": 50})
	_expect_eq(row["level"], 3, "multi_lvup_level")
	_expect_eq(row["new_raw_exp"], 65, "multi_lvup_raw")
	_expect_eq(row["new_exp"], 325, "multi_lvup_permille")


func _test_lucci_cap() -> void:
	var acc := {"user_id": "Rich", "level": 5, "exp": 0, "lucci": 2999950, "lucci_limit_multiplier": 1}
	var row := MockMatchRewardServer.settle_player_match(acc, {"is_win": true, "kills": 2})
	_expect_eq(row["lucci_reward"], 300, "cap_reward_kept")
	_expect_eq(acc["lucci"], 3000000, "cap_clamped_3m")


func _test_doc_and_view_integration() -> void:
	var accs: Array[Dictionary] = [
		{"user_id": "P1", "level": 1, "exp": 80, "lucci": 50},
		{"user_id": "P2", "level": 2, "exp": 30, "lucci": 50},
	]
	var stats: Array[Dictionary] = [
		{"is_win": true, "kills": 2, "is_self": true},
		{"is_win": false, "kills": 0, "is_self": false},
	]
	var doc := MockMatchRewardServer.build_match_result_doc(accs, stats, 0)
	_expect_eq(doc.player_rows.size(), 2, "doc_rows_2")
	_expect_eq(doc.winning_team, 0, "doc_win_team")
	var view := GameResultBoardView.new()
	view.auto_advance = false
	view.set_document(doc, 0, 1)
	_expect_eq(view.assets_loaded(), true, "view_assets_ok")
	view.free()


func _test_game_stage_wire() -> void:
	var stage := GameStageScript.new()
	var accs: Array[Dictionary] = [{"user_id": "Self", "level": 1, "exp": 90, "lucci": 100}]
	var stats: Array[Dictionary] = [{"is_win": true, "kills": 1, "is_self": true}]
	var doc: RefCounted = stage.apply_mock_match_rewards(accs, stats, 0)
	_expect_eq(stage.result_document == doc, true, "stage_doc_assigned")
	_expect_eq(doc.player_rows[0]["leveled_up"], true, "stage_row_lvup")
	# Simulate opcode 192 packet carrying pre-settled server rows
	var handled: bool = stage.on_packet(192, {
		"result": 0,
		"winning_team": 1,
		"result_rows": [{"slot_type": GameResultDocument.SLOT_TYPE_PLAYER, "prev_exp": 200, "new_exp": 600, "level": 3, "lucci_reward": 250}],
	})
	_expect_eq(handled, true, "stage_pkt_192_handled")
	_expect_eq(stage.result_document.winning_team, 1, "stage_pkt_192_win_team")
	_expect_eq(stage.result_document.player_rows[0]["new_exp"], 600, "stage_pkt_192_new_exp")

	# Attach GameResultBoardView via GameResultDlgView.open_from_document
	var dlg := preload("res://view/stage/result/game_result_dlg_view.gd").new()
	dlg.open_from_document(doc, 1, 0)
	_expect_eq(dlg._board_view != null, true, "dlg_board_view_created")
	_expect_eq(dlg._board_view.visible, true, "dlg_board_view_visible")
	_expect_eq(dlg._board_view.assets_loaded(), true, "dlg_board_view_assets_loaded")
	dlg.free()
