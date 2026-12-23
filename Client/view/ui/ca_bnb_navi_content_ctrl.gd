# @orig_class: CBnbNaviContentCtrl
# @c_ref: sub_4B93AE, sub_4B8A1C, sub_4B8A90, sub_4B91EE
# @port_phase: P2_UI_CORE
class_name CABnbNaviContentCtrl
extends CACtrlMsgView

# Direct port of CBnbNaviContentCtrl (ca_part1.c:151125-151699).
# Verified C constants & fields (sub_4B8A90 / sub_4B93AE):
#   - Inherits CCtrlMsgView (sub_A7CDCC / CACtrlMsgView)
#   - Default initial size: (200, 100)
#   - Auto-height formula: (line_count + 1) * (line_height + 1) + 10
#   - Screen clip rect: (0, 0, 800, 600)
#   - Tooltip BG offset from mouse: (-14, -84); tooltip icon inside BG: (+16, +72) (i.e. mouse + (2, -12))
#   - Tooltip backdrop sprite (this[242]): "BnbNavi/Content_Img_TooltipBG" (verified in assets_compact.txt)
#   - Fields: content_type (this[210]), is_new (this+844), is_unread (this+845), is_expanded (this+846),
#             4 string fields (title, summary, detail, tooltip_body)

signal content_clicked(ctrl: CABnbNaviContentCtrl)

const DEFAULT_WIDTH: float = 200.0
const DEFAULT_HEIGHT: float = 100.0
const AUTO_HEIGHT_PADDING: int = 10
const SCREEN_CLIP_RECT: Rect2i = Rect2i(0, 0, 800, 600)
const TOOLTIP_BG_MOUSE_OFFSET: Vector2 = Vector2(-14.0, -84.0)
const TOOLTIP_ICON_IN_BG_OFFSET: Vector2 = Vector2(16.0, 72.0)
const ASSET_TOOLTIP_BG: String = "BnbNavi/Content_Img_TooltipBG"

var content_type: int = 0
var is_new: bool = false
var is_unread: bool = false
var is_expanded: bool = false
var param_a: int = 0
var param_b: int = 0
var title_text: String = ""
var summary_text: String = ""
var detail_text: String = ""
var tooltip_body: String = ""
var tooltip_bg_sprite: CAImageResource = null


# @c_ref: sub_4B93AE (ca_part1.c:151645-151699)
func _init(p_id: int = 0, p_data: Dictionary = {}) -> void:
	super._init(p_id, Vector2(DEFAULT_WIDTH, DEFAULT_HEIGHT))
	set_no_fallback_draw(true, 11)
	if not p_data.is_empty():
		configure_from_dict(p_data)


func configure_from_dict(data: Dictionary) -> void:
	content_type = int(data.get("content_type", 0))
	is_new = bool(data.get("is_new", false))
	is_unread = bool(data.get("is_unread", false))
	is_expanded = false
	param_a = int(data.get("param_a", 0))
	param_b = int(data.get("param_b", 0))
	title_text = str(data.get("title", ""))
	summary_text = str(data.get("summary", ""))
	detail_text = str(data.get("detail", ""))
	tooltip_body = str(data.get("tooltip", ""))
	_refresh_text()


func bind_assets(img_lib: CAImageLib) -> bool:
	if img_lib == null:
		return false
	var res: CAImageResource = img_lib.load_sprite(ASSET_TOOLTIP_BG)
	if res != null and res.is_valid():
		tooltip_bg_sprite = res
		return true
	return false


# @c_ref: sub_4B93AE (line 151690-151692: (line_count + 1) * (line_height + 1) + 10)
static func compute_auto_height(line_count: int, line_height: int) -> int:
	return (maxi(0, line_count) + 1) * (maxi(0, line_height) + 1) + AUTO_HEIGHT_PADDING


# @c_ref: sub_4B8A90 (ca_part1.c:151125-151198)
static func compute_tooltip_bg_pos(mouse_pos: Vector2) -> Vector2:
	return mouse_pos + TOOLTIP_BG_MOUSE_OFFSET


# @c_ref: sub_4B8A90 (ca_part1.c:151125-151198)
static func compute_tooltip_icon_pos(mouse_pos: Vector2) -> Vector2:
	return mouse_pos + TOOLTIP_BG_MOUSE_OFFSET + TOOLTIP_ICON_IN_BG_OFFSET


func update_auto_height(line_height: int = 12) -> float:
	var h: float = float(compute_auto_height(get_line_count(), line_height))
	size = Vector2(size.x, h)
	custom_minimum_size = Vector2(custom_minimum_size.x, h)
	return h


func _refresh_text() -> void:
	clear_messages()
	if not title_text.is_empty():
		append_message("", title_text, EMsgKind.MSG_SYSTEM)
	if not summary_text.is_empty():
		append_message("", summary_text, EMsgKind.MSG_NORMAL)
	if is_expanded and not detail_text.is_empty():
		append_message("", detail_text, EMsgKind.MSG_NORMAL)


func toggle_expanded() -> bool:
	is_expanded = not is_expanded
	_refresh_text()
	return is_expanded


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			is_unread = false
			content_clicked.emit(self)
			accept_event()
