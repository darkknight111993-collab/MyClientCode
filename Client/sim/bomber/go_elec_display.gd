# @orig_class: CGOElecDisplay
# @c_ref: code_0030.c sub_44F3FD (ctor), sub_44F4B7 (dtor), sub_44F509 (fmt), sub_44F570 (configure), sub_44F0FD (step), sub_44F20D (is_drawable), sub_44F2A5 (draw), sub_44F398 (set_message)
# @status: done
class_name GOElecDisplay
extends GameObject

const TEMPLATE_FORMAT: String = "LobbySquare/ElecDisplay%03d" # 0x00C16B38 (sub_44F509); verified on Drive fx/LobbySquare/ElecDisplay001..003,999
const DEFAULT_MESSAGE_KEY: String = "ElecDisplayMessage"      # 0x00C16A90 (sub_44F3FD)
const INITIAL_SCROLL_X: int = -120                            # this[37] = -120 (sub_44F3FD)
const FRAME_STEP_TICKS: int = 5                               # !(v3 % 5) (sub_44F0FD)
const COLOR_STEP_TICKS: int = 20                              # !(v3 % 20) (sub_44F0FD)
const DRAW_FRAME_Y_OFFSET: int = -91                          # a4 - 91 (sub_44F2A5)
const DRAW_TEXT_Y_OFFSET: int = -96                           # a4 - 96 (sub_44F2A5)
const CLIP_HEIGHT: int = 20                                   # v10[3] = 20 (sub_44F2A5)

var display_id: int = 1                 # a3 in sub_44F570 (1..3, 999)
var enabled: bool = false               # this[51] (sub_44F0B0; ctor sets 1, active only when configured & non-empty message)
var message: String = ""                # this+52 (std::string, default key "ElecDisplayMessage")
var message_len: int = 0                # this[38] = this[56]
var scroll_offset_x: int = INITIAL_SCROLL_X # this[37]
var half_clip_width: int = 48           # this[50] = 6 * char_width_count (sub_44F570)
var frame_count: int = 1                # this[47]
var frame_index: int = 0                # this[48]
var anim_tick_counter: int = 0          # this[49]
var color_palette: Array[Dictionary] = [] # this+43 vector<(text_color, outline_color)>
var color_count: int = 1                # this[41]
var color_index: int = 0                # this[42]
var text_color: Color = Color(1.0, 1.0, 0.2, 1.0)    # this[39] (dword_EEEBD8)
var outline_color: Color = Color(0.0, 0.0, 0.0, 1.0) # this[40] (dword_EEEBDC)

# Optional timed display support (compatibility with test_game_stage.gd & timed LobbySquare marquee)
var remaining_ms: int = 0
var active: bool:
	get:
		return is_drawable()
	set(v):
		enabled = v
		set_valid(v)


# @orig_method: 0x0044F3FD CGOElecDisplay::CGOElecDisplay
func _init() -> void:
	super._init()
	display_id = 1
	template_name = format_template(display_id)
	scroll_offset_x = INITIAL_SCROLL_X
	message = ""
	message_len = 0
	color_palette.clear()
	color_count = 1
	color_index = 0
	frame_count = 1
	frame_index = 0
	anim_tick_counter = 0
	half_clip_width = 48
	enabled = false
	remaining_ms = 0
	set_valid(false)


# @orig_method: 0x0044F509 CGOElecDisplay::FormatTemplate
static func format_template(p_display_id: int) -> String:
	return TEMPLATE_FORMAT % p_display_id


# @orig_method: 0x0044F0B0 CGOElecDisplay::SetEnabled
func set_enabled(p_enabled: bool) -> void:
	enabled = p_enabled
	set_valid(is_drawable())


# @orig_method: 0x0044F398 CGOElecDisplay::SetMessage
func set_message(p_msg: String) -> void:
	if p_msg.is_empty():
		message = ""
		message_len = 0
		set_enabled(false)
		return
	message = p_msg
	message_len = message.length()


