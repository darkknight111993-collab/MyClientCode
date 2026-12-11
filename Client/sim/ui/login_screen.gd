# @orig_class: CLoginScreen
# @status: done
class_name LoginScreen
extends UIDialog

var username: String = ""
var password_masked: String = ""
var remember_id: bool = false
var submit_requested: bool = false


func _init() -> void:
	super._init()
	username = ""
	password_masked = ""
	remember_id = false
	submit_requested = false


func set_credentials(p_username: String, p_password: String) -> void:
	username = p_username.strip_edges()
	password_masked = "*".repeat(p_password.length())


func request_submit() -> bool:
	if username.is_empty() or password_masked.is_empty():
		return false
	submit_requested = true
	return true


func on_window_message(msg: int, wparam: int = 0, lparam: int = 0) -> bool:
	last_window_message = msg
	if msg == SystemEnums.EWindowMessage.WM_KEYDOWN and wparam == 13:
		return request_submit()
	if msg == SystemEnums.EWindowMessage.WM_COMMAND:
		return request_submit()
	return super.on_window_message(msg, wparam, lparam)
