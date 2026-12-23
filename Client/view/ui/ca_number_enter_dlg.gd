# @orig_class: CNumberEnterDlg, CLucciEnterDlg, CQuantityEnterDlg
# @c_ref: sub_8471DD, sub_847247, sub_84730D, sub_847341, sub_84757A, sub_84785F, sub_8478C4, sub_84791E, sub_8479DC, sub_847A6C, sub_84863E
# @port_phase: P2_UI_CORE
class_name CANumberEnterDlg
extends CAWndView

# Direct port of CNumberEnterDlg (ca_part1.c:899482-899955, ca_part2.c:41-115).
# Verified C behavior (sub_84863E):
#   - Cancel button: ID = 2, pos = (135, 100), sprite = "Etc/BtCancel", initially enabled.
#   - OK button:     ID = 8000, pos = (19, 100), sprite = "Etc/BtOk", initially disabled until valid.
#   - Edit control:  ID = 8001, rect = (111, 62, 147, 17), max_len = 9, numeric style (0x800).
#   - Digit validation (sub_84785F): every character satisfies '0'..'9' ((c - 48) <= 9).
#   - OK button (ID 8000, sub_84757A) or Enter key (VK_RETURN=13, sub_8475A3): validates and closes with result = 3.
#   - Verified subclass backgrounds in assets_compact.txt:
#       CLucciEnterDlg    (sub_84730D, sub_8478C4, sub_847A6C): "Exchange/Ex_DlgLucci"
#                         (min 10000, max user_lucci; prompt at (33, 34), RGB(0, 73, 147))
#       CQuantityEnterDlg (sub_847341, sub_84791E): "Exchange/Ex_DlgQuantity" (max limit)

signal number_submitted(value: int, result_id: int)
signal dialog_closed(result_id: int)

enum ENumberKind {
	KIND_CUSTOM = 0,
	KIND_LUCCI = 1,
	KIND_QUANTITY = 2,
}

const CTRL_ID_OK: int = 8000
const CTRL_ID_CANCEL: int = 2
const CTRL_ID_EDIT: int = 8001

const RESULT_SUBMIT: int = 3
const RESULT_CANCEL: int = 2
const LUCCI_MIN_DEFAULT: int = 10000
const EDIT_MAX_LENGTH: int = 9

const POS_BTN_OK: Vector2 = Vector2(19.0, 100.0)
const POS_BTN_CANCEL: Vector2 = Vector2(135.0, 100.0)
const EDIT_RECT: Rect2i = Rect2i(111, 62, 147, 17)
const LUCCI_PROMPT_POS: Vector2 = Vector2(33.0, 34.0)
const LUCCI_PROMPT_COLOR: Color = Color8(0, 73, 147)

const ASSET_BG_LUCCI: String = "Exchange/Ex_DlgLucci"
const ASSET_BG_QUANTITY: String = "Exchange/Ex_DlgQuantity"
const ASSET_BT_OK: String = "Etc/BtOk"
const ASSET_BT_CANCEL: String = "Etc/BtCancel"

var number_kind: int = ENumberKind.KIND_CUSTOM
var bg_sprite_path: String = ""
var min_value: int = 0
var max_value: int = 0
var has_max_limit: bool = false
var last_result_id: int = 0
var is_closed: bool = false

var btn_ok: CACtrlButton = null
var btn_cancel: CACtrlButton = null
var num_edit: CACtrlEdit = null


# @c_ref: sub_8471DD, sub_84863E (ca_part1.c:899482-899492, ca_part2.c:41-115)
func _init(p_id: int = 0, p_kind: int = ENumberKind.KIND_CUSTOM, p_max_value: int = 0) -> void:
	super._init(p_id, Vector2.ZERO, Vector2.ZERO)
	number_kind = p_kind
	match number_kind:
		ENumberKind.KIND_LUCCI:
			bg_sprite_path = ASSET_BG_LUCCI
			min_value = LUCCI_MIN_DEFAULT
			max_value = maxi(0, p_max_value)
			has_max_limit = p_max_value > 0
		ENumberKind.KIND_QUANTITY:
			bg_sprite_path = ASSET_BG_QUANTITY
			min_value = 0
			max_value = maxi(0, p_max_value)
			has_max_limit = p_max_value > 0
		_:
			bg_sprite_path = ""
			min_value = 0
			max_value = maxi(0, p_max_value)
			has_max_limit = p_max_value > 0
	_build_controls()


