# @orig_class: CNMAuthMan
# @status: done
class_name NMAuthMan
extends RefCounted

var session_token: String = ""
var authenticated: bool = false
var last_error_code: int = 0


# @orig_method: 0x0054562A CNMAuthMan::CNMAuthMan
func _init() -> void:
	session_token = ""
	authenticated = false
	last_error_code = 0


# @orig_method: 0x0054565A CNMAuthMan::~CNMAuthMan
func dispose() -> void:
	logout()


func authenticate(token: String) -> bool:
	if token.is_empty():
		last_error_code = 1
		return false
	session_token = token
	authenticated = true
	last_error_code = 0
	return true


func logout() -> void:
	session_token = ""
	authenticated = false
