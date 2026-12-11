# @orig_class: CWindowMan
# @status: done
class_name WindowMan
extends RefCounted

var open_dialogs: Array[UIDialog] = []
var focused_dialog: UIDialog = null


# @orig_method: 0x00A78F6E CWindowMan::CWindowMan
func _init() -> void:
	open_dialogs = []
	focused_dialog = null


# @orig_method: 0x00A78E7B CWindowMan::~CWindowMan
func dispose() -> void:
	close_all()


func push_dialog(dlg: UIDialog) -> void:
	if dlg == null:
		return
	if not open_dialogs.has(dlg):
		open_dialogs.append(dlg)
	focused_dialog = dlg


func pop_dialog(dlg: UIDialog) -> void:
	open_dialogs.erase(dlg)
	if focused_dialog == dlg:
		focused_dialog = open_dialogs.back() if not open_dialogs.is_empty() else null


func close_all() -> void:
	for dlg: UIDialog in open_dialogs:
		if dlg != null:
			dlg.close()
	open_dialogs.clear()
	focused_dialog = null
