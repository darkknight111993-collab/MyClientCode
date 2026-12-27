extends SceneTree
# Starts Monster03, damages the boss so ActionList="8" -> "100" runs (rectangle dist=3..9),
# and captures the Attack state + long blast arms (>= 6 tiles).

var _main: Node = null
var _out_dir: String = ""
var _elapsed: float = 0.0
var _step: int = 0
var _captured_dists: Dictionary = {}
var _log_lines: Array[String] = []


func _log(msg: String) -> void:
	var line: String = "[t=%.2fs] %s" % [_elapsed, msg]
	_log_lines.append(line)
	print(line)
	var f: FileAccess = FileAccess.open(_out_dir.path_join("m03_fix_log.txt"), FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(_log_lines) + "\n")
		f.close()


func _initialize() -> void:
	root.size = Vector2i(800, 600)
	_out_dir = ProjectSettings.globalize_path("res://../screenshots")
	DirAccess.make_dir_recursive_absolute(_out_dir)
	_log("init")
	var packed: PackedScene = load("res://scenes/main.tscn") as PackedScene
	_main = packed.instantiate()
	root.add_child(_main)


func _save(filename: String) -> void:
	var out_path: String = _out_dir.path_join(filename)
	var img: Image = root.get_texture().get_image()
	if img != null:
		img.save_png(out_path)
		_log("saved %s" % filename)


func _find_boss(mc) -> GONpcObject:
	if mc == null or mc.monster_component == null:
		return null
	for m in mc.monster_component.monsters:
		if m != null and m.is_valid and m.is_boss:
			return m
	return null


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
		_main.call("_start_selected_match", true)
		_log("called _start_selected_match(true)")
	elif _step == 1 and _elapsed >= 1.8:
		var gv = _main.game_view if "game_view" in _main else null
		var mc = gv.match_ctrl if (gv != null and "match_ctrl" in gv) else null
		var mon_cnt: int = mc.monster_component.monsters.size() if (mc != null and mc.monster_component != null) else -1
		var boss: GONpcObject = _find_boss(mc)
		_save("m03_fix_01_start.png")
		_log("gv=%s mc=%s monsters=%d boss=%s" % [str(gv != null), str(mc != null), mon_cnt, str(boss != null)])
		if boss != null:
			_log("boss id=%d hp=%d/%d anger=%d state=%d cell=%s list=%s" % [
				boss.npc_id, boss.hp, boss.max_hp, boss.anger_hp, boss.state, str(boss.get_grid_cell()),
				boss.script_obj.active_action_list_name if boss.script_obj != null else "null"
			])
			boss.take_damage(1)
			_log("hit1 hp=%d state=%d list=%s idx=%d" % [
				boss.hp, boss.state,
				boss.script_obj.active_action_list_name if boss.script_obj != null else "null",
				boss.script_obj.active_action_index if boss.script_obj != null else -1,
			])
			_step = 2
		elif _elapsed >= 5.0:
			_log("no boss found after 5s, quitting")
			quit(0)
			return true
	elif _step == 2:
		var gv = _main.game_view if "game_view" in _main else null
		var mc = gv.match_ctrl if (gv != null and "match_ctrl" in gv) else null
		var boss: GONpcObject = _find_boss(mc)
		if boss != null and mc.mock_boss_server != null:
			for p: Dictionary in mc.mock_boss_server.dispatched_packets:
				if int(p.get("opcode", 0)) == 126 and int(p.get("type", 0)) == 2:
					var dv: int = int(p.get("dist", -1))
					if dv in [3, 5, 7, 9] and not _captured_dists.has(dv):
						_captured_dists[dv] = true
						_log("ATTACK dist=%d boss_state=%d list=%s idx=%d blasts=%d" % [
							dv, boss.state,
							boss.script_obj.active_action_list_name if boss.script_obj != null else "?",
							boss.script_obj.active_action_index if boss.script_obj != null else -1,
							mc.active_blasts.size() if "active_blasts" in mc else -1,
						])
						_save("m03_fix_dist_%d.png" % dv)
						if _captured_dists.has(9):
							_log("DONE captured all target dists")
							quit(0)
							return true
		if _elapsed >= 25.0:
			_log("TIMEOUT captured=%s" % str(_captured_dists.keys()))
			quit(0)
			return true
	return false
