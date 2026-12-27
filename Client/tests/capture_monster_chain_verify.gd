extends SceneTree
# Verifies Monster01 -> Monster02 transition:
#   1. Clear Monster01 -> MÀN 1 / KẾT THÚC!! + GameResultBoardView (with HẠNG)
#   2. Stage change -> immediately load Monster02 + show CHUẨN BỊ on Monster02
#   3. After CHUẨN BỊ finishes -> automatically chain to BẮT ĐẦU !! on Monster02
# Run: godot --path Client --resolution 800x600 -s res://tests/capture_monster_chain_verify.gd

var _main: Node = null
var _out_dir: String = ""
var _elapsed: float = 0.0
var _step: int = 0
var _t0: float = 0.0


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
			_main.ctx.selected_map_name = "Monster01"
		_main.call("_start_selected_match")
	elif _step == 1 and _elapsed >= 1.0:
		_step = 2
		_main.call("_on_boss_stage_clear_received", 0, false)
		_t0 = _elapsed
	elif _step == 2 and _elapsed >= _t0 + 2.0:
		_step = 3
		_save("chain_01_m1_clear_board.png")
		_main.call("_on_boss_stage_change_received", 118, 1, false)
		_main.call("_on_boss_stage_load_ready", "Monster02", 582)
		_t0 = _elapsed
	elif _step == 3 and _elapsed >= _t0 + 0.5:
		_step = 4
		_save("chain_02_m2_ready.png")
	elif _step == 4 and _elapsed >= _t0 + 2.6:
		_step = 5
		_save("chain_03_m2_start_chained.png")
		quit(0)
		return true
	return false
