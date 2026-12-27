extends SceneTree
# Logs into test01, selects MODE_MONSTER (5, cpp_game_type=14) + default Patrit01 (Hai Tac 01) map,
# captures stage clear and result board matching test_game_result_exp.gd.
# Run: godot --path Client --resolution 800x600 -s res://tests/capture_boss_result.gd

var _main: Node = null
var _frame: int = 0
var _out_dir: String = ""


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
		print("[CAP] saved ", out_path)


func _hide_start_banners(gv: Node) -> void:
	if gv == null:
		return
	if "_event_banner_holder" in gv and gv._event_banner_holder != null:
		gv._event_banner_holder.visible = false
	if "_stage_clear_holder" in gv and gv._stage_clear_holder != null:
		gv._stage_clear_holder.visible = false


func _process(_d: float) -> bool:
	_frame += 1
	if _frame == 3:
		if "ctx" in _main and _main.ctx != null:
			var f: FileAccess = FileAccess.open("res://data/mock_accounts.json", FileAccess.READ)
			if f != null:
				var parsed: Variant = JSON.parse_string(f.get_as_text())
				f.close()
				if parsed is Dictionary:
					_main.ctx.load_mock_accounts_dict(parsed as Dictionary)
					_main.ctx.login_mock_account("test01", "123456", true)
			_main.ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_MONSTER
			_main.ctx.selected_map_name = "Patrit01"
			if "_available_maps" in _main:
				var idx: int = (_main._available_maps as Array).find("Patrit01")
				if idx >= 0:
					_main._current_map_idx = idx
	elif _frame == 5:
		if _main.has_method("_start_selected_match"):
			_main.call("_start_selected_match")
	elif _frame == 12:
		# 1. Stage clear banner on Patrit01 (CStageClearComponent::sub_7560FB)
		_main.call("_on_boss_stage_clear_received", 0, false)
	elif _frame == 20:
		_save("monster_patrit01_stage_clear.png")
		# 2. Open GameResultDlgView via GameResultDocument / GOGameResultNew ("stage_clear")
		var gv = _main.game_view if "game_view" in _main else null
		_hide_start_banners(gv)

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
					"kills": sl.kills if sl != null else (2 if i == 0 else 1),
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
		print("[BOSS] map=Patrit01 mode=MODE_MONSTER(5/14) player_rows=", doc.player_rows.size())
	elif _frame >= 28:
		_save("monster_patrit01_result_board.png")
		quit(0)
		return true
	return false
