# @orig_class: CModifyRoomInfoDlg
# @status: done
class_name ModifyRoomInfoDlg
extends UIDialog

var room_title: String = ""
var room_password: String = ""
var allow_items: bool = true
var applied: bool = false


# @orig_method: 0x0062EA18 CModifyRoomInfoDlg::CModifyRoomInfoDlg
func _init() -> void:
	super._init()
	room_title = ""
	room_password = ""
	allow_items = true
	applied = false


func apply_changes(p_title: String, p_password: String = "", p_allow_items: bool = true) -> Dictionary:
	room_title = p_title.strip_edges()
	room_password = p_password
	allow_items = p_allow_items
	applied = true
	close()
	return {
		"title": room_title,
		"has_password": not room_password.is_empty(),
		"allow_items": allow_items,
	}
