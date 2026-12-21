# @orig_class: CChatIgnoreDlg
# @status: done
class_name ChatIgnoreDlg
extends UIDialog

# Resolved game_unknown_18 (game_screen_matrix.md): aChatIgnoreDial CWnd title & real sprites
const CWND_TITLE: String = "Chat ignore Dialog"
const SPRITE_BG: String = "Lobby/Dlg_LB_IgnoreList"
const SPRITE_BTN_OK: String = "Etc/Dlg_IgnoreList-Bt_Ok"

var ignored_users: Array[String] = []


# @orig_method: 0x006164EF CChatIgnoreDlg::CChatIgnoreDlg
func _init() -> void:
	super._init()
	ignored_users = []


func add_ignore(user_name: String) -> bool:
	var clean: String = user_name.strip_edges()
	if clean.is_empty() or ignored_users.has(clean):
		return false
	ignored_users.append(clean)
	return true


func remove_ignore(user_name: String) -> bool:
	if not ignored_users.has(user_name):
		return false
	ignored_users.erase(user_name)
	return true


func is_ignored(user_name: String) -> bool:
	return ignored_users.has(user_name)
