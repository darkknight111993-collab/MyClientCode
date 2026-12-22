# @orig_class: CGameStage
class_name TestGameStage
extends RefCounted

var _failures: Array[String] = []
var _mock_ms: int = 0
var _sub_ticks: Array[int] = []


func _now() -> int:
	return _mock_ms


func _on_sub_tick(tick_id: int) -> void:
	_sub_ticks.append(tick_id)


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_sub_ticks.clear()
	_test_ctor_and_intro()
	_test_active_match_countdown_and_result()
	_test_pause_guard()
	_test_remaining_match_ms_with_freeze_and_pause()
	_test_unicorn_cases_024()
	_test_bgm_and_advance_and_teams()
	_test_end_to_end_stage_orchestration()
	_test_backward_compat_standalone_and_hidden_catch()
	_test_bomber_factory_and_stage_spawn()
	return _failures


func _test_ctor_and_intro() -> void:
	_mock_ms = 1000
	var gs := GameStage.new(_now)
	_expect_eq(gs.stage_id, 4, "ctor.stage_id")
	_expect_eq(gs.round_state, StageEnums.EGameRoundState.ROUND_INTRO, "ctor.round_state")
	_expect_eq(gs.match_tick_count, 0, "ctor.match_tick_count")
	_expect_eq(gs.match_paused, false, "ctor.match_paused")

	gs.on_enter(1000)
	_expect_eq(gs.intro_ready_sent, false, "enter.intro_ready_false")
	gs.on_update(1, 1, 1030)
	_expect_eq(gs.intro_ready_sent, true, "intro.ready_sent")
	_expect_eq(gs.match_tick_count, 0, "intro.no_match_tick")


func _test_active_match_countdown_and_result() -> void:
	_mock_ms = 1000
	var gs := GameStage.new(_now)
	gs.set_sub_tick_callback(_on_sub_tick)
	gs.on_enter(1000)
	gs.start_match(15000, 0)
	_expect_eq(gs.round_state, StageEnums.EGameRoundState.ROUND_PLAYING, "start.round_state")

	_mock_ms = 6000 # remaining = 10000ms (outside 1001..9999)
	gs.on_update(1, 1, 6000)
	_expect_eq(gs.get_remaining_match_ms(), 10000, "rem.10000")
	_expect_eq(gs.emitted_sounds.size(), 0, "sfx.not_at_10000")

	_mock_ms = 6001 # remaining = 9999ms (inside 1001..9999)
	gs.on_update(1, 2, 6001)
	_expect_eq(gs.get_remaining_match_ms(), 9999, "rem.9999")
	_expect_eq(gs.emitted_sounds, [165], "sfx.emits_165")

	_mock_ms = 16000 # remaining = 0
	gs.on_update(1, 3, 16000)
	_expect_eq(gs.get_remaining_match_ms(), 0, "rem.0")
	_expect_eq(gs.round_state, StageEnums.EGameRoundState.ROUND_RESULT, "end.round_result")


func _test_pause_guard() -> void:
	_sub_ticks.clear()
	_mock_ms = 1000
	var gs := GameStage.new(_now)
	gs.set_sub_tick_callback(_on_sub_tick)
	gs.on_enter(1000)
	gs.start_match(15000, 0)
	gs.match_paused = true

	_mock_ms = 2000
	gs.on_update(3, 10, 2000)
	_expect_eq(gs.match_tick_count, 1, "pause.match_tick_count")
	_expect_eq(_sub_ticks.size(), 0, "pause.skips_sub_ticks")


func _test_remaining_match_ms_with_freeze_and_pause() -> void:
	_mock_ms = 1000
	var gs := GameStage.new(_now)
	gs.on_enter(1000)
	gs.start_match(15000, 0)

	_mock_ms = 6000
	_expect_eq(gs.get_remaining_match_ms(), 10000, "rem_sync.base_5000_elapsed")

	# Freeze at elapsed=5000 for 1000ms -> remaining stays 10000 while frozen
	gs.match_clock.freeze(1000, 5000)
	_mock_ms = 6500
	_expect_eq(gs.get_remaining_match_ms(), 10000, "rem_sync.while_frozen")

	# Auto-unfreeze at 7001 -> clock_start_ms=2000, elapsed=5001 -> remaining=9999
	_mock_ms = 7001
	_expect_eq(gs.get_remaining_match_ms(), 9999, "rem_sync.after_auto_unfreeze")

	# Early unfreeze clamp (no jump backward/forward)
	_mock_ms = 8000 # elapsed=6000, remaining=9000
	gs.match_clock.freeze(1000, 6000)
	_mock_ms = 8500
	_expect_eq(gs.get_remaining_match_ms(), 9000, "rem_sync.second_freeze_held")
	gs.match_clock.unfreeze()
	_expect_eq(gs.get_remaining_match_ms(), 9000, "rem_sync.after_early_unfreeze")

	# Pause/resume adds match_clock.get_paused_ms() into total_paused_ms
	gs.match_clock.pause()
	_mock_ms = 9700
	gs.match_clock.resume()
	_expect_eq(gs.match_clock.get_paused_ms(), 1200, "rem_sync.paused_ms_1200")
	_expect_eq(gs.get_remaining_match_ms(), 9000, "rem_sync.after_pause_resume")


