# @orig_class: COneClickBaseDlg, COneClickConfirmDlg, COneClickSelectDlg
# @c_ref: sub_9687D4, sub_968815, sub_9688AB, sub_968926, sub_968A04, sub_9691DE, sub_96946D, sub_969521, sub_96962F, sub_969720, sub_9697C9, sub_96984D, sub_969931, sub_9699F0, sub_969A39
# @port_phase: P2_UI_CORE
class_name CAOneClickBaseDlg
extends CAWndView

# Direct port of COneClickBaseDlg, COneClickConfirmDlg, and COneClickSelectDlg (ca_part2.c:241914-243035).
# Verified C constants & assets in assets_compact.txt:
#   - Base embeds 1 CCtrlMsgView (ID = 6911, line height = font_h + 5, sub_969931):
#       Standard rect (sub_969A39): Rect2i(35, 112, 390, 120)
#       NewUserReward rect (sub_9699F0): Rect2i(53, 127, 390, 120), 3 reward icons at x=128/236/344, y=201
#       Colors: bg RGB(255, 255, 255), text RGB(1, 75, 158)
#   - Confirm mode (COneClickConfirmDlg):
#       bg: "OneClick/OneClick_Dlg_Confirm"
#       button ID 6910 at (188, 248): "OneClick/OneClick_Bt_Next" or "Etc/BtOk" -> closes with result 3
#       KeymapPopup OK: ID 6910 at (180, 302); NewUserReward OK: ID 6910 at (203, 299)
#   - Select mode (COneClickSelectDlg):
#       bg: "OneClick/OneClick_Dlg_Select"
#       button ID 6930 at (128, 248) "Etc/BtYes" (or (124, 244) "OneClick/OneClick_Bt_JoinNow") -> result 3
#       button ID 6931 at (244, 248) "Etc/BtNo" / "Etc/BtCancel" -> result 1

signal dialog_closed(result_id: int)

enum EOneClickKind {
	KIND_BASE = 0,
	KIND_CONFIRM = 1,
	KIND_SELECT = 2,
}

const CTRL_ID_CONFIRM_NEXT: int = 6910
const CTRL_ID_MSG_VIEW: int = 6911
const CTRL_ID_SELECT_YES: int = 6930
const CTRL_ID_SELECT_NO: int = 6931

const RESULT_CONFIRM: int = 3
const RESULT_DECLINE: int = 1

const MSG_RECT_STANDARD: Rect2i = Rect2i(35, 112, 390, 120)
const MSG_RECT_NEW_USER_REWARD: Rect2i = Rect2i(53, 127, 390, 120)
const MSG_BG_COLOR: Color = Color8(255, 255, 255)
const MSG_TEXT_COLOR: Color = Color8(1, 75, 158)
const MSG_LINE_EXTRA_H: int = 5

const POS_CONFIRM_NEXT: Vector2 = Vector2(188.0, 248.0)
const POS_KEYMAP_OK: Vector2 = Vector2(180.0, 302.0)
const POS_REWARD_OK: Vector2 = Vector2(203.0, 299.0)
const POS_SELECT_YES: Vector2 = Vector2(128.0, 248.0)
const POS_SELECT_JOIN_NOW: Vector2 = Vector2(124.0, 244.0)
const POS_SELECT_NO: Vector2 = Vector2(244.0, 248.0)

const REWARD_ICON_START_X: int = 128
const REWARD_ICON_STEP_X: int = 108
const REWARD_ICON_BASE_Y: int = 201

const ASSET_BG_CONFIRM: String = "OneClick/OneClick_Dlg_Confirm"
const ASSET_BG_SELECT: String = "OneClick/OneClick_Dlg_Select"
const ASSET_BT_NEXT: String = "OneClick/OneClick_Bt_Next"
const ASSET_BT_JOIN_NOW: String = "OneClick/OneClick_Bt_JoinNow"
const ASSET_BT_OK: String = "Etc/BtOk"
const ASSET_BT_YES: String = "Etc/BtYes"
const ASSET_BT_NO: String = "Etc/BtNo"
const ASSET_BT_CANCEL: String = "Etc/BtCancel"

var one_click_kind: int = EOneClickKind.KIND_BASE
var use_join_now_style: bool = false
var use_ok_for_confirm: bool = false
var last_result_id: int = 0
var is_closed: bool = false

var msg_view: CACtrlMsgView = null
var btn_primary: CACtrlButton = null
var btn_secondary: CACtrlButton = null


