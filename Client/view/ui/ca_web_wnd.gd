# @orig_class: CWebWnd
# @c_ref: sub_A85B1C, sub_A857D1
# @port_phase: P2_UI_CORE
class_name CAWebWnd
extends CAWndView

# Direct port of CWebWnd (ca_part2.c:486581-486850).
# Verified C assets & layout in assets_compact.txt + sub_A85B1C (ca_part2.c:486795-486812):
#   - Web screen backdrop: "Etc/WebScreen" (aEtcWebscreen)
#   - Loading animation:   "Etc/WebLoading" (aEtcWebloading)
#   - Exit button sprite:  "Etc/BtWebExit" (CTRL_ID_EXIT = 2010 at (679, 572))
# Embeds CAWebControl (CWebControl) + 1 CCtrlButton (exit).
# Embedded Win32 COM IWebBrowser2 ActiveX host rendering: unknown (OS-native).

signal web_window_closed()

const ASSET_WEB_SCREEN: String = "Etc/WebScreen"
const ASSET_WEB_LOADING: String = "Etc/WebLoading"
const ASSET_BT_WEB_EXIT: String = "Etc/BtWebExit"
const CTRL_ID_EXIT: int = 2010
const POS_BTN_EXIT: Vector2 = Vector2(679.0, 572.0)
const NATIVE_BROWSER_HOST_STATUS: String = "unknown"

var web_control: CAWebControl = null
var btn_exit: CACtrlButton = null
var loading_img: CACtrlImage = null
var is_closed: bool = false


# @c_ref: sub_A85B1C (ca_part2.c:486736-486816)
func _init(p_id: int = 0) -> void:
	super._init(p_id, Vector2.ZERO, Vector2.ZERO)
	web_control = CAWebControl.new()
	web_control.load_state_changed.connect(_on_web_load_state)

	loading_img = CACtrlImage.new(100, Vector2.ZERO)
	loading_img.visible = false
	register_ctrl(100, loading_img)

	btn_exit = CACtrlButton.new(CTRL_ID_EXIT, POS_BTN_EXIT)
	btn_exit.no_fallback_draw = true
	register_ctrl(CTRL_ID_EXIT, btn_exit)


func bind_assets(img_lib: CAImageLib) -> bool:
	if img_lib == null:
		return false
	var any_ok: bool = false
	var bg: CAImageResource = img_lib.load_sprite(ASSET_WEB_SCREEN)
	if bg != null and bg.is_valid():
		set_bg_image(bg, true)
		any_ok = true
	var load_res: CAImageResource = img_lib.load_sprite(ASSET_WEB_LOADING)
	if load_res != null and load_res.is_valid():
		loading_img.bind_image(load_res, Vector2.ZERO, false, false)
		loading_img.set_playing(true, true)
		any_ok = true
	if btn_exit != null and btn_exit.bind_sprite(img_lib, [ASSET_BT_WEB_EXIT], POS_BTN_EXIT, "", Vector2.ZERO, "blue", false):
		any_ok = true
	return any_ok


func navigate(url: String) -> bool:
	is_closed = false
	show_wnd(true)
	return web_control.navigate(url)


func close_web_wnd() -> void:
	is_closed = true
	web_control.close_control()
	show_wnd(false)
	web_window_closed.emit()


func _on_web_load_state(is_loading: bool) -> void:
	if loading_img != null:
		loading_img.visible = is_loading


func _on_child_command(cid: int) -> void:
	super._on_child_command(cid)
	if cid == CTRL_ID_EXIT:
		close_web_wnd()