func _strategy_tag(strat: GameStrategy) -> String:
	if strat is RPGGameStrategy:
		return "rpg"
	if strat is MonSeason2GameStrategy:
		return "mon_season2"
	if strat is ConfusedFightGameStrategy:
		return "confused_fight"
	if strat is NormalGameStrategy:
		return "normal_%d" % (strat as NormalGameStrategy).super_fighter_variant
	return "unknown"


func _test_unicorn_cases_024() -> void:
	# 1. is_mon_season2_theme (7 Unicorn cases, 0x00988CCC)
	var mon2_cases: Array = [
		{"name": "mon2_-1", "map_theme_id": -1, "expected": false},
		{"name": "mon2_0", "map_theme_id": 0, "expected": false},
		{"name": "mon2_112", "map_theme_id": 112, "expected": false},
		{"name": "mon2_113", "map_theme_id": 113, "expected": true},
		{"name": "mon2_114", "map_theme_id": 114, "expected": false},
		{"name": "mon2_115", "map_theme_id": 115, "expected": true},
		{"name": "mon2_116", "map_theme_id": 116, "expected": false},
	]
	for c_v in mon2_cases:
		var c: Dictionary = c_v as Dictionary
		_expect_eq(GameStage.is_mon_season2_theme(int(c["map_theme_id"])), bool(c["expected"]), "uc.%s" % c["name"])

	# 2. select_context (5 Unicorn cases, 0x00704E16)
	var sel_cases: Array = [
		{"name": "valid_0_of_2", "count": 2, "requested_idx": 0, "expected_changed": true, "expected_idx": 0, "expected_ctx_tag": "ctx0"},
		{"name": "valid_1_of_2", "count": 2, "requested_idx": 1, "expected_changed": true, "expected_idx": 1, "expected_ctx_tag": "ctx1"},
		{"name": "invalid_neg1_of_2", "count": 2, "requested_idx": -1, "expected_changed": false, "expected_idx": -1, "expected_ctx_tag": "unchanged"},
		{"name": "invalid_2_of_2", "count": 2, "requested_idx": 2, "expected_changed": false, "expected_idx": -1, "expected_ctx_tag": "unchanged"},
		{"name": "empty_idx_0", "count": 0, "requested_idx": 0, "expected_changed": false, "expected_idx": -1, "expected_ctx_tag": "unchanged"},
	]
	for c_v in sel_cases:
		var c: Dictionary = c_v as Dictionary
		var gs := GameStage.new(_now)
		gs.active_context_index = -1
		gs.game_context = null
		gs.game_contexts.clear()
		var cnt: int = int(c["count"])
		for i in range(cnt):
			var gc := GameContext.new()
			gc.map_name = "ctx%d" % i
			gs.game_contexts.append(gc)
		var changed: bool = gs.select_context(int(c["requested_idx"]))
		_expect_eq(changed, bool(c["expected_changed"]), "uc.%s.changed" % c["name"])
		_expect_eq(gs.active_context_index, int(c["expected_idx"]), "uc.%s.idx" % c["name"])
		var tag: String = gs.get_active_context().map_name if gs.get_active_context() != null else "unchanged"
		_expect_eq(tag, str(c["expected_ctx_tag"]), "uc.%s.ctx_tag" % c["name"])

	# 3. is_bonus_active (8 Unicorn cases, 0x006FFFF5)
	var bonus_cases: Array = [
		{"name": "bonus_0_state_0", "ctx_is_bonus": false, "bonus_swap_state": 0, "expected": false},
		{"name": "bonus_0_state_1", "ctx_is_bonus": false, "bonus_swap_state": 1, "expected": false},
		{"name": "bonus_0_state_2", "ctx_is_bonus": false, "bonus_swap_state": 2, "expected": false},
		{"name": "bonus_0_state_3", "ctx_is_bonus": false, "bonus_swap_state": 3, "expected": false},
		{"name": "bonus_1_state_0", "ctx_is_bonus": true, "bonus_swap_state": 0, "expected": false},
		{"name": "bonus_1_state_1", "ctx_is_bonus": true, "bonus_swap_state": 1, "expected": true},
		{"name": "bonus_1_state_2", "ctx_is_bonus": true, "bonus_swap_state": 2, "expected": false},
		{"name": "bonus_1_state_3", "ctx_is_bonus": true, "bonus_swap_state": 3, "expected": false},
	]
	for c_v in bonus_cases:
		var c: Dictionary = c_v as Dictionary
		var gs := GameStage.new(_now)
		var gc := gs.ensure_game_context()
		gc.is_bonus_context = bool(c["ctx_is_bonus"])
		gs.bonus_swap_state = int(c["bonus_swap_state"])
		_expect_eq(gs.is_bonus_active(), bool(c["expected"]), "uc.%s" % c["name"])

	# 4. step_screen_shake (14 Unicorn cases, 0x0070151D)
	var shake_cases: Array = [
		{"name": "shake_amp4_t0", "amp": 4, "ticks_before": 0, "expected_ticks_after": 0, "expected_dx": 0, "expected_dy": 0},
		{"name": "shake_amp4_t1", "amp": 4, "ticks_before": 1, "expected_ticks_after": 0, "expected_dx": 0, "expected_dy": 0},
		{"name": "shake_amp4_t2", "amp": 4, "ticks_before": 2, "expected_ticks_after": 1, "expected_dx": 4, "expected_dy": 4},
		{"name": "shake_amp4_t3", "amp": 4, "ticks_before": 3, "expected_ticks_after": 2, "expected_dx": 4, "expected_dy": 4},
		{"name": "shake_amp4_t4", "amp": 4, "ticks_before": 4, "expected_ticks_after": 3, "expected_dx": 4, "expected_dy": -4},
		{"name": "shake_amp4_t5", "amp": 4, "ticks_before": 5, "expected_ticks_after": 4, "expected_dx": 4, "expected_dy": -4},
		{"name": "shake_amp4_t6", "amp": 4, "ticks_before": 6, "expected_ticks_after": 5, "expected_dx": 4, "expected_dy": -4},
		{"name": "shake_amp4_t7", "amp": 4, "ticks_before": 7, "expected_ticks_after": 6, "expected_dx": -4, "expected_dy": 4},
		{"name": "shake_amp4_t8", "amp": 4, "ticks_before": 8, "expected_ticks_after": 7, "expected_dx": -4, "expected_dy": 4},
		{"name": "shake_amp4_t10", "amp": 4, "ticks_before": 10, "expected_ticks_after": 9, "expected_dx": 0, "expected_dy": -4},
		{"name": "shake_amp4_t25", "amp": 4, "ticks_before": 25, "expected_ticks_after": 24, "expected_dx": 4, "expected_dy": 4},
		{"name": "shake_amp2_t6", "amp": 2, "ticks_before": 6, "expected_ticks_after": 5, "expected_dx": 2, "expected_dy": -2},
		{"name": "shake_amp2_t13", "amp": 2, "ticks_before": 13, "expected_ticks_after": 12, "expected_dx": -2, "expected_dy": -2},
		{"name": "shake_amp2_t22", "amp": 2, "ticks_before": 22, "expected_ticks_after": 21, "expected_dx": -2, "expected_dy": 0},
	]
	for c_v in shake_cases:
		var c: Dictionary = c_v as Dictionary
		var gs := GameStage.new(_now)
		gs.shake_amplitude = int(c["amp"])
		gs.shake_ticks = int(c["ticks_before"])
		gs.shake_offset = Vector2i.ZERO
		gs.step_screen_shake()
		_expect_eq(gs.shake_ticks, int(c["expected_ticks_after"]), "uc.%s.ticks" % c["name"])
		_expect_eq(gs.shake_offset, Vector2i(int(c["expected_dx"]), int(c["expected_dy"])), "uc.%s.offset" % c["name"])

	# 5. create_strategy_c (9 Unicorn cases, 0x00700F05)
	var strat_cases: Array = [
		{"name": "rpg_17", "cpp_game_type": 17, "map_theme_id": 1, "is_bonus_stage": false, "local_player_count": 1, "expected_strategy": "rpg", "expected_chat_rect": [25, 413, 442, 66], "expected_chat_input_rect": [27, 481, 570, 12], "expected_notice_rect": [145, 7, 565, 12], "expected_chat_bg_asset": "RPG/RPG_ChatBg"},
		{"name": "bonus_overrides_sf", "cpp_game_type": 18, "map_theme_id": 113, "is_bonus_stage": true, "local_player_count": 2, "expected_strategy": "normal_0", "expected_chat_rect": [25, 463, 442, 66], "expected_chat_input_rect": [25, 539, 438, 12], "expected_notice_rect": [647, 38, 140, 12], "expected_chat_bg_asset": ""},
		{"name": "sf_18", "cpp_game_type": 18, "map_theme_id": 1, "is_bonus_stage": false, "local_player_count": 1, "expected_strategy": "normal_1", "expected_chat_rect": [25, 463, 442, 66], "expected_chat_input_rect": [25, 539, 438, 12], "expected_notice_rect": [647, 38, 140, 12], "expected_chat_bg_asset": ""},
		{"name": "sf_21", "cpp_game_type": 21, "map_theme_id": 114, "is_bonus_stage": false, "local_player_count": 1, "expected_strategy": "normal_1", "expected_chat_rect": [25, 463, 442, 66], "expected_chat_input_rect": [25, 539, 438, 12], "expected_notice_rect": [647, 38, 140, 12], "expected_chat_bg_asset": ""},
		{"name": "sf_25", "cpp_game_type": 25, "map_theme_id": 113, "is_bonus_stage": false, "local_player_count": 2, "expected_strategy": "normal_1", "expected_chat_rect": [25, 463, 442, 66], "expected_chat_input_rect": [25, 539, 438, 12], "expected_notice_rect": [647, 38, 140, 12], "expected_chat_bg_asset": ""},
		{"name": "mon2_113_1p", "cpp_game_type": 0, "map_theme_id": 113, "is_bonus_stage": false, "local_player_count": 1, "expected_strategy": "mon_season2", "expected_chat_rect": [25, 457, 442, 66], "expected_chat_input_rect": [27, 525, 570, 12], "expected_notice_rect": [145, 7, 462, 12], "expected_chat_bg_asset": ""},
		{"name": "mon2_115_2p", "cpp_game_type": 0, "map_theme_id": 115, "is_bonus_stage": false, "local_player_count": 2, "expected_strategy": "mon_season2", "expected_chat_rect": [25, 442, 442, 66], "expected_chat_input_rect": [27, 500, 570, 12], "expected_notice_rect": [145, 7, 462, 12], "expected_chat_bg_asset": ""},
		{"name": "confused_114", "cpp_game_type": 0, "map_theme_id": 114, "is_bonus_stage": false, "local_player_count": 1, "expected_strategy": "confused_fight", "expected_chat_rect": [25, 463, 442, 66], "expected_chat_input_rect": [25, 539, 438, 12], "expected_notice_rect": [647, 38, 140, 12], "expected_chat_bg_asset": ""},
		{"name": "normal_default", "cpp_game_type": 0, "map_theme_id": 1, "is_bonus_stage": false, "local_player_count": 1, "expected_strategy": "normal_0", "expected_chat_rect": [25, 463, 442, 66], "expected_chat_input_rect": [25, 539, 438, 12], "expected_notice_rect": [647, 38, 140, 12], "expected_chat_bg_asset": ""},
	]
	for c_v in strat_cases:
		var c: Dictionary = c_v as Dictionary
		var gs := GameStage.new(_now)
		var st: GameStrategy = gs.create_strategy_c(int(c["cpp_game_type"]), int(c["map_theme_id"]), bool(c["is_bonus_stage"]), int(c["local_player_count"]))
		var cr: Array = c["expected_chat_rect"] as Array
		var cir: Array = c["expected_chat_input_rect"] as Array
		var nr: Array = c["expected_notice_rect"] as Array
		_expect_eq(_strategy_tag(st), str(c["expected_strategy"]), "uc.%s.strategy" % c["name"])
		_expect_eq(gs.chat_rect, Rect2i(int(cr[0]), int(cr[1]), int(cr[2]), int(cr[3])), "uc.%s.chat_rect" % c["name"])
		_expect_eq(gs.chat_input_rect, Rect2i(int(cir[0]), int(cir[1]), int(cir[2]), int(cir[3])), "uc.%s.chat_input_rect" % c["name"])
		_expect_eq(gs.notice_rect, Rect2i(int(nr[0]), int(nr[1]), int(nr[2]), int(nr[3])), "uc.%s.notice_rect" % c["name"])
		_expect_eq(gs.chat_bg_asset, str(c["expected_chat_bg_asset"]), "uc.%s.chat_bg_asset" % c["name"])

	# 6. swap_bonus_state (5 Unicorn cases, 0x0070C5DC)
	var swap_cases: Array = [
		{"name": "0_to_1", "prev_state": 0, "next_state": 1, "active_ctx_idx": 0, "saved_ctx_idx": -1, "expected_state_after": 1, "expected_saved_ctx_after": 0, "expected_select_ctx_calls": [1], "expected_bonus_flag_calls": [1]},
		{"name": "1_to_1_noop", "prev_state": 1, "next_state": 1, "active_ctx_idx": 1, "saved_ctx_idx": 0, "expected_state_after": 1, "expected_saved_ctx_after": 0, "expected_select_ctx_calls": [], "expected_bonus_flag_calls": []},
		{"name": "1_to_2", "prev_state": 1, "next_state": 2, "active_ctx_idx": 1, "saved_ctx_idx": 0, "expected_state_after": 2, "expected_saved_ctx_after": 0, "expected_select_ctx_calls": [], "expected_bonus_flag_calls": []},
		{"name": "1_to_3", "prev_state": 1, "next_state": 3, "active_ctx_idx": 1, "saved_ctx_idx": 0, "expected_state_after": 3, "expected_saved_ctx_after": -1, "expected_select_ctx_calls": [0], "expected_bonus_flag_calls": [0]},
		{"name": "0_to_4_invalid", "prev_state": 0, "next_state": 4, "active_ctx_idx": 0, "saved_ctx_idx": -1, "expected_state_after": 0, "expected_saved_ctx_after": -1, "expected_select_ctx_calls": [], "expected_bonus_flag_calls": []},
	]
	for c_v in swap_cases:
		var c: Dictionary = c_v as Dictionary
		var gs := GameStage.new(_now)
		var ctx0 := GameContext.new()
		ctx0.map_name = "main"
		var ctx1 := GameContext.new()
		ctx1.map_name = "bonus"
		ctx1.is_bonus_context = true
		gs.game_contexts = [ctx0, ctx1]
		gs.active_context_index = int(c["active_ctx_idx"])
		gs.game_context = gs.game_contexts[gs.active_context_index]
		gs.bonus_swap_state = int(c["prev_state"])
		gs.saved_context_index = int(c["saved_ctx_idx"])
		var comp := GameComponent.new(0, "main_comp")
		if int(c["prev_state"]) == 0:
			gs.active_components = [comp]
		else:
			gs.backup_components = [comp]
		gs.swap_bonus_state(int(c["next_state"]), 1)
		_expect_eq(gs.bonus_swap_state, int(c["expected_state_after"]), "uc.%s.state" % c["name"])
		_expect_eq(gs.saved_context_index, int(c["expected_saved_ctx_after"]), "uc.%s.saved" % c["name"])
		var sel_exp: Array = c["expected_select_ctx_calls"] as Array
		if not sel_exp.is_empty():
			_expect_eq(gs.active_context_index, int(sel_exp[0]), "uc.%s.active_ctx" % c["name"])
		var flag_exp: Array = c["expected_bonus_flag_calls"] as Array
		if not flag_exp.is_empty():
			_expect_eq(gs.bonus_flag_active, int(flag_exp[0]) != 0, "uc.%s.bonus_flag" % c["name"])
		if int(c["next_state"]) == 1 and int(c["prev_state"]) == 0:
			_expect_eq(gs.active_components.size(), 0, "uc.%s.active_cleared" % c["name"])
			_expect_eq(gs.backup_components.size(), 1, "uc.%s.backup_saved" % c["name"])
		elif int(c["next_state"]) == 3:
			_expect_eq(gs.active_components.size(), 1, "uc.%s.active_restored" % c["name"])
			_expect_eq(gs.backup_components.size(), 0, "uc.%s.backup_cleared" % c["name"])

	# 7. request_exit_stage (2 Unicorn cases, 0x00708FFE)
	var exit_cases: Array = [
		{"name": "exit_to_prepare", "return_to_lobby": false, "expected_cpp_stage_id": 11, "expected_exit_flag": true},
		{"name": "exit_to_lobby", "return_to_lobby": true, "expected_cpp_stage_id": 20, "expected_exit_flag": true},
	]
	for c_v in exit_cases:
		var c: Dictionary = c_v as Dictionary
		var gs := GameStage.new(_now)
		gs.request_exit_stage(bool(c["return_to_lobby"]))
		_expect_eq(gs.cpp_exit_stage_id, int(c["expected_cpp_stage_id"]), "uc.%s.cpp_stage_id" % c["name"])
		_expect_eq(gs.exit_flag, bool(c["expected_exit_flag"]), "uc.%s.exit_flag" % c["name"])
		var exp_godot_stage: int = StageEnums.EStageId.STAGE_LOBBY if bool(c["return_to_lobby"]) else StageEnums.EStageId.STAGE_PREPARE
		_expect_eq(gs.next_stage_id, exp_godot_stage, "uc.%s.next_stage_id" % c["name"])
		_expect_eq(gs.pending_transition, true, "uc.%s.pending_transition" % c["name"])


