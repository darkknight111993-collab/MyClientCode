# @orig_class: CNoticeDlg
# @c_ref: sub_5F9C57, sub_5FBF3F, sub_5FD4E2, sub_5FD638, sub_5FDB92, sub_5FE047
# @port_phase: P2_UI_CORE
class_name CANoticeDlg
extends CAWndView

# Direct port of CNoticeDlg (ca_part1.c:417625-421358).
# Verified C constants & layouts:
#   Backgrounds (verified in assets_compact.txt):
#     - Etc/Dlg_Notice (normal)
#     - Etc/Dlg_Notice_Ret (confirm/return)
#   Embedded CCtrlMsgView:
#     - ID = 1234
#     - Standard rect (sub_5FD4E2 / sub_5FD638 / sub_5FDB92): (31, 84, 240, 92)
#     - Scrollbar rect (sub_5FD4E2 / sub_5FD638 / sub_5FDB92): (272, 75, 19, 106)
#     - Single-OK rect (sub_5FE047): (33, 199, 246, 40)
#   Vertical centering (sub_5FBF3F):
#     - If line_count < 7, prepend int((7 - line_count) / 2) blank lines.
#   Button layouts (verified in assets_compact.txt):
#     - OK+Cancel (sub_5FDB92): ID 1 at (51, 207) Etc/BtOk; ID 2 at (167, 207) Etc/BtCancel
#     - Yes+No (sub_5FD638): ID 1 at (51, 207) Etc/BtYes; ID 2 at (167, 207) Etc/BtNo
#     - Single Close (sub_5FD4E2): ID 2 at (109, 207) Etc/BtClose
#     - Single OK (sub_5FE047): ID 1 at (109, 269) Etc/BtOk
#     - Receive+Delete (sub_5FD638 mode 2): ID 1 at (51, 207) Etc/BtReceive; ID 2 at (167, 207) Etc/BtDelete
#       (verified in IDA 0x5FD73F..0x5FD754; note: VN fx.idx omits these 2 unused sprites).

signal dialog_closed(result_id: int)

enum ENoticeLayout {
	LAYOUT_SINGLE_CLOSE = 0,   # sub_5FD4E2
	LAYOUT_OK_CANCEL = 1,      # sub_5FDB92 / sub_5FD638 mode 0
	LAYOUT_YES_NO = 2,         # sub_5FD638 mode 1
	LAYOUT_SINGLE_OK = 3,      # sub_5FE047
	LAYOUT_NONE = 4,           # CNoticeDlgWithoutButton
	LAYOUT_RECEIVE_DELETE = 5, # sub_5FD638 mode 2 (Etc/BtReceive + Etc/BtDelete)
}

const CTRL_ID_OK: int = 1
const CTRL_ID_CANCEL: int = 2
const CTRL_ID_MSG_VIEW: int = 1234

const CENTER_MIN_LINES: int = 7
const MSG_RECT_STANDARD: Rect2 = Rect2(31.0, 84.0, 240.0, 92.0)
const SCROLL_RECT_STANDARD: Rect2 = Rect2(272.0, 75.0, 19.0, 106.0)
const MSG_RECT_SINGLE_OK: Rect2 = Rect2(33.0, 199.0, 246.0, 40.0)

const POS_BTN_LEFT: Vector2 = Vector2(51.0, 207.0)
const POS_BTN_RIGHT: Vector2 = Vector2(167.0, 207.0)
const POS_BTN_CENTER_CLOSE: Vector2 = Vector2(109.0, 207.0)
const POS_BTN_CENTER_OK: Vector2 = Vector2(109.0, 269.0)

const ASSET_BG_NOTICE: String = "Etc/Dlg_Notice"
const ASSET_BG_NOTICE_RET: String = "Etc/Dlg_Notice_Ret"
const ASSET_BT_OK: String = "Etc/BtOk"
const ASSET_BT_CANCEL: String = "Etc/BtCancel"
const ASSET_BT_YES: String = "Etc/BtYes"
const ASSET_BT_NO: String = "Etc/BtNo"
const ASSET_BT_CLOSE: String = "Etc/BtClose"
const ASSET_BT_DELETE: String = "Etc/BtDelete"   # sub_5FD638 0xC3D6A0 (absent in VN fx.idx)
const ASSET_BT_RECEIVE: String = "Etc/BtReceive" # sub_5FD638 0xC3D6B0 (absent in VN fx.idx)

