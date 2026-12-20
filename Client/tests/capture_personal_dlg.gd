extends SceneTree
# Renders ProfilePartySystemDlgView (Ca Nhan) and saves screenshots for GameStage comparison.
# Run (windowed, needs GPU): godot --path Client --resolution 1280x720 -s res://tests/capture_personal_dlg.gd

var _dlg: Node = null
var _frame: int = 0
var _tab: int = 0


func _initialize() -> void:
	root.size = Vector2i(1280, 720)
	var catalog: CatalogDB = CatalogDB.new()
	catalog.load_all()
	_dlg = ProfilePartySystemDlgView.new()
	_dlg.bind_context(AppContext.new(), catalog.get_shared_image_lib())
	root.add_child(_dlg)
	_dlg.open_profile(1)


func _process(_d: float) -> bool:
	_frame += 1
	if _frame == 20:
		root.get_texture().get_image().save_png("user://personal_dlg_tab1.png")
		print("[CAP] saved ", ProjectSettings.globalize_path("user://personal_dlg_tab1.png"))
		quit()
	return false
