# @orig_class: CWindowMan
# @c_ref: sub_A78F6E, sub_A78E7B, sub_A78323, sub_A783FD, sub_A78401, sub_A78405, sub_A78416, sub_A78567, sub_A78976, sub_A789C9, sub_A78A1A, sub_A78EF9
# @status: done
class_name WindowMan
extends RefCounted

# Sim-layer window manager mirroring CWindowMan (ca_part2.c:473711-474682).
# Tracks modal Z-order stack, active/focused/hover/wheel window IDs, focus lock,
# app active state, and 7 default UI sound slots (-1 = unset, sub_A78323).

const DEFAULT_UI_SOUND_SLOTS: int = 7

var open_dialogs: Array[UIDialog] = []
var focused_dialog: UIDialog = null

var active_window_id: int = 0
var focused_window_id: int = 0
var hover_window_id: int = 0
var wheel_window_id: int = 0
var focus_locked: bool = false
var app_active: bool = true
var default_ui_sounds: Array[int] = []


# @orig_method: 0x00A78F6E CWindowMan::CWindowMan
func _init() -> void:
	open_dialogs = []
	focused_dialog = null
	active_window_id = 0
	focused_window_id = 0
	hover_window_id = 0
	wheel_window_id = 0
	focus_locked = false
	app_active = true
	reset_default_ui_sounds()


# @orig_method: 0x00A78323 CWindowMan::ResetDefaultUISounds
func reset_default_ui_sounds() -> void:
	default_ui_sounds = []
	for _i: int in range(DEFAULT_UI_SOUND_SLOTS):
		default_ui_sounds.append(-1)


# @orig_method: 0x00A78E7B CWindowMan::~CWindowMan
func dispose() -> void:
	close_all()
	active_window_id = 0
	focused_window_id = 0
	hover_window_id = 0
	wheel_window_id = 0
	focus_locked = false


# @orig_method: 0x00A78EF9 CWindowMan::PushOrRaiseModal
func push_dialog(dlg: UIDialog) -> void:
	if dlg == null:
		return
	if open_dialogs.has(dlg):
		open_dialogs.erase(dlg)
	open_dialogs.append(dlg)
	focused_dialog = dlg


# @orig_method: 0x00A78EF9 CWindowMan::BringToFront
func bring_to_front(dlg: UIDialog) -> bool:
	if dlg == null or not open_dialogs.has(dlg):
		return false
	open_dialogs.erase(dlg)
	open_dialogs.append(dlg)
	focused_dialog = dlg
	return true


# @orig_method: 0x00A78567 CWindowMan::GetTopModal
func get_top_dialog() -> UIDialog:
	if open_dialogs.is_empty():
		return null
	return open_dialogs.back() as UIDialog


# @orig_method: 0x00A78A1A CWindowMan::RemoveModal
func pop_dialog(dlg: UIDialog) -> void:
	open_dialogs.erase(dlg)
	if focused_dialog == dlg:
		focused_dialog = open_dialogs.back() if not open_dialogs.is_empty() else null


# @orig_method: 0x00A78567, 0x00A78A1A
func pop_top_modal() -> UIDialog:
	if open_dialogs.is_empty():
		return null
	var top: UIDialog = open_dialogs.pop_back() as UIDialog
	focused_dialog = open_dialogs.back() if not open_dialogs.is_empty() else null
	return top


func close_all() -> void:
	for dlg: UIDialog in open_dialogs:
		if dlg != null:
			dlg.close()
	open_dialogs.clear()
	focused_dialog = null


# @orig_method: 0x00A789C9, 0x00A783FD
func set_active_window(wid: int) -> void:
	active_window_id = wid


# @orig_method: 0x00A78976, 0x00A78401
func set_focused_window(wid: int) -> bool:
	if focus_locked:
		return false
	focused_window_id = wid
	return true


# @orig_method: 0x00A78405, 0x00A78409
func set_hover_window(wid: int) -> void:
	hover_window_id = wid


# @orig_method: 0x00A78416, 0x00A7841A
func set_wheel_window(wid: int) -> void:
	wheel_window_id = wid


# @orig_method: 0x00A78323
func set_default_ui_sound(slot_index: int, sound_id: int) -> bool:
	if slot_index < 0 or slot_index >= DEFAULT_UI_SOUND_SLOTS:
		return false
	default_ui_sounds[slot_index] = sound_id
	return true


func get_default_ui_sound(slot_index: int) -> int:
	if slot_index < 0 or slot_index >= DEFAULT_UI_SOUND_SLOTS:
		return -1
	return default_ui_sounds[slot_index]