var notice_layout: int = ENoticeLayout.LAYOUT_SINGLE_CLOSE
var bg_sprite_path: String = ASSET_BG_NOTICE
var last_result_id: int = 0
var is_closed: bool = false
var raw_lines: PackedStringArray = PackedStringArray()

var msg_view: CACtrlMsgView = null
var vscroll: CACtrlPosition = null
var btn_primary: CACtrlButton = null
var btn_secondary: CACtrlButton = null


# @c_ref: sub_5F9C57 (ca_part1.c:417625)
func _init(p_id: int = 0, p_layout: int = ENoticeLayout.LAYOUT_SINGLE_CLOSE, p_bg_sprite: String = "") -> void:
	super._init(p_id, Vector2.ZERO, Vector2.ZERO)
	notice_layout = p_layout
	if not p_bg_sprite.is_empty():
		bg_sprite_path = p_bg_sprite
	else:
		bg_sprite_path = ASSET_BG_NOTICE_RET if (notice_layout == ENoticeLayout.LAYOUT_OK_CANCEL or notice_layout == ENoticeLayout.LAYOUT_YES_NO or notice_layout == ENoticeLayout.LAYOUT_RECEIVE_DELETE) else ASSET_BG_NOTICE
	_build_controls()


func _build_controls() -> void:
	var msg_rect: Rect2 = MSG_RECT_SINGLE_OK if notice_layout == ENoticeLayout.LAYOUT_SINGLE_OK else MSG_RECT_STANDARD
	msg_view = CACtrlMsgView.new(CTRL_ID_MSG_VIEW, msg_rect.size)
	msg_view.position = msg_rect.position
	msg_view.set_no_fallback_draw(true, 11)
	register_ctrl(CTRL_ID_MSG_VIEW, msg_view)

	if notice_layout != ENoticeLayout.LAYOUT_SINGLE_OK and notice_layout != ENoticeLayout.LAYOUT_NONE:
		vscroll = CACtrlPosition.new(CTRL_ID_MSG_VIEW + 1, SCROLL_RECT_STANDARD.position, SCROLL_RECT_STANDARD.size, true, false)
		register_ctrl(CTRL_ID_MSG_VIEW + 1, vscroll)

	match notice_layout:
		ENoticeLayout.LAYOUT_OK_CANCEL, ENoticeLayout.LAYOUT_YES_NO, ENoticeLayout.LAYOUT_RECEIVE_DELETE:
			btn_primary = CACtrlButton.new(CTRL_ID_OK, POS_BTN_LEFT)
			btn_primary.no_fallback_draw = true
			register_ctrl(CTRL_ID_OK, btn_primary)
			btn_secondary = CACtrlButton.new(CTRL_ID_CANCEL, POS_BTN_RIGHT)
			btn_secondary.no_fallback_draw = true
			register_ctrl(CTRL_ID_CANCEL, btn_secondary)
		ENoticeLayout.LAYOUT_SINGLE_CLOSE:
			btn_secondary = CACtrlButton.new(CTRL_ID_CANCEL, POS_BTN_CENTER_CLOSE)
			btn_secondary.no_fallback_draw = true
			register_ctrl(CTRL_ID_CANCEL, btn_secondary)
		ENoticeLayout.LAYOUT_SINGLE_OK:
			btn_primary = CACtrlButton.new(CTRL_ID_OK, POS_BTN_CENTER_OK)
			btn_primary.no_fallback_draw = true
			register_ctrl(CTRL_ID_OK, btn_primary)
		ENoticeLayout.LAYOUT_NONE:
			pass


