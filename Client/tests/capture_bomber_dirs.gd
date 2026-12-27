extends SceneTree
# Moves BazziPro with REAL keyboard events (KEY_RIGHT, KEY_DOWN, KEY_LEFT, KEY_UP)
# on open Monster01 arena (after CHUẨN BỊ ends) and captures all 4 directions.
# Run: godot --path Client --resolution 800x600 -s res://tests/capture_bomber_dirs.gd

var _main: Node = null
var _out_dir: String = ""
var _elapsed: float = 0.0
var _step: int = 0
var _t0: float = 0.0
var _held_key: int = 0


func _initialize() -> void:
	root.size = Vector2i(800, 600)
	_out_dir = ProjectSettings.globalize_path("res://../screenshots")
	DirAccess.make_dir_recursive_absolute(_out_dir)
	var packed: PackedScene = load("res://scenes/main.tscn") as PackedScene
	_main = packed.instantiate()
	root.add_child(_main)


func _send_key(keycode: int, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.physical_keycode = keycode
	ev.pressed = pressed
	Input.parse_input_event(ev)


func _press_only(keycode: int) -> void:
	if _held_key != 0:
		_send_key(_held_key, false)
	_held_key = keycode
	if keycode != 0:
		_send_key(keycode, true)


func _save(filename: String) -> void:
	var gv = _main.game_view if "game_view" in _main else null
	var mc = gv.match_ctrl if (gv != null and "match_ctrl" in gv) else null
	if mc != null and mc.bombers.size() > 0:
		var b = mc.bombers[0]
		print("[CAP %s] pos=(%d,%d) facing=%d state=%d dir_off=%s" % [
			filename, b.pos_x, b.pos_y, b.get_facing_dir(), b.state, str(b.get_char_deco_dir_offset())
		])
	var out_path: String = _out_dir.path_join(filename)
	var img: Image = root.get_texture().get_image()
	if img != null:
		img.save_png(out_path)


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
			_main.ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_NORMAL
			_main.ctx.selected_map_name = "Patrit01"
		_main.call("_start_selected_match")
		_t0 = _elapsed
	elif _step == 1 and _elapsed >= _t0 + 1.5:
		_step = 2
		# Place player in open lane on Patrit01 so all 4 directions can walk cleanly
		var gv = _main.game_view if "game_view" in _main else null
		var mc = gv.match_ctrl if (gv != null and "match_ctrl" in gv) else null
		if mc != null and mc.bombers.size() > 0:
			mc.bombers[0].set_pos(7 * 40, 2 * 40 + 39)
		_press_only(KEY_RIGHT)
		_t0 = _elapsed
	elif _step == 2 and _elapsed >= _t0 + 0.35:
		_step = 3
		_save("bomber_key_right.png")
		_press_only(KEY_DOWN)
	elif _step == 3 and _elapsed >= _t0 + 0.70:
		_step = 4
		_save("bomber_key_down.png")
		_press_only(KEY_LEFT)
	elif _step == 4 and _elapsed >= _t0 + 1.05:
		_step = 5
		_save("bomber_key_left.png")
		_press_only(KEY_UP)
	elif _step == 5 and _elapsed >= _t0 + 1.40:
		_step = 6
		_save("bomber_key_up.png")
		var ld: Dictionary = _main.ctx.get_active_cosmetic_loadout()
		print("[AVATAR_SLOTS_DICT] ", str(ld.get("avatar_slots", {})))
		var gv = _main.game_view if "game_view" in _main else null
		var mc = gv.match_ctrl if (gv != null and "match_ctrl" in gv) else null
		if mc != null and mc.bombers.size() > 0:
			var b = mc.bombers[0]
			for si in range(b.avatar_layer_paths.size()):
				if not str(b.avatar_layer_paths[si]).is_empty():
					print("[BOMBER_SLOT %d] %s" % [si, b.avatar_layer_paths[si]])
		_press_only(0)
		quit(0)
		return true
	return false
