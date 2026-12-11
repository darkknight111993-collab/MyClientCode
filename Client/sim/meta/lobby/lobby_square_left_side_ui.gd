# @orig_class: CLobbySquareLeftSideUI
# @status: done
class_name LobbySquareLeftSideUI
extends UIDialog

var quick_menu_open: bool = false
var active_shortcut: String = ""


# @orig_method: 0x004D3936 CLobbySquareLeftSideUI::CLobbySquareLeftSideUI
func _init() -> void:
	super._init()
	quick_menu_open = false
	active_shortcut = ""


func trigger_shortcut(shortcut_name: String) -> void:
	active_shortcut = shortcut_name
	quick_menu_open = true