func _test_bgm_and_advance_and_teams() -> void:
	# resolve_map_bgm_c (0x0070EEF3)
	_expect_eq(GameStage.resolve_map_bgm_c(-1, "EventMap01", "", 0), "Mp3/EventBgm", "bgm.event")
	_expect_eq(GameStage.resolve_map_bgm_c(-1, "Village01", "", 0), "", "bgm.static_empty")
	_expect_eq(GameStage.resolve_map_bgm_c(3, "Village01", "XmasTheme", 6), "Mp3/Carol02", "bgm.xmas")
	_expect_eq(GameStage.resolve_map_bgm_c(3, "Village01", "VillageBgm", 0), "Mp3/VillageBgm", "bgm.normal")
	_expect_eq(GameStage.resolve_map_bgm_c(3, "Village01", "", 0), "", "bgm.dyn_empty")

	# advance_next_stage (0x0071AD24)
	var gs := GameStage.new(_now)
	gs.result_reward_dlg = GameResultRewardDlg.new()
	gs.result_reward_dlg.open()
	gs.mode_result_dlg = MonSeason2ResultDlg.new()
	gs.lucky_card_dlg = LuckyCardSelectDlg.new()
	gs.lucky_card_dlg.open()
	gs.exit_flag = true
	gs.round_state = StageEnums.EGameRoundState.ROUND_RESULT
	gs.game_result = GameplayEnums.EGameResult.RESULT_WIN
	gs.advance_next_stage(42)
	_expect_eq(gs.result_reward_dlg == null, true, "adv.reward_cleared")
	_expect_eq(gs.mode_result_dlg == null, true, "adv.mode_dlg_cleared")
	_expect_eq(gs.lucky_card_dlg == null, true, "adv.lucky_cleared")
	_expect_eq(gs.exit_flag, false, "adv.exit_cleared")
	_expect_eq(gs.round_state, StageEnums.EGameRoundState.ROUND_INTRO, "adv.round_intro")
	_expect_eq(gs.game_result, -1, "adv.result_reset")
	_expect_eq(gs.pending_map_id, 42, "adv.pending_map_id")
	_expect_eq(gs.stage_advance_count, 1, "adv.advance_count")

	# check_alive_teams_end (0x0070B57D)
	_expect_eq(gs.check_alive_teams_end([1, 2]), false, "teams.two_alive")
	_expect_eq(gs.check_alive_teams_end([1, 1]), true, "teams.one_distinct_alive")
	_expect_eq(gs.check_alive_teams_end([1], true), false, "teams.suppressed")
	gs.round_state = StageEnums.EGameRoundState.ROUND_RESULT
	_expect_eq(gs.check_alive_teams_end([1]), false, "teams.already_result")


