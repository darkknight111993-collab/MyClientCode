extends SceneTree
# Launches Main with real test01 account and real map, then overlays GameResultDlgView reusing CASlotViewerView.
# Run: godot --path Client --resolution 800x600 -s res://tests/capture_game_result_board.gd

var _main: Node = null
var _frame: int = 0
var _logged_in: bool = false
var _started_match: bool = false
var _opened_result: bool = false
var _out_dir: String = ""


func _initialize() -> void:
	root.size = Vector2i(800, 600)
	_out_dir = ProjectSettings.globalize_path("res://../screenshots")
	DirAccess.make_dir_recursive_absolute(_out_dir)

	var packed: PackedScene = load("res://scenes/main.tscn") as PackedScene
	_main = packed.instantiate()
	root.add_child(_main)


func _process(_d: float) -> bool:
	_frame += 1
	if not _logged_in and _frame == 3:
		_logged_in = true
		if "ctx" in _main and _main.ctx != null:
			var f: FileAccess = FileAccess.open("res://data/mock_accounts.json", FileAccess.READ)
			if f != null:
				var parsed: Variant = JSON.parse_string(f.get_as_text())
				f.close()
				if parsed is Dictionary:
					_main.ctx.load_mock_accounts_dict(parsed as Dictionary)
					_main.ctx.login_mock_account("test01", "123456", true)
	if not _started_match and _frame == 5:
		_started_match = true
		if _main.has_method("_start_selected_match"):
			_main.call("_start_selected_match")
	if not _opened_result and _frame == 12:
		_opened_result = true
		var ctx = _main.ctx if "ctx" in _main else null
		var p1_name: String = ctx.player_name if ctx != null else "test01"
		var p1_char: int = ctx.selected_character_id if ctx != null else 5
		var p1_lv: int = ctx.user_dynamic_info.level if (ctx != null and ctx.user_dynamic_info != null) else 45
		var p1_lucci: int = ctx.user_dynamic_info.lucci if (ctx != null and ctx.user_dynamic_info != null) else 99999
		var p1_loadout: Dictionary = ctx.get_active_cosmetic_loadout() if ctx != null else {}

		var stage := GameStage.new()
		var accs: Array[Dictionary] = [
			{"user_id": p1_name, "level": p1_lv, "exp": 1800, "lucci": p1_lucci},
			{"user_id": "Dao", "level": 32, "exp": 600, "lucci": 8000},
			{"user_id": "Marid", "level": 18, "exp": 200, "lucci": 4000},
		]
		var stats: Array[Dictionary] = [
			{"is_win": true, "kills": 2, "deaths": 0, "is_self": true, "rank": 1, "bonus_exp_pct": 25, "badge_mask": 0b101},
			{"is_win": true, "kills": 1, "deaths": 1, "is_self": false, "rank": 2, "badge_mask": 0b1},
			{"is_win": false, "kills": 0, "deaths": 2, "is_self": false, "rank": 3, "badge_mask": 0},
		]
		var doc := stage.apply_mock_match_rewards(accs, stats, 0)
		doc.c_field_5191 = 0
		doc.player_rows[0]["char_id"] = p1_char
		doc.player_rows[0]["cosmetic_loadout"] = p1_loadout

		var dlg := GameResultDlgView.new()
		dlg.bind_image_lib(_main.catalog.get_shared_image_lib() if ("catalog" in _main and _main.catalog != null) else CAImageLib.new())
		dlg.position = Vector2(36.0, 62.0)
		root.add_child(dlg)
		dlg.open_from_document(doc, 1, 70)
		if dlg._board_view != null:
			dlg._board_view.auto_advance = false
		print("[TEST01] name=", p1_name, " char_id=", p1_char, " lv=", p1_lv, " loadout_keys=", p1_loadout.keys())
	if _frame >= 20:
		var out_path: String = _out_dir.path_join("result_on_live_game.png")
		var img: Image = root.get_texture().get_image()
		if img != null:
			img.save_png(out_path)
			print("[CAP] saved ", out_path)
		quit(0)
		return true
	return false
