extends SceneTree
# Captures real MODE_MONSTER (5, cpp_game_type=14) stage 1 clear sequence on Monster01
# using real elapsed time (5 seconds after clearing stage 1) plus final result board.
# Run: godot --path Client --resolution 800x600 -s res://tests/capture_monster01_stage1.gd

var _main: Node = null
var _out_dir: String = ""
var _elapsed: float = 0.0
var _stage: int = 0
var _clear_time: float = -1.0
var _result_time: float = -1.0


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
	if _stage == 0 and _elapsed >= 0.3:
		_stage = 1
		if "ctx" in _main and _main.ctx != null:
			var f: FileAccess = FileAccess.open("res://data/mock_accounts.json", FileAccess.READ)
			if f != null:
				var parsed: Variant = JSON.parse_string(f.get_as_text())
				f.close()
				if parsed is Dictionary:
					_main.ctx.load_mock_accounts_dict(parsed as Dictionary)
					_main.ctx.login_mock_account("test01", "123456", true)
			_main.ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_MONSTER
			_main.ctx.selected_map_name = "Monster01"
			if "_available_maps" in _main:
				var idx: int = (_main._available_maps as Array).find("Monster01")
				if idx >= 0:
					_main._current_map_idx = idx
		_main.call("_start_selected_match")
	elif _stage == 1 and _elapsed >= 1.0:
		_stage = 2
		var gv = _main.game_view if "game_view" in _main else null
		var mc = gv.match_ctrl if (gv != null and "match_ctrl" in gv) else null
		var mon_cnt: int = mc.monster_component.monsters.size() if (mc != null and mc.monster_component != null) else -1
		print("[MONSTER01] start stage_idx=%d monsters=%d" % [mc.current_stage_idx if mc != null else -1, mon_cnt])
		_save("monster01_delay_01_start.png")
		if mc != null and mc.monster_component != null:
			for m in mc.monster_component.monsters:
				if m != null and m.is_valid:
					m.hp = 0
					m.set_state_and_reset(1)
					m.set_valid(false)
		_main.call("_on_boss_stage_clear_received", 0, false)
		_clear_time = _elapsed
	elif _stage == 2 and _elapsed >= _clear_time + 1.5:
		_stage = 3
		_save("monster01_delay_02_clear_1s5.png")
	elif _stage == 3 and _elapsed >= _clear_time + 3.0:
		_stage = 4
		_save("monster01_delay_03_clear_3s0.png")
	elif _stage == 4 and _elapsed >= _clear_time + 5.0:
		_stage = 5
		_save("monster01_delay_04_clear_5s0.png")
		_open_result_board()
		_result_time = _elapsed
	elif _stage == 5 and _elapsed >= _result_time + 0.8:
		_save("monster01_delay_05_result.png")
		quit(0)
		return true
	return false


func _open_result_board() -> void:
	var gv = _main.game_view if "game_view" in _main else null
	if gv != null:
		if "_event_banner_holder" in gv and gv._event_banner_holder != null:
			gv._event_banner_holder.visible = false
		if "_stage_clear_holder" in gv and gv._stage_clear_holder != null:
			gv._stage_clear_holder.visible = false
	var ctx = _main.ctx if "ctx" in _main else null
	var mc = gv.match_ctrl if (gv != null and "match_ctrl" in gv) else null
	var accs: Array[Dictionary] = []
	var stats: Array[Dictionary] = []
	var self_char: int = ctx.selected_character_id if ctx != null else 5
	var self_lv: int = ctx.user_dynamic_info.level if (ctx != null and ctx.user_dynamic_info != null) else 45
	var self_lucci: int = ctx.user_dynamic_info.lucci if (ctx != null and ctx.user_dynamic_info != null) else 99999
	var self_loadout: Dictionary = ctx.get_active_cosmetic_loadout() if ctx != null else {}
	if mc != null and mc.bombers.size() > 0:
		for i in range(mc.bombers.size()):
			var pname: String = mc.get_slot_display_name(i)
			var sl = mc.game_context.get_slot(i) if mc.game_context != null else null
			var lv_i: int = self_lv if i == 0 else maxi(1, 28 - i * 4)
			accs.append({"user_id": pname, "level": lv_i, "exp": 1200 if i == 0 else 500, "lucci": self_lucci if i == 0 else 4000})
			stats.append({
				"is_win": true,
				"kills": sl.kills if sl != null else 0,
				"deaths": sl.deaths if (sl != null and "deaths" in sl) else 0,
				"is_self": (i == 0),
				"rank": i + 1,
				"bonus_exp_pct": 30 if i == 0 else 0,
				"badge_mask": 0b101 if i == 0 else 0b1,
			})
	var stage := GameStage.new()
	var doc := stage.apply_mock_match_rewards(accs, stats, 0)
	doc.c_field_5191 = 0
	if doc.player_rows.size() > 0:
		doc.player_rows[0]["char_id"] = self_char
		doc.player_rows[0]["cosmetic_loadout"] = self_loadout
	var dlg := GameResultDlgView.new()
	dlg.bind_image_lib(_main.catalog.get_shared_image_lib() if ("catalog" in _main and _main.catalog != null) else CAImageLib.new())
	dlg.position = Vector2(36.0, 62.0)
	root.add_child(dlg)
	dlg.open_from_document(doc, 1, 70, "stage_clear")
	if dlg._board_view != null:
		dlg._board_view.auto_advance = false
	if dlg._mode_badge_lbl != null:
		dlg._mode_badge_lbl.text = "Boss / Stage Clear"