# @orig_method: 0x0044F570 CGOElecDisplay::Configure
func configure(
	p_enable: bool,
	p_display_id: int,
	p_half_char_width: int,
	p_message: String,
	p_frame_count: int = 1,
	p_colors: Array[Dictionary] = []
) -> bool:
	set_enabled(p_enable)
	if not p_enable:
		return false
	if p_message.is_empty():
		set_enabled(false)
		return false
	display_id = p_display_id
	message = p_message
	message_len = message.length()
	template_name = format_template(display_id)
	frame_count = maxi(p_frame_count, 1)
	frame_index = 0
	anim_tick_counter = 0
	half_clip_width = 6 * maxi(p_half_char_width, 1)
	scroll_offset_x = INITIAL_SCROLL_X
	color_palette = p_colors.duplicate(true)
	if color_palette.size() > 0:
		color_count = color_palette.size()
		color_index = 0
		text_color = color_palette[0].get("text", text_color) as Color
		outline_color = color_palette[0].get("outline", outline_color) as Color
	else:
		color_count = 1
		color_index = 0
	set_valid(true)
	return true


# @orig_method: 0x0044F20D CGOElecDisplay::IsDrawable
func is_drawable() -> bool:
	return enabled and not message.is_empty() and not template_name.is_empty()


# @orig_method: 0x0044F0FD CGOElecDisplay::StepAnim
func step_anim() -> int:
	if not is_drawable():
		return ANIM_CONTINUE
	anim_tick_counter += 1
	if (anim_tick_counter % FRAME_STEP_TICKS) == 0:
		if frame_count > 0:
			frame_index = (frame_index + 1) % frame_count
	if (anim_tick_counter % COLOR_STEP_TICKS) == 0:
		anim_tick_counter = 0
		if color_count > 0:
			color_index = (color_index + 1) % color_count
		if color_index < color_palette.size():
			text_color = color_palette[color_index].get("text", text_color) as Color
			outline_color = color_palette[color_index].get("outline", outline_color) as Color
	var prev_scroll: int = scroll_offset_x
	scroll_offset_x = prev_scroll + 1
	var wrap_limit: int = 6 * message_len + 20
	if prev_scroll > wrap_limit:
		scroll_offset_x = 2 * (-10 - half_clip_width)
	return ANIM_CONTINUE


# @orig_method: 0x0044F2A5 CGOElecDisplay::Draw (render-state snapshot for GOBomberView Layer 9)
func get_draw_state() -> Dictionary:
	if not is_drawable():
		return {"visible": false}
	return {
		"visible": true,
		"template": template_name,
		"display_id": display_id,
		"frame_index": frame_index,
		"message": message,
		"frame_offset_y": DRAW_FRAME_Y_OFFSET,
		"text_offset_x": -scroll_offset_x - half_clip_width,
		"text_offset_y": DRAW_TEXT_Y_OFFSET,
		"clip_x": -half_clip_width,
		"clip_y": DRAW_FRAME_Y_OFFSET - 10,
		"clip_w": 2 * half_clip_width,
		"clip_h": CLIP_HEIGHT,
		"text_color": text_color,
		"outline_color": outline_color,
	}


# Compatibility helper for LobbySquare/timed tests (drives authentic CGOElecDisplay state)
func trigger(duration_ms: int = 2000, p_message: String = DEFAULT_MESSAGE_KEY, p_display_id: int = 1) -> void:
	remaining_ms = maxi(0, duration_ms)
	configure(true, p_display_id, 8, p_message, 1)


func update(delta_ms: int) -> bool:
	if not is_drawable():
		return false
	step_anim()
	if remaining_ms > 0:
		remaining_ms -= maxi(0, delta_ms)
		if remaining_ms <= 0:
			stop()
			return false
	return true


# @orig_method: 0x0044F4B7 CGOElecDisplay::~CGOElecDisplay / reset
func stop() -> void:
	enabled = false
	remaining_ms = 0
	message = ""
	message_len = 0
	scroll_offset_x = INITIAL_SCROLL_X
	set_valid(false)
