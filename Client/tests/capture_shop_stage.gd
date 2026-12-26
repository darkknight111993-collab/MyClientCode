extends SceneTree
# Renders ShopStageView (normal 2x5 grid & featured main view) and saves PNGs to ../screenshots/.
# Run (windowed, needs GPU): godot --path Client --resolution 800x600 -s res://tests/capture_shop_stage.gd

var _shop: ShopStageView = null
var _frame: int = 0
var _step: int = 0
var _out_dir: String = ""

const SHOTS: Array[Dictionary] = [
	{"name": "01_normal_grid", "main": 5000, "sub": 5051, "expand_char": false},
	{"name": "02_featured_main", "main": 5000, "sub": 5050, "expand_char": false},
	{"name": "03_char_tab", "main": 5003, "sub": 5149, "expand_char": false},
	{"name": "04_slot_tab", "main": 5004, "sub": 5201, "expand_char": false},
	{"name": "05_char_dropdown", "main": 5000, "sub": 5051, "expand_char": true},
	{"name": "06_buy_dialog", "main": 5000, "sub": 5051, "expand_char": false, "open_buy": true},
]


var _buy_dlg: ShopBuyPresentDlgView = null
var _ctx: AppContext = null
var _img_lib: CAImageLib = null

func _initialize() -> void:
	root.size = Vector2i(800, 600)
	_out_dir = ProjectSettings.globalize_path("res://../screenshots")
	DirAccess.make_dir_recursive_absolute(_out_dir)
	var catalog: CatalogDB = CatalogDB.new()
	catalog.load_all()
	_img_lib = catalog.get_shared_image_lib()
	_ctx = AppContext.new()
	var f: FileAccess = FileAccess.open("res://data/mock_accounts.json", FileAccess.READ)
	if f != null:
		var parsed: Variant = JSON.parse_string(f.get_as_text())
		f.close()
		if parsed is Dictionary:
			_ctx.load_mock_accounts_dict(parsed as Dictionary)
			_ctx.login_mock_account("test01", "123456", true)
	_shop = ShopStageView.new()
	_shop.bind_context(_ctx, _img_lib)
	root.add_child(_shop)
	_buy_dlg = ShopBuyPresentDlgView.new()
	_buy_dlg.bind_context(_ctx, _img_lib)
	root.add_child(_buy_dlg)
	_apply_shot(SHOTS[0])


func _apply_shot(shot: Dictionary) -> void:
	_shop.select_main_tab(int(shot["main"]))
	_shop.select_sub_tab(int(shot["sub"]))
	_shop.char_selector_expanded = bool(shot.get("expand_char", false))
	_shop._sync_char_selector_ui()
	if bool(shot.get("open_buy", false)) and _buy_dlg != null and not _shop.filtered_items.is_empty():
		_buy_dlg.open_for_item(_shop.filtered_items[0], ShopBuyPresentDlgView.EShopDlgMode.MODE_BUY)
	elif _buy_dlg != null:
		_buy_dlg.close_dialog()
	_frame = 0


func _process(_d: float) -> bool:
	_frame += 1
	if _frame >= 8:
		var shot: Dictionary = SHOTS[_step]
		var out_path: String = _out_dir.path_join("shop_" + str(shot["name"]) + ".png")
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
