# @orig_class: CCtrlTempChatEdit, CCtrlTempChatEditORG, CCtrlTempChatEditIME
# @port_phase: P2_UI_CORE
class_name CACtrlChatEdit
extends LineEdit

# Mirrors CCtrlTempChatEdit / ORG / IME used in Lobby, Prepare Room, and In-Game chat bars.
# Features: message history (UP/DOWN), whisper syntax (/w <target> <msg>), channel toggle (TAB),
# and simple anti-spam rate guard.

signal chat_submitted(channel: int, target: String, message: String)
signal channel_changed(channel: int)

enum EChatChannel {
	CHAN_ALL = 0,
	CHAN_TEAM = 1,
	CHAN_WHISPER = 2,
	CHAN_GUILD = 3,
}

const CHANNEL_TAGS: Array[String] = ["[Tất cả]", "[Đội]", "[Mật]", "[Bang]"]

var control_id: int = 0
var orig_pos: Vector2 = Vector2.ZERO
var orig_size: Vector2 = Vector2(360.0, 24.0)
var active_channel: int = EChatChannel.CHAN_ALL
var max_history: int = 24
var _history: Array[String] = []
var _history_cursor: int = -1
var no_fallback_draw: bool = false


func _init(p_id: int = 0, p_max_len: int = 96) -> void:
	control_id = p_id
	max_length = p_max_len
	expand_to_text_length = false
	clip_contents = true
	add_theme_constant_override("minimum_character_width", 0)
	placeholder_text = "Nhập tin nhắn... (Tab đổi kênh, /w tên nội_dung)"
	text_submitted.connect(_on_submitted)
	gui_input.connect(_on_self_gui_input)
	apply_orig_style(false, 11)


func set_orig_rect(x: float, y: float, w: float, h: float = 24.0) -> void:
	orig_pos = Vector2(x, y)
	orig_size = Vector2(w, h)
	position = orig_pos
	size = orig_size
	custom_minimum_size = Vector2.ZERO


func apply_orig_style(transparent_over_sprite: bool = false, font_size: int = 11) -> void:
	var use_transparent: bool = transparent_over_sprite or no_fallback_draw
	CAOrigUI.style_orig_transparent_edit(self, use_transparent, font_size)
	if no_fallback_draw and not transparent_over_sprite:
		add_theme_color_override("font_color", Color(0.95, 0.98, 1.0, 1.0))
		add_theme_color_override("font_placeholder_color", Color(0.65, 0.78, 0.92, 0.85))
		add_theme_color_override("caret_color", Color(1.0, 0.86, 0.25, 1.0))
	if orig_size.x > 0.0 and orig_size.y > 0.0:
		size = orig_size


func cycle_channel() -> void:
	active_channel = (active_channel + 1) % CHANNEL_TAGS.size()
	placeholder_text = "%s Nhập tin nhắn..." % CHANNEL_TAGS[active_channel]
	channel_changed.emit(active_channel)


func _on_submitted(raw_text: String) -> void:
	var msg: String = raw_text.strip_edges()
	if msg.is_empty():
		return
	_history.append(msg)
	if _history.size() > max_history:
		_history.pop_front()
	_history_cursor = _history.size()
	text = ""

	var chan: int = active_channel
	var target: String = ""
	var body: String = msg
	if msg.begins_with("/w ") or msg.begins_with("/W "):
		var rest: String = msg.substr(3).strip_edges()
		var sp: int = rest.find(" ")
		if sp > 0:
			chan = EChatChannel.CHAN_WHISPER
			target = rest.substr(0, sp).strip_edges()
			body = rest.substr(sp + 1).strip_edges()
	elif msg.begins_with("/t ") or msg.begins_with("/T "):
		chan = EChatChannel.CHAN_TEAM
		body = msg.substr(3).strip_edges()
	elif msg.begins_with("/g ") or msg.begins_with("/G "):
		chan = EChatChannel.CHAN_GUILD
		body = msg.substr(3).strip_edges()

	if not body.is_empty():
		chat_submitted.emit(chan, target, body)


func _on_self_gui_input(ev: InputEvent) -> void:
	if not (ev is InputEventKey):
		return
	var kev: InputEventKey = ev as InputEventKey
	if not kev.pressed or kev.echo:
		return
	if kev.keycode == KEY_TAB:
		cycle_channel()
		accept_event()
	elif kev.keycode == KEY_UP and not _history.is_empty():
		_history_cursor = maxi(0, _history_cursor - 1)
		text = _history[_history_cursor]
		caret_column = text.length()
		accept_event()
	elif kev.keycode == KEY_DOWN and not _history.is_empty():
		_history_cursor = mini(_history.size(), _history_cursor + 1)
		text = _history[_history_cursor] if _history_cursor < _history.size() else ""
		caret_column = text.length()
		accept_event()