# @c_ref: sub_84863E (ca_part2.c:41-115)
func _build_controls() -> void:
	btn_ok = CACtrlButton.new(CTRL_ID_OK, POS_BTN_OK)
	btn_ok.no_fallback_draw = true
	btn_ok.enable_btn(false)
	register_ctrl(CTRL_ID_OK, btn_ok)

	btn_cancel = CACtrlButton.new(CTRL_ID_CANCEL, POS_BTN_CANCEL)
	btn_cancel.no_fallback_draw = true
	btn_cancel.enable_btn(true)
	register_ctrl(CTRL_ID_CANCEL, btn_cancel)

	num_edit = CACtrlEdit.new(CTRL_ID_EDIT, EDIT_MAX_LENGTH, false)
	num_edit.no_fallback_draw = true
	num_edit.set_orig_rect(
		float(EDIT_RECT.position.x),
		float(EDIT_RECT.position.y),
		float(EDIT_RECT.size.x),
		float(EDIT_RECT.size.y)
	)
	num_edit.apply_orig_style(true, 11)
	num_edit.text_submitted.connect(_on_edit_enter)
	num_edit.text_changed.connect(_on_edit_text_changed)
	register_ctrl(CTRL_ID_EDIT, num_edit)


# @c_ref: sub_8479DC (ca_part1.c:899881-899905)
func bind_assets(img_lib: CAImageLib, p_custom_bg: String = "") -> bool:
	if not p_custom_bg.is_empty():
		bg_sprite_path = p_custom_bg
	if img_lib == null:
		return false
	var ok: bool = false
	if not bg_sprite_path.is_empty():
		var res: CAImageResource = img_lib.load_sprite(bg_sprite_path)
		if res != null and res.is_valid():
			set_bg_image(res, true)
			ok = true
	if btn_ok != null and btn_ok.bind_sprite(img_lib, [ASSET_BT_OK], POS_BTN_OK, "", Vector2.ZERO, "blue", true):
		ok = true
	if btn_cancel != null and btn_cancel.bind_sprite(img_lib, [ASSET_BT_CANCEL], POS_BTN_CANCEL, "", Vector2.ZERO, "blue", true):
		ok = true
	return ok


# @c_ref: sub_84785F (ca_part1.c:899807-899833)
static func is_valid_digits(raw: String) -> bool:
	if raw.is_empty():
		return false
	for i: int in range(raw.length()):
		var code: int = raw.unicode_at(i)
		if code < 48 or code > 57:
			return false
	return true


func set_input_text(raw: String) -> void:
	if num_edit != null:
		num_edit.text = raw
	_refresh_ok_enabled()


func get_input_text() -> String:
	return num_edit.text if num_edit != null else ""


func get_parsed_value() -> int:
	var raw: String = get_input_text()
	if not is_valid_digits(raw):
		return -1
	return int(raw)


func is_value_in_range(val: int) -> bool:
	if val < min_value:
		return false
	if has_max_limit and val > max_value:
		return false
	return true


func _refresh_ok_enabled() -> void:
	if btn_ok == null:
		return
	var val: int = get_parsed_value()
	btn_ok.enable_btn(val >= 0 and is_value_in_range(val))


# @c_ref: sub_8472C2, sub_8475A3 (ca_part1.c:899515-899523, 899659-899666)
func submit_current() -> bool:
	var val: int = get_parsed_value()
	if val < 0 or not is_value_in_range(val):
		return false
	last_result_id = RESULT_SUBMIT
	is_closed = true
	show_wnd(false)
	number_submitted.emit(val, RESULT_SUBMIT)
	dialog_closed.emit(RESULT_SUBMIT)
	return true


func cancel_dialog() -> void:
	last_result_id = RESULT_CANCEL
	is_closed = true
	show_wnd(false)
	dialog_closed.emit(RESULT_CANCEL)


func _on_edit_text_changed(_new_text: String) -> void:
	_refresh_ok_enabled()


func _on_edit_enter(_new_text: String) -> void:
	submit_current()


# @c_ref: sub_84757A (ca_part1.c:899651-899656)
func _on_child_command(cid: int) -> void:
	super._on_child_command(cid)
	if cid == CTRL_ID_OK or cid == RESULT_SUBMIT:
		submit_current()
	elif cid == CTRL_ID_CANCEL:
		cancel_dialog()
