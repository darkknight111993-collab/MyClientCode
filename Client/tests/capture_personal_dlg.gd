extends SceneTree
# Renders ProfilePartySystemDlgView (Ca Nhan) across every main tab and sub-tab and saves PNGs to ../screenshots/.
# Run (windowed, needs GPU): godot --path Client --resolution 800x600 -s res://tests/capture_personal_dlg.gd

var _dlg: ProfilePartySystemDlgView = null
var _frame: int = 0
var _step: int = 0
var _out_dir: String = ""

const SHOTS: Array[Dictionary] = [
	{"name": "01_info_profile", "main": 0, "sub": 3},
	{"name": "02_info_couple", "main": 0, "sub": 4},
	{"name": "03_info_guild", "main": 0, "sub": 5},
	{"name": "04_info_ladder", "main": 0, "sub": 6},
	{"name": "05_info_winning", "main": 0, "sub": 7},
	{"name": "06_info_title", "main": 0, "sub": 8},
	{"name": "07_item_present", "main": 1, "sub": 9},
	{"name": "08_item_item", "main": 1, "sub": 10},
	{"name": "09_item_chara", "main": 1, "sub": 11},
	{"name": "10_item_emote", "main": 1, "sub": 12},
	{"name": "11_item_slot", "main": 1, "sub": 13},
	{"name": "12_guild_info", "main": 2, "sub": 14},
	{"name": "13_guild_users", "main": 2, "sub": 15},
	{"name": "14_guild_bbs", "main": 2, "sub": 16},
	{"name": "15_guild_admin", "main": 2, "sub": 17},
]


func _initialize() -> void:
	root.size = Vector2i(800, 600)
	_out_dir = ProjectSettings.globalize_path("res://../screenshots")
	DirAccess.make_dir_recursive_absolute(_out_dir)
	var catalog: CatalogDB = CatalogDB.new()
	catalog.load_all()
	var ctx: AppContext = AppContext.new()
	var f: FileAccess = FileAccess.open("res://data/mock_accounts.json", FileAccess.READ)
	if f != null:
		var parsed: Variant = JSON.parse_string(f.get_as_text())
		f.close()
		if parsed is Dictionary:
			ctx.load_mock_accounts_dict(parsed as Dictionary)
			ctx.login_mock_account("test01", "123456", true)
	_dlg = ProfilePartySystemDlgView.new()
	_dlg.bind_context(ctx, catalog.get_shared_image_lib())
	root.add_child(_dlg)
	_dlg.open_profile(0)
	_apply_shot(SHOTS[0])


func _apply_shot(shot: Dictionary) -> void:
	_dlg._select_main_tab(int(shot["main"]))
	_dlg._select_sub_tab(int(shot["sub"]))
	_frame = 0


func _process(_d: float) -> bool:
	_frame += 1
	if _frame >= 6:
		var shot: Dictionary = SHOTS[_step]
		var out_path: String = _out_dir.path_join("personal_" + str(shot["name"]) + ".png")
		var img: Image = root.get_texture().get_image()
		if img != null:
			img.save_png(out_path)
			print("[CAP] saved ", out_path)
		_step += 1
		if _step >= SHOTS.size():
			quit()
			return true
		_apply_shot(SHOTS[_step])
	return false
