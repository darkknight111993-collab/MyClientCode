# @orig_class: CWebDlg
# @c_ref: sub_A861A2, sub_A8639E, sub_A86103
# @port_phase: P2_UI_CORE
class_name CAWebDlg
extends CAWndView

# Direct port of CWebDlg (ca_part2.c:487105-487254).
# Verified C constants & assets in assets_compact.txt (sub_A8639E):
#   - Embeds CAWebControl (CWebControl)
#   - Checkbox "ShowAgain" ("don't show again"): ID = 2011, sprite = "Etc/BtCheckBox"
#   - Close button "CloseWebButton":             ID = 2010, sprite = "Etc/BtClose"
#   - Positions for both buttons are passed in via caller arguments (a2, a3) in sub_A8639E.
# Native Win32 COM/ActiveX web surface rendering: unknown / unsupported in Godot runtime.

signal web_dialog_closed(dont_show_again: bool)
signal dont_show_again_toggled(checked: bool)

const CTRL_ID_CLOSE_WEB: int = 2010
const CTRL_ID_SHOW_AGAIN: int = 2011

const ASSET_BT_CHECKBOX: String = "Etc/BtCheckBox"
const ASSET_BT_CLOSE: String = "Etc/BtClose"
const ASSET_WEB_SCREEN: String = "Etc/WebScreen"
const ASSET_WEB_LOADING: String = "Etc/WebLoading"
const NATIVE_BROWSER_HOST_STATUS: String = "unknown"

var web_control: CAWebControl = null
var dont_show_again: bool = false
var is_closed: bool = false
var checkbox_pos: Vector2 = Vector2.ZERO
var close_pos: Vector2 = Vector2.ZERO

var btn_show_again: CACtrlButton = null
var btn_close: CACtrlButton = null


# @c_ref: sub_A861A2 (ca_part2.c:487105-487128)
func _init(p_id: int = 0, p_checkbox_pos: Vector2 = Vector2.ZERO, p_close_pos: Vector2 = Vector2.ZERO) -> void:
	super._init(p_id, Vector2.ZERO, Vector2.ZERO)
	checkbox_pos = p_checkbox_pos
	close_pos = p_close_pos
	web_control = CAWebControl.new()
	_build_controls()


# @c_ref: sub_A8639E (ca_part2.c:487194-487254)
func _build_controls() -> void:
	btn_show_again = CACtrlButton.new(CTRL_ID_SHOW_AGAIN, checkbox_pos)
	btn_show_again.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_TOGGLE_BANNER
	btn_show_again.no_fallback_draw = true
	register_ctrl(CTRL_ID_SHOW_AGAIN, btn_show_again)

	btn_close = CACtrlButton.new(CTRL_ID_CLOSE_WEB, close_pos)
	btn_close.no_fallback_draw = true
	register_ctrl(CTRL_ID_CLOSE_WEB, btn_close)


func set_button_positions(p_checkbox_pos: Vector2, p_close_pos: Vector2) -> void:
	checkbox_pos = p_checkbox_pos
	close_pos = p_close_pos
	if btn_show_again != null:
		btn_show_again.set_orig_pos(checkbox_pos.x, checkbox_pos.y)
	if btn_close != null:
		btn_close.set_orig_pos(close_pos.x, close_pos.y)


# @c_ref: sub_A8639E (ca_part2.c:487232-487251)
func bind_assets(img_lib: CAImageLib) -> bool:
	if img_lib == null:
		return false
	var any_ok: bool = false
	if btn_show_again != null and btn_show_again.bind_sprite(img_lib, [ASSET_BT_CHECKBOX], checkbox_pos, "", Vector2.ZERO, "blue", true):
		any_ok = true
	if btn_close != null and btn_close.bind_sprite(img_lib, [ASSET_BT_CLOSE], close_pos, "", Vector2.ZERO, "blue", true):
		any_ok = true
	return any_ok


func navigate(url: String) -> bool:
	is_closed = false
	show_wnd(true)
	return web_control.navigate(url)


func close_web_dlg() -> void:
	is_closed = true
	web_control.close_control()
	show_wnd(false)
	web_dialog_closed.emit(dont_show_again)


func _on_child_command(cid: int) -> void:
	super._on_child_command(cid)
	if cid == CTRL_ID_SHOW_AGAIN:
		dont_show_again = not dont_show_again
		if btn_show_again != null:
			btn_show_again.set_selected(dont_show_again)
		dont_show_again_toggled.emit(dont_show_again)
	elif cid == CTRL_ID_CLOSE_WEB:
		close_web_dlg()
