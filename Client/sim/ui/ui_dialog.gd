# @orig_class: CUIDialog
# @status: done
class_name UIDialog
extends RefCounted

const DEFAULT_OPACITY: int = 255
const INVALID_Z_ORDER: int = -1

var dialog_id: int = 0
var owner_id: int = 0
var parent_dialog_id: int = 0
var layer_id: int = 0
var z_order: int = INVALID_Z_ORDER
var visible: bool = true
var modal: bool = false
var is_open: bool = false
var opacity: int = DEFAULT_OPACITY
var bounds: Rect2i = Rect2i()
var controls: Array[RefCounted] = []
var active_control_id: int = -1
var last_event_id: int = SystemEnums.EWindowMessage.WM_COMMAND
var last_window_message: int = 0


# @orig_method: 0x00A704A1 CUIDialog::CUIDialog
func _init() -> void:
	z_order = INVALID_Z_ORDER
	visible = true
	modal = false
	is_open = false
	opacity = DEFAULT_OPACITY
	controls = []
	last_event_id = SystemEnums.EWindowMessage.WM_COMMAND
	last_window_message = 0


# @orig_method: 0x00A705CC CUIDialog::Create
func create(config: Dictionary = {}, register_modal: bool = false) -> bool:
	if config.is_empty() and is_open:
		return false
	dialog_id = int(config.get("dialog_id", dialog_id))
	owner_id = int(config.get("owner_id", owner_id))
	layer_id = int(config.get("layer_id", layer_id))
	modal = bool(config.get("modal", register_modal))
	opacity = int(config.get("opacity", DEFAULT_OPACITY))
	var cfg_z: int = int(config.get("z_order", INVALID_Z_ORDER))
	z_order = cfg_z if cfg_z != INVALID_Z_ORDER else 0
	if config.has("bounds") and config["bounds"] is Rect2i:
		bounds = config["bounds"]
	is_open = true
	visible = true
	return true


func open() -> void:
	is_open = true
	visible = true


# @orig_method: 0x00A70B28 CUIDialog::~CUIDialog
func close() -> void:
	is_open = false
	visible = false
	active_control_id = -1
	controls.clear()


func add_control(control: RefCounted) -> void:
	if control != null and not controls.has(control):
		controls.append(control)


func remove_control(control: RefCounted) -> void:
	controls.erase(control)


func set_visible(flag: bool) -> void:
	visible = flag


func set_opacity(value: int) -> void:
	opacity = clampi(value, 0, 255)


func on_ctrl_event(ctrl_id: int, event_code: int, payload: Variant = null) -> bool:
	if not is_open:
		return false
	active_control_id = ctrl_id
	last_event_id = event_code
	var _ignored: Variant = payload
	return true


func on_window_message(msg: int, wparam: int = 0, lparam: int = 0) -> bool:
	if not is_open:
		return false
	last_window_message = msg
	match msg:
		SystemEnums.EWindowMessage.WM_COMMAND:
			return on_ctrl_event(wparam, msg, lparam)
		SystemEnums.EWindowMessage.WM_KEYDOWN, \
		SystemEnums.EWindowMessage.WM_KEYUP, \
		SystemEnums.EWindowMessage.WM_CHAR, \
		SystemEnums.EWindowMessage.WM_MOUSEMOVE, \
		SystemEnums.EWindowMessage.WM_LBUTTONDOWN, \
		SystemEnums.EWindowMessage.WM_LBUTTONUP, \
		SystemEnums.EWindowMessage.WM_RBUTTONDOWN, \
		SystemEnums.EWindowMessage.WM_RBUTTONUP:
			return true
		_:
			return false


func update(delta_ms: int) -> void:
	if not is_open or delta_ms < 0:
		return
