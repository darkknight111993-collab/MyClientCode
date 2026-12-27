extends SceneTree
# Captures real MODE_MONSTER (5, cpp_game_type=14) stage end -> stage change -> stage start transitions.
# Run: godot --path Client --resolution 800x600 -s res://tests/capture_monster_stage_flow.gd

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
			_main.ctx.selected_map_name = "Aqua01"
	elif _frame == 5:
		_main.call("_start_selected_match")
	elif _frame == 12:
		# Stage End / Clear (CStageClearComponent::sub_7560FB)
		_main.call("_on_boss_stage_clear_received", 0, false)
	elif _frame == 20:
		_save("monster_01_stage_clear.png")
		# Stage Change (CStageClearComponent::sub_755898)
		_main.call("_on_boss_stage_change_received", 0, 1, false)
	elif _frame == 28:
		_save("monster_02_stage_change.png")
		# Stage Start on next map Aqua02 (CStageClearComponent::sub_756621)
		_main.call("_on_boss_stage_load_ready", "Aqua02", 2)
	elif _frame == 38:
		_save("monster_03_stage_start.png")
		quit(0)
		return true
	return false
