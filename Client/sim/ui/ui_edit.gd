# @orig_class: CUIEdit
# @status: done
class_name UIEdit
extends UIDialog

var control_type: int = StageEnums.EUIControlType.UI_EDIT
var text: String = ""
var max_length: int = 256
var password_mode: bool = false
var focused: bool = false
var caret_pos: int = 0


# @orig_method: 0x008E1818 CUIEdit::CUIEdit
func _init(p_max_length: int = 256, p_password: bool = false) -> void:
	super._init()
	control_type = StageEnums.EUIControlType.UI_EDIT
	max_length = maxi(p_max_length, 1)
	password_mode = p_password
	text = ""
	caret_pos = 0


# @orig_method: 0x00424C3F CUIEdit::SetText
func set_text(value: String) -> void:
	text = value.substr(0, max_length)
	caret_pos = text.length()


func append_char(ch: String) -> bool:
	if text.length() + ch.length() > max_length:
		return false
	text += ch
	caret_pos = text.length()
	return true


func backspace() -> void:
	if text.length() > 0:
		text = text.substr(0, text.length() - 1)
		caret_pos = text.length()


func on_window_message(msg: int, wparam: int = 0, lparam: int = 0) -> bool:
	last_window_message = msg
	var _l: int = lparam
	match msg:
		SystemEnums.EWindowMessage.WM_LBUTTONDOWN:
			focused = true
			return true
		SystemEnums.EWindowMessage.WM_KEYDOWN:
			if wparam == 8:
				backspace()
				return true
			return focused
		SystemEnums.EWindowMessage.WM_CHAR:
			if focused and wparam >= 32:
				return append_char(char(wparam))
			return false
		_:
			return super.on_window_message(msg, wparam, lparam)
