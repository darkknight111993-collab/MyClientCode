extends SceneTree
# Starts final stage Monster03 (MODE_MONSTER 5 / cpp_game_type=14), clears all monsters,
# and lets the REAL game flow (MockBossServer -> _finalize_match -> GameStageView._open_detailed_result_dlg)
# automatically open GameResultBoardView (no manual dialog instantiation).
# Run: godot --path Client --resolution 800x600 -s res://tests/capture_monster03_final_result.gd

var _main: Node = null
var _out_dir: String = ""
var _elapsed: float = 0.0
var _step: int = 0
var _clear_t: float = -1.0


func _initialize() -> void:
	root.size = Vector2i(800, 600)
	_out_dir = ProjectSettings.globalize_path("res://../screenshots")
	DirAccess.make_dir_recursive_absolute(_out_dir)
	var packed: PackedScene = load("res://scenes/main.tscn") as PackedScene
	_main = packed.instantiate()
	root.add_child(_main)


func _save(filename: String) -> void:
	var out_path: String = _out_dir.path_join(filename)
	var img: Image = root.get_texture().get_image()
	if img != null:
		img.save_png(out_path)
		print("[CAP t=%.2fs] saved %s" % [_elapsed, out_path])


func _process(delta: float) -> bool:
	_elapsed += delta
	if _step == 0 and _elapsed >= 0.3:
		_step = 1
		if "ctx" in _main and _main.ctx != null:
			var f: FileAccess = FileAccess.open("res://data/mock_accounts.json", FileAccess.READ)
			if f != null:
				var parsed: Variant = JSON.parse_string(f.get_as_text())
				f.close()
				if parsed is Dictionary:
					_main.ctx.load_mock_accounts_dict(parsed as Dictionary)
					_main.ctx.login_mock_account("test01", "123456", true)
			_main.ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_MONSTER
			_main.ctx.selected_map_name = "Monster03"
			if "_available_maps" in _main:
				var idx: int = (_main._available_maps as Array).find("Monster03")
				if idx >= 0:
					_main._current_map_idx = idx
		_main.call("_start_selected_match")
	elif _step == 1 and _elapsed >= 1.2:
		_step = 2
		var gv = _main.game_view if "game_view" in _main else null
		var mc = gv.match_ctrl if (gv != null and "match_ctrl" in gv) else null
		var mon_cnt: int = mc.monster_component.monsters.size() if (mc != null and mc.monster_component != null) else -1
		print("[MONSTER03] start stage_idx=%d monsters=%d" % [mc.current_stage_idx if mc != null else -1, mon_cnt])
		_save("monster03_auto_01_start.png")
		if mc != null and mc.monster_component != null:
			for m in mc.monster_component.monsters:
				if m != null and m.is_valid:
					m.hp = 0
					m.set_state_and_reset(1)
					m.set_valid(false)
		_clear_t = _elapsed
	elif _step == 2 and _elapsed >= _clear_t + 1.0:
		_step = 3
		var gv = _main.game_view if "game_view" in _main else null
		var mc = gv.match_ctrl if (gv != null and "match_ctrl" in gv) else null
		var rs: int = mc.game_stage.round_state if (mc != null and mc.game_stage != null) else -1
		var dlg_vis: bool = (gv != null and gv._result_dlg_view != null and gv._result_dlg_view.visible)
		var board_vis: bool = (gv != null and gv._result_dlg_view != null and gv._result_dlg_view._board_view != null and gv._result_dlg_view._board_view.visible)
		print("[MONSTER03 +1s] round_state=%d dlg_visible=%s board_visible=%s" % [rs, str(dlg_vis), str(board_vis)])
		_save("monster03_auto_02_result_1s.png")
	elif _step == 3 and _elapsed >= _clear_t + 3.0:
		_step = 4
		var gv = _main.game_view if "game_view" in _main else null
		var mc = gv.match_ctrl if (gv != null and "match_ctrl" in gv) else null
		var rs: int = mc.game_stage.round_state if (mc != null and mc.game_stage != null) else -1
		var dlg_vis: bool = (gv != null and gv._result_dlg_view != null and gv._result_dlg_view.visible)
		var board_vis: bool = (gv != null and gv._result_dlg_view != null and gv._result_dlg_view._board_view != null and gv._result_dlg_view._board_view.visible)
		print("[MONSTER03 +3s] round_state=%d dlg_visible=%s board_visible=%s" % [rs, str(dlg_vis), str(board_vis)])
		_save("monster03_auto_03_result_3s.png")
		quit(0)
		return true
	return false
