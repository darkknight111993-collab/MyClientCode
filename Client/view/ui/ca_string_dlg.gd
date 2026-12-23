# @orig_class: CStringDlg
# @c_ref: sub_636DE2, sub_6351A9, sub_63C81C, sub_63C6A3
# @port_phase: P2_UI_CORE
class_name CAStringDlg
extends CANoticeDlg

# Direct port of CStringDlg (ca_part1.c:462077-463483, 466930-467028).
# Verified C behavior (sub_636DE2 & sub_63C81C):
#   - Inherits CNoticeDlg (sub_5F9C57)
#   - Background: Etc/Dlg_Notice_Ret (verified in assets_compact.txt)
#   - Embeds CCtrlMultiEdit (sub_8E186C), ID = 4646 (sub_A70AFE(4646))
#   - Exact CCtrlMultiEdit rect (sub_63C81C, lines 467001-467009):
#       Rect2i(35, 86, 220, 95), max_chars_per_line = 35, max_total_chars = 320.
#   - Single-line Z-Order sibling (sub_63C6A3, lines 466948-466954):
#       ID = 4646, Rect2i(48, 140, 228, 12), max_chars = 16.

signal text_submitted(value: String)

const CTRL_ID_MULTI_EDIT: int = 4646
const EDIT_RECT_MULTILINE: Rect2i = Rect2i(35, 86, 220, 95)
const EDIT_MAX_LINE_CHARS: int = 35
const EDIT_MAX_TOTAL_CHARS: int = 320
const EDIT_RECT_SINGLELINE_ZORDER: Rect2i = Rect2i(48, 140, 228, 12)
const EDIT_MAX_SINGLELINE_CHARS: int = 16

var prompt_text: String = ""
var default_value: String = ""
var multi_edit: CACtrlMultiEdit = null


# @c_ref: sub_636DE2, sub_63C81C (ca_part1.c:463447-463483, 466987-467028)
func _init(p_id: int = 0, p_prompt: String = "", p_default: String = "") -> void:
	prompt_text = p_prompt
	default_value = p_default
	super._init(p_id, ENoticeLayout.LAYOUT_OK_CANCEL, ASSET_BG_NOTICE_RET)
	multi_edit = CACtrlMultiEdit.new(CTRL_ID_MULTI_EDIT, EDIT_MAX_TOTAL_CHARS)
	multi_edit.set_orig_rect(
		float(EDIT_RECT_MULTILINE.position.x),
		float(EDIT_RECT_MULTILINE.position.y),
		float(EDIT_RECT_MULTILINE.size.x),
		float(EDIT_RECT_MULTILINE.size.y)
	)
	multi_edit.apply_orig_style(true, 11)
	multi_edit.text = default_value
	multi_edit.submit_requested.connect(_on_multi_edit_submit)
	register_ctrl(CTRL_ID_MULTI_EDIT, multi_edit)
	if not prompt_text.is_empty():
		set_notice_text(prompt_text)


func set_edit_rect(x: float, y: float, w: float, h: float) -> void:
	if multi_edit != null:
		multi_edit.set_orig_rect(x, y, w, h)


func get_input_text() -> String:
	return multi_edit.text if multi_edit != null else ""


func set_input_text(val: String) -> void:
	if multi_edit != null:
		multi_edit.text = val


func _on_multi_edit_submit(full_text: String) -> void:
	text_submitted.emit(full_text)
	close_with_result(CTRL_ID_OK)


func _on_child_command(cid: int) -> void:
	if cid == CTRL_ID_OK:
		text_submitted.emit(get_input_text())
	super._on_child_command(cid)
