# @orig_class: CInputMan
# @status: done
class_name InputMan
extends RefCounted

var pressed_keys: Dictionary = {}
var mouse_pos: Vector2i = Vector2i.ZERO
var mouse_buttons: int = 0


# @orig_method: 0x00A81DAF CInputMan::CInputMan
func _init() -> void:
	pressed_keys = {}
	mouse_pos = Vector2i.ZERO
	mouse_buttons = 0


# @orig_method: 0x00A81EB4 CInputMan::~CInputMan
func dispose() -> void:
	pressed_keys.clear()
	mouse_buttons = 0


func set_key_state(key_code: int, down: bool) -> void:
	pressed_keys[key_code] = down


func is_key_down(key_code: int) -> bool:
	return bool(pressed_keys.get(key_code, false))


func dispatch_window_message(msg: int, key_or_btn: int = 0) -> void:
	match msg:
		SystemEnums.EWindowMessage.WM_KEYDOWN:
			set_key_state(key_or_btn, true)
		SystemEnums.EWindowMessage.WM_KEYUP:
			set_key_state(key_or_btn, false)
		SystemEnums.EWindowMessage.WM_LBUTTONDOWN:
			mouse_buttons |= 1
		SystemEnums.EWindowMessage.WM_LBUTTONUP:
			mouse_buttons &= ~1
		SystemEnums.EWindowMessage.WM_RBUTTONDOWN:
			mouse_buttons |= 2
		SystemEnums.EWindowMessage.WM_RBUTTONUP:
			mouse_buttons &= ~2
