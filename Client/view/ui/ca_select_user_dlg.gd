# @orig_class: CSelectUserDlg
# @c_ref: sub_606320, sub_6065A1, sub_606243
# @port_phase: P2_UI_CORE
class_name CASelectUserDlg
extends CAWndView

# Direct port of CSelectUserDlg (ca_part1.c:426595-426881).
# Verified C constants & assets in assets_compact.txt:
#   - Background: "Etc/Dlg_SelectUser"
#   - Cancel button: ID = 2, pos = (124, 176), sprite = "Etc/BtCancel"
#   - Select button 0: ID = 8000, pos = (246, 104), sprite = "Etc/Dlg_SelectUserBt_Select"
#   - Select button 1: ID = 8001, pos = (246, 131), sprite = "Etc/Dlg_SelectUserBt_Select"
#   - Text draw positions (ca_part1.c:426711-426755):
#       Prompt: (32, 76), RGB(0, 105, 189)
#       User 0: (144, 109), max 12 chars, RGB(0, 58, 115) / active RGB(0, 105, 189)
#       User 1: (144, 136), max 12 chars, RGB(0, 58, 115) / active RGB(0, 105, 189)

signal user_selected(slot_index: int, user_name: String)
signal selection_canceled()

const CTRL_ID_CANCEL: int = 2
const CTRL_ID_SELECT_0: int = 8000
const CTRL_ID_SELECT_1: int = 8001

const POS_BTN_CANCEL: Vector2 = Vector2(124.0, 176.0)
const POS_BTN_SELECT_0: Vector2 = Vector2(246.0, 104.0)
const POS_BTN_SELECT_1: Vector2 = Vector2(246.0, 131.0)

const POS_LABEL_PROMPT: Vector2 = Vector2(32.0, 76.0)
const POS_LABEL_USER_0: Vector2 = Vector2(144.0, 109.0)
const POS_LABEL_USER_1: Vector2 = Vector2(144.0, 136.0)
const USER_NAME_MAX_CHARS: int = 12

const COLOR_PROMPT: Color = Color8(0, 105, 189)
const COLOR_USER_NORMAL: Color = Color8(0, 58, 115)
const COLOR_USER_ACTIVE: Color = Color8(0, 105, 189)

const ASSET_BG_SELECT_USER: String = "Etc/Dlg_SelectUser"
const ASSET_BT_CANCEL: String = "Etc/BtCancel"
const ASSET_BT_SELECT: String = "Etc/Dlg_SelectUserBt_Select"

var user_names: Array[String] = ["", ""]
var selected_slot: int = -1
var is_closed: bool = false

var btn_cancel: CACtrlButton = null
var btn_select_0: CACtrlButton = null
var btn_select_1: CACtrlButton = null


# @c_ref: sub_606320, sub_6065A1 (ca_part1.c:426595-426881)
func _init(p_id: int = 0, p_user0: String = "", p_user1: String = "") -> void:
	super._init(p_id, Vector2.ZERO, Vector2.ZERO)
	user_names[0] = p_user0
	user_names[1] = p_user1
	_build_controls()


func _build_controls() -> void:
	btn_cancel = CACtrlButton.new(CTRL_ID_CANCEL, POS_BTN_CANCEL)
	btn_cancel.no_fallback_draw = true
	register_ctrl(CTRL_ID_CANCEL, btn_cancel)

	btn_select_0 = CACtrlButton.new(CTRL_ID_SELECT_0, POS_BTN_SELECT_0)
	btn_select_0.no_fallback_draw = true
	register_ctrl(CTRL_ID_SELECT_0, btn_select_0)

	btn_select_1 = CACtrlButton.new(CTRL_ID_SELECT_1, POS_BTN_SELECT_1)
	btn_select_1.no_fallback_draw = true
	register_ctrl(CTRL_ID_SELECT_1, btn_select_1)


func bind_assets(img_lib: CAImageLib) -> bool:
	if img_lib == null:
		return false
	var any_ok: bool = false
	var bg: CAImageResource = img_lib.load_sprite(ASSET_BG_SELECT_USER)
	if bg != null and bg.is_valid():
		set_bg_image(bg, true)
		any_ok = true
	if btn_cancel != null and btn_cancel.bind_sprite(img_lib, [ASSET_BT_CANCEL], POS_BTN_CANCEL, "", Vector2.ZERO, "blue", true):
		any_ok = true
	if btn_select_0 != null and btn_select_0.bind_sprite(img_lib, [ASSET_BT_SELECT], POS_BTN_SELECT_0, "", Vector2.ZERO, "blue", true):
		any_ok = true
	if btn_select_1 != null and btn_select_1.bind_sprite(img_lib, [ASSET_BT_SELECT], POS_BTN_SELECT_1, "", Vector2.ZERO, "blue", true):
		any_ok = true
	return any_ok


func set_users(p_user0: String, p_user1: String) -> void:
	user_names[0] = p_user0
	user_names[1] = p_user1
	if btn_select_0 != null:
		btn_select_0.enable_btn(not p_user0.is_empty())
	if btn_select_1 != null:
		btn_select_1.enable_btn(not p_user1.is_empty())


func _on_child_command(cid: int) -> void:
	super._on_child_command(cid)
	if cid == CTRL_ID_SELECT_0:
		selected_slot = 0
		is_closed = true
		show_wnd(false)
		user_selected.emit(0, user_names[0])
	elif cid == CTRL_ID_SELECT_1:
		selected_slot = 1
		is_closed = true
		show_wnd(false)
		user_selected.emit(1, user_names[1])
	elif cid == CTRL_ID_CANCEL:
		selected_slot = -1
		is_closed = true
		show_wnd(false)
		selection_canceled.emit()