func _make_small_map() -> Dictionary:
	var rows: Array = []
	for _r in range(5):
		var row: Array = []
		for _c in range(7):
			row.append({"ground": 0, "object": -1})
		rows.append(row)
	return {
		"cols": 7,
		"rows": 5,
		"spawns": [[1, 1], [5, 3]],
		"grid": rows,
		"items": [],
		"item_drop_rate": 100,
	}


func _test_end_to_end_stage_orchestration() -> void:
	# Normal mode end-to-end via StageRouter -> GameStage -> MatchController
	var ctx := AppContext.new()
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_NORMAL
	ctx.sound_man.register_wave(165, "Wave/CountDown")
	var router := StageRouter.new(ctx)
	var mc: MatchController = router.start_quick_match(_make_small_map(), {}, "TestArena", 1, 1000, 1337)
	var gs: GameStage = router.current_stage as GameStage
	_expect_eq(gs != null, true, "e2e.gs_exists")
	_expect_eq(gs.get_match_controller() == mc, true, "e2e.gs_binds_mc")
	_expect_eq(gs.get_active_context() != null, true, "e2e.has_context")
	_expect_eq(gs.get_active_context().get_play_map() != null, true, "e2e.has_play_map")
	_expect_eq(gs.game_strategy != null, true, "e2e.has_strategy")
	_expect_eq(gs.active_components.is_empty(), false, "e2e.has_components")
	_expect_eq(gs.rpg_wnds, [null, null, null], "e2e.normal_rpg_wnds_null")
	_expect_eq(gs.result_document != null, true, "e2e.has_result_doc")

	# Shake decrements by exactly 1 tick per router.step_tick() and mc advances by +1
	gs.shake_amplitude = 4
	gs.shake_ticks = 6
	var tick_before_active: int = mc.sim_tick_index
	router.step_tick(1030)
	_expect_eq(gs.shake_ticks, 5, "e2e.shake_decrements_once_per_tick")
	_expect_eq(mc.sim_tick_index, tick_before_active + 1, "e2e.mc_advances_one_tick_active")

	# Countdown SFX 165 drains into ctx and leaves gs.emitted_sounds empty
	_mock_ms = 1000
	gs.match_clock.set_clock_source(_now)
	gs.start_match(9000, 0) # remaining = 9000ms (inside 1001..9999)
	ctx.drain_sounds()
	router.step_tick(1060)
	_expect_eq(gs.emitted_sounds.is_empty(), true, "e2e.emitted_sounds_drained")
	_expect_eq(ctx.drain_sounds().has(165), true, "e2e.ctx_received_165")

	# ROUND_RESULT still ticks _result_tick_callback exactly once per frame (no freeze, no double-tick)
	gs.finish_match(GameplayEnums.EGameResult.RESULT_WIN)
	var tick_before_result: int = mc.sim_tick_index
	router.step_tick(1090)
	_expect_eq(mc.sim_tick_index, tick_before_result + 1, "e2e.mc_advances_one_tick_result")

	# exit_flag = true interrupts _sub_tick_callback early
	_sub_ticks.clear()
	gs.set_sub_tick_callback(_on_sub_tick)
	gs.exit_flag = true
	gs.on_match_tick(3, 10)
	_expect_eq(_sub_ticks.size(), 0, "e2e.exit_flag_breaks_sub_ticks")
	router.dispose()

	# RPG mode creates 3 rpg_wnds
	var ctx_rpg := AppContext.new()
	ctx_rpg.selected_game_mode = GameplayEnums.EGameMode.MODE_RPG
	var router_rpg := StageRouter.new(ctx_rpg)
	router_rpg.start_quick_match(_make_small_map(), {}, "RpgArena", 1, 1000, 1337)
	var gs_rpg: GameStage = router_rpg.current_stage as GameStage
	_expect_eq(gs_rpg.rpg_wnds.size(), 3, "e2e.rpg_wnds_size_3")
	_expect_eq(gs_rpg.rpg_wnds[0] is GameQuestWnd, true, "e2e.rpg_wnd_0")
	_expect_eq(gs_rpg.rpg_wnds[1] is GameMiniMapWnd, true, "e2e.rpg_wnd_1")
	_expect_eq(gs_rpg.rpg_wnds[2] is GamePartyWnd, true, "e2e.rpg_wnd_2")
	_expect_eq(gs_rpg.game_strategy is RPGGameStrategy, true, "e2e.rpg_strategy")
	router_rpg.dispose()


