# @orig_class: CAdminMsgViewBase
# @c_ref: sub_A80F64, sub_A80FF6
# @port_phase: P2_UI_CORE
class_name CAAdminMsgViewBase
extends CAWndView

# Direct port of CAdminMsgViewBase (ca_part2.c:482113-482440).
# Static centered ChatBalloon overlay (NOT a scrolling marquee).
# Verified C fields (sub_A80F64 / sub_A8109B / sub_A81160):
#   - Loads sprite "Game/ChatBalloon" (aGameChatballoo_0, verified fx/Game/ChatBalloon in assets_compact.txt)
#   - this[13] = 60 (MAX_CHARS_PER_LINE)
#   - this[15] = 10000 (display duration in ms = 10 seconds)
#   - this[14] = 0 (elapsed timer ms)
#   - Anchor centered on ((screen_w - ime_right_inset - box_w) / 2, (screen_h - box_h) / 2)

signal admin_message_shown(message: String)
signal admin_message_expired(message: String)

const ASSET_CHAT_BALLOON: String = "Game/ChatBalloon"
const MAX_CHARS_PER_LINE: int = 60
const DEFAULT_METRIC_60: int = MAX_CHARS_PER_LINE
const DEFAULT_DISPLAY_DURATION_MS: int = 10000

var balloon_sprite: CAImageResource = null
var metric_limit: int = MAX_CHARS_PER_LINE
var display_duration_ms: int = DEFAULT_DISPLAY_DURATION_MS
var elapsed_ms: int = 0
var ime_right_inset: int = 0
var queue: Array[String] = []
var active_message: String = ""
var is_showing_message: bool = false
var label_ctrl: CACtrlLabel = null


# @c_ref: sub_A80F64 (ca_part2.c:482113-482142)
func _init(p_id: int = 0, p_pos: Vector2 = Vector2.ZERO, p_size: Vector2 = Vector2.ZERO) -> void:
	super._init(p_id, p_pos, p_size)
	metric_limit = MAX_CHARS_PER_LINE
	display_duration_ms = DEFAULT_DISPLAY_DURATION_MS
	elapsed_ms = 0
	label_ctrl = CACtrlLabel.new(p_id * 10 + 1, "", Vector2.ZERO)
	register_ctrl(p_id * 10 + 1, label_ctrl)
	visible = false


# @c_ref: sub_A81160, sub_A8109B (ca_part2.c:482152-482440)
func compute_anchor_pos(screen_size: Vector2i, box_size: Vector2i) -> Vector2i:
	@warning_ignore("integer_division")
	var x: int = (screen_size.x - ime_right_inset - box_size.x) / 2
	@warning_ignore("integer_division")
	var y: int = (screen_size.y - box_size.y) / 2
	return Vector2i(x, y)


func bind_assets(img_lib: CAImageLib) -> bool:
	if img_lib == null:
		return false
	var res: CAImageResource = img_lib.load_sprite(ASSET_CHAT_BALLOON)
	if res != null and res.is_valid():
		balloon_sprite = res
		set_bg_image(res, false)
		return true
	return false


func push_admin_message(msg: String) -> void:
	if msg.is_empty():
		return
	queue.append(msg)
	if not is_showing_message:
		_show_next_message()


func _show_next_message() -> void:
	if queue.is_empty():
		active_message = ""
		is_showing_message = false
		elapsed_ms = 0
		if label_ctrl != null:
			label_ctrl.text = ""
		visible = false
		return
	active_message = str(queue.pop_front())
	is_showing_message = true
	elapsed_ms = 0
	if label_ctrl != null:
		label_ctrl.text = active_message
	visible = true
	admin_message_shown.emit(active_message)


func tick_ms(delta_ms: int) -> void:
	if not is_showing_message:
		return
	elapsed_ms += maxi(0, delta_ms)
	if elapsed_ms >= display_duration_ms:
		var finished: String = active_message
		is_showing_message = false
		admin_message_expired.emit(finished)
		_show_next_message()


func clear_messages() -> void:
	queue.clear()
	active_message = ""
	is_showing_message = false
	elapsed_ms = 0
	if label_ctrl != null:
		label_ctrl.text = ""
	visible = false


func _process(delta: float) -> void:
	if is_showing_message:
		tick_ms(int(round(delta * 1000.0)))
