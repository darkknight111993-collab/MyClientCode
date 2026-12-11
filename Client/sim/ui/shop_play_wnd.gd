# @orig_class: CShopPlayWnd
# @status: done
class_name ShopPlayWnd
extends UIDialog

var play_map: ShopPlayMap = null
var preview_bomber: GOShopBomber = null
var preview_running: bool = false


# @orig_method: 0x007F28D0 CShopPlayWnd::CShopPlayWnd
func _init() -> void:
	super._init()
	play_map = ShopPlayMap.new()
	preview_bomber = GOShopBomber.new()
	preview_running = false


# @orig_method: 0x007F2990 CShopPlayWnd::~CShopPlayWnd
func close() -> void:
	preview_running = false
	if preview_bomber != null:
		preview_bomber.dispose()
	if play_map != null:
		play_map.dispose()
	super.close()


func start_preview() -> void:
	preview_running = true


func update(delta_ms: int) -> void:
	super.update(delta_ms)
	if preview_running and preview_bomber != null:
		preview_bomber.update_actions(delta_ms)
