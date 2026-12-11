# @orig_class: CUIButton
# @status: done
class_name UIButton
extends UIDialog

var control_type: int = StageEnums.EUIControlType.UI_BUTTON
var button_state: int = StageEnums.EUIButtonState.BTN_NORMAL
var enabled: bool = true
var label_text: String = ""
var click_count: int = 0
var _on_click: Callable = Callable()


# @orig_method: 0x00A7BFDD CUIButton::CUIButton
func _init(p_label: String = "") -> void:
	super._init()
	control_type = StageEnums.EUIControlType.UI_BUTTON
	button_state = StageEnums.EUIButtonState.BTN_NORMAL
	enabled = true
	label_text = p_label
	click_count = 0


# @orig_method: 0x00A7BEF1 CUIButton::SetState
func set_button_state(state: int) -> void:
	if not enabled:
		button_state = StageEnums.EUIButtonState.BTN_DISABLED
		return
	button_state = state


# @orig_method: 0x00416D42 CUIButton::OnClick
func trigger_click() -> bool:
	if not enabled or not visible:
		return false
	button_state = StageEnums.EUIButtonState.BTN_PRESSED
	click_count += 1
	if _on_click.is_valid():
		_on_click.call(dialog_id)
	return true


func set_enabled(flag: bool) -> void:
	enabled = flag
	button_state = StageEnums.EUIButtonState.BTN_NORMAL if flag else StageEnums.EUIButtonState.BTN_DISABLED


func set_click_handler(cb: Callable) -> void:
	_on_click = cb


func on_window_message(msg: int, wparam: int = 0, lparam: int = 0) -> bool:
	if not enabled or not visible:
		return false
	last_window_message = msg
	var _w: int = wparam
	var _l: int = lparam
	match msg:
		SystemEnums.EWindowMessage.WM_MOUSEMOVE:
			set_button_state(StageEnums.EUIButtonState.BTN_HOVER)
			return true
		SystemEnums.EWindowMessage.WM_LBUTTONDOWN:
			set_button_state(StageEnums.EUIButtonState.BTN_PRESSED)
			return true
		SystemEnums.EWindowMessage.WM_LBUTTONUP:
			var clicked: bool = trigger_click()
			set_button_state(StageEnums.EUIButtonState.BTN_NORMAL)
			return clicked
		_:
			return super.on_window_message(msg, wparam, lparam)