func _test_backward_compat_standalone_and_hidden_catch() -> void:
	# Standalone MatchController.new(ctx) without StageRouter
	var ctx := AppContext.new()
	var mc := MatchController.new(ctx)
	mc.load_map(_make_small_map(), {}, "SoloArena", 1, 42)
	var prev_tick: int = mc.sim_tick_index
	mc.step_tick()
	_expect_eq(mc.sim_tick_index, prev_tick + 1, "compat.standalone_step_tick")
	mc.dispose()

	# HiddenCatchGameStage still inherits cleanly and overrides on_leave()
	var hc := HiddenCatchGameStage.new(_now)
	hc.configure_round(2, 3)
	_expect_eq(hc.stage_id, StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME, "compat.hc_stage_id")
	_expect_eq(hc.record_find(1, 100), true, "compat.hc_find_1")
	hc.on_leave()
	_expect_eq(hc.team_scores.is_empty(), true, "compat.hc_on_leave_clears")


func _test_bomber_factory_and_stage_spawn() -> void:
	# 1. Exact C++ sub_576D99 (resolve_bomber_type_c) branches
	_expect_eq(BomberFactory.resolve_bomber_type_c(0, -1, 0, false), BomberFactory.CASE_GAME, "bf.normal")
	_expect_eq(BomberFactory.resolve_bomber_type_c(0, -1, 8, false), BomberFactory.CASE_CLOVER, "bf.clover_sub8")
	_expect_eq(BomberFactory.resolve_bomber_type_c(0, -1, 6, false), BomberFactory.CASE_ZOMBIE, "bf.zombie_sub6")
	_expect_eq(BomberFactory.resolve_bomber_type_c(0, -1, 1, false), BomberFactory.CASE_SURVIVAL, "bf.survival_sub1")
	_expect_eq(BomberFactory.resolve_bomber_type_c(10, -1, 0, false), BomberFactory.CASE_SURVIVAL, "bf.survival_10")
	_expect_eq(BomberFactory.resolve_bomber_type_c(11, -1, 0, false), BomberFactory.CASE_HEDGEHOG, "bf.hedgehog_11")
	_expect_eq(BomberFactory.resolve_bomber_type_c(12, -1, 0, false), BomberFactory.CASE_CAPTAIN, "bf.captain_12")
	_expect_eq(BomberFactory.resolve_bomber_type_c(13, -1, 0, false), BomberFactory.CASE_TIMEBOMB, "bf.timebomb_13")
	_expect_eq(BomberFactory.resolve_bomber_type_c(14, -1, 0, false), BomberFactory.CASE_STAGE_CLEAR, "bf.monster_14")
	_expect_eq(BomberFactory.resolve_bomber_type_c(0, 95, 0, false), BomberFactory.CASE_STAGE_CLEAR, "bf.theme_95")
	_expect_eq(BomberFactory.resolve_bomber_type_c(0, 113, 0, false), BomberFactory.CASE_MON_SEASON2, "bf.mon_s2_113")
	_expect_eq(BomberFactory.resolve_bomber_type_c(0, 115, 0, false), BomberFactory.CASE_MON_SEASON2, "bf.mon_s2_115")
	_expect_eq(BomberFactory.resolve_bomber_type_c(0, 132, 0, false), BomberFactory.CASE_OLYMPIC_SHOOTING, "bf.olympic_132")
	_expect_eq(BomberFactory.resolve_bomber_type_c(15, -1, 0, false), BomberFactory.CASE_TUTORIAL, "bf.tutorial_15")
	_expect_eq(BomberFactory.resolve_bomber_type_c(16, -1, 0, false), BomberFactory.CASE_AI_BATTLE, "bf.ai_battle_16")
	_expect_eq(BomberFactory.resolve_bomber_type_c(17, -1, 0, false), BomberFactory.CASE_RPG, "bf.rpg_17")
	_expect_eq(BomberFactory.resolve_bomber_type_c(18, -1, 0, false), BomberFactory.CASE_SUPER_FIGHTER, "bf.super_fighter_18")
	_expect_eq(BomberFactory.resolve_bomber_type_c(21, -1, 0, false), BomberFactory.CASE_SUPER_FIGHTER, "bf.super_fighter_21")
	_expect_eq(BomberFactory.resolve_bomber_type_c(25, -1, 0, false), BomberFactory.CASE_SUPER_FIGHTER, "bf.super_fighter_25")
	_expect_eq(BomberFactory.resolve_bomber_type_c(19, -1, 0, false), BomberFactory.CASE_ZZOLMAN, "bf.zzolman_19")
	_expect_eq(BomberFactory.resolve_bomber_type_c(20, -1, 0, false), BomberFactory.CASE_SNOW_BALL, "bf.snowball_20")
	_expect_eq(BomberFactory.resolve_bomber_type_c(27, -1, 0, false), BomberFactory.CASE_IAM_BOSS, "bf.iam_boss_27")
	_expect_eq(BomberFactory.resolve_bomber_type_c(27, 90, 0, false), BomberFactory.CASE_GAME, "bf.iam_boss_bonus_theme")
	_expect_eq(BomberFactory.resolve_bomber_type_c(30, -1, 0, false), BomberFactory.CASE_NPC_CAPTAIN, "bf.npc_captain_30")
	_expect_eq(BomberFactory.resolve_bomber_type_c(32, -1, 0, false), BomberFactory.CASE_CA_HERO_GAME, "bf.ca_hero_32")
	_expect_eq(BomberFactory.resolve_bomber_type_c(33, -1, 0, false), BomberFactory.CASE_SNOW_BEAR, "bf.snowbear_33")
	_expect_eq(BomberFactory.resolve_bomber_type_c(0, -1, 0, true, 0), BomberFactory.CASE_AI_BATTLE, "bf.is_ai_flag")
	_expect_eq(BomberFactory.resolve_bomber_type_c(0, -1, 0, true, 26), BomberFactory.CASE_FIGHTER_OF_LEGEND, "bf.is_ai_fol_26")
	_expect_eq(BomberFactory.resolve_bomber_type_c(15, -1, 0, true, 0), BomberFactory.CASE_TUTORIAL, "bf.ai_blocked_for_tutorial")
	_expect_eq(BomberFactory.resolve_hidden_catch_bomber_type(), BomberFactory.CASE_HIDDEN_CATCH, "bf.hidden_catch")

	# 2. All 27 BomberFactory cases instantiate cleanly with a non-null GameStage
	var gs := GameStage.new(_now)
	for case_id in range(BomberFactory.TOTAL_FACTORY_CASES):
		var b: GOBomber = BomberFactory.create_bomber_by_type(case_id, gs, true)
		_expect_eq(b != null, true, "bf.non_null_stage_case_%d" % case_id)
		if b != null:
			_expect_eq(b.field_item != null, true, "bf.case_%d.has_field_item" % case_id)
			_expect_eq(b.ginseng_effect != null, true, "bf.case_%d.has_ginseng_effect" % case_id)
			_expect_eq(b.elec_display != null, true, "bf.case_%d.has_elec_display" % case_id)
			if b.has_method("dispose"):
				b.call("dispose")

	# 3. GameStage.spawn_match_bombers -> GameContext.rebuild_bombers
	gs.init_stage_for_match(GameplayEnums.EGameMode.MODE_AI_BATTLE, "TestAI", 11, 9, [], -1, false, 1, 180000, 3)
	_expect_eq(gs.bomber_factory_type, BomberFactory.CASE_AI_BATTLE, "gs.spawn_ai_battle_type")
	_expect_eq(gs.game_context.get_bomber_count(), 3, "gs.spawn_ai_battle_count")
	_expect_eq(gs.game_context.get_bomber(0) is GOAIBattleBomber, true, "gs.spawn_ai_battle_slot0")
	_expect_eq(gs.game_context.get_bomber(2) is GOAIBattleBomber, true, "gs.spawn_ai_battle_slot2")

	# 4. HiddenCatchGameStage overrides resolve_bomber_type (0x00576D62 -> 22)
	var hc := HiddenCatchGameStage.new(_now)
	_expect_eq(hc.resolve_bomber_type(), BomberFactory.CASE_HIDDEN_CATCH, "hc.resolve_bomber_type")
	var hc_bombers: Array[GOBomber] = hc.spawn_match_bombers(2)
	_expect_eq(hc_bombers.size(), 2, "hc.spawn_count")
	_expect_eq(hc_bombers[0] is GOHiddenCatchBomber, true, "hc.spawn_class")

	# 5. Embedded GOBomber helpers & hide_costumes propagate to render state
	var hh := GOHedgehogBomber.new(gs)
	hh.ginseng_effect.activate(2000)
	hh.elec_display.trigger(1000)
	hh.set_hedgehog_transformed(true)
	var rs: Dictionary = hh.get_render_state(0)
	_expect_eq(bool(rs.get("ginseng_effect_active", false)), true, "bomber.rs_ginseng_active")
	_expect_eq(bool(rs.get("elec_display_active", false)), true, "bomber.rs_elec_active")
	_expect_eq(bool(rs.get("hide_costumes", false)), true, "bomber.rs_hide_costumes")
	hh.dispose()