# @c_ref: sub_5FD4E2, sub_5FD638, sub_5FDB92, sub_5FE047
func bind_assets(img_lib: CAImageLib) -> bool:
	if img_lib == null:
		return false
	var any_ok: bool = false
	if not bg_sprite_path.is_empty() and bg_sprite_path != "unknown":
		var bg_res: CAImageResource = img_lib.load_sprite(bg_sprite_path)
		if bg_res != null and bg_res.is_valid():
			set_bg_image(bg_res, true)
			any_ok = true
	if vscroll != null:
		if vscroll.bind_assets(img_lib, false):
			any_ok = true
	match notice_layout:
		ENoticeLayout.LAYOUT_OK_CANCEL:
			if btn_primary != null and btn_primary.bind_sprite(img_lib, [ASSET_BT_OK], POS_BTN_LEFT, "", Vector2.ZERO, "blue", true):
				any_ok = true
			if btn_secondary != null and btn_secondary.bind_sprite(img_lib, [ASSET_BT_CANCEL], POS_BTN_RIGHT, "", Vector2.ZERO, "blue", true):
				any_ok = true
		ENoticeLayout.LAYOUT_YES_NO:
			if btn_primary != null and btn_primary.bind_sprite(img_lib, [ASSET_BT_YES], POS_BTN_LEFT, "", Vector2.ZERO, "blue", true):
				any_ok = true
			if btn_secondary != null and btn_secondary.bind_sprite(img_lib, [ASSET_BT_NO], POS_BTN_RIGHT, "", Vector2.ZERO, "blue", true):
				any_ok = true
		ENoticeLayout.LAYOUT_RECEIVE_DELETE:
			if btn_primary != null and btn_primary.bind_sprite(img_lib, [ASSET_BT_RECEIVE], POS_BTN_LEFT, "", Vector2.ZERO, "blue", true):
				any_ok = true
			if btn_secondary != null and btn_secondary.bind_sprite(img_lib, [ASSET_BT_DELETE], POS_BTN_RIGHT, "", Vector2.ZERO, "blue", true):
				any_ok = true
		ENoticeLayout.LAYOUT_SINGLE_CLOSE:
			if btn_secondary != null and btn_secondary.bind_sprite(img_lib, [ASSET_BT_CLOSE], POS_BTN_CENTER_CLOSE, "", Vector2.ZERO, "blue", true):
				any_ok = true
		ENoticeLayout.LAYOUT_SINGLE_OK:
			if btn_primary != null and btn_primary.bind_sprite(img_lib, [ASSET_BT_OK], POS_BTN_CENTER_OK, "", Vector2.ZERO, "blue", true):
				any_ok = true
		ENoticeLayout.LAYOUT_NONE:
			pass
	return any_ok


# @c_ref: sub_5FBF3F (vertical centering for < 7 lines)
static func compute_center_padding_lines(line_count: int) -> int:
	if line_count < CENTER_MIN_LINES:
		return int((CENTER_MIN_LINES - line_count) / 2)
	return 0


# @c_ref: sub_5FBF3F
func set_notice_text(text_body: String) -> void:
	raw_lines = text_body.split("\n") if not text_body.is_empty() else PackedStringArray()
	if msg_view == null:
		return
	msg_view.clear_messages()
	var pad: int = compute_center_padding_lines(raw_lines.size())
	for _i: int in range(pad):
		msg_view.append_message("", "", CACtrlMsgView.EMsgKind.MSG_NORMAL)
	for line: String in raw_lines:
		msg_view.append_message("", line, CACtrlMsgView.EMsgKind.MSG_NORMAL)


func close_with_result(result_id: int) -> void:
	if is_closed:
		return
	last_result_id = result_id
	is_closed = true
	show_wnd(false)
	dialog_closed.emit(result_id)


func on_escape_pressed() -> bool:
	close_with_result(CTRL_ID_CANCEL)
	return true


func _on_child_command(cid: int) -> void:
	super._on_child_command(cid)
	if cid == CTRL_ID_OK or cid == CTRL_ID_CANCEL:
		close_with_result(cid)
