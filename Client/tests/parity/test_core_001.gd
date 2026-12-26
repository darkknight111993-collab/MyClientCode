# @c_ref: CGameStage::CreateStrategy @ 0x00700F05
extends SceneTree

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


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


func _init() -> void:
	_test_is_mon_season2_theme()
	_test_create_strategy_c()
	if _failures.is_empty():
		print("[PASS] CORE-001")
		quit(0)
	else:
		for msg: String in _failures:
			push_error("[FAIL] " + msg)
			print("[FAIL] " + msg)
		quit(1)


func _test_is_mon_season2_theme() -> void:
	var cases: Array[Dictionary] = [
		{"name": "mon2_neg1", "theme": -1, "expected": false},
		{"name": "mon2_0", "theme": 0, "expected": false},
		{"name": "mon2_112", "theme": 112, "expected": false},
		{"name": "mon2_113", "theme": 113, "expected": true},
		{"name": "mon2_114", "theme": 114, "expected": false},
		{"name": "mon2_115", "theme": 115, "expected": true},
		{"name": "mon2_116", "theme": 116, "expected": false},
	]
	for c: Dictionary in cases:
		_expect_eq(
			GameStage.is_mon_season2_theme(int(c["theme"])),
			bool(c["expected"]),
			str(c["name"])
		)


func _test_create_strategy_c() -> void:
	var cases: Array[Dictionary] = [
		# RPG takes priority even if bonus/mon2/confused flags are set.
		{
			"name": "rpg_17_priority",
			"type": 17, "theme": 113, "bonus": true, "players": 2,
			"strat": "rpg",
			"chat": Rect2i(25, 413, 442, 66),
			"input": Rect2i(27, 481, 570, 12),
			"notice": Rect2i(145, 7, 565, 12),
			"bg": "RPG/RPG_ChatBg",
		},
		# Bonus stage overrides super-fighter, mon_season2, and confused_fight.
		{
			"name": "bonus_overrides_sf_mon2",
			"type": 18, "theme": 113, "bonus": true, "players": 2,
			"strat": "normal_0",
			"chat": Rect2i(25, 463, 442, 66),
			"input": Rect2i(25, 539, 438, 12),
			"notice": Rect2i(647, 38, 140, 12),
			"bg": "",
		},
		{
			"name": "sf_18",
			"type": 18, "theme": 1, "bonus": false, "players": 1,
			"strat": "normal_1",
			"chat": Rect2i(25, 463, 442, 66),
			"input": Rect2i(25, 539, 438, 12),
			"notice": Rect2i(647, 38, 140, 12),
			"bg": "",
		},
		{
			"name": "sf_21_overrides_114",
			"type": 21, "theme": 114, "bonus": false, "players": 1,
			"strat": "normal_1",
			"chat": Rect2i(25, 463, 442, 66),
			"input": Rect2i(25, 539, 438, 12),
			"notice": Rect2i(647, 38, 140, 12),
			"bg": "",
		},
		{
			"name": "sf_25_overrides_113",
			"type": 25, "theme": 113, "bonus": false, "players": 2,
			"strat": "normal_1",
			"chat": Rect2i(25, 463, 442, 66),
			"input": Rect2i(25, 539, 438, 12),
			"notice": Rect2i(647, 38, 140, 12),
			"bg": "",
		},
		{
			"name": "mon2_113_1p",
			"type": 0, "theme": 113, "bonus": false, "players": 1,
			"strat": "mon_season2",
			"chat": Rect2i(25, 457, 442, 66),
			"input": Rect2i(27, 525, 570, 12),
			"notice": Rect2i(145, 7, 462, 12),
			"bg": "",
		},
		{
			"name": "mon2_115_0p",
			"type": 0, "theme": 115, "bonus": false, "players": 0,
			"strat": "mon_season2",
			"chat": Rect2i(25, 457, 442, 66),
			"input": Rect2i(27, 525, 570, 12),
			"notice": Rect2i(145, 7, 462, 12),
			"bg": "",
		},
		{
			"name": "mon2_115_2p",
			"type": 0, "theme": 115, "bonus": false, "players": 2,
			"strat": "mon_season2",
			"chat": Rect2i(25, 442, 442, 66),
			"input": Rect2i(27, 500, 570, 12),
			"notice": Rect2i(145, 7, 462, 12),
			"bg": "",
		},
		{
			"name": "confused_114",
			"type": 0, "theme": 114, "bonus": false, "players": 1,
			"strat": "confused_fight",
			"chat": Rect2i(25, 463, 442, 66),
			"input": Rect2i(25, 539, 438, 12),
			"notice": Rect2i(647, 38, 140, 12),
			"bg": "",
		},
		{
			"name": "normal_default",
			"type": 0, "theme": 1, "bonus": false, "players": 1,
			"strat": "normal_0",
			"chat": Rect2i(25, 463, 442, 66),
			"input": Rect2i(25, 539, 438, 12),
			"notice": Rect2i(647, 38, 140, 12),
			"bg": "",
		},
	]
	for c: Dictionary in cases:
		var gs := GameStage.new()
		var st: GameStrategy = gs.create_strategy_c(
			int(c["type"]),
			int(c["theme"]),
			bool(c["bonus"]),
			int(c["players"])
		)
		var label: String = str(c["name"])
		_expect_eq(_strategy_tag(st), str(c["strat"]), label + ".strategy")
		_expect_eq(gs.game_strategy == st, true, label + ".assigned")
		_expect_eq(gs.chat_rect, c["chat"], label + ".chat_rect")
		_expect_eq(gs.chat_input_rect, c["input"], label + ".chat_input_rect")
		_expect_eq(gs.notice_rect, c["notice"], label + ".notice_rect")
		_expect_eq(gs.chat_bg_asset, str(c["bg"]), label + ".chat_bg_asset")