# @c_ref: sub_9687D4, sub_968815, sub_968926, sub_969931, sub_969A39
func _init(p_id: int = 0, p_kind: int = EOneClickKind.KIND_CONFIRM, p_use_join_now: bool = false) -> void:
	super._init(p_id, Vector2.ZERO, Vector2.ZERO)
	one_click_kind = p_kind
	use_join_now_style = p_use_join_now
	_build_controls()


func _build_controls() -> void:
	msg_view = CACtrlMsgView.new(CTRL_ID_MSG_VIEW, Vector2(MSG_RECT_STANDARD.size.x, MSG_RECT_STANDARD.size.y))
	msg_view.set_orig_rect(
		float(MSG_RECT_STANDARD.position.x),
		float(MSG_RECT_STANDARD.position.y),
		float(MSG_RECT_STANDARD.size.x),
		float(MSG_RECT_STANDARD.size.y)
	)
	msg_view.set_no_fallback_draw(true, 11)
	register_ctrl(CTRL_ID_MSG_VIEW, msg_view)

	match one_click_kind:
		EOneClickKind.KIND_CONFIRM:
			btn_primary = CACtrlButton.new(CTRL_ID_CONFIRM_NEXT, POS_CONFIRM_NEXT)
			btn_primary.no_fallback_draw = true
			register_ctrl(CTRL_ID_CONFIRM_NEXT, btn_primary)
		EOneClickKind.KIND_SELECT:
			var yes_pos: Vector2 = POS_SELECT_JOIN_NOW if use_join_now_style else POS_SELECT_YES
			btn_primary = CACtrlButton.new(CTRL_ID_SELECT_YES, yes_pos)
			btn_primary.no_fallback_draw = true
			register_ctrl(CTRL_ID_SELECT_YES, btn_primary)
			btn_secondary = CACtrlButton.new(CTRL_ID_SELECT_NO, POS_SELECT_NO)
			btn_secondary.no_fallback_draw = true
			register_ctrl(CTRL_ID_SELECT_NO, btn_secondary)
		_:
			pass


# @c_ref: sub_96946D, sub_969521, sub_96962F, sub_969720
func bind_assets(img_lib: CAImageLib) -> bool:
	if img_lib == null:
		return false
	var any_ok: bool = false
	match one_click_kind:
		EOneClickKind.KIND_CONFIRM:
			var bg: CAImageResource = img_lib.load_sprite(ASSET_BG_CONFIRM)
			if bg != null and bg.is_valid():
				set_bg_image(bg, true)
				any_ok = true
			var bt_path: String = ASSET_BT_OK if use_ok_for_confirm else ASSET_BT_NEXT
			if btn_primary != null and btn_primary.bind_sprite(img_lib, [bt_path], POS_CONFIRM_NEXT, "", Vector2.ZERO, "blue", true):
				any_ok = true
		EOneClickKind.KIND_SELECT:
			var bg_s: CAImageResource = img_lib.load_sprite(ASSET_BG_SELECT)
			if bg_s != null and bg_s.is_valid():
				set_bg_image(bg_s, true)
				any_ok = true
			var yes_pos: Vector2 = POS_SELECT_JOIN_NOW if use_join_now_style else POS_SELECT_YES
			var yes_path: String = ASSET_BT_JOIN_NOW if use_join_now_style else ASSET_BT_YES
			var no_path: String = ASSET_BT_CANCEL if use_join_now_style else ASSET_BT_NO
			if btn_primary != null and btn_primary.bind_sprite(img_lib, [yes_path], yes_pos, "", Vector2.ZERO, "blue", true):
				any_ok = true
			if btn_secondary != null and btn_secondary.bind_sprite(img_lib, [no_path], POS_SELECT_NO, "", Vector2.ZERO, "blue", true):
				any_ok = true
		_:
			pass
	return any_ok


func set_message(text_body: String) -> void:
	if msg_view == null:
		return
	msg_view.clear_messages()
	for line: String in text_body.split("\n"):
		msg_view.append_message("", line, CACtrlMsgView.EMsgKind.MSG_NORMAL)


func close_with_result(result_id: int) -> void:
	last_result_id = result_id
	is_closed = true
	show_wnd(false)
	dialog_closed.emit(result_id)


func _on_child_command(cid: int) -> void:
	super._on_child_command(cid)
	if cid == CTRL_ID_CONFIRM_NEXT or cid == CTRL_ID_SELECT_YES:
		close_with_result(RESULT_CONFIRM)
	elif cid == CTRL_ID_SELECT_NO:
		close_with_result(RESULT_DECLINE)
