# @orig_class: CWebControl
# @c_ref: sub_A86D9D, sub_A87229
# @port_phase: P2_UI_CORE
class_name CAWebControl
extends RefCounted

# Direct port of CWebControl (ca_part2.c:487600-488087, IDA sub_A86D9D / sub_A86F74 / sub_A87229).
# Verified C fields:
#   - 5 COM interface vtables (0xC9AE74..0xC9ADAC), IWebBrowser2 pointers at this[8]/this[9]
#   - URL buffer capacity: 1024 bytes (0x400, this + 13)
#   - Active/allow flag: this[12] = 1
#   - Teardown (sub_A86F74): detaches connection point (sub_A1F1B0), calls Stop (+56), Quit (+128), Release (+8)
# OS boundary: Win32 COM/ActiveX IWebBrowser2 surface is bridged via navigation_requested/load_state_changed signals.

signal navigation_requested(url: String)
signal load_state_changed(is_loading: bool)

const MAX_URL_BYTES: int = 1024
const NATIVE_BROWSER_HOST_STATUS: String = "os_win32_com_bridged"

var current_url: String = ""
var is_active: bool = true
var is_loading: bool = false
var host_rect: Rect2 = Rect2()


# @c_ref: sub_A86D9D (ca_part2.c:487600-487619)
func _init() -> void:
	current_url = ""
	is_active = true
	is_loading = false
	host_rect = Rect2()


func navigate(url: String) -> bool:
	if not is_active:
		return false
	var trimmed: String = url.strip_edges()
	if trimmed.length() > MAX_URL_BYTES:
		trimmed = trimmed.substr(0, MAX_URL_BYTES)
	current_url = trimmed
	is_loading = not current_url.is_empty()
	load_state_changed.emit(is_loading)
	navigation_requested.emit(current_url)
	return true


func notify_load_complete() -> void:
	if is_loading:
		is_loading = false
		load_state_changed.emit(false)


func set_host_rect(rect: Rect2) -> void:
	host_rect = rect


func close_control() -> void:
	is_loading = false
	current_url = ""
